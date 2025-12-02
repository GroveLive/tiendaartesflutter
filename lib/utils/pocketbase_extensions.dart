// lib/utils/pocketbase_extensions.dart
import 'package:pocketbase/pocketbase.dart';

extension RecordModelExtensions on RecordModel {
  String getString(String field) => data[field]?.toString() ?? '';
  
  int getInt(String field) {
    final value = data[field];
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
  
  double getDouble(String field) {
    final value = data[field];
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
  
  DateTime? getDateTime(String field) {
    final value = data[field];
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
  
  bool getBool(String field) {
    final value = data[field];
    if (value is bool) return value;
    if (value is String) return value.toLowerCase() == 'true';
    return false;
  }
}