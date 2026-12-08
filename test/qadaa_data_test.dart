import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qadaa/qadaa_data.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    QadaaPrayerStore.setDatabasePathForTesting(
      path.join(Directory.systemTemp.path, 'qadaa_data_test.db'),
    );
  });

  setUp(() async {
    await QadaaPrayerStore.resetForTesting();
    SharedPreferences.setMockInitialValues({});
  });

  test('migrates existing count-only progress without losing it', () async {
    SharedPreferences.setMockInitialValues({'qadaa.completed': 7});

    final snapshot = await QadaaPrayerStore.load();

    expect(snapshot.legacyCompleted, 7);
    expect(snapshot.records, isEmpty);
    expect(snapshot.completedCount, 7);

    await QadaaPrayerStore.save(snapshot);
    final reloaded = await QadaaPrayerStore.load();
    expect(reloaded.completedCount, 7);
  });

  test('persists each prayer record and restores newest records first', () async {
    final older = PrayerRecord(
      prayer: 'fajr',
      completedAt: DateTime.utc(2026, 10, 20, 6),
    );
    final newer = PrayerRecord(
      prayer: 'isha',
      completedAt: DateTime.utc(2026, 10, 21, 20),
    );
    final snapshot = const QadaaPrayerStoreSnapshot(
      legacyCompleted: 2,
      records: [],
    ).add(older).add(newer);

    await QadaaPrayerStore.save(snapshot);
    final restored = await QadaaPrayerStore.load();

    expect(restored.completedCount, 4);
    expect(restored.records.map((record) => record.prayer), ['isha', 'fajr']);
    expect(restored.records.first.completedAt, newer.completedAt);
  });

  test('migrates legacy records and planning values into SQLite without deleting old keys', () async {
    const record = '{"prayer":"asr","completedAt":"2026-10-21T15:00:00.000Z"}';
    SharedPreferences.setMockInitialValues({
      'qadaa.completed': 9,
      'qadaa.prayerRecords': '[$record]',
      'qadaa.years': 3,
      'qadaa.dailyTarget': 6,
    });

    final migrated = await QadaaPrayerStore.load();
    final prefs = await SharedPreferences.getInstance();
    expect(migrated.legacyCompleted, 9);
    expect(migrated.records, hasLength(1));
    expect(migrated.years, 3);
    expect(migrated.dailyTarget, 6);
    // Migration is non-destructive: original keys remain available for recovery.
    expect(prefs.getInt('qadaa.completed'), 9);
    expect(prefs.getString('qadaa.prayerRecords'), '[$record]');
    await QadaaPrayerStore.closeForTesting();
    final reopened = await QadaaPrayerStore.load();
    expect(reopened.completedCount, 10);
    expect(reopened.years, 3);
    expect(reopened.dailyTarget, 6);
  });

  test('migrates the previous versioned preference envelope into SQLite', () async {
    const record = '{"prayer":"maghrib","completedAt":"2026-11-02T18:00:00.000Z"}';
    const envelope = '{"format":"qadaa-store","version":1,"years":7,'
        '"dailyTarget":4,"legacyCompleted":5,"records":[$record]}';
    SharedPreferences.setMockInitialValues({
      QadaaPrayerStore.storageKey: envelope,
    });

    final migrated = await QadaaPrayerStore.load();
    expect(migrated.legacyCompleted, 5);
    expect(migrated.records.single.prayer, 'maghrib');
    expect(migrated.years, 7);
    expect(migrated.dailyTarget, 4);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(QadaaPrayerStore.storageKey), envelope);
    await QadaaPrayerStore.closeForTesting();
    final reopened = await QadaaPrayerStore.load();
    expect(reopened.completedCount, 6);
  });

  test('saves plan and prayer history transactionally and survives database reopen', () async {
    final snapshot = QadaaPrayerStoreSnapshot(
      legacyCompleted: 4,
      records: [
        PrayerRecord(
          prayer: 'isha',
          completedAt: DateTime.utc(2026, 11, 1, 20),
        ),
      ],
      years: 5,
      dailyTarget: 8,
    );

    await QadaaPrayerStore.save(snapshot);
    await QadaaPrayerStore.closeForTesting();
    final restored = await QadaaPrayerStore.load();

    expect(restored.legacyCompleted, 4);
    expect(restored.records, hasLength(1));
    expect(restored.years, 5);
    expect(restored.dailyTarget, 8);
  });

  test('invalid replacement leaves the previously committed SQLite state intact', () async {
    final original = QadaaPrayerStoreSnapshot(
      legacyCompleted: 2,
      records: [
        PrayerRecord(
          prayer: 'fajr',
          completedAt: DateTime.utc(2026, 11, 2, 5),
        ),
      ],
      years: 2,
      dailyTarget: 5,
    );
    await QadaaPrayerStore.save(original);
    await expectLater(
      QadaaPrayerStore.save(const QadaaPrayerStoreSnapshot(
        legacyCompleted: 2,
        records: [],
        years: 81,
        dailyTarget: 5,
      )),
      throwsArgumentError,
    );

    final restored = await QadaaPrayerStore.load();
    expect(restored.records, hasLength(1));
    expect(restored.years, 2);
  });

  test('SQLite transaction rolls back every row when a record insert fails', () async {
    final original = QadaaPrayerStoreSnapshot(
      legacyCompleted: 3,
      records: [
        PrayerRecord(
          prayer: 'fajr',
          completedAt: DateTime.utc(2026, 11, 3, 5),
        ),
      ],
      years: 4,
      dailyTarget: 6,
    );
    await QadaaPrayerStore.save(original);
    final db = await QadaaPrayerStore.databaseForTesting;
    await db.execute("""
      CREATE TRIGGER reject_isha BEFORE INSERT ON prayer_records
      WHEN NEW.prayer = 'isha'
      BEGIN SELECT RAISE(ABORT, 'forced test failure'); END;
    """);

    await expectLater(
      QadaaPrayerStore.save(QadaaPrayerStoreSnapshot(
        legacyCompleted: 0,
        records: [
          PrayerRecord(
            prayer: 'maghrib',
            completedAt: DateTime.utc(2026, 11, 4, 18),
          ),
          PrayerRecord(
            prayer: 'isha',
            completedAt: DateTime.utc(2026, 11, 4, 20),
          ),
        ],
        years: 9,
        dailyTarget: 9,
      )),
      throwsA(anything),
    );

    final afterFailure = await QadaaPrayerStore.load();
    expect(afterFailure.legacyCompleted, 3);
    expect(afterFailure.records, hasLength(1));
    expect(afterFailure.records.single.prayer, 'fajr');
    expect(afterFailure.years, 4);
    expect(afterFailure.dailyTarget, 6);
  });

  test('round-trips a record through JSON', () {
    final record = PrayerRecord(
      prayer: 'dhuhr',
      completedAt: DateTime.utc(2026, 10, 29, 12, 30),
    );

    expect(
      PrayerRecord.fromJson(record.toJson()).toJson(),
      record.toJson(),
    );
  });

  test('damaged or unknown prayer records do not crash startup', () async {
    SharedPreferences.setMockInitialValues({
      'qadaa.legacyCompleted': 3,
      'qadaa.prayerRecords':
          '[{"prayer":"not-a-prayer","completedAt":"2026-01-01T00:00:00.000Z"}]',
    });
    final snapshot = await QadaaPrayerStore.load();
    expect(snapshot.legacyCompleted, 3);
    expect(snapshot.records, isEmpty);
    expect(snapshot.completedCount, 3);
  });

  test('empty history does not discard migrated legacy progress', () async {
    SharedPreferences.setMockInitialValues({
      'qadaa.completed': 8,
      'qadaa.prayerRecords': '[]',
    });
    final snapshot = await QadaaPrayerStore.load();
    expect(snapshot.legacyCompleted, 8);
    expect(snapshot.records, isEmpty);
  });

  test('malformed JSON history is ignored without losing legacy progress', () async {
    SharedPreferences.setMockInitialValues({
      'qadaa.legacyCompleted': 11,
      'qadaa.prayerRecords': '[{"prayer":',
    });

    final snapshot = await QadaaPrayerStore.load();

    expect(snapshot.legacyCompleted, 11);
    expect(snapshot.records, isEmpty);
    expect(snapshot.completedCount, 11);
  });

  test('invalid timestamps and non-list history do not crash startup', () async {
    SharedPreferences.setMockInitialValues({
      'qadaa.legacyCompleted': 5,
      'qadaa.prayerRecords':
          '[{"prayer":"fajr","completedAt":"not-a-date"}]',
    });

    final invalidTimestamp = await QadaaPrayerStore.load();
    expect(invalidTimestamp.completedCount, 5);
    expect(invalidTimestamp.records, isEmpty);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('qadaa.prayerRecords', '{"prayer":"fajr"}');

    final nonList = await QadaaPrayerStore.load();
    expect(nonList.completedCount, 5);
    expect(nonList.records, isEmpty);
  });

  test('versioned backup round-trips estimate, target and prayer history', () {
    final source = QadaaBackup(
      years: 4,
      dailyTarget: 7,
      snapshot: QadaaPrayerStoreSnapshot(
        legacyCompleted: 12,
        records: [
          PrayerRecord(
            prayer: 'maghrib',
            completedAt: DateTime.utc(2026, 10, 29, 18),
          ),
          PrayerRecord(
            prayer: 'fajr',
            completedAt: DateTime.utc(2026, 10, 28, 5),
          ),
        ],
      ),
    );

    final restored = QadaaBackup.decode(source.encode());

    expect(restored.years, 4);
    expect(restored.dailyTarget, 7);
    expect(restored.snapshot.legacyCompleted, 12);
    expect(restored.snapshot.completedCount, 14);
    expect(restored.snapshot.records.map((item) => item.prayer),
        ['maghrib', 'fajr']);
  });

  test('backup export rejects invalid prayer types before producing a file', () {
    final backup = QadaaBackup(
      years: 1,
      dailyTarget: 5,
      snapshot: QadaaPrayerStoreSnapshot(
        legacyCompleted: 0,
        records: [
          PrayerRecord(
            prayer: 'not-a-prayer',
            completedAt: DateTime.utc(2026, 11, 5, 12),
          ),
        ],
      ),
    );
    expect(backup.encode, throwsArgumentError);
  });

  test('backup rejects unsupported versions and invalid record types', () {
    expect(
      () => QadaaBackup.decode('{"format":"qadaa-backup","version":99}'),
      throwsFormatException,
    );
    expect(
      () => QadaaBackup.decode(
        '{"format":"qadaa-backup","version":1,"years":1,"dailyTarget":5,'
        '"legacyCompleted":0,"records":[{"prayer":"invalid",'
        '"completedAt":"2026-01-01T00:00:00Z"}]}',
      ),
      throwsFormatException,
    );
  });

  test('backup rejects out-of-range planning values', () {
    expect(
      () => QadaaBackup.decode(
        '{"format":"qadaa-backup","version":1,"years":81,"dailyTarget":5,'
        '"legacyCompleted":0,"records":[]}',
      ),
      throwsFormatException,
    );
  });


  test('backup rejects oversized input before decoding', () {
    expect(
      () => QadaaBackup.decode(List.filled(QadaaBackup.maxSourceLength + 1, ' ').join()),
      throwsFormatException,
    );
  });

  test('backup rejects duplicate prayer records', () {
    const record = '{"prayer":"fajr","completedAt":"2026-01-01T00:00:00Z"}';
    const source = '{"format":"qadaa-backup","version":1,"years":1,'
        '"dailyTarget":5,"legacyCompleted":0,"records":[$record,$record]}';
    expect(() => QadaaBackup.decode(source), throwsFormatException);
  });

  test('backup rejects record counts above the supported limit', () {
    final records = List.filled(
      QadaaBackup.maxRecords + 1,
      '{"prayer":"fajr","completedAt":"2026-01-01T00:00:00Z"}',
    ).join(',');
    final source = '{"format":"qadaa-backup","version":1,"years":1,'
        '"dailyTarget":5,"legacyCompleted":0,"records":[$records]}';
    expect(() => QadaaBackup.decode(source), throwsFormatException);
  });

  test('local history rejects duplicate records without losing legacy count', () async {
    const record = '{"prayer":"isha","completedAt":"2026-01-01T00:00:00Z"}';
    SharedPreferences.setMockInitialValues({
      'qadaa.legacyCompleted': 6,
      'qadaa.prayerRecords': '[$record,$record]',
    });
    final snapshot = await QadaaPrayerStore.load();
    expect(snapshot.legacyCompleted, 6);
    expect(snapshot.records, isEmpty);
    expect(snapshot.completedCount, 6);
  });

}
