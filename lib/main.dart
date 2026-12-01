import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ru', null);
  await initializeDateFormatting('en', null);
  runApp(const AnytimeApp());
}

enum BaseMode { alabaster, noir }
enum AccentColorType { champagne, bordeaux, chocolate }

class LuxuryThemeData {
  final BaseMode base;
  final AccentColorType accent;

  const LuxuryThemeData(this.base, this.accent);

  Color get bg => base == BaseMode.alabaster ? const Color(0xFFF5F0E8) : const Color(0xFF241A18);
  Color get surface => base == BaseMode.alabaster ? const Color(0xFFEBE3D8) : const Color(0xFF1B1715);
  Color get text => base == BaseMode.alabaster ? const Color(0xFF241A18) : const Color(0xFFF5F0E8);
  Color get muted => base == BaseMode.alabaster ? const Color(0xFF81766D) : const Color(0xFF9E958E);
  Color get border => base == BaseMode.alabaster
      ? const Color(0xFF241A18).withValues(alpha: 0.13)
      : const Color(0xFFF5F0E8).withValues(alpha: 0.13);

  Color get accentColor {
    switch (accent) {
      case AccentColorType.champagne:
        return const Color(0xFFC9A978);
      case AccentColorType.bordeaux:
        return const Color(0xFF702334);
      case AccentColorType.chocolate:
        return const Color(0xFF50372D);
    }
  }

  Color get accentForeground =>
      accent == AccentColorType.champagne ? const Color(0xFF241A18) : const Color(0xFFF5F0E8);

  String label(String lang) {
    final b = base == BaseMode.alabaster ? 'Alabaster' : 'Noir';
    final a = lang == 'ru'
        ? (accent == AccentColorType.champagne
            ? 'Шампань'
            : accent == AccentColorType.bordeaux
                ? 'Бордо'
                : 'Шоколад')
        : (accent == AccentColorType.champagne
            ? 'Champagne'
            : accent == AccentColorType.bordeaux
                ? 'Bordeaux'
                : 'Chocolate');
    return '$b × $a';
  }
}

class AppStrings {
  static const Map<String, Map<String, String>> _data = {
    'ru': {
      'library': 'Библиотека',
      'grades': 'Оценки',
      'home': 'Обложка',
      'tasks': 'Задачи',
      'calendar': 'Календарь',
      'settings': 'SETTINGS',
      'moodboard': 'ПЕРСОНАЛЬНЫЙ МУДБОРД',
      'add_photo': '+ Фото',
      'add_quote': '+ Цитата',
      'letter_day': 'ПИСЬМО ДНЯ',
      'hot_tasks': 'ГОРЯЩИЕ ЗАДАЧИ (P1–P2)',
      'today_events': 'СОБЫТИЯ НА СЕГОДНЯ',
      'no_hot': 'Нет срочных задач на сегодня',
      'no_events': 'Событий на сегодня нет',
      'add_material': 'ДОБАВИТЬ УЧЕБНЫЙ МАТЕРИАЛ',
      'subject': 'Предмет (например, Химия)',
      'book_title': 'Название учебника или конспекта',
      'pick_pdf': 'Выбрать PDF / файл',
      'save': 'Сохранить',
      'open_pdf': 'Читать',
      'h1': '1 полугодие',
      'h2': '2 полугодие',
      'year': 'Год',
      'gpa_title': 'ОБЩИЙ СРЕДНИЙ БАЛЛ',
      'total_marks': 'Всего оценок',
      'fives': 'Пятёрок (5)',
      'fours': 'Четвёрок (4)',
      'add_subject': '+ Предмет',
      'add_section': '+ Добавить раздел',
      'add_task_in': '+ Добавить задачу',
      'due_date': 'Срок выполнения',
      'remind_time': 'Время',
      'add_subtask': '+ Подзадача',
      'lux_combos': '6 Luxury Combinations',
      'language': 'Language',
      'vibration': 'Вибрация',
      'stats_archive': 'Статистика и архив',
      'data_sync': 'Данные',
      'export_btn': 'Сохранить копию',
      'import_btn': 'Загрузить копию',
      'on': 'ВКЛ',
      'off': 'ВЫКЛ',
    },
    'en': {
      'library': 'Library',
      'grades': 'Grades',
      'home': 'Cover',
      'tasks': 'Tasks',
      'calendar': 'Calendar',
      'settings': 'SETTINGS',
      'moodboard': 'PERSONAL MOODBOARD',
      'add_photo': '+ Photo',
      'add_quote': '+ Quote',
      'letter_day': 'LETTER OF THE DAY',
      'hot_tasks': 'PRIORITY TASKS (P1–P2)',
      'today_events': 'TODAY’S EVENTS',
      'no_hot': 'No urgent tasks for today',
      'no_events': 'No events scheduled today',
      'add_material': 'ADD STUDY MATERIAL',
      'subject': 'Subject (e.g. Chemistry)',
      'book_title': 'Textbook or notes title',
      'pick_pdf': 'Choose PDF / file',
      'save': 'Save',
      'open_pdf': 'Read',
      'h1': '1st Half',
      'h2': '2nd Half',
      'year': 'Full Year',
      'gpa_title': 'CUMULATIVE WEIGHTED GPA',
      'total_marks': 'Total Grades',
      'fives': 'Fives (5)',
      'fours': 'Fours (4)',
      'add_subject': '+ Subject',
      'add_section': '+ Add Section',
      'add_task_in': '+ Add Task',
      'due_date': 'Due date',
      'remind_time': 'Time',
      'add_subtask': '+ Subtask',
      'lux_combos': '6 Luxury Combinations',
      'language': 'Language',
      'vibration': 'Vibration',
      'stats_archive': 'Statistics & Archive',
      'data_sync': 'Data',
      'export_btn': 'Save Backup',
      'import_btn': 'Load Backup',
      'on': 'ON',
      'off': 'OFF',
    },
  };

  static String t(String lang, String key) => _data[lang]?[key] ?? key;
}
InputDecoration luxuryInputDecoration(
  LuxuryThemeData t, {
  required String hint,
  IconData? icon,
}) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(2),
    borderSide: BorderSide(color: t.border, width: 0.8),
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: t.muted, fontSize: 13),
    prefixIcon: icon == null ? null : Icon(icon, size: 19, color: t.muted),
    enabledBorder: border,
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(2),
      borderSide: BorderSide(color: t.accentColor, width: 1.1),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  );
}

class MoodItem {
  String id;
  String type; // 'image' | 'quote'
  String content;
  String fontFamily;
  double x;
  double y;
  double width;
  double height;
  int zIndex;

  MoodItem({
    required this.id,
    required this.type,
    required this.content,
    this.fontFamily = 'Georgia',
    this.x = 20,
    this.y = 20,
    this.width = 160,
    this.height = 120,
    this.zIndex = 1,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'content': content,
        'fontFamily': fontFamily,
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'zIndex': zIndex,
      };

  factory MoodItem.fromJson(Map<String, dynamic> j) => MoodItem(
        id: j['id'],
        type: j['type'],
        content: j['content'],
        fontFamily: j['fontFamily'] ?? 'Georgia',
        x: (j['x'] as num).toDouble(),
        y: (j['y'] as num).toDouble(),
        width: (j['width'] as num).toDouble(),
        height: (j['height'] as num).toDouble(),
        zIndex: j['zIndex'] ?? 1,
      );
}

class LibraryDoc {
  String id;
  String subject;
  String title;
  String filePath;
  String fileName;

  LibraryDoc({
    required this.id,
    required this.subject,
    required this.title,
    required this.filePath,
    required this.fileName,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'subject': subject,
        'title': title,
        'filePath': filePath,
        'fileName': fileName,
      };

  factory LibraryDoc.fromJson(Map<String, dynamic> j) => LibraryDoc(
        id: j['id'],
        subject: j['subject'],
        title: j['title'],
        filePath: j['filePath'] ?? '',
        fileName: j['fileName'] ?? '',
      );
}

class WeightedMark {
  int value;
  int weight;
  WeightedMark(this.value, this.weight);

  Map<String, dynamic> toJson() => {'value': value, 'weight': weight};
  factory WeightedMark.fromJson(Map<String, dynamic> j) => WeightedMark(j['value'], j['weight']);
}

class SubjectGradeItem {
  String id;
  String name;
  List<WeightedMark> marks;

  SubjectGradeItem({required this.id, required this.name, required this.marks});

  double get average {
    if (marks.isEmpty) return 0.0;
    int sum = 0;
    int totalW = 0;
    for (final m in marks) {
      sum += m.value * m.weight;
      totalW += m.weight;
    }
    return totalW == 0 ? 0.0 : sum / totalW;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'marks': marks.map((e) => e.toJson()).toList(),
      };

  factory SubjectGradeItem.fromJson(Map<String, dynamic> j) => SubjectGradeItem(
        id: j['id'],
        name: j['name'],
        marks: (j['marks'] as List).map((e) => WeightedMark.fromJson(e)).toList(),
      );
}

class SubTaskItem {
  String title;
  bool done;
  SubTaskItem(this.title, {this.done = false});

  Map<String, dynamic> toJson() => {'title': title, 'done': done};
  factory SubTaskItem.fromJson(Map<String, dynamic> j) =>
      SubTaskItem(j['title'], done: j['done'] ?? false);
}


class TaskNotificationService {
  TaskNotificationService._();
  static final TaskNotificationService instance = TaskNotificationService._();
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> initialize() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final dynamic zone = await FlutterTimezone.getLocalTimezone();
      final String zoneName = zone.identifier as String;
      tz.setLocalLocation(tz.getLocation(zoneName));
    } catch (_) {
      // Keep timezone package's fallback if the device timezone cannot be read.
    }
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _plugin.initialize(settings);
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    await android?.requestExactAlarmsPermission();
    _ready = true;
  }

  int _notificationId(String id, {bool early = false}) {
    final base = int.tryParse(id) ?? id.hashCode.abs();
    return (base % 1000000000) * 2 + (early ? 1 : 0);
  }

  DateTime? _scheduledDate(TodoTaskItem task) {
    if (task.dueDate == null || task.remindTime == null) return null;
    final date = DateTime.tryParse(task.dueDate!);
    if (date == null) return null;
    final raw = task.remindTime!.trim();
    final match = RegExp(r'^(\d{1,2}):(\d{2})(?:\s*([AaPp][Mm]))?$').firstMatch(raw);
    if (match == null) return null;
    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final suffix = match.group(3)?.toUpperCase();
    if (suffix == 'PM' && hour < 12) hour += 12;
    if (suffix == 'AM' && hour == 12) hour = 0;
    if (hour > 23 || minute > 59) return null;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  Future<void> cancelTask(TodoTaskItem task) async {
    if (!_ready) await initialize();
    await _plugin.cancel(_notificationId(task.id));
    await _plugin.cancel(_notificationId(task.id, early: true));
  }

  Future<void> scheduleTask(TodoTaskItem task) async {
    if (!_ready) await initialize();
    await cancelTask(task);
    if (task.completedAt != null) return;
    final local = _scheduledDate(task);
    if (local == null) return;
    final now = DateTime.now();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'anytime_task_reminders',
        'Напоминания о задачах',
        channelDescription: 'Напоминания о задачах ANYTIME',
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    final selected = tz.TZDateTime.from(local, tz.local);
    if (selected.isAfter(now)) {
      await _plugin.zonedSchedule(
        _notificationId(task.id),
        'ANYTIME · Напоминание',
        task.title,
        selected,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
    final early = selected.subtract(const Duration(minutes: 15));
    if (early.isAfter(tz.TZDateTime.now(tz.local))) {
      await _plugin.zonedSchedule(
        _notificationId(task.id, early: true),
        'ANYTIME · Скоро срок',
        'Через 15 минут: ${task.title}',
        early,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  Future<void> syncTasks(List<TodoTaskItem> tasks) async {
    if (!_ready) await initialize();
    for (final task in tasks) {
      await scheduleTask(task);
    }
  }
}

class TodoTaskItem {
  String id;
  String section;
  String title;
  int priority; // 1..4
  String? dueDate; // yyyy-MM-dd
  String? remindTime;
  List<SubTaskItem> subtasks;
  String? completedAt;

  TodoTaskItem({
    required this.id,
    required this.section,
    required this.title,
    this.priority = 3,
    this.dueDate,
    this.remindTime,
    List<SubTaskItem>? subtasks,
    this.completedAt,
  }) : subtasks = subtasks ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'section': section,
        'title': title,
        'priority': priority,
        'dueDate': dueDate,
        'remindTime': remindTime,
        'subtasks': subtasks.map((e) => e.toJson()).toList(),
        'completedAt': completedAt,
      };

  factory TodoTaskItem.fromJson(Map<String, dynamic> j) => TodoTaskItem(
        id: j['id'],
        section: j['section'] ?? 'Входящие',
        title: j['title'],
        priority: j['priority'] ?? 3,
        dueDate: j['dueDate'],
        remindTime: j['remindTime'],
        subtasks: (j['subtasks'] as List? ?? []).map((e) => SubTaskItem.fromJson(e)).toList(),
        completedAt: j['completedAt'],
      );
}

class AppState extends ChangeNotifier {
  BaseMode baseMode = BaseMode.alabaster;
  AccentColorType accentType = AccentColorType.bordeaux;
  String lang = 'ru';
  bool hapticEnabled = true;

  List<MoodItem> moodboard = [];

  List<LibraryDoc> library = [];
  Map<String, List<SubjectGradeItem>> gradePeriods = {
    'h1': [
      SubjectGradeItem(id: 's1', name: 'Химия', marks: [WeightedMark(5, 3), WeightedMark(4, 2)]),
      SubjectGradeItem(id: 's2', name: 'Биология', marks: [WeightedMark(5, 2), WeightedMark(5, 2)]),
    ],
    'h2': [],
    'year': [],
  };

  List<String> taskSections = ['Повседневные', 'Химия', 'Подготовка'];
  List<TodoTaskItem> tasks = [];
  List<TodoTaskItem> archivedTasks = [];

  Map<String, int> calDayColors = {};
  Map<String, List<String>> calEvents = {};

  LuxuryThemeData get theme => LuxuryThemeData(baseMode, accentType);

  void buzz([bool heavy = false]) {
    if (!hapticEnabled) return;
    if (heavy) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('anytime_state_v2');
    if (raw == null) return;
    try {
      importFromJsonString(raw, silent: true);
    } catch (_) {}
  }

  Future<void> save() async {
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('anytime_state_v2', exportToJsonString());
  }

  String exportToJsonString() {
    return jsonEncode({
      'baseMode': baseMode.index,
      'accentType': accentType.index,
      'lang': lang,
      'hapticEnabled': hapticEnabled,
      'moodboard': moodboard.map((e) => e.toJson()).toList(),
      'library': library.map((e) => e.toJson()).toList(),
      'gradePeriods': gradePeriods.map(
        (k, v) => MapEntry(k, v.map((e) => e.toJson()).toList()),
      ),
      'taskSections': taskSections,
      'tasks': tasks.map((e) => e.toJson()).toList(),
      'archivedTasks': archivedTasks.map((e) => e.toJson()).toList(),
      'calDayColors': calDayColors,
      'calEvents': calEvents,
    });
  }

  void importFromJsonString(String raw, {bool silent = false}) {
    final j = jsonDecode(raw) as Map<String, dynamic>;
    final baseIndex = (j['baseMode'] as int?) ?? 0;
    baseMode = BaseMode.values[baseIndex.clamp(0, BaseMode.values.length - 1)];
    final accentIndex = (j['accentType'] as int?) ?? 1;
    accentType = AccentColorType.values[accentIndex.clamp(0, AccentColorType.values.length - 1)];
    lang = j['lang'] ?? 'ru';
    hapticEnabled = j['hapticEnabled'] ?? true;
    moodboard = (j['moodboard'] as List? ?? [])
        .map((e) => MoodItem.fromJson(e))
        .where((item) => !(item.id == 'm1' || item.id == 'm2'))
        .toList();
    library = (j['library'] as List? ?? []).map((e) => LibraryDoc.fromJson(e)).toList();
    if (j['gradePeriods'] != null) {
      final gp = j['gradePeriods'] as Map<String, dynamic>;
      gradePeriods = gp.map(
        (k, v) => MapEntry(
          k,
          (v as List).map((e) => SubjectGradeItem.fromJson(e)).toList(),
        ),
      );
    }
    taskSections = List<String>.from(j['taskSections'] ?? ['Повседневные']);
    tasks = (j['tasks'] as List? ?? []).map((e) => TodoTaskItem.fromJson(e)).toList();
    archivedTasks =
        (j['archivedTasks'] as List? ?? []).map((e) => TodoTaskItem.fromJson(e)).toList();
    calDayColors = Map<String, int>.from(j['calDayColors'] ?? {});
    final ce = j['calEvents'] as Map<String, dynamic>? ?? {};
    calEvents = ce.map((k, v) => MapEntry(k, List<String>.from(v)));
    if (!silent) save();
  }
}

class AnytimeApp extends StatefulWidget {
  const AnytimeApp({super.key});
  @override
  State<AnytimeApp> createState() => _AnytimeAppState();
}

class _AnytimeAppState extends State<AnytimeApp> {
  final AppState appState = AppState();

  @override
  void initState() {
    super.initState();
    appState.load().then((_) async {
      await TaskNotificationService.instance.initialize();
      await TaskNotificationService.instance.syncTasks(appState.tasks);
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final t = appState.theme;
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'ANYTIME',
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: t.bg,
            colorScheme: ColorScheme.fromSeed(
              seedColor: t.accentColor,
              brightness: t.base == BaseMode.noir ? Brightness.dark : Brightness.light,
              surface: t.bg,
            ),
            textSelectionTheme: TextSelectionThemeData(
              cursorColor: t.accentColor,
              selectionColor: t.accentColor.withValues(alpha: 0.22),
              selectionHandleColor: t.accentColor,
            ),
            snackBarTheme: SnackBarThemeData(
              backgroundColor: t.text,
              contentTextStyle: TextStyle(color: t.bg, fontSize: 13),
              behavior: SnackBarBehavior.floating,
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            ),
            dividerTheme: DividerThemeData(color: t.border, thickness: 0.7, space: 1),
            appBarTheme: AppBarTheme(
              backgroundColor: t.bg,
              foregroundColor: t.text,
              elevation: 0,
              scrolledUnderElevation: 0,
              titleTextStyle: TextStyle(fontFamily: 'Georgia', fontSize: 22, color: t.text),
            ),
          ),
          home: MainShell(state: appState),
        );
      },
    );
  }
}
class MainShell extends StatefulWidget {
  final AppState state;
  const MainShell({super.key, required this.state});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 2; // Центр — Обложка

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final t = s.theme;
    final titles = [
      AppStrings.t(s.lang, 'library'),
      AppStrings.t(s.lang, 'grades'),
      AppStrings.t(s.lang, 'home'),
      AppStrings.t(s.lang, 'tasks'),
      AppStrings.t(s.lang, 'calendar'),
    ];

    final pages = [
      LibraryScreen(state: s),
      GradesScreen(state: s),
      HomeCoverScreen(state: s),
      TasksScreen(state: s),
      CalendarScreen(state: s),
    ];

    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        toolbarHeight: 76,
        backgroundColor: t.bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.8),
          child: Container(height: 0.8, color: t.border),
        ),
        titleSpacing: 22,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(width: 17, height: 1, color: t.accentColor),
                const SizedBox(width: 7),
                Text(
                  'ANYTIME  /  AN EDITORIAL PLANNER',
                  style: TextStyle(fontSize: 8, letterSpacing: 1.65, color: t.muted, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              titles[_index],
              style: TextStyle(fontFamily: 'Georgia', fontSize: 25, height: 1.0, color: t.text),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: AppStrings.t(s.lang, 'settings'),
            icon: Icon(Icons.tune_rounded, color: t.text, size: 21),
            onPressed: () {
              s.buzz();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SettingsScreen(state: s)),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: pages[_index],
      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(top: 7, bottom: 5),
        decoration: BoxDecoration(
          color: t.bg,
          border: Border(top: BorderSide(color: t.border, width: 0.8)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              _navIcon(0, Icons.menu_book_outlined, titles[0], t, s),
              _navIcon(1, Icons.school_outlined, titles[1], t, s),
              _navIcon(2, Icons.circle_outlined, titles[2], t, s),
              _navIcon(3, Icons.checklist_rounded, titles[3], t, s),
              _navIcon(4, Icons.calendar_month_outlined, titles[4], t, s),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navIcon(int idx, IconData icon, String label, LuxuryThemeData t, AppState s) {
    final active = _index == idx;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: InkWell(
          onTap: () {
            s.buzz();
            setState(() => _index = idx);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 42,
                  height: 27,
                  decoration: BoxDecoration(
                    color: active ? t.accentColor.withValues(alpha: 0.12) : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(icon, size: 19, color: active ? t.accentColor : t.muted),
                ),
                const SizedBox(height: 3),
                Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 8,
                    letterSpacing: 0.55,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? t.text : t.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomeCoverScreen extends StatefulWidget {
  final AppState state;
  const HomeCoverScreen({super.key, required this.state});
  @override
  State<HomeCoverScreen> createState() => _HomeCoverScreenState();
}

class _HomeCoverScreenState extends State<HomeCoverScreen> {
  String? _selectedId;

  static const _lettersRu = [
    'Сегодня твой ритм задаёт спокойная уверенность. Сделай главное с лёгкостью и без суеты.',
    'Маленькие дисциплинированные шаги создают тот самый результат, которым ты будешь гордиться.',
    'Твоё внимание — главный люкс. Инвестируй его только в то, что приближает тебя к цели.',
    'Порядок на обложке дня рождает ясность в мыслях и лёгкость в решениях.',
  ];

  static const _lettersEn = [
    'Today your rhythm is set by quiet confidence. Do what matters with grace and poise.',
    'Small disciplined steps create the exact result you will be proud of.',
    'Your attention is the ultimate luxury. Invest it only in what moves you forward.',
    'Editorial order in your day brings clarity to your mind and ease to your choices.',
  ];

  Future<void> _addPhoto() async {
    final s = widget.state;
    s.buzz();
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    final item = MoodItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: 'image',
      content: picked.path,
      x: 24,
      y: 24,
      width: 140,
      height: 165,
      zIndex: s.moodboard.length + 1,
    );
    s.moodboard.add(item);
    setState(() => _selectedId = item.id);
    s.save();
  }

  Future<void> _addQuote() async {
    final s = widget.state;
    final t = s.theme;
    s.buzz();
    final ctrl = TextEditingController();
    bool useSerif = true;
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: t.bg,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          title: Text('Цитата на мудборд', style: TextStyle(fontFamily: 'Georgia', color: t.text)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrl,
                style: TextStyle(color: t.text),
                decoration: InputDecoration(
                  hintText: 'Введите текст...',
                  hintStyle: TextStyle(color: t.muted),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Georgia'),
                    selected: useSerif,
                    onSelected: (_) => setD(() => useSerif = true),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Editorial Sans'),
                    selected: !useSerif,
                    onSelected: (_) => setD(() => useSerif = false),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Добавить')),
          ],
        ),
      ),
    );
    if (res == true && ctrl.text.trim().isNotEmpty) {
      final item = MoodItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: 'quote',
        content: ctrl.text.trim(),
        fontFamily: useSerif ? 'Georgia' : 'sans-serif',
        x: 30,
        y: 40,
        width: 200,
        height: 72,
        zIndex: s.moodboard.length + 1,
      );
      s.moodboard.add(item);
      setState(() => _selectedId = item.id);
      s.save();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final t = s.theme;
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE • MMMM d', s.lang).format(now).toUpperCase();
    final todayKey = DateFormat('yyyy-MM-dd').format(now);
    final letterList = s.lang == 'ru' ? _lettersRu : _lettersEn;
    final letter = letterList[now.day % letterList.length];

    final sortedBoard = [...s.moodboard]..sort((a, b) => a.zIndex.compareTo(b.zIndex));
    MoodItem? selectedItem;
    for (final m in s.moodboard) {
      if (m.id == _selectedId) selectedItem = m;
    }

    final hotTasks = s.tasks
        .where((task) => task.priority <= 2 || task.dueDate == todayKey)
        .toList()
      ..sort((a, b) => a.priority.compareTo(b.priority));
    final todayEvents = s.calEvents[todayKey] ?? [];

    return ListView(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.border, width: 0.8))),
          child: Column(
            children: [
              Text(dateStr, style: TextStyle(fontSize: 10, letterSpacing: 2.2, color: t.muted)),
              const SizedBox(height: 6),
              Text('ANYTIME', style: TextStyle(fontFamily: 'Georgia', fontSize: 38, letterSpacing: 5, color: t.text)),
              Text('Anya’s Edition', style: TextStyle(fontFamily: 'Georgia', fontStyle: FontStyle.italic, fontSize: 15, color: t.accentColor)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppStrings.t(s.lang, 'moodboard'), style: TextStyle(fontSize: 10, letterSpacing: 2, color: t.muted)),
                  Row(
                    children: [
                      _miniBtn(AppStrings.t(s.lang, 'add_photo'), _addPhoto, t),
                      const SizedBox(width: 6),
                      _miniBtn(AppStrings.t(s.lang, 'add_quote'), _addQuote, t),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => setState(() => _selectedId = null),
                child: Container(
                  height: 310,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: t.surface,
                    border: Border.all(color: t.border, width: 0.8),
                  ),
                  child: Stack(
                    children: [
                      if (sortedBoard.isEmpty)
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.image_outlined, size: 30, color: t.muted.withValues(alpha: 0.65)),
                              const SizedBox(height: 10),
                              Text(
                                s.lang == 'ru' ? 'Добавь фотографии для своего мудборда' : 'Add photos to your moodboard',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Georgia',
                                  fontStyle: FontStyle.italic,
                                  fontSize: 14,
                                  color: t.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ...sortedBoard.map((item) {
                      final isSel = item.id == _selectedId;
                      return Positioned(
                        left: item.x,
                        top: item.y,
                        child: GestureDetector(
                          onTap: () {
                            s.buzz();
                            setState(() => _selectedId = item.id);
                          },
                          onPanUpdate: (d) {
                            setState(() {
                              item.x = (item.x + d.delta.dx).clamp(0.0, 260.0).toDouble();
                              item.y = (item.y + d.delta.dy).clamp(0.0, 250.0).toDouble();
                            });
                          },
                          onPanEnd: (_) => s.save(),
                          child: Container(
                            width: item.width,
                            height: item.height,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSel ? t.accentColor : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            child: item.type == 'image'
                                ? (File(item.content).existsSync()
                                    ? Image.file(File(item.content), fit: BoxFit.cover)
                                    : Container(color: t.bg, child: Icon(Icons.image, color: t.muted)))
                                : Container(
                                    padding: const EdgeInsets.all(8),
                                    color: t.bg.withValues(alpha: 0.92),
                                    child: Text(
                                      item.content,
                                      style: TextStyle(
                                        fontFamily: item.fontFamily,
                                        fontSize: 12,
                                        color: t.text,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                      );
                    }),
                    ],
                  ),
                ),
              ),
              if (selectedItem != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(border: Border.all(color: t.border, width: 0.8)),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text('W:', style: TextStyle(fontSize: 11, color: t.muted)),
                          Expanded(
                            child: Slider(
                              value: selectedItem.width.clamp(60, 280).toDouble(),
                              min: 60,
                              max: 280,
                              activeColor: t.accentColor,
                              onChanged: (v) => setState(() => selectedItem!.width = v),
                              onChangeEnd: (_) => s.save(),
                            ),
                          ),
                          Text('H:', style: TextStyle(fontSize: 11, color: t.muted)),
                          Expanded(
                            child: Slider(
                              value: selectedItem.height.clamp(40, 260).toDouble(),
                              min: 40,
                              max: 260,
                              activeColor: t.accentColor,
                              onChanged: (v) => setState(() => selectedItem!.height = v),
                              onChangeEnd: (_) => s.save(),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _miniBtn('Вперёд', () {
                            s.buzz();
                            setState(() => selectedItem!.zIndex++);
                            s.save();
                          }, t),
                          _miniBtn('Назад', () {
                            s.buzz();
                            setState(() => selectedItem!.zIndex = (selectedItem!.zIndex - 1).clamp(1, 99).toInt());
                            s.save();
                          }, t),
                          _miniBtn('Удалить', () {
                            s.buzz(true);
                            setState(() {
                              s.moodboard.removeWhere((e) => e.id == selectedItem!.id);
                              _selectedId = null;
                            });
                            s.save();
                          }, t),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        Divider(height: 0.8, thickness: 0.8, color: t.border),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: t.surface,
              border: Border(left: BorderSide(color: t.accentColor, width: 2.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.t(s.lang, 'letter_day'), style: TextStyle(fontSize: 10, letterSpacing: 2, color: t.muted)),
                const SizedBox(height: 6),
                Text(letter, style: TextStyle(fontFamily: 'Georgia', fontStyle: FontStyle.italic, fontSize: 15, color: t.text)),
              ],
            ),
          ),
        ),
        Divider(height: 0.8, thickness: 0.8, color: t.border),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.t(s.lang, 'hot_tasks'), style: TextStyle(fontSize: 10, letterSpacing: 2, color: t.muted)),
              const SizedBox(height: 8),
              if (hotTasks.isEmpty)
                Text(AppStrings.t(s.lang, 'no_hot'), style: TextStyle(fontSize: 13, color: t.muted))
              else
                ...hotTasks.take(4).map((task) => Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.border, width: 0.8))),
                      child: Row(
                        children: [
                          Text('P${task.priority} ', style: TextStyle(fontWeight: FontWeight.bold, color: t.accentColor, fontSize: 12)),
                          Expanded(child: Text(task.title, style: TextStyle(color: t.text, fontSize: 13))),
                          if (task.dueDate != null)
                            Text(task.dueDate!, style: TextStyle(fontSize: 11, color: t.muted)),
                        ],
                      ),
                    )),
              const SizedBox(height: 18),
              Text(AppStrings.t(s.lang, 'today_events'), style: TextStyle(fontSize: 10, letterSpacing: 2, color: t.muted)),
              const SizedBox(height: 8),
              if (todayEvents.isEmpty)
                Text(AppStrings.t(s.lang, 'no_events'), style: TextStyle(fontSize: 13, color: t.muted))
              else
                ...todayEvents.map((ev) => Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.border, width: 0.8))),
                      child: Text('• $ev', style: TextStyle(color: t.text, fontSize: 13)),
                    )),
            ],
          ),
        ),
      ],
    );
  }

  Widget _miniBtn(String label, VoidCallback onTap, LuxuryThemeData t) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(border: Border.all(color: t.border, width: 0.8)),
        child: Text(label.toUpperCase(), style: TextStyle(fontSize: 9, letterSpacing: 1.2, color: t.text)),
      ),
    );
  }
}
class LibraryScreen extends StatefulWidget {
  final AppState state;
  const LibraryScreen({super.key, required this.state});
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _subjCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  String _pickedPath = '';
  String _pickedName = '';

  Future<void> _pickFile() async {
    final s = widget.state;
    s.buzz();
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'epub', 'png', 'jpg'],
    );
    if (res != null && res.files.single.path != null) {
      final orig = File(res.files.single.path!);
      final dir = await getApplicationDocumentsDirectory();
      final savedName = '${DateTime.now().millisecondsSinceEpoch}_${res.files.single.name}';
      final copied = await orig.copy('${dir.path}/$savedName');
      setState(() {
        _pickedPath = copied.path;
        _pickedName = res.files.single.name;
      });
    }
  }

  void _saveDoc() {
    final s = widget.state;
    if (_subjCtrl.text.trim().isEmpty || _titleCtrl.text.trim().isEmpty) return;
    s.buzz(true);
    s.library.insert(
      0,
      LibraryDoc(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        subject: _subjCtrl.text.trim(),
        title: _titleCtrl.text.trim(),
        filePath: _pickedPath,
        fileName: _pickedName,
      ),
    );
    _subjCtrl.clear();
    _titleCtrl.clear();
    setState(() {
      _pickedPath = '';
      _pickedName = '';
    });
    s.save();
  }

  void _openDoc(LibraryDoc doc) {
    final s = widget.state;
    s.buzz();
    if (doc.filePath.isEmpty || !File(doc.filePath).existsSync()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Файл не прикреплён или недоступен')),
      );
      return;
    }
    if (doc.filePath.toLowerCase().endsWith('.pdf')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => InAppPdfReaderScreen(doc: doc, theme: s.theme),
        ),
      );
    } else {
      OpenFilex.open(doc.filePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final t = s.theme;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
          child: Row(
            children: [
              Expanded(child: Text(
                s.lang == 'ru' ? 'УЧЕБНЫЕ МАТЕРИАЛЫ' : 'STUDY COLLECTION',
                style: TextStyle(fontSize: 9, letterSpacing: 1.8, color: t.muted, fontWeight: FontWeight.w600),
              )),
              Text('${s.library.length.toString().padLeft(2, '0')}',
                style: TextStyle(fontFamily: 'Georgia', fontSize: 15, color: t.accentColor)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.t(s.lang, 'add_material'), style: TextStyle(fontSize: 10, letterSpacing: 2, color: t.muted)),
              const SizedBox(height: 10),
              TextField(
                controller: _subjCtrl,
                style: TextStyle(color: t.text, fontSize: 13),
                decoration: InputDecoration(
                  hintText: AppStrings.t(s.lang, 'subject'),
                  hintStyle: TextStyle(color: t.muted, fontSize: 13),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(2), borderSide: BorderSide(color: t.border, width: 0.8)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(2), borderSide: BorderSide(color: t.accentColor, width: 1)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _titleCtrl,
                style: TextStyle(color: t.text, fontSize: 13),
                decoration: InputDecoration(
                  hintText: AppStrings.t(s.lang, 'book_title'),
                  hintStyle: TextStyle(color: t.muted, fontSize: 13),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(2), borderSide: BorderSide(color: t.border, width: 0.8)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(2), borderSide: BorderSide(color: t.accentColor, width: 1)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _pickFile,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                        decoration: BoxDecoration(
                          color: t.surface.withValues(alpha: 0.55),
                          border: Border.all(color: t.border, width: 0.8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.attach_file, size: 17, color: t.muted),
                            const SizedBox(width: 8),
                            Expanded(child: Text(
                          _pickedName.isEmpty ? AppStrings.t(s.lang, 'pick_pdf') : _pickedName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: _pickedName.isEmpty ? t.muted : t.accentColor),
                        )),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _saveDoc,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 18),
                      color: t.accentColor,
                      child: Text(
                        AppStrings.t(s.lang, 'save').toUpperCase(),
                        style: TextStyle(fontSize: 11, letterSpacing: 1.5, color: t.accentForeground, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Divider(height: 0.8, thickness: 0.8, color: t.border),
        ...s.library.map((doc) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: InkWell(
                onTap: () => _openDoc(doc),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                  decoration: BoxDecoration(
                    color: t.surface.withValues(alpha: 0.55),
                    border: Border.all(color: t.border, width: 0.8),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(border: Border.all(color: t.border, width: 0.8)),
                        child: Icon(
                          doc.fileName.toLowerCase().endsWith('.pdf') ? Icons.picture_as_pdf_outlined : Icons.description_outlined,
                          color: t.accentColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(doc.subject.toUpperCase(), style: TextStyle(fontSize: 10, letterSpacing: 1.8, color: t.accentColor)),
                          const SizedBox(height: 3),
                          Text(doc.title, style: TextStyle(fontFamily: 'Georgia', fontSize: 16, color: t.text)),
                          if (doc.fileName.isNotEmpty)
                            Text(doc.fileName, style: TextStyle(fontSize: 11, color: t.muted)),
                        ],
                      ),
                    ),
                    if (doc.filePath.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(border: Border.all(color: t.border, width: 0.8)),
                        child: Text(AppStrings.t(s.lang, 'open_pdf').toUpperCase(), style: TextStyle(fontSize: 10, letterSpacing: 1.2, color: t.text)),
                      ),
                    IconButton(
                      icon: Icon(Icons.close, size: 18, color: t.muted),
                      onPressed: () {
                        s.buzz();
                        s.library.removeWhere((e) => e.id == doc.id);
                        s.save();
                      },
                    ),
                    ],
                  ),
                ),
              ),
            )),
      ],
    );
  }
}

class InAppPdfReaderScreen extends StatefulWidget {
  final LibraryDoc doc;
  final LuxuryThemeData theme;
  const InAppPdfReaderScreen({super.key, required this.doc, required this.theme});
  @override
  State<InAppPdfReaderScreen> createState() => _InAppPdfReaderScreenState();
}

class _InAppPdfReaderScreenState extends State<InAppPdfReaderScreen> {
  final PdfViewerController _controller = PdfViewerController();
  int _page = 1;
  int _totalPages = 0;

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        backgroundColor: t.bg,
        elevation: 0,
        iconTheme: IconThemeData(color: t.text),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.8),
          child: Container(height: 0.8, color: t.border),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.doc.subject.toUpperCase()} • $_page / $_totalPages',
              style: TextStyle(fontSize: 9, letterSpacing: 1.8, color: t.accentColor),
            ),
            Text(
              widget.doc.title,
              style: TextStyle(fontFamily: 'Georgia', fontSize: 16, color: t.text),
            ),
          ],
        ),
      ),
      body: PdfViewer.file(
        widget.doc.filePath,
        controller: _controller,
        params: PdfViewerParams(
          backgroundColor: t.surface,
          onViewerReady: (document, controller) {
            setState(() => _totalPages = document.pages.length);
          },
          onPageChanged: (pageNumber) {
            if (pageNumber != null) setState(() => _page = pageNumber);
          },
        ),
      ),
    );
  }
}
class GradesScreen extends StatefulWidget {
  final AppState state;
  const GradesScreen({super.key, required this.state});
  @override
  State<GradesScreen> createState() => _GradesScreenState();
}

class _GradesScreenState extends State<GradesScreen> {
  String _period = 'h1';
  final _subjCtrl = TextEditingController();

  void _addSubject() {
    final s = widget.state;
    final name = _subjCtrl.text.trim();
    if (name.isEmpty) return;
    s.buzz();
    s.gradePeriods.putIfAbsent(_period, () => []).add(
      SubjectGradeItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        marks: [],
      ),
    );
    _subjCtrl.clear();
    s.save();
  }


  Future<void> _editSubject(SubjectGradeItem subj) async {
    final controller = TextEditingController(text: subj.name);
    final t = widget.state.theme;
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: t.bg,
        title: Text('Изменить предмет', style: TextStyle(color: t.text, fontFamily: 'Georgia')),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: TextStyle(color: t.text),
          decoration: InputDecoration(
            hintText: 'Название предмета',
            hintStyle: TextStyle(color: t.muted),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Сохранить')),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      subj.name = result;
      widget.state.buzz();
      await widget.state.save();
      if (mounted) setState(() {});
    }
  }

  Future<void> _deleteSubject(SubjectGradeItem subj) async {
    final t = widget.state.theme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: t.bg,
        title: Text('Удалить предмет?', style: TextStyle(color: t.text, fontFamily: 'Georgia')),
        content: Text('«${subj.name}» и все оценки по нему будут удалены.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('Удалить', style: TextStyle(color: t.accentColor))),
        ],
      ),
    );
    if (confirmed == true) {
      widget.state.gradePeriods[_period]?.removeWhere((item) => item.id == subj.id);
      widget.state.buzz();
      await widget.state.save();
      if (mounted) setState(() {});
    }
  }

  Future<void> _addMarkDialog(SubjectGradeItem subj) async {
    final s = widget.state;
    final t = s.theme;
    s.buzz();
    int val = 5;
    int weight = 1;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: t.bg,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          title: Text(subj.name, style: TextStyle(fontFamily: 'Georgia', color: t.text)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Оценка:', style: TextStyle(fontSize: 11, color: t.muted)),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [2, 3, 4, 5].map((v) {
                  final sel = val == v;
                  return InkWell(
                    onTap: () => setD(() => val = v),
                    child: Container(
                      width: 44,
                      height: 40,
                      alignment: Alignment.center,
                      color: sel ? t.accentColor : t.surface,
                      child: Text('$v', style: TextStyle(fontFamily: 'Georgia', fontSize: 18, color: sel ? t.accentForeground : t.text)),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Text('Коэффициент (вес):', style: TextStyle(fontSize: 11, color: t.muted)),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [1, 2, 3, 4, 5].map((w) {
                  final sel = weight == w;
                  return InkWell(
                    onTap: () => setD(() => weight = w),
                    child: Container(
                      width: 38,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: sel ? t.accentColor : Colors.transparent,
                        border: Border.all(color: t.border, width: 0.8),
                      ),
                      child: Text('×$w', style: TextStyle(fontSize: 12, color: sel ? t.accentForeground : t.text)),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Добавить')),
          ],
        ),
      ),
    );
    if (ok == true) {
      s.buzz(true);
      subj.marks.add(WeightedMark(val, weight));
      s.save();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final t = s.theme;
    final list = s.gradePeriods.putIfAbsent(_period, () => []);

    int totalW = 0;
    int weightedSum = 0;
    int countAll = 0;
    int count5 = 0;
    int count4 = 0;

    for (final subj in list) {
      for (final m in subj.marks) {
        weightedSum += m.value * m.weight;
        totalW += m.weight;
        countAll++;
        if (m.value == 5) count5++;
        if (m.value == 4) count4++;
      }
    }
    final overallGpa = totalW == 0 ? 0.0 : weightedSum / totalW;

    return ListView(
      children: [
        Row(
          children: [
            _periodBtn('h1', AppStrings.t(s.lang, 'h1'), t, s),
            _periodBtn('h2', AppStrings.t(s.lang, 'h2'), t, s),
            _periodBtn('year', AppStrings.t(s.lang, 'year'), t, s),
          ],
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(14, 12, 14, 4),
          decoration: BoxDecoration(
            color: t.surface.withValues(alpha: 0.48),
            border: Border.all(color: t.border, width: 0.8),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(border: Border(right: BorderSide(color: t.border, width: 0.8))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppStrings.t(s.lang, 'gpa_title'), style: TextStyle(fontSize: 9, letterSpacing: 1.8, color: t.muted)),
                      const SizedBox(height: 6),
                      Text(overallGpa.toStringAsFixed(2), style: TextStyle(fontFamily: 'Georgia', fontSize: 42, color: t.text)),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _statLine(AppStrings.t(s.lang, 'total_marks'), '$countAll', t),
                      const SizedBox(height: 8),
                      _statLine(AppStrings.t(s.lang, 'fives'), '$count5', t),
                      const SizedBox(height: 8),
                      _statLine(AppStrings.t(s.lang, 'fours'), '$count4', t),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _subjCtrl,
                  style: TextStyle(color: t.text, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: AppStrings.t(s.lang, 'subject'),
                    hintStyle: TextStyle(color: t.muted, fontSize: 13),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: t.border, width: 0.8)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: t.accentColor, width: 1)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: _addSubject,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(border: Border.all(color: t.border, width: 0.8)),
                  child: Text(AppStrings.t(s.lang, 'add_subject').toUpperCase(), style: TextStyle(fontSize: 10, letterSpacing: 1.3, color: t.text)),
                ),
              ),
            ],
          ),
        ),
        Divider(height: 0.8, thickness: 0.8, color: t.border),
        ...list.map((subj) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.border, width: 0.8))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(subj.name, style: TextStyle(fontFamily: 'Georgia', fontSize: 17, color: t.text))),
                      Text(
                        subj.marks.isEmpty ? '—' : subj.average.toStringAsFixed(2),
                        style: TextStyle(fontFamily: 'Georgia', fontSize: 19, color: t.accentColor, fontWeight: FontWeight.bold),
                      ),
                      PopupMenuButton<String>(
                        color: t.bg,
                        icon: Icon(Icons.more_vert, color: t.muted, size: 20),
                        onSelected: (value) {
                          if (value == 'edit') _editSubject(subj);
                          if (value == 'delete') _deleteSubject(subj);
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(value: 'edit', child: Text('Редактировать')),
                          const PopupMenuItem(value: 'delete', child: Text('Удалить предмет')),
                        ],
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => _addMarkDialog(subj),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(border: Border.all(color: t.border, width: 0.8)),
                          child: Text('+ ОЦЕНКА', style: TextStyle(fontSize: 9, letterSpacing: 1.2, color: t.text)),
                        ),
                      ),
                    ],
                  ),
                  if (subj.marks.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: List.generate(subj.marks.length, (idx) {
                        final m = subj.marks[idx];
                        return InkWell(
                          onLongPress: () {
                            s.buzz();
                            subj.marks.removeAt(idx);
                            s.save();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(border: Border.all(color: t.border, width: 0.8)),
                            child: Text('${m.value} ×${m.weight}', style: TextStyle(fontSize: 12, color: t.text)),
                          ),
                        );
                      }),
                    ),
],
],
),
)),
],
);
}
Widget _periodBtn(String key, String label, LuxuryThemeData t, AppState s) {
final active = _period == key;
return Expanded(
child: InkWell(
onTap: () {
s.buzz();
setState(() => _period = key);
},
child: Container(
padding: const EdgeInsets.symmetric(vertical: 12),
alignment: Alignment.center,
decoration: BoxDecoration(
color: active ? t.accentColor.withValues(alpha: 0.10) : t.bg,
border: Border(
bottom: BorderSide(color: active ? t.accentColor : t.border, width: active ? 2 : 0.8),
right: BorderSide(color: t.border, width: 0.8),
),
),
child: Text(
label.toUpperCase(),
style: TextStyle(fontSize: 10, letterSpacing: 1.4, color: active ? t.accentColor : t.muted, fontWeight: FontWeight.w700),
),
),
),
);
}
Widget _statLine(String label, String val, LuxuryThemeData t) {
return Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(label, style: TextStyle(fontSize: 11, color: t.muted)),
Text(val, style: TextStyle(fontFamily: 'Georgia', fontSize: 14, color: t.text, fontWeight: FontWeight.bold)),
],
);
}
}


class TasksScreen extends StatefulWidget {
  final AppState state;
  const TasksScreen({super.key, required this.state});
  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  late PageController _pageController;
  int _page = 0;

  List<String> get _sections => ['Все', ...widget.state.taskSections];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _addSection() async {
    final t = widget.state.theme;
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: t.bg,
        title: Text('Новый раздел', style: TextStyle(color: t.text, fontFamily: 'Georgia')),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: TextStyle(color: t.text),
          decoration: InputDecoration(hintText: 'Название раздела', hintStyle: TextStyle(color: t.muted)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Создать')),
        ],
      ),
    );
    if (result != null && result.isNotEmpty && !widget.state.taskSections.contains(result)) {
      widget.state.taskSections.add(result);
      widget.state.buzz();
      await widget.state.save();
      if (mounted) {
        setState(() => _page = _sections.length - 1);
        _pageController.animateToPage(_page, duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic);
      }
    }
  }

  Future<void> _taskDialog({TodoTaskItem? task}) async {
    final s = widget.state;
    final t = s.theme;
    final titleCtrl = TextEditingController(text: task?.title ?? '');
    String section = task?.section ??
        (_page == 0 ? (s.taskSections.isNotEmpty ? s.taskSections.first : 'Повседневные') : _sections[_page]);
    if (!s.taskSections.contains(section) && s.taskSections.isNotEmpty) section = s.taskSections.first;
    int priority = task?.priority ?? 3;
    DateTime? due = task?.dueDate == null ? null : DateTime.tryParse(task!.dueDate!);
    String? remindTime = task?.remindTime;
    final subtasks = task == null
        ? <SubTaskItem>[]
        : task.subtasks.map((item) => SubTaskItem(item.title, done: item.done)).toList();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: t.bg,
          title: Text(task == null ? 'Новая задача' : 'Редактировать задачу',
              style: TextStyle(fontFamily: 'Georgia', color: t.text)),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              TextField(controller: titleCtrl, autofocus: true, style: TextStyle(color: t.text),
                decoration: InputDecoration(hintText: 'Что нужно сделать?', hintStyle: TextStyle(color: t.muted))),
              const SizedBox(height: 12),
              DropdownButton<String>(
                value: section, isExpanded: true, dropdownColor: t.bg,
                items: s.taskSections.map((e) => DropdownMenuItem(value: e, child: Text(e, style: TextStyle(color: t.text)))).toList(),
                onChanged: (v) { if (v != null) setD(() => section = v); },
              ),
              const SizedBox(height: 10),
              Text('Приоритет', style: TextStyle(color: t.muted, fontSize: 12)),
              Wrap(spacing: 8, children: [1, 2, 3, 4].map((p) => ChoiceChip(
                label: Text('P$p'),
                selected: priority == p,
                selectedColor: t.accentColor.withValues(alpha: 0.18),
                backgroundColor: t.surface,
                side: BorderSide(color: priority == p ? t.accentColor : t.border),
                labelStyle: TextStyle(color: t.text),
                onSelected: (_) => setD(() => priority = p),
              )).toList()),
              const SizedBox(height: 10),
              TextButton.icon(
                icon: Icon(Icons.calendar_today, color: t.accentColor),
                label: Text(due == null ? 'Добавить срок' : DateFormat('dd.MM.yyyy').format(due!), style: TextStyle(color: t.text)),
                onPressed: () async {
                  final d = await showDatePicker(context: ctx, initialDate: due ?? DateTime.now(),
                    firstDate: DateTime(2000), lastDate: DateTime(2100));
                  if (d != null) setD(() => due = d);
                },
              ),
              TextButton.icon(
                icon: Icon(Icons.alarm, color: t.accentColor),
                label: Text(remindTime ?? 'Добавить время напоминания', style: TextStyle(color: t.text)),
                onPressed: () async {
                  final initial = TimeOfDay.now();
                  final time = await showTimePicker(context: ctx, initialTime: initial);
                  if (time != null) setD(() => remindTime = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}');
                },
              ),
              if (remindTime != null)
                Align(alignment: Alignment.centerLeft, child: TextButton(
                  onPressed: () => setD(() => remindTime = null),
                  child: Text('Убрать напоминание', style: TextStyle(color: t.muted)),
                )),
              if (task != null) ...[
                const SizedBox(height: 8),
                Text('ПОДЗАДАЧИ', style: TextStyle(fontSize: 10, letterSpacing: 1.4, color: t.muted)),
                ...List.generate(subtasks.length, (index) => Row(children: [
                  Expanded(child: Text(subtasks[index].title, style: TextStyle(color: t.text, fontSize: 12))),
                  IconButton(onPressed: () => setD(() => subtasks.removeAt(index)),
                    icon: Icon(Icons.close, size: 17, color: t.muted)),
                ])),
                TextButton.icon(
                  onPressed: () async {
                    final c = TextEditingController();
                    final value = await showDialog<String>(context: ctx, builder: (dctx) => AlertDialog(
                      backgroundColor: t.bg,
                      title: Text('Новая подзадача', style: TextStyle(color: t.text)),
                      content: TextField(controller: c, autofocus: true),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(dctx), child: const Text('Отмена')),
                        TextButton(onPressed: () => Navigator.pop(dctx, c.text.trim()), child: const Text('Добавить')),
                      ],
                    ));
                    if (value != null && value.isNotEmpty) setD(() => subtasks.add(SubTaskItem(value)));
                  },
                  icon: Icon(Icons.add, color: t.accentColor, size: 17),
                  label: Text('Добавить подзадачу', style: TextStyle(color: t.text)),
                ),
              ],
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(task == null ? 'Добавить' : 'Сохранить')),
          ],
        ),
      ),
    );
    if (ok == true && titleCtrl.text.trim().isNotEmpty) {
      if (task == null) {
        final created = TodoTaskItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          section: section, title: titleCtrl.text.trim(), priority: priority,
          dueDate: due == null ? null : DateFormat('yyyy-MM-dd').format(due!),
          remindTime: remindTime, subtasks: subtasks,
        );
        s.tasks.add(created);
        await TaskNotificationService.instance.scheduleTask(created);
      } else {
        task
          ..title = titleCtrl.text.trim()
          ..section = section
          ..priority = priority
          ..dueDate = due == null ? null : DateFormat('yyyy-MM-dd').format(due!)
          ..remindTime = remindTime
          ..subtasks = subtasks;
        await TaskNotificationService.instance.scheduleTask(task);
      }
      s.buzz(true);
      await s.save();
      if (mounted) setState(() {});
    }
  }

  Future<void> _deleteTask(TodoTaskItem task) async {
    final t = widget.state.theme;
    final yes = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: t.bg,
      title: Text('Удалить задачу?', style: TextStyle(color: t.text, fontFamily: 'Georgia')),
      content: Text('«${task.title}» будет удалена.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('Удалить', style: TextStyle(color: t.accentColor))),
      ],
    ));
    if (yes == true) {
      await TaskNotificationService.instance.cancelTask(task);
      widget.state.tasks.removeWhere((item) => item.id == task.id);
      await widget.state.save();
      if (mounted) setState(() {});
    }
  }

  void _complete(TodoTaskItem task, bool done) async {
    final s = widget.state;
    if (done) {
      task.completedAt = DateFormat('yyyy-MM-dd').format(DateTime.now());
      s.tasks.remove(task);
      s.archivedTasks.insert(0, task);
      await TaskNotificationService.instance.cancelTask(task);
    } else {
      task.completedAt = null;
      s.archivedTasks.remove(task);
      s.tasks.add(task);
      await TaskNotificationService.instance.scheduleTask(task);
    }
    s.buzz();
    await s.save();
    if (mounted) setState(() {});
  }

  Widget _taskPage(String section) {
    final s = widget.state;
    final t = s.theme;
    final visible = s.tasks.where((task) => section == 'Все' || task.section == section).toList()
      ..sort((a, b) => a.priority.compareTo(b.priority));
    return ListView(
      key: PageStorageKey<String>('tasks-$section'),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Row(children: [
            Expanded(child: Text(section.toUpperCase(), style: TextStyle(fontFamily: 'Georgia', fontSize: 23, color: t.text))),
            Text('${visible.length} задач', style: TextStyle(color: t.accentColor, fontSize: 11)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(children: [
            Expanded(child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: t.text, side: BorderSide(color: t.border)),
              onPressed: _addSection, icon: const Icon(Icons.create_new_folder_outlined), label: const Text('Раздел'),
            )),
            const SizedBox(width: 8),
            Expanded(child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: t.accentColor, foregroundColor: t.accentForeground),
              onPressed: _taskDialog, icon: const Icon(Icons.add), label: const Text('Задача'),
            )),
          ]),
        ),
        if (visible.isEmpty)
          Padding(padding: const EdgeInsets.all(28), child: Center(
            child: Text('Здесь пока пусто.\nДобавь задачу — и начнём.',
              textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Georgia', color: t.muted)),
          )),
        ...visible.map((task) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: t.surface, border: Border.all(color: t.border, width: 0.8)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Checkbox(value: false, onChanged: (v) { if (v == true) _complete(task, true); }, activeColor: t.accentColor),
              Expanded(child: InkWell(onTap: () => _taskDialog(task: task),
                child: Text(task.title, style: TextStyle(color: t.text, fontSize: 14)))),
              Text('P${task.priority}', style: TextStyle(color: t.accentColor, fontWeight: FontWeight.bold)),
              PopupMenuButton<String>(
                color: t.bg,
                icon: Icon(Icons.more_vert, color: t.muted, size: 19),
                onSelected: (value) {
                  if (value == 'edit') _taskDialog(task: task);
                  if (value == 'delete') _deleteTask(task);
                },
                itemBuilder: (ctx) => const [
                  PopupMenuItem(value: 'edit', child: Text('Редактировать')),
                  PopupMenuItem(value: 'delete', child: Text('Удалить')),
                ],
              ),
            ]),
            Padding(padding: const EdgeInsets.only(left: 44),
              child: Text(task.section + (task.dueDate == null ? '' : ' • ${task.dueDate}') +
                (task.remindTime == null ? '' : ' • ${task.remindTime}'),
                style: TextStyle(color: t.muted, fontSize: 11))),
            if (task.subtasks.isNotEmpty) ...task.subtasks.map((sub) => Padding(
              padding: const EdgeInsets.only(left: 42),
              child: CheckboxListTile(
                dense: true, contentPadding: EdgeInsets.zero,
                title: Text(sub.title, style: TextStyle(color: t.text, fontSize: 12)),
                value: sub.done,
                onChanged: (v) { sub.done = v ?? false; s.save(); setState(() {}); },
              ),
            )),
          ]),
        )),
        if (section == 'Все') ...[
          const Divider(),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text('ВЫПОЛНЕНО: ${s.archivedTasks.length}',
              style: TextStyle(fontSize: 10, letterSpacing: 2, color: t.muted))),
          ...s.archivedTasks.take(8).map((task) => ListTile(
            dense: true,
            leading: Icon(Icons.check_circle_outline, color: t.accentColor),
            title: Text(task.title, style: TextStyle(color: t.muted)),
            subtitle: Text(task.section, style: TextStyle(color: t.muted, fontSize: 11)),
            trailing: IconButton(icon: Icon(Icons.undo, color: t.muted), onPressed: () => _complete(task, false)),
          )),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.state.theme;
    final sections = _sections;
    if (_page >= sections.length) _page = sections.length - 1;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
        child: Row(children: [
          Expanded(child: Text('МОИ ЗАДАЧИ', style: TextStyle(fontSize: 10, letterSpacing: 2, color: t.muted))),
          Text('${widget.state.tasks.length} активных', style: TextStyle(color: t.accentColor, fontSize: 11)),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 4),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(
            onPressed: _page > 0 ? () => _pageController.previousPage(duration: const Duration(milliseconds: 220), curve: Curves.easeOut) : null,
            icon: Icon(Icons.chevron_left, color: t.muted),
          ),
          Text(sections[_page], style: TextStyle(fontFamily: 'Georgia', fontSize: 15, color: t.text)),
          IconButton(
            onPressed: _page < sections.length - 1 ? () => _pageController.nextPage(duration: const Duration(milliseconds: 220), curve: Curves.easeOut) : null,
            icon: Icon(Icons.chevron_right, color: t.muted),
          ),
        ]),
      ),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(sections.length, (index) =>
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: index == _page ? 18 : 5,
          height: 5,
          decoration: BoxDecoration(
            color: index == _page ? t.accentColor : t.border,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      )),
      const SizedBox(height: 4),
      Expanded(
        child: PageView.builder(
          controller: _pageController,
          itemCount: sections.length,
          onPageChanged: (index) => setState(() => _page = index),
          itemBuilder: (context, index) => _taskPage(sections[index]),
        ),
      ),
    ]);
  }
}

class CalendarScreen extends StatefulWidget {
  final AppState state;
  const CalendarScreen({super.key, required this.state});
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  String _selectedDay = DateFormat('yyyy-MM-dd').format(DateTime.now());
  final _eventCtrl = TextEditingController();

  static const _palette = [
    Color(0xFF721827), // Бордо
    Color(0xFFC9A978), // Шампань
    Color(0xFF4A2E22), // Тёмный шоколад
    Color(0xFF4B5335), // Оливковый
    Color(0xFF1D2939), // Ночной синий
  ];

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final t = s.theme;
    final monthTitle = DateFormat('MMMM yyyy', s.lang).format(_focusedMonth).toUpperCase();
    final daysInMonth = DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    final firstWeekday = DateTime(_focusedMonth.year, _focusedMonth.month, 1).weekday; // 1..7
    final leadingEmpty = firstWeekday - 1;
    final totalCells = ((leadingEmpty + daysInMonth + 6) ~/ 7) * 7;
    final dayEvents = s.calEvents[_selectedDay] ?? [];
    final weekdayLabels = List.generate(
      7,
      (i) => DateFormat.E(s.lang).format(DateTime(2024, 1, 1 + i)).toUpperCase(),
    );

    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () {
                  s.buzz();
                  setState(() => _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1));
                },
                child: Padding(padding: const EdgeInsets.all(6), child: Text('←', style: TextStyle(color: t.text, fontSize: 16))),
              ),
              Text(monthTitle, style: TextStyle(fontFamily: 'Georgia', fontSize: 16, letterSpacing: 1.5, color: t.text)),
              InkWell(
                onTap: () {
                  s.buzz();
                  setState(() => _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1));
                },
                child: Padding(padding: const EdgeInsets.all(6), child: Text('→', style: TextStyle(color: t.text, fontSize: 16))),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            children: weekdayLabels.map((label) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 9,
                      letterSpacing: 0.6,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
                    ),
                  ),
                ),
              ),
            )).toList(),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalCells,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7),
          itemBuilder: (ctx, idx) {
            if (idx < leadingEmpty) {
              return Container(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: t.border, width: 0.6),
                    right: BorderSide(color: t.border, width: 0.6),
                  ),
                ),
              );
            }
            final dayNum = idx - leadingEmpty + 1;
            if (dayNum > daysInMonth) {
              return Container(
                decoration: BoxDecoration(
                  border: Border.all(color: t.border, width: 0.6),
                ),
              );
            }
            final key = '${_focusedMonth.year}-${_focusedMonth.month.toString().padLeft(2, '0')}-${dayNum.toString().padLeft(2, '0')}';
            final colorVal = s.calDayColors[key];
            final hasEvents = (s.calEvents[key] ?? []).isNotEmpty;
            final isSel = key == _selectedDay;

            return InkWell(
              onTap: () {
                s.buzz();
                setState(() => _selectedDay = key);
              },
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: colorVal != null ? Color(colorVal) : Colors.transparent,
                  border: Border.all(
                    color: isSel ? t.accentColor : t.border,
                    width: isSel ? 1.8 : 0.6,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$dayNum',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 12,
                        color: colorVal != null ? const Color(0xFFF5F0E8) : t.text,
                      ),
                    ),
                    if (hasEvents)
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colorVal != null ? const Color(0xFFF5F0E8) : t.accentColor,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_selectedDay, style: TextStyle(fontSize: 11, letterSpacing: 1.8, color: t.muted)),
                  Row(
                    children: [
                      InkWell(
                        onTap: () {
                          s.buzz();
                          s.calDayColors.remove(_selectedDay);
                          s.save();
                        },
                        child: Container(
                          width: 24,
                          height: 24,
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(border: Border.all(color: t.border, width: 0.8)),
                          child: Icon(Icons.close, size: 14, color: t.muted),
                        ),
                      ),
                      ..._palette.map((c) => InkWell(
                            onTap: () {
                              s.buzz(true);
                              s.calDayColors[_selectedDay] = c.toARGB32();
                              s.save();
                            },
                            child: Container(
                              width: 24,
                              height: 24,
                              margin: const EdgeInsets.only(left: 5),
                              color: c,
                            ),
                          )),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _eventCtrl,
                      style: TextStyle(color: t.text, fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Событие или встреча...',
                        hintStyle: TextStyle(color: t.muted, fontSize: 13),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: t.border, width: 0.8)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: t.accentColor, width: 1)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () {
                      if (_eventCtrl.text.trim().isEmpty) return;
                      s.buzz();
                      s.calEvents.putIfAbsent(_selectedDay, () => []).add(_eventCtrl.text.trim());
                      _eventCtrl.clear();
                      s.save();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      color: t.accentColor,
                      child: Text('ОК', style: TextStyle(fontSize: 11, color: t.accentForeground, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...List.generate(dayEvents.length, (i) => Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.border, width: 0.8))),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text('• ${dayEvents[i]}', style: TextStyle(color: t.text, fontSize: 13))),
                        InkWell(
                          onTap: () {
                            s.buzz();
                            dayEvents.removeAt(i);
                            s.save();
                          },
                          child: Icon(Icons.close, size: 16, color: t.muted),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ],
    );
  }
}
class SettingsScreen extends StatelessWidget {
  final AppState state;
  const SettingsScreen({super.key, required this.state});

  Future<void> _exportBackup(BuildContext context) async {
    state.buzz();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/ANYTIME_backup.json');
    await file.writeAsString(state.exportToJsonString());
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], text: 'ANYTIME Backup'));
  }

  Future<void> _importBackup(BuildContext context) async {
    state.buzz();
    final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
    if (res != null && res.files.single.path != null) {
      final raw = await File(res.files.single.path!).readAsString();
      state.importFromJsonString(raw);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Данные успешно восстановлены')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final t = state.theme;
        return Scaffold(
          backgroundColor: t.bg,
          appBar: AppBar(
            backgroundColor: t.bg,
            elevation: 0,
            iconTheme: IconThemeData(color: t.text),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(0.8),
              child: Container(height: 0.8, color: t.border),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.t(state.lang, 'settings'),
                  style: TextStyle(fontFamily: 'Georgia', fontSize: 22, letterSpacing: 2, color: t.text),
                ),
                Text(
                  'ANYTIME',
                  style: TextStyle(fontSize: 9, letterSpacing: 2.5, color: t.accentColor),
                ),
              ],
            ),
          ),
          body: ListView(
            children: [
              // 1. 6 Luxury Combinations -> отдельный экран
              InkWell(
                onTap: () {
                  state.buzz();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => LuxuryCombinationsScreen(state: state)),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.border, width: 0.8))),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppStrings.t(state.lang, 'lux_combos'), style: TextStyle(fontFamily: 'Georgia', fontSize: 18, color: t.text)),
                          const SizedBox(height: 4),
                          Text(t.label(state.lang).toUpperCase(), style: TextStyle(fontSize: 10, letterSpacing: 1.6, color: t.accentColor)),
                        ],
                      ),
                      Icon(Icons.arrow_forward_ios, size: 15, color: t.muted),
                    ],
                  ),
                ),
              ),

              // 2. Language (RU / ENG)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.border, width: 0.8))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppStrings.t(state.lang, 'language'), style: TextStyle(fontFamily: 'Georgia', fontSize: 18, color: t.text)),
                    Row(
                      children: [
                        _langChip('ru', 'RU', t),
                        const SizedBox(width: 6),
                        _langChip('en', 'ENG', t),
                      ],
                    ),
                  ],
                ),
              ),

              // 3. Вибрация
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.border, width: 0.8))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppStrings.t(state.lang, 'vibration'), style: TextStyle(fontFamily: 'Georgia', fontSize: 18, color: t.text)),
                    InkWell(
                      onTap: () {
                        state.hapticEnabled = !state.hapticEnabled;
                        state.buzz(true);
                        state.save();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: state.hapticEnabled ? t.accentColor : Colors.transparent,
                          border: Border.all(color: t.border, width: 0.8),
                        ),
                        child: Text(
                          state.hapticEnabled ? AppStrings.t(state.lang, 'on') : AppStrings.t(state.lang, 'off'),
                          style: TextStyle(fontSize: 10, letterSpacing: 1.5, color: state.hapticEnabled ? t.accentForeground : t.muted, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 4. Статистика и архив -> отдельный экран
              InkWell(
                onTap: () {
                  state.buzz();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => StatsArchiveScreen(state: state)),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.border, width: 0.8))),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppStrings.t(state.lang, 'stats_archive'), style: TextStyle(fontFamily: 'Georgia', fontSize: 18, color: t.text)),
                          const SizedBox(height: 4),
                          Text('АНАЛИТИКА ПРОГРЕССА И ИСТОРИЯ', style: TextStyle(fontSize: 10, letterSpacing: 1.5, color: t.muted)),
                        ],
                      ),
                      Icon(Icons.arrow_forward_ios, size: 15, color: t.muted),
                    ],
                  ),
                ),
              ),

              // 5. Данные
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppStrings.t(state.lang, 'data_sync'), style: TextStyle(fontFamily: 'Georgia', fontSize: 18, color: t.text)),
                    const SizedBox(height: 4),
                    Text('СИНХРОНИЗАЦИЯ И РЕЗЕРВНАЯ КОПИЯ JSON', style: TextStyle(fontSize: 10, letterSpacing: 1.5, color: t.muted)),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => _exportBackup(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              color: t.accentColor,
                              alignment: Alignment.center,
                              child: Text(
                                AppStrings.t(state.lang, 'export_btn').toUpperCase(),
                                style: TextStyle(fontSize: 10, letterSpacing: 1.4, color: t.accentForeground, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            onTap: () => _importBackup(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(border: Border.all(color: t.border, width: 0.8)),
                              alignment: Alignment.center,
                              child: Text(
                                AppStrings.t(state.lang, 'import_btn').toUpperCase(),
                                style: TextStyle(fontSize: 10, letterSpacing: 1.4, color: t.text),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _langChip(String code, String label, LuxuryThemeData t) {
    final active = state.lang == code;
    return InkWell(
      onTap: () {
        state.lang = code;
        state.buzz();
        state.save();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active ? t.accentColor : Colors.transparent,
          border: Border.all(color: t.border, width: 0.8),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 10, letterSpacing: 1.4, color: active ? t.accentForeground : t.muted, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class LuxuryCombinationsScreen extends StatelessWidget {
  final AppState state;
  const LuxuryCombinationsScreen({super.key, required this.state});

  static const _combos = [
    LuxuryThemeData(BaseMode.alabaster, AccentColorType.champagne),
    LuxuryThemeData(BaseMode.alabaster, AccentColorType.bordeaux),
    LuxuryThemeData(BaseMode.alabaster, AccentColorType.chocolate),
    LuxuryThemeData(BaseMode.noir, AccentColorType.champagne),
    LuxuryThemeData(BaseMode.noir, AccentColorType.bordeaux),
    LuxuryThemeData(BaseMode.noir, AccentColorType.chocolate),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final t = state.theme;
        return Scaffold(
          backgroundColor: t.bg,
          appBar: AppBar(
            backgroundColor: t.bg,
            elevation: 0,
            iconTheme: IconThemeData(color: t.text),
            bottom: PreferredSize(preferredSize: const Size.fromHeight(0.8), child: Container(height: 0.8, color: t.border)),
            title: Text('6 LUXURY COMBINATIONS', style: TextStyle(fontFamily: 'Georgia', fontSize: 16, letterSpacing: 1.5, color: t.text)),
          ),
          body: ListView.builder(
            itemCount: _combos.length,
            itemBuilder: (ctx, idx) {
              final combo = _combos[idx];
              final isSelected = state.baseMode == combo.base && state.accentType == combo.accent;
              return InkWell(
                onTap: () {
                  state.baseMode = combo.base;
                  state.accentType = combo.accent;
                  state.buzz(true);
                  state.save();
                },
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: combo.bg,
                    border: Border(bottom: BorderSide(color: t.border, width: 0.8)),
                  ),
                  child: Row(
                    children: [
                      Container(width: 36, height: 36, color: combo.accentColor),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '0${idx + 1} • ${combo.base == BaseMode.alabaster ? 'DAY EDITION' : 'EVENING EDITION'}',
                              style: TextStyle(fontSize: 9, letterSpacing: 2, color: combo.muted),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              combo.label(state.lang),
                              style: TextStyle(fontFamily: 'Georgia', fontSize: 18, color: combo.text),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        Icon(Icons.check, color: combo.accentColor, size: 22),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class StatsArchiveScreen extends StatelessWidget {
  final AppState state;
  const StatsArchiveScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final t = state.theme;
    final activeCount = state.tasks.length;
    final doneCount = state.archivedTasks.length;
    final totalTasks = activeCount + doneCount;
    final pct = totalTasks == 0 ? 0 : ((doneCount / totalTasks) * 100).round();

    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final pastEvents = <MapEntry<String, String>>[];
    int totalEventsCount = 0;
    state.calEvents.forEach((dateKey, list) {
      totalEventsCount += list.length;
      if (dateKey.compareTo(todayStr) < 0) {
        for (final ev in list) {
          pastEvents.add(MapEntry(dateKey, ev));
        }
      }
    });

    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        backgroundColor: t.bg,
        elevation: 0,
        iconTheme: IconThemeData(color: t.text),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(0.8), child: Container(height: 0.8, color: t.border)),
        title: Text('СТАТИСТИКА И АРХИВ', style: TextStyle(fontFamily: 'Georgia', fontSize: 17, letterSpacing: 1.4, color: t.text)),
      ),
      body: ListView(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.border, width: 0.8))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ОБЩАЯ ЭФФЕКТИВНОСТЬ', style: TextStyle(fontSize: 10, letterSpacing: 2, color: t.muted)),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('$pct%', style: TextStyle(fontFamily: 'Georgia', fontSize: 48, color: t.accentColor, height: 1)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Выполнено $doneCount из $totalTasks задач.\nВсего запланировано событий: $totalEventsCount.',
                        style: TextStyle(fontSize: 12, color: t.text, height: 1.4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: t.surface,
                    border: Border(left: BorderSide(color: t.accentColor, width: 2.5)),
                  ),
                  child: Text(
                    pct >= 60
                        ? 'Безупречный результат: твоя дисциплина задаёт высочайший стандарт.'
                        : 'Отличный темп: каждый закрытый пункт приближает тебя к большой цели.',
                    style: TextStyle(fontFamily: 'Georgia', fontStyle: FontStyle.italic, fontSize: 14, color: t.text),
                  ),
                ),
                const SizedBox(height: 16),
                Text('РАЗБИВКА ПО РАЗДЕЛАМ', style: TextStyle(fontSize: 10, letterSpacing: 2, color: t.muted)),
                const SizedBox(height: 8),
                ...state.taskSections.map((sec) {
                  final secDone = state.archivedTasks.where((e) => e.section == sec).length;
                  final secActive = state.tasks.where((e) => e.section == sec).length;
                  final secTotal = secDone + secActive;
                  final secPct = secTotal == 0 ? 0 : ((secDone / secTotal) * 100).round();
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(sec, style: TextStyle(fontSize: 13, color: t.text)),
                        Text('$secDone / $secTotal ($secPct%)', style: TextStyle(fontFamily: 'Georgia', fontSize: 13, color: t.accentColor)),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Text('АРХИВ ВЫПОЛНЕННЫХ ЗАДАЧ (${state.archivedTasks.length})', style: TextStyle(fontSize: 10, letterSpacing: 2, color: t.muted)),
          ),
          if (state.archivedTasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text('Выполненных задач пока нет', style: TextStyle(fontSize: 13, color: t.muted)),
            )
          else
            ...state.archivedTasks.map((task) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.border, width: 0.6))),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text('✓ ${task.title}', style: TextStyle(fontSize: 13, color: t.text))),
                      Text('${task.section} • ${task.completedAt ?? ''}', style: TextStyle(fontSize: 10, color: t.muted)),
                    ],
                  ),
                )),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
            child: Text('АРХИВ ПРОШЕДШИХ СОБЫТИЙ (${pastEvents.length})', style: TextStyle(fontSize: 10, letterSpacing: 2, color: t.muted)),
          ),
          if (pastEvents.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: Text('Прошедших событий пока нет', style: TextStyle(fontSize: 13, color: t.muted)),
            )
          else
            ...pastEvents.map((entry) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.border, width: 0.6))),
                  child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Expanded(child: Text('• ${entry.value}', style: TextStyle(fontSize: 13, color: t.text))),
Text(entry.key, style: TextStyle(fontSize: 11, color: t.muted)),
],
),
)),
],
),
);
}
}
