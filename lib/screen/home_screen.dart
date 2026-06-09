import 'package:flutter/material.dart';
import 'package:calender_sheduler/component/today_banner.dart';
import 'package:calender_sheduler/component/schedule_bottom_sheet.dart';
import 'package:calender_sheduler/const/colors.dart';
import 'package:calender_sheduler/database/drift_database.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime selectedDate = DateTime.utc(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );

  // 실제 Drift 데이터베이스 인스턴스 정식 선언
  late final LocalDatabase database;

  @override
  void initState() {
    super.initState();
    database = LocalDatabase(); // 데이터베이스 초기화
  }

  // 특정 날짜의 압박도 단계를 계산해주는 함수 (0~4단계)
  int getPressureLevel(DateTime date, int totalAmount) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDay = DateTime(date.year, date.month, date.day);

    int remainingDays = targetDay.difference(today).inDays;
    if (remainingDays < 0) return 0; // 지난 날짜는 평온 상태로 처리

    // 하루당 평균 공부 분량 계산
    double todayAmount = remainingDays > 0 ? totalAmount / remainingDays : totalAmount.toDouble();

    if (remainingDays == 0) return 4; // 멸망 (당일 마감)
    if (todayAmount >= 5) return 3;   // 위기
    if (todayAmount >= 3) return 2;   // 경고
    if (todayAmount >= 1.5) return 1; // 보통
    return 0;                         // 평온
  }

  // 히트맵 단계별 파스텔톤 색상 매칭
  Color getHeatmapColor(int level) {
    switch (level) {
      case 4: return const Color(0xFFFFCDD2); // 멸망 (진한 연빨강)
      case 3: return const Color(0xFFFFECB3); // 위기 (연노랑)
      case 2: return const Color(0xFFFFFFE0); // 경고 (밝은 노랑)
      case 1: return const Color(0xFFE1BEE7); // 보통 (연보라)
      case 0:
      default:
        return const Color(0xFFE8F5E9); // 평온 (연초록)
    }
  }

  // 일정 카드 내부의 D-Day 및 수치 계산 함수
  Map<String, dynamic> calculatePressure(DateTime deadline, int totalAmount) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDay = DateTime(deadline.year, deadline.month, deadline.day);

    int remainingDays = targetDay.difference(today).inDays;
    if (remainingDays < 0) remainingDays = 0;

    double todayAmount = remainingDays > 0 ? totalAmount / remainingDays : totalAmount.toDouble();
    double tomorrowAmount = remainingDays > 1 ? totalAmount / (remainingDays - 1) : totalAmount.toDouble();

    int level = getPressureLevel(deadline, totalAmount);
    Color cardColor = getHeatmapColor(level);

    return {
      'days': remainingDays,
      'todayAmount': todayAmount.toStringAsFixed(1),
      'tomorrowAmount': tomorrowAmount.toStringAsFixed(1),
      'color': cardColor,
      'level': level,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: PRIMARY_COLOR,
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isDismissible: true,
            builder: (_) => ScheduleBottomSheet(
              selectedDate: selectedDate,
            ),
            isScrollControlled: true,
          );
        },
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        // 💡 StreamBuilder가 최상단에서 DB의 실시간 상태를 감시하여 배너와 리스트를 동시에 업데이트합니다.
        child: StreamBuilder<List<dynamic>>(
          stream: database.watchSchedules(selectedDate),
          builder: (context, snapshot) {
            final scheduleList = snapshot.data ?? [];
            final scheduleCount = scheduleList.length; // 그날 마감되는 총 일정 개수

            return Column(
              children: [
                // 1. 커스텀 히트맵 캘린더 영역
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        "${selectedDate.year}년 ${selectedDate.month}월",
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          crossAxisSpacing: 6,
                          mainAxisSpacing: 6,
                        ),
                        itemCount: 28, // 시뮬레이션을 위한 이번 달 28일 격자 고정 표기
                        itemBuilder: (context, index) {
                          final day = index + 1;
                          final targetDate = DateTime.utc(selectedDate.year, selectedDate.month, day);

                          // 해당 일자에 매칭되는 일정들의 분량을 합산해 잔디 색상 레벨 결정
                          final targetSchedules = scheduleList.where((s) => s.date.day == day).toList();
                          int totalAmt = targetSchedules.isNotEmpty ? targetSchedules.first.amount : 0;
                          final int level = getPressureLevel(targetDate, totalAmt == 0 ? 0 : totalAmt);

                          final bool isSelected = selectedDate.day == day;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedDate = targetDate;
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: getHeatmapColor(level),
                                borderRadius: BorderRadius.circular(6),
                                border: isSelected
                                    ? Border.all(color: PRIMARY_COLOR, width: 2.5) // 선택된 날짜 테두리 강조
                                    : null,
                              ),
                              child: Center(
                                child: Text(
                                  '$day',
                                  style: TextStyle(
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8.0),

                // 2. 알림 배너 영역 (count 실시간 연동 완료)
                TodayBanner(
                  selectedDate: selectedDate,
                  count: scheduleCount,
                ),
                const SizedBox(height: 8.0),

                // 3. 하단 마감 일정 리스트 뷰 영역 (밀어서 삭제 기능 포함)
                Expanded(
                  child: scheduleList.isEmpty
                      ? const Center(
                    child: Text(
                      '이날은 잡힌 마감 일정이 없습니다.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                      : ListView.builder(
                    itemCount: scheduleCount,
                    itemBuilder: (context, index) {
                      final schedule = scheduleList[index];
                      final calc = calculatePressure(selectedDate, schedule.amount);

                      // 💡 각 일정을 밀어서 삭제할 수 있도록 Dismissible로 감싸줍니다.
                      return Dismissible(
                        key: ObjectKey(schedule.id),
                        direction: DismissDirection.endToStart, // 오른쪽에서 왼쪽으로 밀어서 삭제
                        background: Container(
                          margin: const EdgeInsets.only(bottom: 8.0, left: 8.0, right: 8.0),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.only(right: 20.0),
                          alignment: Alignment.centerRight,
                          child: const Icon(
                            Icons.delete_forever,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        onDismissed: (direction) async {
                          // 💡 데이터베이스에서 실제로 데이터 삭제 실행
                          await database.removeSchedule(schedule.id);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('"${schedule.content}" 일정이 완전히 삭제되었습니다.'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8.0, left: 8.0, right: 8.0),
                          child: Card(
                            color: calc['color'],
                            elevation: 2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Row(
                                children: [
                                  // 💡 기획서 캐릭터 연동 포인트: 압박도가 높을 때만 폭탄 아이콘 노출!
                                  calc['level'] >= 3
                                      ? ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.asset(
                                      'assets/bomb_emoji.png',
                                      width: 45,
                                      height: 45,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) =>
                                      const Text("😱", style: TextStyle(fontSize: 35)),
                                    ),
                                  )
                                      : const Text("😐", style: TextStyle(fontSize: 40)),

                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${schedule.content} (D-${calc['days']})',
                                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '▶ 오늘 할 일: 하루 ${calc['todayAmount']}단원',
                                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.blueAccent),
                                        ),
                                        Text(
                                          '⚠️ 오늘 미루면 내일은? 하루 ${calc['tomorrowAmount']}단원!',
                                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.redAccent),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${schedule.startTime}시~${schedule.endTime}시',
                                    style: TextStyle(color: PRIMARY_COLOR, fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}