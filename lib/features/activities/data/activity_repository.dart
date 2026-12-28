import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/activity_record.dart';

abstract interface class ActivityRepository {
  Future<List<ActivityRecord>> getAll();
  Future<void> save(ActivityRecord record);
  Future<void> delete(String id);
}

/// Local repository — used when Supabase is not configured.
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
          .map((e) => ActivityRecord.fromJson(
              Map<String, dynamic>.from(e as Map)))
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> save(ActivityRecord record) async {
    final records = await getAll();
    final updated = [
      record,
      ...records.where((e) => e.id != record.id),
    ];

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(updated.map((e) => e.toJson()).toList()),
    );
  }

  @override
  Future<void> delete(String id) async {
    final records = await getAll();
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _key,
      jsonEncode(
        records.where((e) => e.id != id).map((e) => e.toJson()).toList(),
      ),
    );
  }
}

/// Supabase repository — stores activities in PostgreSQL.
class SupabaseActivityRepository implements ActivityRepository {
  final SupabaseClient _client;

  SupabaseActivityRepository(this._client);

  @override
  Future<List<ActivityRecord>> getAll() async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated.');
    }

    final response = await _client
        .from('activities')
        .select()
        .eq('owner_id', user.id)
        .order('activity_date', ascending: false);

    return response.map((json) {
      return ActivityRecord(
        id: json['id'] as String,
        type: ActivityType.values.firstWhere(
          (e) => e.name == json['type'],
        ),
        crop: json['crop'] as String,
        field: json['field'] as String,
        quantity: json['quantity'] as String? ?? '',
        date: DateTime.parse(json['activity_date'] as String),
        notes: json['notes'] as String? ?? '',
      );
    }).toList();
  }

  @override
  Future<void> save(ActivityRecord record) async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated.');
    }

    // PostgreSQL generates the UUID automatically.
    await _client.from('activities').insert({
      'owner_id': user.id,
      'type': record.type.name,
      'crop': record.crop,
      'field': record.field,
      'quantity': record.quantity,
      'activity_date': record.date.toUtc().toIso8601String(),
      'notes': record.notes,
    });
  }

  @override
  Future<void> delete(String id) async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated.');
    }

    await _client
        .from('activities')
        .delete()
        .eq('id', id)
        .eq('owner_id', user.id);
  }
}
