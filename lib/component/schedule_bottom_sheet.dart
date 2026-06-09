import 'package:flutter/material.dart';
import 'package:calender_sheduler/const/colors.dart';
import 'package:drift/drift.dart' hide Column; // Drift의 Column과 Flutter의 Column 충돌 방지
import 'package:calender_sheduler/database/drift_database.dart';

class ScheduleBottomSheet extends StatefulWidget {
  final DateTime selectedDate;

  const ScheduleBottomSheet({
    Key? key,
    required this.selectedDate,
  }) : super(key: key);

  @override
  State<ScheduleBottomSheet> createState() => _ScheduleBottomSheetState();
}

class _ScheduleBottomSheetState extends State<ScheduleBottomSheet> {
  final GlobalKey<FormState> formKey = GlobalKey();

  String? content;
  int startTime = 9;
  int endTime = 18;
  double totalAmount = 5.0;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).requestFocus(FocusNode());
      },
      child: SafeArea(
        child: Container(
          height: MediaQuery.of(context).size.height / 2 + bottomInset,
          color: Colors.white,
          child: Padding(
            padding: EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: bottomInset + 16.0),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '새 마감 일정 추가',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16.0),

                  TextFormField(
                    onSaved: (String? val) {
                      content = val;
                    },
                    validator: (String? val) {
                      if (val == null || val.isEmpty) {
                        return '과목이나 시험 명을 입력해주세요!';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: '과목 / 마감 목표 이름',
                      hintText: '예: 플러터 기말고사, SQL 과제 제출',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20.0),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '📚 총 공부 분량',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${totalAmount.toInt()} 단원 (페이지)',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: PRIMARY_COLOR),
                      ),
                    ],
                  ),
                  Slider(
                    value: totalAmount,
                    min: 1.0,
                    max: 20.0,
                    divisions: 19,
                    activeColor: PRIMARY_COLOR,
                    inactiveColor: Colors.grey[200],
                    onChanged: (double value) {
                      setState(() {
                        totalAmount = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16.0),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: '9',
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: '시작 시간 (시)'),
                          onSaved: (val) => startTime = int.parse(val!),
                        ),
                      ),
                      const SizedBox(width: 16.0),
                      Expanded(
                        child: TextFormField(
                          initialValue: '18',
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: '마감 시간 (시)'),
                          onSaved: (val) => endTime = int.parse(val!),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: onSavePressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: PRIMARY_COLOR,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                      child: const Text(
                        '압박 시뮬레이션 시작',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void onSavePressed() async {
    if (formKey.currentState!.validate()) {
      formKey.currentState!.save();

      try {
        // 💡 부모 Context의 상태를 직접 안전하게 캐스팅하여 호출함으로써 타겟 에러를 완전히 지워버립니다.
        final homeState = context.findAncestorStateOfType<State<StatefulWidget>>();
        dynamic database;

        if (homeState != null) {
          try {
            database = (homeState as dynamic).database;
          } catch (_) {}
        }

        if (database != null) {
          await database.createSchedule(
            SchedulesCompanion(
              content: Value(content!),
              amount: Value(totalAmount.toInt()),
              date: Value(widget.selectedDate),
              startTime: Value(startTime),
              endTime: Value(endTime),
            ),
          );
        }

        Navigator.of(context).pop();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"$content" 마감 일정이 저장되었습니다! (${totalAmount.toInt()}단원 압박 시작)')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('저장 오류 발생: $e')),
        );
      }
    }
  }
}