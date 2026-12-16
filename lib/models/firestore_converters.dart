import 'package:cloud_firestore/cloud_firestore.dart';

/// Chuyển giá trị Firestore (Timestamp/DateTime/null) sang DateTime.
DateTime? toDateTime(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return null;
}

/// Chuyển DateTime sang Timestamp để lưu Firestore.
Timestamp? toTimestamp(DateTime? value) =>
    value == null ? null : Timestamp.fromDate(value);

/// Số Firestore có thể là int hoặc double; tiền VND luôn dùng int.
int toInt(dynamic value, [int fallback = 0]) =>
    value is num ? value.toInt() : fallback;
