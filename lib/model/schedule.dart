import 'package:drift/drift.dart';

class Schedules extends Table {
  // 1. 식별 가능한 고유 ID
  IntColumn get id => integer().autoIncrement()();

  // 2. 과목 및 마감 일정 내용
  TextColumn get content => text()();

  // 3. 💡 기획서 반영: 총 공부량 / 해야 할 분량 (단원 수)
  IntColumn get amount => integer()();

  // 4. 마감 날짜
  DateTimeColumn get date => dateTime()();

  // 5. 시작 시간 및 종료 시간
  IntColumn get startTime => integer()();
  IntColumn get endTime => integer()();
}