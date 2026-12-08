import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'qadaa_data.dart';
import 'qadaa_reminders.dart';
import 'package:shared_preferences/shared_preferences.dart';

const forest = Color(0xFF145B49);
const green = Color(0xFF16866B);
const cream = Color(0xFFFFFCF4);
const gold = Color(0xFFD3A64B);
const ink = Color(0xFF173E34);

const translations = <String, Map<String, String>>{
  'ar': {
    'welcome':'مرحبًا بك في قضاء','intro':'رفيقك لتنظيم قضاء الصلوات الفائتة','choose':'اختر لغة التطبيق','continue':'المتابعة','home':'الرئيسية','plan':'الخطة اليومية','stats':'الإحصائيات','encouragement':'التشجيع','settings':'الإعدادات','missed':'الصلوات الفائتة','estimate':'تقدير الفوائت','completed':'تم قضاؤها','remaining':'المتبقي','total':'الإجمالي التقديري','progress':'نسبة الإنجاز','years':'سنوات الفوائت','save':'حفظ التقدير','daily':'الهدف اليومي','prayers':'صلوات','savePlan':'حفظ الخطة','log':'تسجيل صلاة تم قضاؤها','motivation':'خطوة ثابتة كل يوم خير من الانقطاع.','verse':'﴿ وَأَقِمِ الصَّلَاةَ لِذِكْرِي ﴾','verseRef':'طه: 14','subtitle':'ابدأ بخطوة صغيرة، واستمر بثبات','language':'اللغة','note':'هذا تقدير للتنظيم الشخصي، وليس فتوى شرعية.','edit':'تعديل','notifications':'التنبيهات','reminderDescription':'تذكير يومي لطيف في الوقت الذي تختاره.','reminderTime':'وقت التذكير','reminderBody':'حان وقت متابعة خطة قضاء الصلوات بالقدر الذي يناسبك.','permissionDenied':'لم تسمح بإشعارات قضاء. يمكنك تفعيلها من إعدادات الجهاز.','reminderSaved':'تم حفظ التذكير اليومي.','welcomeBack':'السلام عليكم','fajr':'الفجر','dhuhr':'الظهر','asr':'العصر','maghrib':'المغرب','isha':'العشاء','recentRecords':'آخر الصلوات المسجلة','fiveDaily':'الصلوات الخمس اليومية','target':'الهدف','days':'أيام','today':'اليوم','thisWeek':'هذا الأسبوع','byPrayer':'حسب الصلاة','dailyProgress':'إنجاز اليوم','planRemaining':'المدة التقريبية المتبقية','atTarget':'وفق هدفك اليومي','noData':'ابدأ بإدخال تقديرك للسنوات التي فاتتك فيها الصلاة.', 'backup':'النسخ الاحتياطي', 'exportBackup':'نسخ بياناتي', 'importBackup':'استعادة نسخة', 'backupHint':'احتفظ بنسخة من سجل صلواتك وخطتك. تُحفظ البيانات على جهازك.', 'pasteBackup':'الصق محتوى نسخة قضاء هنا', 'backupCopied':'تم نسخ النسخة الاحتياطية', 'backupRestored':'تمت استعادة البيانات', 'backupSaveFailed':'تعذر حفظ النسخة. لم تتغير بياناتك الحالية', 'saveFailed':'تعذر حفظ التغيير. بقيت بياناتك الحالية كما هي', 'backupInvalid':'النسخة غير صالحة أو غير مدعومة', 'restoreConfirm':'ستستبدل الاستعادة البيانات الحالية. هل تريد المتابعة؟', 'cancel':'إلغاء', 'restore':'استعادة', 'privacyLocal':'بياناتك محفوظة محليًا على هذا الجهاز.', 'encouragementMessage':"كل صلاة تسجلها خطوة ثابتة إلى الأمام. تابع بالقدر الذي تستطيع، دون ضغط أو مقارنة.", 'encouragementEmpty':"لم تسجل صلاة قضاء بعد. ابدأ بتسجيل أول صلاة أنجزتها ليظهر تقدمك هنا.", 'goalReached':"أكملت هدفك اليومي. أحسنت، حافظ على التوازن والاستمرار.", 'currentStreak':"أيام الاستمرار", 'activeDays':"أيام النشاط", 'lastPrayer':"آخر صلاة مسجلة", 'noPrayerYet':"لا توجد صلاة مسجلة بعد", 'todayTarget':"إنجاز الهدف اليومي", 'weeklyRecords':"صلوات هذا الأسبوع", 'recordedTotal':"الصلوات المسجلة"
  },
  'es': {
    'welcome':'Te damos la bienvenida a Qadaa','intro':'Tu compañero para organizar las oraciones pendientes','choose':'Elige el idioma','continue':'Continuar','home':'Inicio','plan':'Plan diario','stats':'Estadísticas','encouragement':'Motivación','settings':'Ajustes','missed':'Oraciones pendientes','estimate':'Calcular pendientes','completed':'Realizadas','remaining':'Pendientes','total':'Total estimado','progress':'Progreso','years':'Años estimados','save':'Guardar estimación','daily':'Objetivo diario','prayers':'oraciones','savePlan':'Guardar plan','log':'Registrar una oración realizada','motivation':'Un paso constante cada día es mejor que rendirse.','verse':'«Establece la oración para recordarme»','verseRef':'Ta-Ha 20:14','subtitle':'Empieza poco a poco y continúa con constancia','language':'Idioma','note':'Es una estimación organizativa, no una opinión religiosa.','edit':'Editar','notifications':'Notificaciones','reminderDescription':'Un recordatorio diario a la hora que elijas.','reminderTime':'Hora del recordatorio','reminderBody':'Es hora de continuar tu plan de recuperación a tu propio ritmo.','permissionDenied':'No se concedió permiso para las notificaciones. Puedes activarlo en los ajustes del dispositivo.','reminderSaved':'Recordatorio diario guardado.','welcomeBack':'Bienvenido','fajr':'Fajr','dhuhr':'Dhuhr','asr':'Asr','maghrib':'Maghrib','isha':'Isha','recentRecords':'Registros recientes','fiveDaily':'Las cinco oraciones diarias','target':'Objetivo','days':'días','today':'Hoy','thisWeek':'Esta semana','byPrayer':'Por oración','dailyProgress':'Progreso de hoy','planRemaining':'Tiempo restante estimado','atTarget':'Según tu objetivo diario','noData':'Introduce una estimación de los años de oraciones pendientes.', 'backup':'Copia de seguridad', 'exportBackup':'Copiar mis datos', 'importBackup':'Restaurar copia', 'backupHint':'Guarda una copia de tu historial de oraciones y tu plan. Los datos permanecen en tu dispositivo.', 'pasteBackup':'Pega aquí la copia de Qadaa', 'backupCopied':'Copia de seguridad copiada', 'backupRestored':'Datos restaurados', 'backupSaveFailed':'No se pudo guardar la copia. Tus datos actuales no han cambiado', 'saveFailed':'No se pudo guardar el cambio. Tus datos actuales no han cambiado', 'backupInvalid':'La copia no es válida o no es compatible', 'restoreConfirm':'La restauración sustituirá los datos actuales. ¿Continuar?', 'cancel':'Cancelar', 'restore':'Restaurar', 'privacyLocal':'Tus datos se guardan localmente en este dispositivo.', 'encouragementMessage':"Cada oración que registras es un paso adelante. Continúa a tu ritmo, sin presión ni comparaciones.", 'encouragementEmpty':"Todavía no has registrado ninguna oración recuperada. Registra la primera para ver tu progreso aquí.", 'goalReached':"Has alcanzado tu objetivo diario. ¡Bien hecho! Mantén un ritmo equilibrado.", 'currentStreak':"Racha actual", 'activeDays':"Días activos", 'lastPrayer':"Última oración registrada", 'noPrayerYet':"Aún no hay oraciones registradas", 'todayTarget':"Objetivo diario", 'weeklyRecords':"Oraciones de esta semana", 'recordedTotal':"Oraciones registradas"
  },
  'en': {
    'welcome':'Welcome to Qadaa','intro':'Your companion for organizing missed prayers','choose':'Choose your language','continue':'Continue','home':'Home','plan':'Daily plan','stats':'Statistics','encouragement':'Encouragement','settings':'Settings','missed':'Missed prayers','estimate':'Estimate missed prayers','completed':'Completed','remaining':'Remaining','total':'Estimated total','progress':'Progress','years':'Estimated years','save':'Save estimate','daily':'Daily target','prayers':'prayers','savePlan':'Save plan','log':'Log a completed prayer','motivation':'A steady step each day is better than stopping.','verse':'“Establish prayer for My remembrance”','verseRef':'Ta-Ha 20:14','subtitle':'Start small and keep moving forward','language':'Language','note':'An organizational estimate, not a religious ruling.','edit':'Edit','notifications':'Notifications','reminderDescription':'A gentle daily reminder at a time you choose.','reminderTime':'Reminder time','reminderBody':'It’s time to continue your Qadaa plan at your own pace.','permissionDenied':'Qadaa notifications were not allowed. You can enable them in device settings.','reminderSaved':'Daily reminder saved.','welcomeBack':'Welcome','fajr':'Fajr','dhuhr':'Dhuhr','asr':'Asr','maghrib':'Maghrib','isha':'Isha','recentRecords':'Recent prayer records','fiveDaily':'The five daily prayers','target':'Target','days':'days','today':'Today','thisWeek':'This week','byPrayer':'By prayer','dailyProgress':'Today’s progress','planRemaining':'Estimated time remaining','atTarget':'At your daily target','noData':'Enter an estimate of the years of missed prayers.', 'backup':'Backup', 'exportBackup':'Copy my data', 'importBackup':'Restore backup', 'backupHint':'Keep a copy of your prayer history and plan. Your data stays on this device.', 'pasteBackup':'Paste your Qadaa backup here', 'backupCopied':'Backup copied', 'backupRestored':'Data restored', 'backupSaveFailed':'Could not save the backup. Your current data has not changed', 'saveFailed':'Could not save this change. Your current data has not changed', 'backupInvalid':'This backup is invalid or unsupported', 'restoreConfirm':'Restoring will replace current data. Continue?', 'cancel':'Cancel', 'restore':'Restore', 'privacyLocal':'Your data is stored locally on this device.', 'encouragementMessage':"Every prayer you record is a steady step forward. Keep a pace that works for you, without pressure or comparison.", 'encouragementEmpty':"You have not recorded a make-up prayer yet. Log your first completed prayer to see your progress here.", 'goalReached':"You reached your daily target. Well done—keep a balanced, steady pace.", 'currentStreak':"Current streak", 'activeDays':"Active days", 'lastPrayer':"Last recorded prayer", 'noPrayerYet':"No prayer recorded yet", 'todayTarget':"Daily target progress", 'weeklyRecords':"Prayers this week", 'recordedTotal':"Prayers recorded"
  },
  'fr': {
    'welcome':'Bienvenue sur Qadaa','intro':'Votre compagnon pour organiser les prières à rattraper','choose':'Choisissez la langue','continue':'Continuer','home':'Accueil','plan':'Plan quotidien','stats':'Statistiques','encouragement':'Encouragement','settings':'Paramètres','missed':'Prières à rattraper','estimate':'Estimer les prières','completed':'Effectuées','remaining':'Restantes','total':'Total estimé','progress':'Progression','years':'Années estimées','save':'Enregistrer','daily':'Objectif quotidien','prayers':'prières','savePlan':'Valider le plan','log':'Enregistrer une prière effectuée','motivation':'Un petit pas chaque jour vaut mieux que l’abandon.','verse':'« Accomplis la prière pour te souvenir de Moi »','verseRef':'Taha : 14','subtitle':'Commencez doucement, avancez avec constance','language':'Langue','note':'Estimation d’organisation, pas un avis religieux.','edit':'Modifier','notifications':'Notifications','reminderDescription':'Un rappel quotidien à l’heure de votre choix.','reminderTime':'Heure du rappel','reminderBody':'Il est temps de poursuivre votre plan de rattrapage à votre rythme.','permissionDenied':'Les notifications Qadaa ne sont pas autorisées. Vous pouvez les activer dans les paramètres de l’appareil.','reminderSaved':'Rappel quotidien enregistré.','welcomeBack':'Bienvenue','fajr':'Fajr','dhuhr':'Dhouhr','asr':'Asr','maghrib':'Maghrib','isha':'Icha','recentRecords':'Prières récemment enregistrées','fiveDaily':'Les cinq prières quotidiennes','target':'Objectif','days':'jours','today':'Aujourd’hui','thisWeek':'Cette semaine','byPrayer':'Par prière','dailyProgress':'Progrès du jour','planRemaining':'Durée restante estimée','atTarget':'Avec votre objectif quotidien','noData':'Saisissez une estimation des années de prières à rattraper.', 'backup':'Sauvegarde', 'exportBackup':'Copier mes données', 'importBackup':'Restaurer une sauvegarde', 'backupHint':'Conservez une copie de votre historique de prières et de votre plan. Vos données restent sur cet appareil.', 'pasteBackup':'Collez votre sauvegarde Qadaa ici', 'backupCopied':'Sauvegarde copiée', 'backupRestored':'Données restaurées', 'backupSaveFailed':'Impossible d’enregistrer la sauvegarde. Vos données actuelles sont inchangées', 'saveFailed':'Impossible d’enregistrer cette modification. Vos données actuelles sont inchangées', 'backupInvalid':'Cette sauvegarde est invalide ou non prise en charge', 'restoreConfirm':'La restauration remplacera les données actuelles. Continuer ?', 'cancel':'Annuler', 'restore':'Restaurer', 'privacyLocal':'Vos données sont stockées localement sur cet appareil.', 'encouragementMessage':"Chaque prière enregistrée est un pas en avant. Avancez à votre rythme, sans pression ni comparaison.", 'encouragementEmpty':"Vous n’avez pas encore enregistré de prière de rattrapage. Enregistrez-en une pour voir votre progression ici.", 'goalReached':"Votre objectif quotidien est atteint. Bravo, gardez un rythme régulier et équilibré.", 'currentStreak':"Série actuelle", 'activeDays':"Jours actifs", 'lastPrayer':"Dernière prière enregistrée", 'noPrayerYet':"Aucune prière enregistrée pour le moment", 'todayTarget':"Progression de l’objectif quotidien", 'weeklyRecords':"Prières cette semaine", 'recordedTotal':"Prières enregistrées"
  },
  'de': {
    'welcome':'Willkommen bei Qadaa','intro':'Dein Begleiter zum Nachholen versäumter Gebete','choose':'Sprache auswählen','continue':'Weiter','home':'Startseite','plan':'Tagesplan','stats':'Statistik','encouragement':'Motivation','settings':'Einstellungen','missed':'Versäumte Gebete','estimate':'Gebete schätzen','completed':'Nachgeholt','remaining':'Offen','total':'Geschätzte Gesamtzahl','progress':'Fortschritt','years':'Geschätzte Jahre','save':'Schätzung speichern','daily':'Tagesziel','prayers':'Gebete','savePlan':'Plan speichern','log':'Nachgeholtes Gebet erfassen','motivation':'Ein beständiger Schritt jeden Tag ist besser als aufzugeben.','verse':'„Verrichte das Gebet zu Meinem Gedenken“','verseRef':'Ta-Ha 20:14','subtitle':'Fange klein an und bleibe beständig','language':'Sprache','note':'Eine organisatorische Schätzung, keine religiöse Rechtsauskunft.','edit':'Bearbeiten','notifications':'Benachrichtigungen','reminderDescription':'Eine tägliche Erinnerung zu deiner gewählten Zeit.','reminderTime':'Erinnerungszeit','reminderBody':'Setze deinen Qadaa-Plan in deinem eigenen Tempo fort.','permissionDenied':'Qadaa-Benachrichtigungen wurden nicht erlaubt. Du kannst sie in den Geräteeinstellungen aktivieren.','reminderSaved':'Tägliche Erinnerung gespeichert.','welcomeBack':'Willkommen','fajr':'Fadschr','dhuhr':'Dhuhr','asr':'Asr','maghrib':'Maghrib','isha':'Ischa','recentRecords':'Zuletzt erfasste Gebete','fiveDaily':'Die fünf täglichen Gebete','target':'Ziel','days':'Tage','today':'Heute','thisWeek':'Diese Woche','byPrayer':'Nach Gebet','dailyProgress':'Heutiger Fortschritt','planRemaining':'Geschätzte Restdauer','atTarget':'Bei deinem Tagesziel','noData':'Gib eine Schätzung der Jahre mit versäumten Gebeten ein.', 'backup':'Datensicherung', 'exportBackup':'Meine Daten kopieren', 'importBackup':'Sicherung wiederherstellen', 'backupHint':'Bewahre eine Kopie deines Gebetsverlaufs und Plans auf. Deine Daten bleiben auf diesem Gerät.', 'pasteBackup':'Füge hier deine Qadaa-Sicherung ein', 'backupCopied':'Sicherung kopiert', 'backupRestored':'Daten wiederhergestellt', 'backupSaveFailed':'Sicherung konnte nicht gespeichert werden. Deine aktuellen Daten sind unverändert', 'saveFailed':'Änderung konnte nicht gespeichert werden. Deine aktuellen Daten sind unverändert', 'backupInvalid':'Diese Sicherung ist ungültig oder wird nicht unterstützt', 'restoreConfirm':'Beim Wiederherstellen werden aktuelle Daten ersetzt. Fortfahren?', 'cancel':'Abbrechen', 'restore':'Wiederherstellen', 'privacyLocal':'Deine Daten werden lokal auf diesem Gerät gespeichert.'
 , 'encouragementMessage':"Jedes erfasste Gebet ist ein stetiger Schritt nach vorn. Gehe dein eigenes Tempo – ohne Druck und Vergleiche.", 'encouragementEmpty':"Du hast noch kein nachgeholtes Gebet erfasst. Erfasse dein erstes Gebet, um deinen Fortschritt hier zu sehen.", 'goalReached':"Du hast dein Tagesziel erreicht. Gut gemacht – bleib in einem ausgewogenen Tempo beständig.", 'currentStreak':"Aktuelle Serie", 'activeDays':"Aktive Tage", 'lastPrayer':"Zuletzt erfasstes Gebet", 'noPrayerYet':"Noch kein Gebet erfasst", 'todayTarget':"Fortschritt beim Tagesziel", 'weeklyRecords':"Gebete diese Woche", 'recordedTotal':"Erfasste Gebete"
  }
};

String tr(String language, String key) =>
    translations[language]?[key] ?? translations['en']![key] ?? key;

const languages = <(String, String, String)>[
  ('ar', 'العربية', 'ع'),
  ('es', 'Español', 'ES'),
  ('en', 'English', 'EN'),
  ('fr', 'Français', 'FR'),
  ('de', 'Deutsch', 'DE'),
];

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const QadaaApp());
}

class QadaaApp extends StatefulWidget {
  const QadaaApp({super.key});
  @override
  State<QadaaApp> createState() => _QadaaAppState();
}

class _QadaaAppState extends State<QadaaApp> {
  String? language;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      language = prefs.getString('qadaa.language');
      loading = false;
    });
  }

  Future<void> _setLanguage(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('qadaa.language', value);
    if (mounted) setState(() => language = value);
  }

  @override
  Widget build(BuildContext context) {
    final lang = language ?? 'ar';
    return MaterialApp(
      title: 'Qadaa | قضاء',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: forest, surface: cream),
        visualDensity: VisualDensity.standard,
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: forest, height: 1.2),
          titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: forest, height: 1.25),
          bodyLarge: TextStyle(fontSize: 15, color: ink, height: 1.45),
          bodyMedium: TextStyle(fontSize: 14, color: ink, height: 1.4),
          labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        navigationBarTheme: NavigationBarThemeData(
          height: 76,
          backgroundColor: const Color(0xFFFFFEFA),
          indicatorColor: const Color(0xFFDCEDE4),
          labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
            fontSize: 10.5,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w600,
            color: states.contains(WidgetState.selected) ? forest : ink,
          )),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(48, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            backgroundColor: forest,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFFFFEFA),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE4E0D5))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE4E0D5))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: green, width: 1.6)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      ),
      home: loading
          ? const Scaffold(
              backgroundColor: forest,
              body: Center(child: CircularProgressIndicator(color: gold)),
            )
          : language == null
              ? LanguagePage(onChoose: _setLanguage)
              : Directionality(
                  textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                  child: HomePage(language: lang, onLanguageChange: _setLanguage),
                ),
    );
  }
}

class LanguagePage extends StatefulWidget {
  const LanguagePage({super.key, required this.onChoose});
  final Future<void> Function(String) onChoose;
  @override
  State<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage> {
  String selected = 'ar';
  bool saving = false;

  @override
  Widget build(BuildContext context) {
    String t(String key) => tr(selected, key);
    return Directionality(
      textDirection: selected == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: SceneryPainter()),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      width: 104,
                      height: 104,
                      decoration: BoxDecoration(
                        color: forest,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: gold, width: 2),
                      ),
                      child: const Icon(Icons.mosque_rounded, color: Color(0xFFFFE8A8), size: 60),
                    ),
                    const SizedBox(height: 22),
                    Text(t('welcome'), textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 29, fontWeight: FontWeight.w900, color: forest)),
                    const SizedBox(height: 10),
                    Text(t('intro'), textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 15, height: 1.7, color: ink)),
                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: cream,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: gold),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(t('choose'), textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: forest)),
                          const SizedBox(height: 14),
                          for (final item in languages)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: InkWell(
                                onTap: () => setState(() => selected = item.$1),
                                borderRadius: BorderRadius.circular(15),
                                child: Container(
                                  padding: const EdgeInsets.all(13),
                                  decoration: BoxDecoration(
                                    color: selected == item.$1 ? const Color(0xFFE2EEE4) : Colors.white,
                                    borderRadius: BorderRadius.circular(15),
                                    border: Border.all(color: selected == item.$1 ? green : const Color(0xFFE6E2D7)),
                                  ),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor: forest,
                                        child: Text(item.$3, style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(child: Text(item.$2, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: ink))),
                                      Icon(selected == item.$1 ? Icons.radio_button_checked : Icons.radio_button_off, color: green),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 10),
                          FilledButton(
                            onPressed: saving ? null : () async {
                              setState(() => saving = true);
                              await widget.onChoose(selected);
                            },
                            style: FilledButton.styleFrom(backgroundColor: forest, padding: const EdgeInsets.all(16)),
                            child: saving
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : Text(t('continue'), style: const TextStyle(fontWeight: FontWeight.w800)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.language, required this.onLanguageChange});
  final String language;
  final Future<void> Function(String) onLanguageChange;
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  int tab = 0;
  int years = 0;
  int legacyCompleted = 0;
  List<PrayerRecord> records = [];
  int get completed => legacyCompleted + records.length;
  int dailyTarget = 5;
  bool loading = true;
  bool reminderEnabled = false;
  int reminderHour = 20;
  int reminderMinute = 0;

  String get lang => widget.language;
  String t(String key) => tr(lang, key);
  int get total => years * 365 * 5;
  int get remaining => (total - completed).clamp(0, total);
  int get progress => total == 0 ? 0 : (completed * 100 / total).round().clamp(0, 100).toInt();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final snapshot = await QadaaPrayerStore.load();
    if (!mounted) return;
    setState(() {
      years = snapshot.years;
      legacyCompleted = snapshot.legacyCompleted;
      records = snapshot.records;
      dailyTarget = snapshot.dailyTarget;
      reminderEnabled = prefs.getBool('qadaa.reminder.enabled') ?? false;
      reminderHour = (prefs.getInt('qadaa.reminder.hour') ?? 20).clamp(0, 23).toInt();
      reminderMinute = (prefs.getInt('qadaa.reminder.minute') ?? 0).clamp(0, 59).toInt();
      loading = false;
    });
    if (reminderEnabled) await _refreshReminder();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && reminderEnabled) {
      _refreshReminder();
    }
  }

  Future<void> _refreshReminder() async {
    try {
      final refreshed =
          await QadaaReminderService.instance.refreshDailyReminder(
        enabled: reminderEnabled,
        storedTime:
            '${reminderHour.toString().padLeft(2, '0')}:${reminderMinute.toString().padLeft(2, '0')}',
        title: t('notifications'),
        body: t('reminderBody'),
      );
      if (!refreshed && reminderEnabled) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('qadaa.reminder.enabled', false);
        if (!mounted) return;
        setState(() => reminderEnabled = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t('permissionDenied'))),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('saveFailed'))),
      );
    }
  }

  Future<void> _setReminderEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    if (!value) {
      await QadaaReminderService.instance.disableDailyReminder();
      await prefs.setBool('qadaa.reminder.enabled', false);
      if (mounted) setState(() => reminderEnabled = false);
      return;
    }
    final granted = await QadaaReminderService.instance.enableDailyReminder(
      time: ReminderTime(hour: reminderHour, minute: reminderMinute),
      title: t('notifications'),
      body: t('reminderBody'),
    );
    if (!mounted) return;
    if (!granted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t('permissionDenied'))));
      return;
    }
    await prefs.setBool('qadaa.reminder.enabled', true);
    await prefs.setInt('qadaa.reminder.hour', reminderHour);
    await prefs.setInt('qadaa.reminder.minute', reminderMinute);
    if (!mounted) return;
    setState(() => reminderEnabled = true);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t('reminderSaved'))));
  }

  Future<void> _chooseReminderTime() async {
    final chosen = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: reminderHour, minute: reminderMinute),
    );
    if (chosen == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('qadaa.reminder.hour', chosen.hour);
    await prefs.setInt('qadaa.reminder.minute', chosen.minute);
    if (!mounted) return;
    setState(() {
      reminderHour = chosen.hour;
      reminderMinute = chosen.minute;
    });
    if (reminderEnabled) await _refreshReminder();
  }

  Future<bool> _persistSnapshot(QadaaPrayerStoreSnapshot snapshot) async {
    try {
      await QadaaPrayerStore.save(snapshot);
      return true;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t('saveFailed'))),
        );
      }
      return false;
    }
  }

  Future<void> _editEstimate() async {
    int draft = years;
    final result = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: cream,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t('estimate'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: forest)),
              const SizedBox(height: 16),
              Text('${t('years')}: $draft', style: const TextStyle(fontWeight: FontWeight.bold, color: ink)),
              Slider(value: draft.toDouble(), min: 0, max: 80, divisions: 80, activeColor: green,
                  label: '$draft', onChanged: (value) => update(() => draft = value.round())),
              Text('${draft * 365 * 5} ${t('prayers')}', style: const TextStyle(color: forest, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              Text(t('note'), style: const TextStyle(fontSize: 12, color: Colors.black54)),
              const SizedBox(height: 14),
              FilledButton(onPressed: () => Navigator.pop(ctx, draft),
                  style: FilledButton.styleFrom(backgroundColor: forest), child: Text(t('save'))),
            ],
          ),
        ),
      ),
    );
    if (result == null) return;
    final saved = await _persistSnapshot(QadaaPrayerStoreSnapshot(
      legacyCompleted: legacyCompleted,
      records: records,
      years: result,
      dailyTarget: dailyTarget,
    ));
    if (!saved || !mounted) return;
    setState(() => years = result);
  }

  Future<void> _editPlan() async {
    int draft = dailyTarget;
    final result = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: cream,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(t('plan'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: forest)),
            const SizedBox(height: 16),
            Text('${t('daily')}: $draft ${t('prayers')}', style: const TextStyle(fontWeight: FontWeight.bold)),
            Slider(value: draft.toDouble(), min: 1, max: 20, divisions: 19, activeColor: green,
                onChanged: (value) => update(() => draft = value.round())),
            Text('${(remaining / draft / 365).toStringAsFixed(1)} ${t('years')}',
                style: const TextStyle(color: forest, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            FilledButton(onPressed: () => Navigator.pop(ctx, draft),
                style: FilledButton.styleFrom(backgroundColor: forest), child: Text(t('savePlan'))),
          ]),
        ),
      ),
    );
    if (result == null) return;
    final saved = await _persistSnapshot(QadaaPrayerStoreSnapshot(
      legacyCompleted: legacyCompleted,
      records: records,
      years: years,
      dailyTarget: result,
    ));
    if (!saved || !mounted) return;
    setState(() => dailyTarget = result);
  }

  Future<void> _changeLanguage() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: cream,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final item in languages)
            ListTile(title: Text(item.$2), onTap: () => Navigator.pop(ctx, item.$1),
                trailing: item.$1 == lang ? const Icon(Icons.check_circle, color: green) : null),
        ]),
      ),
    );
    if (result != null && result != lang) await widget.onLanguageChange(result);
  }

  Future<void> _logPrayer() async {
    // Prayer history is factual data and must remain recordable even before
    // the user enters an estimated backlog total.
    final prayer = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: cream,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t('log'), style: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.w900, color: forest,
              )),
              const SizedBox(height: 12),
              for (final id in const ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'])
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  visualDensity: VisualDensity.compact,
                  leading: const Icon(Icons.check_circle_outline, color: green),
                  title: Text(t(id)),
                  onTap: () => Navigator.pop(ctx, id),
                ),
            ],
          ),
        ),
      ),
    );
    if (prayer == null) return;
    final record = PrayerRecord(prayer: prayer, completedAt: DateTime.now().toUtc());
    final updatedRecords = [record, ...records];
    final saved = await _persistSnapshot(QadaaPrayerStoreSnapshot(
      legacyCompleted: legacyCompleted,
      records: updatedRecords,
      years: years,
      dailyTarget: dailyTarget,
    ));
    if (!saved || !mounted) return;
    setState(() => records = updatedRecords);
  }


  Future<void> _exportBackup() async {
    final backup = QadaaBackup(years: years, dailyTarget: dailyTarget,
      snapshot: QadaaPrayerStoreSnapshot(legacyCompleted: legacyCompleted, records: records));
    await Clipboard.setData(ClipboardData(text: backup.encode()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t('backupCopied'))));
  }

  Future<void> _importBackup() async {
    var sourceText = '';
    final source = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('importBackup')),
        content: TextField(
          minLines: 4,
          maxLines: 8,
          onChanged: (value) => sourceText = value,
          decoration: InputDecoration(
            hintText: t('pasteBackup'),
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t('cancel'))),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, sourceText.trim()),
            child: Text(t('restore')),
          ),
        ],
      ),
    );
    if (source == null || source.isEmpty) return;
    late final QadaaBackup backup;
    try {
      backup = QadaaBackup.decode(source);
    } on FormatException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t('backupInvalid'))));
      return;
    }
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(t('restoreConfirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t('restore'))),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await QadaaPrayerStore.save(QadaaPrayerStoreSnapshot(
        legacyCompleted: backup.snapshot.legacyCompleted,
        records: backup.snapshot.records,
        years: backup.years,
        dailyTarget: backup.dailyTarget,
      ));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('backupSaveFailed'))),
      );
      return;
    }
    if (!mounted) return;
    setState(() {
      years = backup.years;
      dailyTarget = backup.dailyTarget;
      legacyCompleted = backup.snapshot.legacyCompleted;
      records = backup.snapshot.records;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t('backupRestored'))));
  }

  Widget _settingsPage() => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Text(t('settings'), style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: forest)),
      const SizedBox(height: 18),
      Card(color: Colors.white, child: ListTile(
        leading: const Icon(Icons.language_rounded, color: forest),
        title: Text(t('language')),
        subtitle: Text(languages.firstWhere((item) => item.$1 == lang).$2),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: _changeLanguage,
      )),
      const SizedBox(height: 18),
      Card(color: Colors.white, child: Column(children: [
        SwitchListTile(
          key: const ValueKey('daily-reminder-switch'),
          secondary: const Icon(Icons.notifications_active_outlined, color: forest),
          title: Text(t('notifications')),
          subtitle: Text(t('reminderDescription')),
          value: reminderEnabled,
          onChanged: _setReminderEnabled,
        ),
        ListTile(
          key: const ValueKey('daily-reminder-time'),
          leading: const Icon(Icons.schedule_rounded, color: forest),
          title: Text(t('reminderTime')),
          trailing: Text(TimeOfDay(hour: reminderHour, minute: reminderMinute).format(context),
              style: const TextStyle(fontWeight: FontWeight.w800, color: forest)),
          onTap: _chooseReminderTime,
        ),
      ])),
      const SizedBox(height: 18),
      Text(t('backup'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: forest)),
      const SizedBox(height: 6),
      Text(t('backupHint'), style: const TextStyle(color: ink, height: 1.5)),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: _exportBackup, icon: const Icon(Icons.copy_all_rounded), label: Text(t('exportBackup'))),
      const SizedBox(height: 8),
      OutlinedButton.icon(onPressed: _importBackup, icon: const Icon(Icons.restore_rounded), label: Text(t('importBackup'))),
      const SizedBox(height: 20),
      const Divider(),
      const SizedBox(height: 10),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.lock_outline_rounded, color: green),
        const SizedBox(width: 10),
        Expanded(child: Text(t('privacyLocal'), style: const TextStyle(color: ink, height: 1.5))),
      ]),
      const SizedBox(height: 12),
      Text(t('note'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.black54)),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _home(),
      _planPage(),
      _statsPage(),
      _encouragementPage(),
      _settingsPage(),
    ];

    return Scaffold(
      body: SafeArea(child: loading ? const Center(child: CircularProgressIndicator(color: green))
          : IndexedStack(index: tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        height: 76,
        selectedIndex: tab,
        onDestinationSelected: (index) => setState(() => tab = index),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: t('home')),
          NavigationDestination(icon: const Icon(Icons.calendar_month_outlined), label: t('plan')),
          NavigationDestination(icon: const Icon(Icons.bar_chart_rounded), label: t('stats')),
          NavigationDestination(icon: const Icon(Icons.volunteer_activism_outlined), label: t('encouragement')),
          NavigationDestination(icon: const Icon(Icons.settings_outlined), label: t('settings')),
        ],
      ),
    );
  }


  DateTime _localDay(DateTime value) {
    final local = value.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  int _recordsOn(DateTime day) =>
      records.where((record) => _localDay(record.completedAt) == day).length;

  int get _todayCount => _recordsOn(_localDay(DateTime.now()));

  int get _weekCount {
    final today = _localDay(DateTime.now());
    final monday = today.subtract(Duration(days: today.weekday - 1));
    return records.where((record) {
      final day = _localDay(record.completedAt);
      return !day.isBefore(monday) && !day.isAfter(today);
    }).length;
  }

  int _dayKey(DateTime value) => _localDay(value).millisecondsSinceEpoch;

  Set<int> get _activeDayKeys =>
      records.map((record) => _dayKey(record.completedAt)).toSet();

  int get _activeDays => _activeDayKeys.length;

  int get _currentStreak {
    final activeDays = _activeDayKeys;
    var day = _localDay(DateTime.now());
    if (!activeDays.contains(_dayKey(day))) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (activeDays.contains(_dayKey(day))) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  PrayerRecord? get _latestRecord {
    if (records.isEmpty) return null;
    return records.reduce((a, b) =>
        a.completedAt.isAfter(b.completedAt) ? a : b);
  }

  String _formatRecordDate(DateTime value) {
    final local = value.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year}';
  }

  int _prayerCount(String prayer) =>
      records.where((record) => record.prayer == prayer).length;

  Widget _summaryTile(String label, String value, IconData icon, {Key? key}) => Container(
    key: key,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE9E5D9))),
    child: Row(children: [
      CircleAvatar(
        radius: 21,
        backgroundColor: const Color(0xFFE4EFE5),
        child: Icon(icon, color: forest, size: 21),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Text(label, style: const TextStyle(color: ink, fontSize: 14, height: 1.3),
          maxLines: 2, overflow: TextOverflow.ellipsis),
      ),
      const SizedBox(width: 8),
      Flexible(
        child: Text(value, textAlign: TextAlign.end, maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: forest,
            fontFeatures: [FontFeature.tabularFigures()])),
      ),
    ]),
  );

  Widget _planPage() {
    final daysNeeded = remaining == 0 ? 0 : (remaining / dailyTarget).ceil();
    final todayProgress = (dailyTarget == 0 ? 0.0 : _todayCount / dailyTarget).clamp(0.0, 1.0);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t('plan'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: forest)),
        const SizedBox(height: 8),
        Text(t('atTarget'), style: const TextStyle(color: ink)),
        const SizedBox(height: 18),
        _summaryTile(t('daily'), '$dailyTarget ${t('prayers')}', Icons.flag_rounded),
        const SizedBox(height: 10),
        _summaryTile(t('remaining'), _format(remaining), Icons.hourglass_bottom_rounded),
        const SizedBox(height: 10),
        _summaryTile(t('planRemaining'),
          '$daysNeeded ${t('days')}',
          Icons.event_available_rounded),
        const SizedBox(height: 18),
        ClipRRect(borderRadius: BorderRadius.circular(12), child: LinearProgressIndicator(
          minHeight: 10, value: todayProgress, color: green, backgroundColor: const Color(0xFFE6E8DE))),
        const SizedBox(height: 8),
        Text('${t('dailyProgress')}: $_todayCount / $dailyTarget',
          style: const TextStyle(fontWeight: FontWeight.w700, color: forest)),
        const SizedBox(height: 18),
        FilledButton.icon(onPressed: _editPlan, icon: const Icon(Icons.tune_rounded),
          style: FilledButton.styleFrom(backgroundColor: forest, padding: const EdgeInsets.all(15)),
          label: Text(t('edit'))),
        const SizedBox(height: 10),
        Text(t('note'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.black54)),
      ]),
    );
  }

  Widget _statsPage() => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(t('stats'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: forest)),
      const SizedBox(height: 18),
      _summaryTile(
        t('completed'),
        _format(completed),
        Icons.check_circle_rounded,
        key: const ValueKey('completed-summary'),
      ),
      const SizedBox(height: 10),
      _summaryTile(t('remaining'), _format(remaining), Icons.pending_actions_rounded),
      const SizedBox(height: 10),
      _summaryTile(t('today'), '$_todayCount', Icons.today_rounded),
      const SizedBox(height: 10),
      _summaryTile(t('thisWeek'), '$_weekCount', Icons.date_range_rounded),
      const SizedBox(height: 22),
      Text(t('byPrayer'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: forest)),
      const SizedBox(height: 8),
      for (final prayer in const ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'])
        Padding(padding: const EdgeInsets.only(bottom: 8),
          child: _summaryTile(t(prayer), _format(_prayerCount(prayer)), Icons.mosque_outlined)),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: _editEstimate, icon: const Icon(Icons.edit_outlined), label: Text(t('estimate'))),
      Text(t('note'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.black54)),
    ]),
  );


  Widget _encouragementPage() {
    final todayProgress =
        (dailyTarget == 0 ? 0.0 : _todayCount / dailyTarget).clamp(0.0, 1.0);
    final latest = _latestRecord;
    final headline = records.isEmpty
        ? t('encouragementEmpty')
        : _todayCount >= dailyTarget
            ? t('goalReached')
            : t('encouragementMessage');

    return SingleChildScrollView(
      key: const ValueKey('encouragement-page'),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t('encouragement'),
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: forest)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF0E0),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFDCE6D3)),
            ),
            child: Column(children: [
              const CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white,
                child: Icon(Icons.volunteer_activism_rounded, color: forest, size: 32),
              ),
              const SizedBox(height: 14),
              Text(headline, textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, height: 1.55,
                      fontWeight: FontWeight.w800, color: forest)),
            ]),
          ),
          const SizedBox(height: 18),
          _summaryTile(t('recordedTotal'), _format(records.length),
              Icons.check_circle_outline_rounded,
              key: const ValueKey('encouragement-recorded-total')),
          const SizedBox(height: 10),
          _summaryTile(t('currentStreak'), '$_currentStreak ${t('days')}',
              Icons.local_fire_department_rounded,
              key: const ValueKey('encouragement-current-streak')),
          const SizedBox(height: 10),
          _summaryTile(t('activeDays'), '$_activeDays ${t('days')}',
              Icons.calendar_month_rounded,
              key: const ValueKey('encouragement-active-days')),
          const SizedBox(height: 10),
          _summaryTile(t('weeklyRecords'), _format(_weekCount),
              Icons.date_range_rounded,
              key: const ValueKey('encouragement-weekly-records')),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE9E5D9))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(t('todayTarget'),
                  style: const TextStyle(fontSize: 16,
                      fontWeight: FontWeight.w800, color: forest)),
              const SizedBox(height: 12),
              Semantics(
                label: t('todayTarget'),
                value: '$_todayCount / $dailyTarget',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    minHeight: 12, value: todayProgress, color: green,
                    backgroundColor: const Color(0xFFE6E8DE)),
                ),
              ),
              const SizedBox(height: 9),
              Text('$_todayCount / $dailyTarget', textAlign: TextAlign.end,
                  style: const TextStyle(fontWeight: FontWeight.w900, color: forest,
                      fontFeatures: [FontFeature.tabularFigures()])),
            ]),
          ),
          const SizedBox(height: 10),
          _summaryTile(t('lastPrayer'),
              latest == null ? t('noPrayerYet')
                  : '${t(latest.prayer)} · ${_formatRecordDate(latest.completedAt)}',
              Icons.history_rounded,
              key: const ValueKey('encouragement-last-prayer')),
          const SizedBox(height: 16),
          OutlinedButton.icon(onPressed: _editPlan, icon: const Icon(Icons.tune_rounded),
              label: Text(t('edit'))),
          const SizedBox(height: 8),
          Text(t('note'), textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _home() => CustomScrollView(slivers: [
    SliverToBoxAdapter(
      child: SizedBox(
        height: 230,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
          child: Stack(fit: StackFit.expand, children: [
            const CustomPaint(painter: SceneryPainter()),
            Positioned(top: 8, left: 12, right: 12, child: Row(children: [
              IconButton(onPressed: () => setState(() => tab = 4), icon: const Icon(Icons.settings_outlined, color: forest)),
              const Spacer(),
              IconButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t('notifications')))),
                  icon: const Icon(Icons.notifications_none_rounded, color: forest)),
            ])),
            PositionedDirectional(start: 16, end: 16, bottom: 18, child: Container(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 16, 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFCF4).withValues(alpha: .94),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white.withValues(alpha: .8)),
                boxShadow: const [BoxShadow(color: Color(0x220D3328), blurRadius: 18, offset: Offset(0, 6))],
              ),
              child: Row(children: [
                Container(width: 58, height: 58, decoration: BoxDecoration(color: forest,
                    borderRadius: BorderRadius.circular(17), border: Border.all(color: gold, width: 1.5)),
                    child: const Icon(Icons.mosque_rounded, color: Color(0xFFFFE8A8), size: 36)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  const Text('قضاء | Qadaa', maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 24, height: 1.15, fontWeight: FontWeight.w900, color: forest)),
                  const SizedBox(height: 4),
                  Text(t('subtitle'), maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: ink, fontSize: 12, height: 1.25)),
                ])),
              ]),
            )),
          ]),
        ),
      ),
    ),
    SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList(delegate: SliverChildListDelegate([
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFFEAF0E0), borderRadius: BorderRadius.circular(20)),
          child: Row(children: [
            const Icon(Icons.auto_awesome_rounded, color: green, size: 28),
            const SizedBox(width: 10),
            Expanded(child: Text(t('verse'), style: const TextStyle(fontWeight: FontWeight.w800, color: forest))),
            Text(t('verseRef'), style: const TextStyle(fontSize: 11, color: ink)),
          ])),
        const SizedBox(height: 14),
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE9E5D9))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t('missed'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: forest)),
            const SizedBox(height: 14),
            Row(children: [
              SizedBox(width: 84, height: 84, child: Stack(alignment: Alignment.center, children: [
                SizedBox.expand(child: CircularProgressIndicator(value: progress / 100, strokeWidth: 8, color: green,
                    backgroundColor: const Color(0xFFE9E9DF))),
                Text('$progress%', style: const TextStyle(fontWeight: FontWeight.w900, color: forest, fontSize: 20)),
              ])),
              const SizedBox(width: 12),
              Expanded(child: Column(children: [
                _metric(t('total'), _format(total)),
                _metric(t('completed'), _format(completed)),
                _metric(t('remaining'), _format(remaining)),
              ])),
            ]),
            if (years == 0) Padding(padding: const EdgeInsets.only(top: 8), child: Text(t('noData'), style: const TextStyle(color: ink, fontSize: 12))),
            const SizedBox(height: 8),
            Text('${t('years')}: $years', style: const TextStyle(color: ink, fontSize: 12)),
          ])),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _action(t('estimate'), Icons.calculate_rounded, const Color(0xFFFAF0DC), gold, _editEstimate)),
          const SizedBox(width: 10),
          Expanded(child: _action(t('plan'), Icons.event_available_rounded, const Color(0xFFDDF1E7), green, _editPlan)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _action(t('stats'), Icons.insights_rounded, const Color(0xFFECE7FA), const Color(0xFF7057C9), () => setState(() => tab = 2))),
          const SizedBox(width: 10),
          Expanded(child: _action(t('encouragement'), Icons.volunteer_activism_rounded, const Color(0xFFE1F1F8), const Color(0xFF258DB1), () => setState(() => tab = 3))),
        ]),
        const SizedBox(height: 14),
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [forest, Color(0xFF247D63)]), borderRadius: BorderRadius.circular(22)),
          child: Row(children: [
            const Icon(Icons.spa_rounded, color: Color(0xFFE5C77B), size: 34),
            const SizedBox(width: 12),
            Expanded(child: Text(t('motivation'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
          ])),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: _logPrayer, icon: const Icon(Icons.check_circle_outline), label: Text(t('log')),
            style: OutlinedButton.styleFrom(foregroundColor: forest, padding: const EdgeInsets.all(14))),
        if (records.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(t('recentRecords'), style: const TextStyle(
            fontSize: 16, fontWeight: FontWeight.w900, color: forest,
          )),
          const SizedBox(height: 6),
          for (final record in records.take(3))
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              leading: const Icon(Icons.check_circle, color: green),
              title: Text(t(record.prayer)),
              subtitle: Text(record.completedAt.toLocal().toString().substring(0, 16)),
              dense: true,
            ),
        ],
        const SizedBox(height: 8),
        Text(t('note'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Colors.black54)),
      ])),
    ),
  ]);

  String _format(int number) => number.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

  Widget _metric(String label, String value) => Container(
    width: double.infinity, margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.all(9),
    decoration: BoxDecoration(color: const Color(0xFFFAFAF4), borderRadius: BorderRadius.circular(12)),
    child: Row(children: [
      Expanded(child: Text(label, style: const TextStyle(fontSize: 11, color: ink))),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w900, color: forest)),
    ]),
  );

  Widget _action(String label, IconData icon, Color background, Color accent, VoidCallback action) => Material(
    color: background, borderRadius: BorderRadius.circular(20),
    child: InkWell(onTap: action, borderRadius: BorderRadius.circular(20), child: Container(
      constraints: const BoxConstraints(minHeight: 112), padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(backgroundColor: accent, child: Icon(icon, color: Colors.white)),
        const SizedBox(height: 12),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w900, color: ink)),
        Align(alignment: AlignmentDirectional.centerEnd, child: Icon(Icons.arrow_forward_rounded, color: accent)),
      ]),
    )),
  );


}

class SceneryPainter extends CustomPainter {
  const SceneryPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..shader = const LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [Color(0xFFF5D9A8), Color(0xFFFFF5DC), Color(0xFFD9E5D1)],
    ).createShader(rect));
    canvas.drawCircle(Offset(size.width * .52, size.height * .34), size.height * .11,
        Paint()..color = const Color(0xFFFFF2BE));

    void hill(List<Offset> points, Color color) {
      final path = Path()..moveTo(0, size.height);
      for (final point in points) {
        path.lineTo(point.dx * size.width, point.dy * size.height);
      }
      path.lineTo(size.width, size.height);
      path.close();
      canvas.drawPath(path, Paint()..color = color);
    }

    hill([const Offset(0,.60), const Offset(.12,.48), const Offset(.23,.56), const Offset(.39,.37),
      const Offset(.53,.55), const Offset(.67,.42), const Offset(.83,.59), const Offset(1,.46)], const Color(0xFFD8D7B9));
    hill([const Offset(0,.72), const Offset(.16,.57), const Offset(.29,.67), const Offset(.47,.50),
      const Offset(.63,.67), const Offset(.79,.54), const Offset(1,.68)], const Color(0xFF9CB7A0));
    hill([const Offset(0,.84), const Offset(.15,.68), const Offset(.31,.78), const Offset(.49,.65),
      const Offset(.68,.79), const Offset(.85,.65), const Offset(1,.76)], const Color(0xFF5B8B73));

    final mosque = Paint()..color = const Color(0xFF245C4A);
    final x = size.width * .18;
    final y = size.height * .64;
    canvas.drawRect(Rect.fromLTWH(x, y + 20, 76, 48), mosque);
    canvas.drawArc(Rect.fromCenter(center: Offset(x + 38, y + 20), width: 45, height: 49),
        3.14159, 3.14159, true, mosque);
    canvas.drawRect(Rect.fromLTWH(x - 15, y - 20, 11, 88), mosque);
    canvas.drawRect(Rect.fromLTWH(x - 18, y - 24, 17, 6), mosque);
    canvas.drawCircle(Offset(x - 9.5, y - 28), 3, Paint()..color = gold);
    canvas.drawRect(Rect.fromLTWH(x + 14, y + 43, 13, 25), Paint()..color = const Color(0xFFF5E8C9));
    canvas.drawRect(Rect.fromLTWH(x + 47, y + 43, 13, 25), Paint()..color = const Color(0xFFF5E8C9));
  }

  @override
  bool shouldRepaint(covariant SceneryPainter oldDelegate) => false;
}
