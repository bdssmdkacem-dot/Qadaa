import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qadaa/qadaa_data.dart';
import 'package:qadaa/main.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    QadaaPrayerStore.setDatabasePathForTesting(
      path.join(Directory.systemTemp.path, 'qadaa_widget_test.db'),
    );
  });

  setUp(() async {
    await QadaaPrayerStore.resetForTesting();
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> chooseLanguage(WidgetTester tester, String language, String button) async {
    await tester.pumpWidget(const QadaaApp());
    await tester.pumpAndSettle();
    final label = switch (language) {
      'ar' => 'العربية',
      'es' => 'Español',
      'en' => 'English',
      'fr' => 'Français',
      _ => 'Deutsch',
    };
    await tester.ensureVisible(find.text(label).first);
    await tester.tap(find.text(label).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(button));
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
  }

  testWidgets('first launch shows all five language options', (tester) async {
    await tester.pumpWidget(const QadaaApp());
    await tester.pumpAndSettle();
    expect(find.text('اختر لغة التطبيق'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
    expect(find.text('Español'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Français'), findsOneWidget);
    expect(find.text('Deutsch'), findsOneWidget);
  });

  testWidgets('language onboarding switches RTL for Arabic and LTR for Spanish', (tester) async {
    await tester.pumpWidget(const QadaaApp());
    await tester.pumpAndSettle();

    final arabicDirection = tester.widget<Directionality>(
      find.ancestor(
        of: find.text('اختر لغة التطبيق'),
        matching: find.byType(Directionality),
      ).first,
    );
    expect(arabicDirection.textDirection, TextDirection.rtl);

    await tester.tap(find.text('Español').first);
    await tester.pumpAndSettle();
    final spanishDirection = tester.widget<Directionality>(
      find.ancestor(
        of: find.text('Elige el idioma'),
        matching: find.byType(Directionality),
      ).first,
    );
    expect(spanishDirection.textDirection, TextDirection.ltr);
  });

  testWidgets('Arabic selection opens localized home', (tester) async {
    await chooseLanguage(tester, 'ar', 'المتابعة');
    expect(find.text('الصلوات الفائتة'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('qadaa.language'), 'ar');
  });

  testWidgets('Spanish, English, French and German home are translated', (tester) async {
    for (final item in [
      ('es', 'Continuar', 'Oraciones pendientes', 'Inicio'),
      ('en', 'Continue', 'Missed prayers', 'Home'),
      ('fr', 'Continuer', 'Prières à rattraper', 'Accueil'),
      ('de', 'Weiter', 'Versäumte Gebete', 'Startseite'),
    ]) {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(const SizedBox.shrink());
      await chooseLanguage(tester, item.$1, item.$2);
      expect(find.text(item.$3), findsOneWidget);
      expect(find.text(item.$4), findsOneWidget);
    }
  });

  testWidgets('saved language skips onboarding after app restart', (tester) async {
    SharedPreferences.setMockInitialValues({'qadaa.language': 'fr'});
    await tester.pumpWidget(const QadaaApp());
    await tester.pumpAndSettle();
    expect(find.text('Prières à rattraper'), findsOneWidget);
    expect(find.text('Choisissez la langue'), findsNothing);
  });

  testWidgets('navigation opens statistics and settings', (tester) async {
    SharedPreferences.setMockInitialValues({'qadaa.language': 'en'});
    await tester.pumpWidget(const QadaaApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Statistics'));
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
  });
  testWidgets('logging a qadaa prayer stores its type and timestamp', (tester) async {
    SharedPreferences.setMockInitialValues({
      'qadaa.language': 'en',
      'qadaa.years': 1,
    });
    await tester.pumpWidget(const QadaaApp());
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Log a completed prayer'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Log a completed prayer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fajr'));
    await tester.pumpAndSettle();

    final snapshot = await QadaaPrayerStore.load();
    expect(snapshot.records.map((record) => record.prayer), contains('fajr'));
    expect(snapshot.records.first.completedAt, isNotNull);
    expect(snapshot.completedCount, 1);
  });

  testWidgets('prayer history can be recorded before estimating missed prayers', (tester) async {
    SharedPreferences.setMockInitialValues({'qadaa.language': 'en'});
    await tester.pumpWidget(const QadaaApp());
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Log a completed prayer'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Log a completed prayer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Isha'));
    await tester.pumpAndSettle();

    final snapshot = await QadaaPrayerStore.load();
    expect(snapshot.records.map((record) => record.prayer), contains('isha'));
    expect(snapshot.completedCount, 1);
  });

  testWidgets('prayer record survives closing and reopening the app', (tester) async {
    SharedPreferences.setMockInitialValues({
      'qadaa.language': 'en',
      'qadaa.years': 1,
    });
    await tester.pumpWidget(const QadaaApp());
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Log a completed prayer'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Log a completed prayer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dhuhr'));
    await tester.pumpAndSettle();

    // Dispose the widget tree and close SQLite before relaunching. This
    // verifies that data survives a real database-handle reopen.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await QadaaPrayerStore.closeForTesting();
    await tester.pumpWidget(const QadaaApp());
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Recent prayer records'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Recent prayer records'), findsOneWidget);
    expect(find.text('Dhuhr'), findsOneWidget);
    final snapshot = await QadaaPrayerStore.load();
    expect(snapshot.records.map((record) => record.prayer), contains('dhuhr'));
    expect(snapshot.completedCount, 1);

    // Verify the aggregate survives relaunch on the statistics screen. The
    // home-page metric is above the recent-record section and may be offscreen.
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Statistics'),
    ));
    await tester.pumpAndSettle();
    final completedTile = find.byKey(const ValueKey('completed-summary'));
    expect(completedTile, findsOneWidget);
    expect(
      find.descendant(of: completedTile, matching: find.text('1')),
      findsOneWidget,
    );
  });


  testWidgets('plan and statistics use real prayer record data', (tester) async {
    final now = DateTime.now().toUtc();
    SharedPreferences.setMockInitialValues({
      'qadaa.language': 'en',
      'qadaa.years': 1,
      'qadaa.dailyTarget': 3,
      'qadaa.prayerRecords': '[{"prayer":"fajr","completedAt":"${now.toIso8601String()}"},{"prayer":"isha","completedAt":"${now.toIso8601String()}"}]',
    });
    await tester.pumpWidget(const QadaaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Daily plan'));
    await tester.pumpAndSettle();
    expect(find.text('Today’s progress: 2 / 3'), findsOneWidget);
    expect(find.text('3 prayers'), findsOneWidget);

    await tester.tap(find.text('Statistics'));
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
    expect(find.text('Fajr'), findsOneWidget);
    expect(find.text('Isha'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
  });



  testWidgets('all localized screens fit a narrow Android viewport', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final item in [
      ('ar', 'الخطة اليومية', 'الإحصائيات', 'الإعدادات'),
      ('es', 'Plan diario', 'Estadísticas', 'Ajustes'),
      ('en', 'Daily plan', 'Statistics', 'Settings'),
      ('fr', 'Plan quotidien', 'Statistiques', 'Paramètres'),
      ('de', 'Tagesplan', 'Statistik', 'Einstellungen'),
    ]) {
      SharedPreferences.setMockInitialValues({'qadaa.language': item.$1});
      await tester.pumpWidget(const QadaaApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'home overflow for ${item.$1}');

      final navigationBar = find.byType(NavigationBar);
      expect(navigationBar, findsOneWidget);
      final navRect = tester.getRect(navigationBar);
      for (final index in [1, 2, 4]) {
        await tester.tapAt(Offset(
          navRect.left + navRect.width * (index + 0.5) / 5,
          navRect.center.dy,
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull,
            reason: 'layout overflow for ${item.$1} on navigation item $index');
      }
    }
  });


  testWidgets('all tabs remain usable at common widths with enlarged text', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.binding.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.devicePixelRatio = 1;
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.3;

    for (final width in [320.0, 360.0, 412.0]) {
      tester.view.physicalSize = Size(width, 800);
      SharedPreferences.setMockInitialValues({'qadaa.language': 'ar'});
      await tester.pumpWidget(const QadaaApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'home overflow at width $width');

      final nav = find.byType(NavigationBar);
      expect(nav, findsOneWidget);
      final rect = tester.getRect(nav);
      for (var index = 0; index < 5; index++) {
        await tester.tapAt(Offset(
          rect.left + rect.width * (index + 0.5) / 5,
          rect.center.dy,
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull,
            reason: 'tab $index overflow at width $width with text scale 1.3');
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });


  testWidgets('settings exposes localized backup and local privacy controls', (tester) async {
    SharedPreferences.setMockInitialValues({'qadaa.language': 'en'});
    await tester.pumpWidget(const QadaaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Backup'), findsOneWidget);
    expect(find.text('Copy my data'), findsOneWidget);
    expect(find.text('Restore backup'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Your data is stored locally on this device.'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Your data is stored locally on this device.'), findsOneWidget);

    await tester.tap(find.text('Restore backup'));
    await tester.pumpAndSettle();
    expect(find.text('Paste your Qadaa backup here'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'not a backup');
    await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
    await tester.pumpAndSettle();
    expect(find.text('This backup is invalid or unsupported'), findsOneWidget);
  });



  testWidgets('daily reminder controls are localized and disabled by default', (tester) async {
    const labels = {
      'ar': ('التنبيهات', 'وقت التذكير'),
      'es': ('Notificaciones', 'Hora del recordatorio'),
      'en': ('Notifications', 'Reminder time'),
      'fr': ('Notifications', 'Heure du rappel'),
      'de': ('Benachrichtigungen', 'Erinnerungszeit'),
    };
    for (final entry in labels.entries) {
      SharedPreferences.setMockInitialValues({'qadaa.language': entry.key});
      await tester.pumpWidget(const QadaaApp());
      await tester.pumpAndSettle();
      final settingsLabel = switch (entry.key) {
        'ar' => 'الإعدادات',
        'es' => 'Ajustes',
        'en' => 'Settings',
        'fr' => 'Paramètres',
        _ => 'Einstellungen',
      };
      await tester.tap(find.text(settingsLabel));
      await tester.pumpAndSettle();
      expect(find.text(entry.value.$1), findsOneWidget);
      expect(find.text(entry.value.$2), findsOneWidget);
      final reminderSwitch = tester.widget<SwitchListTile>(
        find.byKey(const ValueKey('daily-reminder-switch')),
      );
      expect(reminderSwitch.value, isFalse);
      expect(reminderSwitch.onChanged, isNotNull);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });

  testWidgets('encouragement shows a useful empty state before the first record', (tester) async {
    SharedPreferences.setMockInitialValues({'qadaa.language': 'en'});
    await tester.pumpWidget(const QadaaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Encouragement'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('encouragement-page')), findsOneWidget);
    expect(find.text('You have not recorded a make-up prayer yet. Log your first completed prayer to see your progress here.'), findsOneWidget);
    expect(find.text('No prayer recorded yet'), findsOneWidget);
    expect(find.text('0 days'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('encouragement derives streak, active days and goal from records', (tester) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final records = [
      PrayerRecord(prayer: 'fajr', completedAt: today.add(const Duration(hours: 7)).toUtc()),
      PrayerRecord(prayer: 'dhuhr', completedAt: today.add(const Duration(hours: 12)).toUtc()),
      PrayerRecord(prayer: 'asr', completedAt: today.subtract(const Duration(days: 1)).add(const Duration(hours: 15)).toUtc()),
      PrayerRecord(prayer: 'isha', completedAt: today.subtract(const Duration(days: 2)).add(const Duration(hours: 20)).toUtc()),
    ];
    SharedPreferences.setMockInitialValues({
      'qadaa.language': 'en',
      'qadaa.dailyTarget': 2,
      'qadaa.years': 1,
      'qadaa.prayerRecords': jsonEncode(records.map((record) => record.toJson()).toList()),
    });
    await tester.pumpWidget(const QadaaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Encouragement'));
    await tester.pumpAndSettle();

    expect(find.text('You reached your daily target. Well done—keep a balanced, steady pace.'), findsOneWidget);
    expect(find.text('3 days'), findsNWidgets(2));
    expect(find.text('4'), findsWidgets);
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.textContaining('Dhuhr ·'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('encouragement content is translated in all five languages', (tester) async {
    const emptyMessages = {
      'ar': 'لم تسجل صلاة قضاء بعد. ابدأ بتسجيل أول صلاة أنجزتها ليظهر تقدمك هنا.',
      'es': 'Todavía no has registrado ninguna oración recuperada. Registra la primera para ver tu progreso aquí.',
      'en': 'You have not recorded a make-up prayer yet. Log your first completed prayer to see your progress here.',
      'fr': 'Vous n’avez pas encore enregistré de prière de rattrapage. Enregistrez-en une pour voir votre progression ici.',
      'de': 'Du hast noch kein nachgeholtes Gebet erfasst. Erfasse dein erstes Gebet, um deinen Fortschritt hier zu sehen.',
    };
    for (final entry in emptyMessages.entries) {
      SharedPreferences.setMockInitialValues({'qadaa.language': entry.key});
      await tester.pumpWidget(const QadaaApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.volunteer_activism_outlined));
      await tester.pumpAndSettle();
      expect(find.text(entry.value), findsOneWidget, reason: 'encouragement translation for ${entry.key}');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });

  testWidgets('encouragement remains usable with RTL and enlarged text', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.binding.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({'qadaa.language': 'ar'});
    await tester.pumpWidget(const QadaaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.volunteer_activism_outlined));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('encouragement-page')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('encouragement-page')),
        matching: find.text('التشجيع'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('إنجاز الهدف اليومي'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('إنجاز الهدف اليومي'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

}
