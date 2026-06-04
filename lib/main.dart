import 'package:calender_sheduler/database/drift_database.dart';
import 'package:calender_sheduler/screen/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:calendar_Scheduler/database/drift_database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting();

  final database = LocalDatabase();

  GetIt.I.registerSingleten<LocalDatabase>(database);
  runApp(
      MaterialApp(
        home: HomeScreen(),
      ),
  );
}

