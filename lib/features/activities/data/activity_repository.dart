import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/activity_record.dart';

abstract interface class ActivityRepository {
  Future<List<ActivityRecord>> getAll();
  Future<void> save(ActivityRecord record);
  Future<void> delete(String id);
}

class LocalActivityRepository implements ActivityRepository {
  static const _key = 'farmassist_activity_records_v1';
  @override
  Future<List<ActivityRecord>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) =>
              ActivityRecord.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> save(ActivityRecord record) async {
    final records = await getAll();
    final updated = [record, ...records.where((e) => e.id != record.id)];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(updated.map((e) => e.toJson()).toList()));
  }

  @override
  Future<void> delete(String id) async {
    final records = await getAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key,
        jsonEncode(
            records.where((e) => e.id != id).map((e) => e.toJson()).toList()));
  }
}
