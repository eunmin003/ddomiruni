import 'dart:io';
import 'package:drift/drift.dart';
// 💡 lazyDatabase와 NativeDatabase를 쓰기 위해 반드시 필요한 임포트입니다!
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:calender_sheduler/model/schedule.dart';

part 'drift_database.g.dart';

@DriftDatabase(tables: [Schedules])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // 1. 특정 날짜의 일정을 실시간으로 계속 감시하며 불러오는 함수
  Stream<List<Schedule>> watchSchedules(DateTime date) {
    return (select(schedules)..where((tbl) => tbl.date.equals(date))).watch();
  }

  // 2. 새로운 마감 일정을 디바이스에 영구 저장하는 함수
  Future<int> createSchedule(SchedulesCompanion data) =>
      into(schedules).insert(data);

  // 3. 밀어서 삭제했을 때 내부 파일에서도 완전히 지워버리는 함수
  Future<int> removeSchedule(int id) =>
      (delete(schedules)..where((tbl) => tbl.id.equals(id))).go();
}

// 💡 lazyDatabase 에러를 해결한 영구 저장소 연결 로직
QueryExecutor _openConnection() {
  return lazyDatabase(() async {
    // 폰 안의 안전한 '문서(Documents)' 폴더 경로를 가져옵니다.
    final dbFolder = await getApplicationDocumentsDirectory();
    // 해당 폴더 안에 'db.sqlite'라는 이름으로 파일을 생성합니다.
    final file = File(p.join(dbFolder.path, 'db.sqlite'));
    return NativeDatabase(file);
  });
}