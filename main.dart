import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const AnytimeApp());
}

class AnytimeApp extends StatefulWidget {
  const AnytimeApp({super.key});

  @override
  State<AnytimeApp> createState() => _AnytimeAppState();
}

class _AnytimeAppState extends State<AnytimeApp> {
  // Settings & Theme State
  bool isNoir = false;
  int accentIndex = 1; // 0: Champagne, 1: Bordeaux, 2: Chocolate
  String lang = 'ru';
  bool hapticEnabled = true;

  // Navigation
  int currentIndex = 2; // Center: Cover / Home

  // Moodboard items
  List<Map<String, dynamic>> moodItems = [
    {
      'id': 1,
      'type': 'quote',
      'text': '«Элегантность — это отказ от всего лишнего».',
      'serif': true,
      'x': 16.0,
      'y': 16.0,
      'w': 210.0,
      'h': 76.0,
    },
    {
      'id': 2,
      'type': 'quote',
      'text': 'PARISIAN CHIC • FOCUS & GRACE',
      'serif': false,
      'x': 90.0,
      'y': 130.0,
      'w': 220.0,
      'h': 54.0,
    },
  ];
  int? selectedMoodId;

  // Library items
  List<Map<String, String>> library = [
    {'subject': 'Химия', 'title': 'Органическая химия. Конспект', 'file': 'organic_notes.pdf'},
    {'subject': 'Биология', 'title': 'Клеточная структура и генетика', 'file': 'biology_guide.pdf'},
  ];

  // Grades by period: h1, h2, year
  String gradePeriod = 'h1';
  Map<String, List<Map<String, dynamic>>> subjects = {
    'h1': [
      {
        'name': 'Химия',
        'grades': [
          {'v': 5, 'w': 3},
          {'v': 4, 'w': 2},
          {'v': 5, 'w': 1},
        ]
      },
      {
        'name': 'Биология',
        'grades': [
          {'v': 5, 'w': 2},
          {'v': 5, 'w': 2},
        ]
      },
    ],
    'h2': [
      {
        'name': 'Химия',
        'grades': [
          {'v': 5, 'w': 2},
        ]
      },
    ],
    'year': [
      {
        'name': 'Химия',
        'grades': [
          {'v': 5, 'w': 3},
        ]
      },
    ],
  };

  // Tasks
  List<String> categories = ['Все', 'Повседневные', 'Химия', 'Подготовка'];
  String selectedCategory = 'Все';
  List<Map<String, dynamic>> tasks = [
    {
      'title': 'Решить вариант ЕГЭ по химии',
      'cat': 'Химия',
      'prio': 1,
      'date': 'Сегодня',
      'time': '18:00',
      'subtasks': [
        {'text': 'Часть 1', 'done': true},
        {'text': 'Задачи 33–34', 'done': false},
      ]
    },
    {
      'title': 'Обновить мудборд на неделю',
      'cat': 'Повседневные',
      'prio': 2,
      'date': 'Сегодня',
      'time': '20:00',
      'subtasks': <Map<String, dynamic>>[]
    },
  ];
  List<Map<String, dynamic>> archivedTasks = [];

  // Calendar
  DateTime focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  String selectedDayKey = _fmtDate(DateTime.now());
  Map<String, Color> dayColors = {};
  Map<String, List<String>> dayEvents = {};

  static String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void triggerHaptic([bool heavy = false]) {
    if (!hapticEnabled) return;
    if (heavy) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  Color get bgColor => isNoir ? const Color(0xFF120F0E) : const Color(0xFFF7F3EE);
  Color get surfaceColor => isNoir ? const Color(0xFF1B1715) : const Color(0xFFEFE9E1);
  Color get textColor => isNoir ? const Color(0xFFF7F3EE) : const Color(0xFF120F0E);
  Color get mutedColor => isNoir ? const Color(0xFF9E958E) : const Color(0xFF7A726B);
  Color get borderColor => textColor.withOpacity(0.22);

  Color get accentColor {
    if (accentIndex == 0) return const Color(0xFFC9A978); // Champagne
    if (accentIndex == 1) return const Color(0xFF721827); // Bordeaux
    return const Color(0xFF4A2E22); // Dark Chocolate
  }

  Color get accentFg => accentIndex == 0 ? const Color(0xFF120F0E) : const Color(0xFFF7F3EE);

  String tr(String ru, String en) => lang == 'ru' ? ru : en;

  @override
  Widget build(BuildContext context) {
    final titles = [
      tr('Библиотека', 'Library'),
      tr('Оценки', 'Grades'),
      tr('Обложка', 'Cover'),
      tr('Задачи', 'Tasks'),
      tr('Календарь', 'Calendar'),
    ];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "ANYTIME — Anya's Edition",
      theme: ThemeData(
        scaffoldBackgroundColor: bgColor,
        colorScheme: ColorScheme(
          brightness: isNoir ? Brightness.dark : Brightness.light,
          primary: accentColor,
          onPrimary: accentFg,
          secondary: accentColor,
          onSecondary: accentFg,
          error: Colors.red.shade800,
          onError: Colors.white,
          surface: bgColor,
          onSurface: textColor,
        ),
        dividerColor: borderColor,
      ),
      home: Builder(
        builder: (ctx) => Scaffold(
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(62),
            child: Container(
              decoration: BoxDecoration(
                color: bgColor,
                border: Border(bottom: BorderSide(color: borderColor, width: 0.9)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ANYTIME • EDITION',
                          style: TextStyle(
                            fontSize: 9.5,
                            letterSpacing: 2.2,
                            fontWeight: FontWeight.w600,
                            color: mutedColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          titles[currentIndex],
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 20,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(Icons.tune, color: textColor, size: 21),
                      onPressed: () {
                        triggerHaptic();
                        _openSettingsSheet(ctx);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          body: IndexedStack(
            index: currentIndex,
            children: [
              _buildLibraryTab(ctx),
              _buildGradesTab(ctx),
              _buildHomeTab(ctx),
              _buildTasksTab(ctx),
              _buildCalendarTab(ctx),
            ],
          ),
          bottomNavigationBar: Container(
            height: 62,
            decoration: BoxDecoration(
              color: bgColor,
              border: Border(top: BorderSide(color: borderColor, width: 0.9)),
            ),
            child: Row(
              children: [
                _navItem(0, Icons.menu_book_outlined),
                _navItem(1, Icons.school_outlined),
                _navItem(2, Icons.auto_awesome_outlined),
                _navItem(3, Icons.check_box_outlined),
                _navItem(4, Icons.calendar_today_outlined),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int idx, IconData icon) {
    final active = currentIndex == idx;
    return Expanded(
      child: InkWell(
        onTap: () {
          triggerHaptic();
          setState(() => currentIndex = idx);
        },
        child: Container(
          decoration: BoxDecoration(
            border: active
                ? Border(top: BorderSide(color: accentColor, width: 2))
                : null,
          ),
          child: Center(
            child: Icon(
              icon,
              size: idx == 2 ? 23 : 20,
              color: active ? accentColor : mutedColor,
            ),
          ),
        ),
      ),
    );
  }

  // ==================== 1. HOME / COVER ====================
  Widget _buildHomeTab(BuildContext ctx) {
    final letters = [
      tr(
        'Сегодня твой ритм задаёт спокойная уверенность. Сделай главное с лёгкостью и без суеты.',
        'Today your rhythm is set by calm confidence. Accomplish what matters with ease and grace.',
      ),
      tr(
        'Маленькие дисциплинированные шаги создают тот самый результат, которым ты будешь гордиться.',
        'Small disciplined steps build the exact result you will be proud of.',
      ),
    ];
    final letter = letters[DateTime.now().day % letters.length];
    final hotTasks = tasks.where((t) => (t['prio'] as int) <= 2).toList()
      ..sort((a, b) => (a['prio'] as int).compareTo(b['prio'] as int));
    final todayEvents = dayEvents[_fmtDate(DateTime.now())] ?? [];

    return ListView(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: borderColor, width: 0.9)),
          ),
          child: Column(
            children: [
              Text(
                _fmtDate(DateTime.now()),
                style: TextStyle(fontSize: 10, letterSpacing: 2.5, color: mutedColor),
              ),
              const SizedBox(height: 6),
              Text(
                'ANYTIME',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 38,
                  letterSpacing: 6,
                  color: textColor,
                ),
              ),
              Text(
                "Anya's Edition",
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontStyle: FontStyle.italic,
                  fontSize: 15,
                  color: accentColor,
                ),
              ),
            ],
          ),
        ),
        // Moodboard Canvas
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: borderColor, width: 0.9)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    tr('ПЕРСОНАЛЬНЫЙ МУДБОРД', 'PERSONAL MOODBOARD'),
                    style: TextStyle(fontSize: 10, letterSpacing: 2.0, color: mutedColor),
                  ),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: borderColor),
                      shape: const RoundedRectangleBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    ),
                    onPressed: () => _openSettingsSheet(ctx),
                    child: Text(
                      tr('СТУДИЯ', 'STUDIO'),
                      style: TextStyle(fontSize: 9.5, letterSpacing: 1.5, color: textColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                height: 250,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: surfaceColor,
                  border: Border.all(color: borderColor, width: 0.9),
                ),
                child: Stack(
                  children: moodItems.map((item) {
                    final isSel = item['id'] == selectedMoodId;
                    return Positioned(
                      left: item['x'],
                      top: item['y'],
                      child: GestureDetector(
                        onTap: () => setState(() => selectedMoodId = item['id']),
                        onPanUpdate: (d) {
                          setState(() {
                            item['x'] = (item['x'] + d.delta.dx).clamp(0.0, 220.0);
                            item['y'] = (item['y'] + d.delta.dy).clamp(0.0, 190.0);
                          });
                        },
                        child: Container(
                          width: item['w'],
                          height: item['h'],
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: bgColor,
                            border: Border.all(
                              color: isSel ? accentColor : borderColor,
                              width: isSel ? 1.4 : 0.9,
                            ),
                          ),
                          child: Text(
                            item['text'],
                            style: TextStyle(
                              fontFamily: item['serif'] ? 'Georgia' : null,
                              fontSize: 12.5,
                              color: textColor,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        // Letter of the Day
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: borderColor, width: 0.9)),
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surfaceColor,
              border: Border(left: BorderSide(color: accentColor, width: 2.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('ПИСЬМО ДНЯ', 'LETTER OF THE DAY'),
                  style: TextStyle(fontSize: 10, letterSpacing: 2.0, color: mutedColor),
                ),
                const SizedBox(height: 6),
                Text(
                  letter,
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontStyle: FontStyle.italic,
                    fontSize: 15,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ),
        // Hot tasks widget
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: borderColor, width: 0.9)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('ГОРЯЩИЕ ЗАДАЧИ (P1–P2)', 'PRIORITY TASKS (P1–P2)'),
                style: TextStyle(fontSize: 10, letterSpacing: 2.0, color: mutedColor),
              ),
              const SizedBox(height: 8),
              if (hotTasks.isEmpty)
                Text(tr('Нет срочных задач', 'No urgent tasks'), style: TextStyle(color: mutedColor, fontSize: 12)),
              ...hotTasks.take(3).map((t) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      'P${t['prio']}  •  ${t['title']}',
                      style: TextStyle(fontSize: 13.5, color: textColor),
                    ),
                  )),
            ],
          ),
        ),
        // Today events widget
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('СОБЫТИЯ СЕГОДНЯ', "TODAY'S EVENTS"),
                style: TextStyle(fontSize: 10, letterSpacing: 2.0, color: mutedColor),
              ),
              const SizedBox(height: 8),
              if (todayEvents.isEmpty)
                Text(tr('Событий нет', 'No events today'), style: TextStyle(color: mutedColor, fontSize: 12)),
              ...todayEvents.map((e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Text('•  $e', style: TextStyle(fontSize: 13.5, color: textColor)),
                  )),
            ],
          ),
        ),
      ],
    );
  }

  // ==================== 2. LIBRARY ====================
  Widget _buildLibraryTab(BuildContext ctx) {
    final subjCtrl = TextEditingController();
    final titleCtrl = TextEditingController();

    return ListView(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: borderColor, width: 0.9)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('ДОБАВИТЬ УЧЕБНЫЙ МАТЕРИАЛ', 'ADD STUDY MATERIAL'),
                style: TextStyle(fontSize: 10, letterSpacing: 2.0, color: mutedColor),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: subjCtrl,
                decoration: InputDecoration(
                  hintText: tr('Предмет (например, Химия)', 'Subject (e.g. Chemistry)'),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  hintText: tr('Название учебника / PDF', 'Textbook / PDF title'),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: accentFg,
                    shape: const RoundedRectangleBorder(),
                  ),
                  onPressed: () {
                    if (subjCtrl.text.trim().isEmpty || titleCtrl.text.trim().isEmpty) return;
                    triggerHaptic();
                    setState(() {
                      library.insert(0, {
                        'subject': subjCtrl.text.trim(),
                        'title': titleCtrl.text.trim(),
                        'file': '${titleCtrl.text.trim().toLowerCase().replaceAll(' ', '_')}.pdf',
                      });
                    });
                  },
                  child: Text(tr('ПРИКРЕПИТЬ И СОХРАНИТЬ', 'ATTACH & SAVE'), style: const TextStyle(letterSpacing: 1.5, fontSize: 11)),
                ),
              ),
            ],
          ),
        ),
        ...library.asMap().entries.map((entry) {
          final idx = entry.key;
          final item = entry.value;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: borderColor, width: 0.9)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['subject']!.toUpperCase(), style: TextStyle(fontSize: 10, letterSpacing: 1.8, color: mutedColor)),
                      const SizedBox(height: 3),
                      Text(item['title']!, style: TextStyle(fontFamily: 'Georgia', fontSize: 16, color: textColor)),
                      Text(item['file']!, style: TextStyle(fontSize: 11, color: accentColor)),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, size: 18, color: mutedColor),
                  onPressed: () {
                    triggerHaptic();
                    setState(() => library.removeAt(idx));
                  },
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ==================== 3. GRADES ====================
  Widget _buildGradesTab(BuildContext ctx) {
    final list = subjects[gradePeriod]!;
    double weightedSum = 0;
    int weightTotal = 0;
    int countAll = 0, count5 = 0, count4 = 0;

    for (final s in list) {
      for (final g in (s['grades'] as List)) {
        final v = g['v'] as int;
        final w = g['w'] as int;
        weightedSum += v * w;
        weightTotal += w;
        countAll++;
        if (v == 5) count5++;
        if (v == 4) count4++;
      }
    }
    final overallGpa = weightTotal == 0 ? '0.00' : (weightedSum / weightTotal).toStringAsFixed(2);

    return ListView(
      children: [
        // Period Tabs
        Row(
          children: [
            _periodBtn('h1', tr('1 ПОЛУГОДИЕ', '1ST SEM')),
            _periodBtn('h2', tr('2 ПОЛУГОДИЕ', '2ND SEM')),
            _periodBtn('year', tr('ГОД', 'YEAR')),
          ],
        ),
        // GPA Hero Card
        Container(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: borderColor, width: 0.9))),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(border: Border(right: BorderSide(color: borderColor, width: 0.9))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr('ОБЩИЙ СРЕДНИЙ БАЛЛ', 'OVERALL GPA'), style: TextStyle(fontSize: 9.5, letterSpacing: 1.8, color: mutedColor)),
                      const SizedBox(height: 6),
                      Text(overallGpa, style: TextStyle(fontFamily: 'Georgia', fontSize: 42, color: textColor)),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      _statLine(tr('Всего', 'Total'), '$countAll'),
                      _statLine(tr('Пятёрок (5)', 'Fives (5)'), '$count5'),
                      _statLine(tr('Четвёрок (4)', 'Fours (4)'), '$count4'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        // Add subject button
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: borderColor, width: 0.9))),
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: borderColor),
              shape: const RoundedRectangleBorder(),
            ),
            onPressed: () => _promptAddSubject(ctx),
            child: Text(tr('+ ДОБАВИТЬ ПРЕДМЕТ', '+ ADD SUBJECT'), style: TextStyle(fontSize: 11, letterSpacing: 1.5, color: textColor)),
          ),
        ),
        // Subject List
        ...list.map((s) {
          final grades = s['grades'] as List;
          double sSum = 0;
          int sW = 0;
          for (final g in grades) {
            sSum += (g['v'] as int) * (g['w'] as int);
            sW += (g['w'] as int);
          }
          final sAvg = sW == 0 ? '—' : (sSum / sW).toStringAsFixed(2);

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: borderColor, width: 0.9))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(s['name'], style: TextStyle(fontFamily: 'Georgia', fontSize: 17, color: textColor)),
                    Row(
                      children: [
                        Text(sAvg, style: TextStyle(fontFamily: 'Georgia', fontSize: 18, fontWeight: FontWeight.bold, color: accentColor)),
                        const SizedBox(width: 10),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: borderColor),
                            shape: const RoundedRectangleBorder(),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          ),
                          onPressed: () => _promptAddGrade(ctx, s),
                          child: Text('+ Оценка', style: TextStyle(fontSize: 11, color: textColor)),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: grades.asMap().entries.map((ge) {
                    return InkWell(
                      onTap: () {
                        triggerHaptic();
                        setState(() => grades.removeAt(ge.key));
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(border: Border.all(color: borderColor)),
                        child: Text(
                          '${ge.value['v']} ×${ge.value['w']}',
                          style: TextStyle(fontSize: 12, color: textColor),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _periodBtn(String key, String label) {
    final active = gradePeriod == key;
    return Expanded(
      child: InkWell(
        onTap: () {
          triggerHaptic();
          setState(() => gradePeriod = key);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? accentColor : bgColor,
            border: Border(
              right: BorderSide(color: borderColor, width: 0.9),
              bottom: BorderSide(color: borderColor, width: 0.9),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                letterSpacing: 1.4,
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
                color: active ? accentFg : mutedColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _statLine(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 11.5, color: mutedColor)),
          Text(val, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: textColor)),
        ],
      ),
    );
  }

  void _promptAddSubject(BuildContext ctx) {
    final ctrl = TextEditingController();
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        backgroundColor: bgColor,
        shape: const RoundedRectangleBorder(),
        title: Text(tr('Новый предмет', 'New Subject'), style: TextStyle(fontFamily: 'Georgia', color: textColor)),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                setState(() => subjects[gradePeriod]!.add({'name': ctrl.text.trim(), 'grades': <Map<String, int>>[]}));
              }
              Navigator.pop(ctx);
            },
            child: Text(tr('Добавить', 'Add'), style: TextStyle(color: accentColor)),
          ),
        ],
      ),
    );
  }

  void _promptAddGrade(BuildContext ctx, Map<String, dynamic> subj) {
    int val = 5;
    int weight = 1;
    showDialog(
      context: ctx,
      builder: (_) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          backgroundColor: bgColor,
          shape: const RoundedRectangleBorder(),
          title: Text(subj['name'], style: TextStyle(fontFamily: 'Georgia', color: textColor)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(tr('Оценка:', 'Grade:'), style: TextStyle(color: textColor)),
                  DropdownButton<int>(
                    value: val,
                    dropdownColor: bgColor,
                    items: [5, 4, 3, 2].map((e) => DropdownMenuItem(value: e, child: Text('$e'))).toList(),
                    onChanged: (v) => setDlgState(() => val = v!),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(tr('Коэффициент:', 'Weight:'), style: TextStyle(color: textColor)),
                  DropdownButton<int>(
                    value: weight,
                    dropdownColor: bgColor,
                    items: [1, 2, 3, 4, 5].map((e) => DropdownMenuItem(value: e, child: Text('×$e'))).toList(),
                    onChanged: (w) => setDlgState(() => weight = w!),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                triggerHaptic();
                setState(() => (subj['grades'] as List).add({'v': val, 'w': weight}));
                Navigator.pop(ctx);
              },
              child: Text(tr('Сохранить', 'Save'), style: TextStyle(color: accentColor)),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 4. TASKS ====================
  Widget _buildTasksTab(BuildContext ctx) {
    final filtered = tasks
        .where((t) => selectedCategory == 'Все' || t['cat'] == selectedCategory)
        .toList()
      ..sort((a, b) => (a['prio'] as int).compareTo(b['prio'] as int));

    return ListView(
      children: [
        // Category chips
        Container(
          height: 48,
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: borderColor, width: 0.9))),
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: categories.map((c) {
              final active = selectedCategory == c;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: InkWell(
                  onTap: () {
                    triggerHaptic();
                    setState(() => selectedCategory = c);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: active ? accentColor : Colors.transparent,
                      border: Border.all(color: active ? accentColor : borderColor),
                    ),
                    child: Text(
                      c.toUpperCase(),
                      style: TextStyle(fontSize: 10, letterSpacing: 1.2, color: active ? accentFg : textColor),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        // Add task button bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: borderColor, width: 0.9))),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: accentFg,
                    shape: const RoundedRectangleBorder(),
                  ),
                  onPressed: () => _promptAddTask(ctx),
                  child: Text(tr('+ НОВАЯ ЗАДАЧА', '+ NEW TASK'), style: const TextStyle(fontSize: 11, letterSpacing: 1.5)),
                ),
              ),
            ],
          ),
        ),
        // Task items
        ...filtered.map((t) {
          final prio = t['prio'] as int;
          final prioColor = prio == 1
              ? Colors.red.shade700
              : prio == 2
                  ? const Color(0xFFC9A978)
                  : prio == 3
                      ? Colors.blue.shade600
                      : mutedColor;
          final subs = t['subtasks'] as List;

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: borderColor, width: 0.9))),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () {
                    triggerHaptic(true);
                    setState(() {
                      tasks.remove(t);
                      t['doneAt'] = _fmtDate(DateTime.now());
                      archivedTasks.insert(0, t);
                    });
                  },
                  child: Container(
                    width: 19,
                    height: 19,
                    margin: const EdgeInsets.only(top: 2, right: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: prioColor, width: 1.6),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t['title'], style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500, color: textColor)),
                      const SizedBox(height: 3),
                      Text(
                        'P$prio • ${t['cat']} • ${t['date']} ${t['time']}',
                        style: TextStyle(fontSize: 10, letterSpacing: 1.2, color: mutedColor),
                      ),
                      ...subs.map((st) => InkWell(
                            onTap: () {
                              triggerHaptic();
                              setState(() => st['done'] = !st['done']);
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: Text(
                                '${st['done'] ? '☑' : '☐'}  ${st['text']}',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: mutedColor,
                                  decoration: st['done'] ? TextDecoration.lineThrough : null,
                                ),
                              ),
                            ),
                          )),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  void _promptAddTask(BuildContext ctx) {
    final titleCtrl = TextEditingController();
    final subCtrl = TextEditingController();
    String cat = categories.length > 1 ? categories[1] : 'Повседневные';
    int prio = 2;

    showDialog(
      context: ctx,
      builder: (_) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          backgroundColor: bgColor,
          shape: const RoundedRectangleBorder(),
          title: Text(tr('Новая задача', 'New Task'), style: TextStyle(fontFamily: 'Georgia', color: textColor)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(hintText: tr('Название задачи', 'Task title')),
              ),
              const SizedBox(height: 8),
              DropdownButton<int>(
                isExpanded: true,
                value: prio,
                dropdownColor: bgColor,
                items: [1, 2, 3, 4].map((p) => DropdownMenuItem(value: p, child: Text('Priority P$p'))).toList(),
                onChanged: (v) => setDlgState(() => prio = v!),
              ),
              DropdownButton<String>(
                isExpanded: true,
                value: cat,
                dropdownColor: bgColor,
                items: categories.where((c) => c != 'Все').map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setDlgState(() => cat = v!),
              ),
              TextField(
                controller: subCtrl,
                decoration: InputDecoration(hintText: tr('Подзадачи через запятую', 'Subtasks comma-separated')),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (titleCtrl.text.trim().isNotEmpty) {
                  triggerHaptic();
                  final subs = subCtrl.text
                      .split(',')
                      .map((e) => e.trim())
                      .where((e) => e.isNotEmpty)
                      .map((e) => {'text': e, 'done': false})
                      .toList();
                  setState(() {
                    tasks.add({
                      'title': titleCtrl.text.trim(),
                      'cat': cat,
                      'prio': prio,
                      'date': _fmtDate(DateTime.now()),
                      'time': '19:00',
                      'subtasks': subs,
                    });
                  });
                }
                Navigator.pop(ctx);
              },
              child: Text(tr('Добавить', 'Add'), style: TextStyle(color: accentColor)),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 5. CALENDAR ====================
  Widget _buildCalendarTab(BuildContext ctx) {
    final daysInMonth = DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final firstWeekday = (DateTime(focusedMonth.year, focusedMonth.month, 1).weekday + 6) % 7;
    final palette = [
      const Color(0xFF721827), // Bordeaux
      const Color(0xFFC9A978), // Champagne
      const Color(0xFF4A2E22), // Chocolate
      const Color(0xFF4B5335), // Olive
      const Color(0xFF1D2939), // Midnight Blue
    ];
    final events = dayEvents[selectedDayKey] ?? [];
    final eventCtrl = TextEditingController();

    return ListView(
      children: [
        // Month Switcher
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: borderColor, width: 0.9))),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back, size: 18, color: textColor),
                onPressed: () => setState(() => focusedMonth = DateTime(focusedMonth.year, focusedMonth.month - 1)),
              ),
              Text(
                '${focusedMonth.year} • ${focusedMonth.month.toString().padLeft(2, '0')}',
                style: TextStyle(fontFamily: 'Georgia', fontSize: 18, color: textColor),
              ),
              IconButton(
                icon: Icon(Icons.arrow_forward, size: 18, color: textColor),
                onPressed: () => setState(() => focusedMonth = DateTime(focusedMonth.year, focusedMonth.month + 1)),
              ),
            ],
          ),
        ),
        // Square Grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7),
          itemCount: firstWeekday + daysInMonth,
          itemBuilder: (_, idx) {
            if (idx < firstWeekday) {
              return Container(decoration: BoxDecoration(border: Border.all(color: borderColor, width: 0.4)));
            }
            final day = idx - firstWeekday + 1;
            final key = _fmtDate(DateTime(focusedMonth.year, focusedMonth.month, day));
            final fill = dayColors[key];
            final hasEv = (dayEvents[key] ?? []).isNotEmpty;
            final isSel = key == selectedDayKey;

            return InkWell(
              onTap: () {
                triggerHaptic();
                setState(() => selectedDayKey = key);
              },
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: fill ?? Colors.transparent,
                  border: Border.all(
                    color: isSel ? accentColor : borderColor,
                    width: isSel ? 1.8 : 0.4,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$day',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 12.5,
                        color: fill != null ? const Color(0xFFF7F3EE) : textColor,
                      ),
                    ),
                    if (hasEv)
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: fill != null ? const Color(0xFFF7F3EE) : accentColor,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        // Day Palette & Events
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(selectedDayKey, style: TextStyle(fontSize: 11, letterSpacing: 1.8, color: mutedColor)),
                  Row(
                    children: [
                      InkWell(
                        onTap: () => setState(() => dayColors.remove(selectedDayKey)),
                        child: Container(
                          width: 22,
                          height: 22,
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(border: Border.all(color: borderColor)),
                          child: Center(child: Text('×', style: TextStyle(color: textColor, fontSize: 12))),
                        ),
                      ),
                      ...palette.map((c) => InkWell(
                            onTap: () {
                              triggerHaptic();
                              setState(() => dayColors[selectedDayKey] = c);
                            },
                            child: Container(
                              width: 22,
                              height: 22,
                              margin: const EdgeInsets.only(left: 5),
                              color: c,
                            ),
                          )),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: eventCtrl,
                      decoration: InputDecoration(
                        hintText: tr('Записать встречу или дело...', 'Add event or meeting...'),
                        border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: accentFg,
                      shape: const RoundedRectangleBorder(),
                    ),
                    onPressed: () {
                      if (eventCtrl.text.trim().isEmpty) return;
                      triggerHaptic();
                      setState(() {
                        dayEvents.putIfAbsent(selectedDayKey, () => []).add(eventCtrl.text.trim());
                      });
                    },
                    child: const Text('+'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...events.map((e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Text('•  $e', style: TextStyle(fontSize: 13.5, color: textColor)),
                  )),
            ],
          ),
        ),
      ],
    );
  }

  // ==================== SETTINGS, STUDIO & ARCHIVE ====================
  void _openSettingsSheet(BuildContext ctx) {
    final total = tasks.length + archivedTasks.length;
    final pct = total == 0 ? 0 : ((archivedTasks.length / total) * 100).round();

    showModalBottomSheet(
      context: ctx,
      backgroundColor: bgColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(),
      builder: (_) => StatefulBuilder(
        builder: (context, setModal) => Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(tr('НАСТРОЙКИ И СТУДИЯ', 'SETTINGS & STUDIO'), style: TextStyle(fontFamily: 'Georgia', fontSize: 19, color: textColor)),
                const Divider(height: 24),
                Text(tr('6 ЛЮКСОВЫХ КОМБИНАЦИЙ', '6 LUXURY COMBINATIONS'), style: TextStyle(fontSize: 10, letterSpacing: 1.8, color: mutedColor)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() => isNoir = false);
                          setModal(() {});
                        },
                        child: const Text('Alabaster'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() => isNoir = true);
                          setModal(() {});
                        },
                        child: const Text('Noir'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() => accentIndex = 0);
                          setModal(() {});
                        },
                        child: Text(tr('Шампань', 'Champagne')),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() => accentIndex = 1);
                          setModal(() {});
                        },
                        child: Text(tr('Бордо', 'Bordeaux')),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() => accentIndex = 2);
                          setModal(() {});
                        },
                        child: Text(tr('Шоколад', 'Chocolate')),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() => lang = lang == 'ru' ? 'en' : 'ru');
                          setModal(() {});
                        },
                        child: Text('RU / EN (${lang.toUpperCase()})'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() => hapticEnabled = !hapticEnabled);
                          setModal(() {});
                        },
                        child: Text('Haptic: ${hapticEnabled ? "ON" : "OFF"}'),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Text(tr('ЕДИНЫЙ АРХИВ И СТАТИСТИКА', 'UNIFIED ARCHIVE & STATS'), style: TextStyle(fontSize: 10, letterSpacing: 1.8, color: mutedColor)),
                const SizedBox(height: 6),
                Text(
                  tr('Выполнено: $pct% (${archivedTasks.length} из $total)', 'Completed: $pct% (${archivedTasks.length} of $total)'),
                  style: TextStyle(fontFamily: 'Georgia', fontSize: 15, color: textColor),
                ),
                const Divider(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: accentColor, foregroundColor: accentFg, shape: const RoundedRectangleBorder()),
                    onPressed: () {
                      final backup = jsonEncode({'tasks': tasks.length, 'archived': archivedTasks.length});
                      Clipboard.setData(ClipboardData(text: backup));
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(content: Text(tr('Резервная копия скопирована в буфер обмена', 'Backup JSON copied to clipboard'))),
                      );
                    },
                    child: Text(tr('ЭКСПОРТ РЕЗЕРВНОЙ КОПИИ', 'EXPORT BACKUP JSON')),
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
