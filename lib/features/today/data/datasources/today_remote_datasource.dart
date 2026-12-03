import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/daily_schedule_model.dart';

class TodayRemoteDataSource {
  TodayRemoteDataSource(this._db);

  final FirebaseFirestore _db;

  static const dailyPath = 'daily';

  /// The editor's schedule for [dateKey], or null when nothing is planned.
  Future<DailyScheduleModel?> getSchedule(String dateKey) async {
    final doc = await _db.collection(dailyPath).doc(dateKey).get();
    final data = doc.data();
    return data == null ? null : DailyScheduleModel.fromJson(data);
  }
}
