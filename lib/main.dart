import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

void main() {
  runApp(const CalendarSchedulerApp());
}

class CalendarSchedulerApp extends StatelessWidget {
  const CalendarSchedulerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '또미루니',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple, brightness: Brightness.light),
      ),
      home: const MainNavigationScreen(),
    );
  }
}

// [하단 탭 내비게이션 관리 클래스]
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  // 전체 앱에서 공유할 일정 데이터 리스트
  final List<Map<String, dynamic>> _deadlines = [
    {'title': '모바일 프로그래밍 시험', 'amount': 10, 'date': DateTime.now().add(const Duration(days: 5))},
    {'title': '컴퓨터 네트워크 과제', 'amount': 5, 'date': DateTime.now().add(const Duration(days: 1))},
  ];

  // 일정을 추가할 때 호출할 함수
  void _addDeadline(Map<String, dynamic> newDeadline) {
    setState(() {
      _deadlines.add(newDeadline);
    });
  }

  @override
  Widget build(BuildContext context) {
    // 탭별로 보여줄 화면 리스트 (데이터와 함수 전달)
    final List<Widget> screens = [
      TtoMiruniMainScreen(deadlines: _deadlines, onAdd: _addDeadline),
      TtoMiruniCalendarScreen(deadlines: _deadlines),
      const TtoMiruniFriendScreen(),
    ];

    return Scaffold(
      body: SafeArea(child: screens[_selectedIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: Colors.purple,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: '홈'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: '캘린더'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: '친구목록'),
        ],
      ),
    );
  }
}

// [압박도 및 이모티콘 5단계 계산 공통 함수]
Map<String, dynamic> calculatePressure(DateTime deadline, int totalAmount) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final targetDay = DateTime(deadline.year, deadline.month, deadline.day);

  int remainingDays = targetDay.difference(today).inDays;
  if (remainingDays < 0) remainingDays = 0;

  double todayAmount = remainingDays > 0 ? totalAmount / remainingDays : totalAmount.toDouble();
  double tomorrowAmount = remainingDays > 1 ? totalAmount / (remainingDays - 1) : totalAmount.toDouble();

  String emoji = "😊";
  Color cardColor = const Color(0xFFE8F5E9);
  String statusText = "평온함";

  if (remainingDays == 0) {
    emoji = "😱"; cardColor = const Color(0xFFFFEBEE); statusText = "멸망";
  } else if (todayAmount >= 5) {
    emoji = "😰"; cardColor = const Color(0xFFFFFDE7); statusText = "위기";
  } else if (todayAmount >= 3) {
    emoji = "😟"; cardColor = const Color(0xFFFFF3E0); statusText = "경고";
  } else if (todayAmount >= 1.5) {
    emoji = "😐"; cardColor = const Color(0xFFF3E5F5); statusText = "보통";
  }

  return {
    'days': remainingDays,
    'todayAmount': todayAmount.toStringAsFixed(1),
    'tomorrowAmount': tomorrowAmount.toStringAsFixed(1),
    'emoji': emoji,
    'color': cardColor,
    'status': statusText,
  };
}

// [1번 탭: 메인 홈 화면]
class TtoMiruniMainScreen extends StatelessWidget {
  final List<Map<String, dynamic>> deadlines;
  final Function(Map<String, dynamic>) onAdd;

  const TtoMiruniMainScreen({super.key, required this.deadlines, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('또미루니 ⏰', style: TextStyle(fontWeight: FontWeight.bold))),
      body: deadlines.isEmpty
          ? const Center(child: Text('등록된 마감일이 없습니다.\n+ 버튼을 눌러 추가하세요!'))
          : ListView.builder(
        itemCount: deadlines.length,
        itemBuilder: (context, index) {
          final item = deadlines[index];
          final calc = calculatePressure(item['date'], item['amount']);

          return Card(
            color: calc['color'],
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Text(calc['emoji'], style: const TextStyle(fontSize: 45)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${item['title']} (D-${calc['days']})',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('총 공부량: ${item['amount']}단원', style: const TextStyle(color: Colors.black54)),
                        const Divider(height: 12),
                        Text('▶ 오늘 할 일: 하루 ${calc['todayAmount']}단원',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                        Text('⚠️ 오늘 미루면 내일은? 하루 ${calc['tomorrowAmount']}단원!',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddAssignmentDialog(context),
        child: const Icon(Icons.add_task),
      ),
    );
  }

  void _showAddAssignmentDialog(BuildContext context) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 7));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('새 일정 등록'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(controller: titleController, decoration: const InputDecoration(labelText: '과목명 / 시험·과제명')),
              TextFormField(controller: amountController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: '총 공부량 (단원)')),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  final picked = await showDatePicker(context: context, initialDate: selectedDate, firstDate: DateTime.now(), lastDate: DateTime(2030));
                  if (picked != null) selectedDate = picked;
                },
                child: const Text('마감 날짜 선택'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty && amountController.text.isNotEmpty) {
                // 💡 int.parse 대신 int.tryParse를 사용하고, 숫자가 아니면 기본값 5로 대체합니다.
                final parsedAmount = int.tryParse(amountController.text) ?? 5;

                onAdd({
                  'title': titleController.text,
                  'amount': parsedAmount, // 💡 안전하게 변환된 숫자가 들어갑니다.
                  'date': selectedDate
                });
                Navigator.pop(context);
              }
            },
            // ..
            child: const Text('등록'),
          ),
        ],
      ),
    );
  }
}

// [2번 탭: 마감 캘린더 화면]
class TtoMiruniCalendarScreen extends StatefulWidget {
  final List<Map<String, dynamic>> deadlines;
  const TtoMiruniCalendarScreen({super.key, required this.deadlines});

  @override
  State<TtoMiruniCalendarScreen> createState() => _TtoMiruniCalendarScreenState();
}

class _TtoMiruniCalendarScreenState extends State<TtoMiruniCalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  List<dynamic> _getEventsForDay(DateTime day) {
    return widget.deadlines.where((d) => isSameDay(d['date'], day)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('마감 캘린더 📅')),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onFormatChanged: (format) => setState(() => _calendarFormat = format),
            eventLoader: _getEventsForDay,
            calendarStyle: const CalendarStyle(
              todayDecoration: BoxDecoration(color: Colors.purpleAccent, shape: BoxShape.circle),
              selectedDecoration: BoxDecoration(color: Colors.purple, shape: BoxShape.circle),
              markerDecoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle),
            ),
          ),
          const Divider(),
          Expanded(
            child: _selectedDay == null
                ? const Center(child: Text('날짜를 선택하면 해당 날짜의 마감이 표시됩니다.'))
                : ListView(
              children: _getEventsForDay(_selectedDay!).map((event) {
                final calc = calculatePressure(event['date'], event['amount']);
                return ListTile(
                  leading: Text(calc['emoji'], style: const TextStyle(fontSize: 24)),
                  title: Text(event['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('하루 필요 공부량: ${calc['todayAmount']}단원'),
                  trailing: Text('D-${calc['days']}', style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// [3번 탭: 친구들의 안색 화면]
class TtoMiruniFriendScreen extends StatelessWidget {
  const TtoMiruniFriendScreen({super.key});

  final List<Map<String, dynamic>> _friends = const [
    {'name': '신승민 (팀원)', 'status': '😰 위기', 'msg': '하루에 6단원 해야 됨 살려줘', 'color': Color(0xFFFFFDE7)},
    {'name': '홍길동', 'status': '😱 멸망', 'msg': '오늘 밤샘 확정 대리출석 구함', 'color': Color(0xFFFFEBEE)},
    {'name': '이몽룡', 'status': '😐 보통', 'msg': '나름 계획대로 순항 중', 'color': Color(0xFFF3E5F5)},
    {'name': '성춘향', 'status': '😊 평온', 'msg': '과제 미리 끝내서 주말에 놀러감~', 'color': Color(0xFFE8F5E9)},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('친구들의 안색 👥')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              '🔥 친구들의 실시간 망함 치수 (뒷공부 방지용)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.purple),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _friends.length,
              itemBuilder: (context, index) {
                final friend = _friends[index];
                return Card(
                  color: friend['color'],
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: ListTile(
                    leading: const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person)),
                    title: Text(friend['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(friend['msg'], style: const TextStyle(color: Colors.black54)),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.black.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
                      child: Text(
                        friend['status'],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

