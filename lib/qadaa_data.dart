import 'dart:convert';

import 'package:path/path.dart' as path;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

/// A single manually logged make-up prayer. Timestamps are stored in UTC.
class PrayerRecord {
  const PrayerRecord({required this.prayer, required this.completedAt});

  final String prayer;
  final DateTime completedAt;

  Map<String, Object?> toJson() => {
        'prayer': prayer,
        'completedAt': completedAt.toUtc().toIso8601String(),
      };

  factory PrayerRecord.fromJson(Map<String, Object?> json) {
    final prayer = json['prayer'];
    final completedAt = json['completedAt'];
    if (prayer is! String ||
        !_validPrayers.contains(prayer) ||
        completedAt is! String) {
      throw const FormatException('Invalid Qadaa prayer record');
    }
    try {
      return PrayerRecord(
        prayer: prayer,
        completedAt: DateTime.parse(completedAt).toUtc(),
      );
    } on FormatException {
      throw const FormatException('Invalid Qadaa prayer timestamp');
    }
  }
}

const _validPrayers = {'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'};

/// Transactional local-first persistence.
///
/// Prayer records and planning values are committed in one SQLite transaction.
/// The legacy SharedPreferences keys are read only during migration and are
/// intentionally retained as a recovery source after the migration commits.
class QadaaPrayerStore {
  QadaaPrayerStore._();

  static const storageKey = 'qadaa.store.v1';
  static const recordsKey = 'qadaa.prayerRecords';
  static const legacyCompletedKey = 'qadaa.legacyCompleted';
  static const maxHistoryBytes = 4 * 1024 * 1024;
  static const maxRecords = 100000;
  static const maxLegacyCompleted = 1000000000;

  static const _databaseName = 'qadaa.db';
  static const _metaTable = 'qadaa_meta';
  static const _recordsTable = 'prayer_records';
  static Future<Database>? _databaseFuture;
  static String? _databasePathOverride;

  /// Isolates SQLite files between Flutter test suites.
  static void setDatabasePathForTesting(String value) {
    _databasePathOverride = value;
  }

  static Future<String> _databasePath() async =>
      _databasePathOverride ?? path.join(await getDatabasesPath(), _databaseName);

  static Future<Database> _database() {
    return _databaseFuture ??= _openDatabase().catchError((Object error) {
      _databaseFuture = null;
      throw error;
    });
  }

  static Future<Database> _openDatabase() async {
    final db = await openDatabase(
      await _databasePath(),
      version: 1,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
        await database.execute('PRAGMA journal_mode = WAL');
        await database.execute('PRAGMA synchronous = FULL');
      },
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE $_metaTable (
            id INTEGER PRIMARY KEY CHECK (id = 1),
            schema_version INTEGER NOT NULL,
            years INTEGER NOT NULL CHECK (years BETWEEN 0 AND 80),
            daily_target INTEGER NOT NULL CHECK (daily_target BETWEEN 1 AND 20),
            legacy_completed INTEGER NOT NULL
              CHECK (legacy_completed BETWEEN 0 AND $maxLegacyCompleted),
            migration_complete INTEGER NOT NULL CHECK (migration_complete IN (0, 1))
          )
        ''');
        await database.execute('''
          CREATE TABLE $_recordsTable (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            prayer TEXT NOT NULL
              CHECK (prayer IN ('fajr', 'dhuhr', 'asr', 'maghrib', 'isha')),
            completed_at_utc TEXT NOT NULL,
            UNIQUE (prayer, completed_at_utc)
          )
        ''');
        await database.insert(_metaTable, {
          'id': 1,
          'schema_version': 1,
          'years': 0,
          'daily_target': 5,
          'legacy_completed': 0,
          'migration_complete': 0,
        });
      },
    );
    try {
      await _migrateLegacyData(db);
      return db;
    } catch (_) {
      await db.close();
      rethrow;
    }
  }

  static Future<void> _migrateLegacyData(Database db) async {
    final meta = await db.query(_metaTable, where: 'id = ?', whereArgs: [1]);
    if (meta.isNotEmpty && meta.first['migration_complete'] == 1) return;

    // Decode the most recent envelope first, then fall back to the older keys.
    // No legacy key is deleted, even after a successful import.
    final prefs = await SharedPreferences.getInstance();
    QadaaPrayerStoreSnapshot snapshot;
    final envelope = prefs.getString(storageKey);
    if (envelope != null) {
      try {
        snapshot = _decodeEnvelope(envelope);
      } on FormatException {
        snapshot = _readLegacyKeys(prefs);
      } on TypeError {
        snapshot = _readLegacyKeys(prefs);
      }
    } else {
      snapshot = _readLegacyKeys(prefs);
    }

    await db.transaction((txn) async {
      await txn.delete(_recordsTable);
      for (final record in snapshot.records) {
        await txn.insert(_recordsTable, {
          'prayer': record.prayer,
          'completed_at_utc': record.completedAt.toUtc().toIso8601String(),
        });
      }
      await txn.insert(
        _metaTable,
        {
          'id': 1,
          'schema_version': 1,
          'years': snapshot.years,
          'daily_target': snapshot.dailyTarget,
          'legacy_completed': snapshot.legacyCompleted,
          'migration_complete': 1,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  static QadaaPrayerStoreSnapshot _readLegacyKeys(
    SharedPreferences prefs,
  ) {
    final legacy = (prefs.getInt(legacyCompletedKey) ??
            prefs.getInt('qadaa.completed') ??
            0)
        .clamp(0, maxLegacyCompleted)
        .toInt();
    final years = (prefs.getInt('qadaa.years') ?? 0).clamp(0, 80).toInt();
    final dailyTarget =
        (prefs.getInt('qadaa.dailyTarget') ?? 5).clamp(1, 20).toInt();
    final raw = prefs.getString(recordsKey);
    var records = <PrayerRecord>[];
    if (raw != null && raw.isNotEmpty) {
      try {
        records = _decodeRecords(raw);
      } on FormatException {
        records = <PrayerRecord>[];
      } on TypeError {
        records = <PrayerRecord>[];
      }
    }
    return QadaaPrayerStoreSnapshot(
      legacyCompleted: legacy,
      records: records,
      years: years,
      dailyTarget: dailyTarget,
    );
  }

  static Future<QadaaPrayerStoreSnapshot> load() async {
    final db = await _database();
    final meta = await db.query(_metaTable, where: 'id = ?', whereArgs: [1]);
    if (meta.isEmpty || meta.first['migration_complete'] != 1) {
      throw StateError('Qadaa database migration did not complete');
    }
    final row = meta.first;
    final rows = await db.query(
      _recordsTable,
      orderBy: 'completed_at_utc DESC, id DESC',
    );
    final records = rows
        .map((item) => PrayerRecord.fromJson({
              'prayer': item['prayer'],
              'completedAt': item['completed_at_utc'],
            }))
        .toList();
    return QadaaPrayerStoreSnapshot(
      legacyCompleted: row['legacy_completed'] as int,
      records: records,
      years: row['years'] as int,
      dailyTarget: row['daily_target'] as int,
    );
  }

  static Future<void> save(QadaaPrayerStoreSnapshot snapshot) async {
    _validateSnapshot(snapshot);
    final db = await _database();
    await db.transaction((txn) async {
      await txn.delete(_recordsTable);
      for (final record in snapshot.records) {
        await txn.insert(_recordsTable, {
          'prayer': record.prayer,
          'completed_at_utc': record.completedAt.toUtc().toIso8601String(),
        });
      }
      await txn.insert(
        _metaTable,
        {
          'id': 1,
          'schema_version': 1,
          'years': snapshot.years,
          'daily_target': snapshot.dailyTarget,
          'legacy_completed': snapshot.legacyCompleted,
          'migration_complete': 1,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  static void _validateSnapshot(QadaaPrayerStoreSnapshot snapshot) {
    if (snapshot.legacyCompleted < 0 ||
        snapshot.legacyCompleted > maxLegacyCompleted ||
        snapshot.years < 0 ||
        snapshot.years > 80 ||
        snapshot.dailyTarget < 1 ||
        snapshot.dailyTarget > 20) {
      throw ArgumentError(
        'Qadaa data contains values outside supported limits',
      );
    }
    if (snapshot.records.length > maxRecords) {
      throw ArgumentError(
        'Prayer history exceeds the supported record limit',
      );
    }
    for (final record in snapshot.records) {
      if (!_validPrayers.contains(record.prayer)) {
        throw ArgumentError('Prayer history contains an invalid prayer type');
      }
    }
    _rejectDuplicateRecords(snapshot.records);
    _encodeEnvelope(snapshot); // Enforce the persisted-size limit.
  }

  static String _encodeEnvelope(QadaaPrayerStoreSnapshot snapshot) {
    final result = jsonEncode({
      'format': 'qadaa-store',
      'version': 1,
      'years': snapshot.years,
      'dailyTarget': snapshot.dailyTarget,
      'legacyCompleted': snapshot.legacyCompleted,
      'records': snapshot.records.map((record) => record.toJson()).toList(),
    });
    if (utf8.encode(result).length > maxHistoryBytes) {
      throw ArgumentError('Qadaa data exceeds the supported size');
    }
    return result;
  }

  static QadaaPrayerStoreSnapshot _decodeEnvelope(String source) {
    if (utf8.encode(source).length > maxHistoryBytes) {
      throw const FormatException('Qadaa data exceeds the supported size');
    }
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic> ||
        decoded['format'] != 'qadaa-store' ||
        decoded['version'] != 1) {
      throw const FormatException('Unsupported Qadaa local data');
    }
    final years = decoded['years'];
    final dailyTarget = decoded['dailyTarget'];
    final legacy = decoded['legacyCompleted'];
    if (years is! int ||
        years < 0 ||
        years > 80 ||
        dailyTarget is! int ||
        dailyTarget < 1 ||
        dailyTarget > 20 ||
        legacy is! int ||
        legacy < 0 ||
        legacy > maxLegacyCompleted) {
      throw const FormatException('Invalid Qadaa local planning values');
    }
    return QadaaPrayerStoreSnapshot(
      legacyCompleted: legacy,
      records: _decodeRecordsValue(decoded['records']),
      years: years,
      dailyTarget: dailyTarget,
    );
  }

  static List<PrayerRecord> _decodeRecords(String source) {
    if (utf8.encode(source).length > maxHistoryBytes) {
      throw const FormatException('Prayer history exceeds the supported size');
    }
    return _decodeRecordsValue(jsonDecode(source));
  }

  static List<PrayerRecord> _decodeRecordsValue(Object? decoded) {
    if (decoded is! List || decoded.length > maxRecords) {
      throw const FormatException('Prayer history has an invalid size');
    }
    final records = decoded.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid Qadaa prayer record');
      }
      return PrayerRecord.fromJson(item);
    }).toList();
    _rejectDuplicateRecords(records);
    records.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return records;
  }

  /// Exposes the test database for transaction-failure regression tests only.
  static Future<Database> get databaseForTesting => _database();

  /// Closes the handle without deleting the file, simulating a process restart.
  static Future<void> closeForTesting() async {
    final pending = _databaseFuture;
    _databaseFuture = null;
    if (pending != null) await (await pending).close();
  }

  /// Test-only database reset. Production code never calls this method.
  static Future<void> resetForTesting() async {
    final pending = _databaseFuture;
    _databaseFuture = null;
    if (pending != null) {
      try {
        await (await pending).close();
      } catch (_) {
        // The database may have failed during initialization.
      }
    }
    await deleteDatabase(await _databasePath());
  }
}

class QadaaPrayerStoreSnapshot {
  const QadaaPrayerStoreSnapshot({
    required this.legacyCompleted,
    required this.records,
    this.years = 0,
    this.dailyTarget = 5,
  });

  final int legacyCompleted;
  final List<PrayerRecord> records;
  final int years;
  final int dailyTarget;

  int get completedCount => legacyCompleted + records.length;

  QadaaPrayerStoreSnapshot add(PrayerRecord record) => QadaaPrayerStoreSnapshot(
        legacyCompleted: legacyCompleted,
        records: [record, ...records],
        years: years,
        dailyTarget: dailyTarget,
      );
}

void _rejectDuplicateRecords(List<PrayerRecord> records) {
  final seen = <String>{};
  for (final record in records) {
    final key = '${record.prayer}|'
        '${record.completedAt.toUtc().microsecondsSinceEpoch}';
    if (!seen.add(key)) {
      throw const FormatException('Duplicate Qadaa prayer record');
    }
  }
}

/// Versioned, portable backup format. Import rejects invalid payloads before
/// any persisted value is changed. The limits also protect the import path
/// from unexpectedly large clipboard contents.
class QadaaBackup {
  const QadaaBackup({
    required this.years,
    required this.dailyTarget,
    required this.snapshot,
  });

  static const maxSourceLength = 1024 * 1024;
  static const maxRecords = 10000;

  final int years;
  final int dailyTarget;
  final QadaaPrayerStoreSnapshot snapshot;

  String encode() {
    if (years < 0 ||
        years > 80 ||
        dailyTarget < 1 ||
        dailyTarget > 20 ||
        snapshot.legacyCompleted < 0 ||
        snapshot.legacyCompleted > QadaaPrayerStore.maxLegacyCompleted) {
      throw ArgumentError('Backup contains values outside supported limits');
    }
    if (snapshot.records.length > maxRecords) {
      throw ArgumentError('Backup contains too many prayer records');
    }
    if (snapshot.records.any((record) => !_validPrayers.contains(record.prayer))) {
      throw ArgumentError('Backup contains an invalid prayer type');
    }
    _rejectDuplicateRecords(snapshot.records);
    final result = jsonEncode({
      'format': 'qadaa-backup',
      'version': 1,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'years': years,
      'dailyTarget': dailyTarget,
      'legacyCompleted': snapshot.legacyCompleted,
      'records': snapshot.records.map((record) => record.toJson()).toList(),
    });
    if (utf8.encode(result).length > maxSourceLength) {
      throw ArgumentError('Backup exceeds the supported size');
    }
    return result;
  }

  factory QadaaBackup.decode(String source) {
    if (utf8.encode(source).length > maxSourceLength) {
      throw const FormatException('Qadaa backup exceeds the supported size');
    }
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic> ||
        decoded['format'] != 'qadaa-backup' ||
        decoded['version'] != 1) {
      throw const FormatException('Unsupported Qadaa backup');
    }
    final years = decoded['years'];
    final dailyTarget = decoded['dailyTarget'];
    final legacy = decoded['legacyCompleted'];
    final rawRecords = decoded['records'];
    if (years is! int ||
        years < 0 ||
        years > 80 ||
        dailyTarget is! int ||
        dailyTarget < 1 ||
        dailyTarget > 20 ||
        legacy is! int ||
        legacy < 0 ||
        legacy > QadaaPrayerStore.maxLegacyCompleted ||
        rawRecords is! List ||
        rawRecords.length > maxRecords) {
      throw const FormatException('Invalid Qadaa backup values');
    }
    final records = rawRecords.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid Qadaa backup record');
      }
      return PrayerRecord.fromJson(item);
    }).toList()
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    _rejectDuplicateRecords(records);
    return QadaaBackup(
      years: years,
      dailyTarget: dailyTarget,
      snapshot: QadaaPrayerStoreSnapshot(
        legacyCompleted: legacy,
        records: records,
        years: years,
        dailyTarget: dailyTarget,
      ),
    );
  }
}
