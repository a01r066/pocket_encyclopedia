import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Current time, overridable in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The reader's local calendar date as "yyyy-MM-dd".
String dateKey(DateTime local) =>
    '${local.year.toString().padLeft(4, '0')}-'
    '${local.month.toString().padLeft(2, '0')}-'
    '${local.day.toString().padLeft(2, '0')}';

/// Whole days since 1970-01-01 for the reader's local calendar date. Same
/// number for everyone on the same date, regardless of time zone offset.
int dayNumber(DateTime local) =>
    DateTime.utc(local.year, local.month, local.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;
