import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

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
        !const {'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'}.contains(prayer) ||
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

/// Local-first persistence. Related planning values and prayer history are
/// committed together in one versioned preference value to avoid partial
/// multi-key updates. SharedPreferences is not a transactional database, but
/// one-key replacement avoids the old three-write inconsistency window.
class QadaaPrayerStore {
  QadaaPrayerStore._();

  static const storageKey = 'qadaa.store.v1';
  static const recordsKey = 'qadaa.prayerRecords';
  static const legacyCompletedKey = 'qadaa.legacyCompleted';
  static const maxHistoryBytes = 4 * 1024 * 1024;
  static const maxRecords = 100000;
  static const maxLegacyCompleted = 1000000000;

  static Future<QadaaPrayerStoreSnapshot> load() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getString(storageKey);
    final hasExistingEnvelope = current != null;
    if (current != null) {
      try {
        final snapshot = _decodeEnvelope(current);
        return snapshot;
      } on FormatException {
        // Preserve the malformed envelope for diagnosis; recover from legacy
        // keys below rather than overwriting potentially recoverable data.
      } on TypeError {
        // Same safe fallback as malformed JSON.
      }
    }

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

    final migrated = QadaaPrayerStoreSnapshot(
      legacyCompleted: legacy,
      records: records,
      years: years,
      dailyTarget: dailyTarget,
    );
    // Best-effort migration: if this write fails, the old keys remain intact
    // and this in-memory snapshot can still be used for the current session.
    try {
      if (!hasExistingEnvelope) {
        await prefs.setString(storageKey, _encodeEnvelope(migrated));
      }
    } catch (_) {
      // Do not make startup depend on a migration write.
    }
    return migrated;
  }

  static Future<void> save(QadaaPrayerStoreSnapshot snapshot) async {
    _validateSnapshot(snapshot);
    final encoded = _encodeEnvelope(snapshot);
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString(storageKey, encoded);
    if (!saved) {
      throw StateError('Qadaa data could not be committed to local storage');
    }
  }

  static void _validateSnapshot(QadaaPrayerStoreSnapshot snapshot) {
    if (snapshot.legacyCompleted < 0 ||
        snapshot.legacyCompleted > maxLegacyCompleted ||
        snapshot.years < 0 ||
        snapshot.years > 80 ||
        snapshot.dailyTarget < 1 ||
        snapshot.dailyTarget > 20) {
      throw ArgumentError('Qadaa data contains values outside supported limits');
    }
    if (snapshot.records.length > maxRecords) {
      throw ArgumentError('Prayer history exceeds the supported record limit');
    }
    _rejectDuplicateRecords(snapshot.records);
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
    if (result.length > maxHistoryBytes) {
      throw ArgumentError('Qadaa data exceeds the supported size');
    }
    return result;
  }

  static QadaaPrayerStoreSnapshot _decodeEnvelope(String source) {
    if (source.length > maxHistoryBytes) {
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
    if (source.length > maxHistoryBytes) {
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
    if (years < 0 || years > 80 || dailyTarget < 1 || dailyTarget > 20 ||
        snapshot.legacyCompleted < 0 ||
        snapshot.legacyCompleted > QadaaPrayerStore.maxLegacyCompleted) {
      throw ArgumentError('Backup contains values outside supported limits');
    }
    if (snapshot.records.length > maxRecords) {
      throw ArgumentError('Backup contains too many prayer records');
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
    if (result.length > maxSourceLength) {
      throw ArgumentError('Backup exceeds the supported size');
    }
    return result;
  }

  factory QadaaBackup.decode(String source) {
    if (source.length > maxSourceLength) {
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
