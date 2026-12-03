import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

/// Reads Firestore `Timestamp`s (and ISO strings / epoch millis from seed
/// files or tests) into `DateTime`; writes `Timestamp`.
class TimestampConverter implements JsonConverter<DateTime?, Object?> {
  const TimestampConverter();

  @override
  DateTime? fromJson(Object? json) => switch (json) {
        Timestamp t => t.toDate(),
        String s => DateTime.tryParse(s),
        int ms => DateTime.fromMillisecondsSinceEpoch(ms),
        _ => null,
      };

  @override
  Object? toJson(DateTime? date) =>
      date == null ? null : Timestamp.fromDate(date);
}

/// Merges a document's id into its data so models can be built with
/// `fromJson`.
Map<String, dynamic> withId(DocumentSnapshot<Map<String, dynamic>> doc) =>
    {...?doc.data(), 'id': doc.id};
