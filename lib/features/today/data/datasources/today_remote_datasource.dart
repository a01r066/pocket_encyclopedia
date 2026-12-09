import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/firestore/localized_json.dart';
import '../models/daily_schedule_model.dart';

class TodayRemoteDataSource {
  TodayRemoteDataSource(this._db, {this.language = 'en'});

  final FirebaseFirestore _db;

  /// Content language: `i18n.<language>.hook` replaces the English hook.
  final String language;

  static const dailyPath = 'daily';

  /// The editor's schedule for [dateKey], or null when nothing is planned.
  Future<DailyScheduleModel?> getSchedule(String dateKey) async {
    final doc = await _db.collection(dailyPath).doc(dateKey).get();
    final data = doc.data();
    return data == null
        ? null
        : DailyScheduleModel.fromJson(localizedJson(data, language));
  }
}
