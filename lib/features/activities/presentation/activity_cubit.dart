import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/activity_repository.dart';
import '../domain/activity_record.dart';

class ActivityState {
  final List<ActivityRecord> records;
  final bool loading;
  final String? error;

  const ActivityState({
    this.records = const [],
    this.loading = false,
    this.error,
  });

  List<ActivityRecord> recordsOf(ActivityType type) =>
      records.where((e) => e.type == type).toList();
}

class ActivityCubit extends Cubit<ActivityState> {
  final ActivityRepository repository;
  final SupabaseClient client;

  StreamSubscription<AuthState>? _authSubscription;
  String? _activeUserId;
  int _loadVersion = 0;

  ActivityCubit(this.repository, this.client)
      : super(const ActivityState()) {
    final user = client.auth.currentUser;

    if (user != null) {
      _activeUserId = user.id;
      load();
    }

    _authSubscription = client.auth.onAuthStateChange.listen((event) {
      final user = event.session?.user;

      if (user == null) {
        _activeUserId = null;
        _loadVersion++;
        emit(const ActivityState());
        return;
      }

      if (_activeUserId != user.id) {
        _activeUserId = user.id;
        _loadVersion++;
        emit(const ActivityState(loading: true));
        load();
      }
    });
  }

  Future<void> load() async {
    final userId = client.auth.currentUser?.id;

    if (userId == null) {
      emit(const ActivityState());
      return;
    }

    final version = ++_loadVersion;

    emit(ActivityState(
      records: state.records,
      loading: true,
    ));

    try {
      final records = await repository.getAll();

      if (isClosed ||
          version != _loadVersion ||
          client.auth.currentUser?.id != userId) {
        return;
      }

      emit(ActivityState(records: records));
    } catch (e) {
      if (isClosed ||
          version != _loadVersion ||
          client.auth.currentUser?.id != userId) {
        return;
      }

      emit(ActivityState(error: e.toString()));
    }
  }

  Future<void> add(ActivityRecord record) async {
    await repository.save(record);
    await load();
  }

  Future<void> remove(String id) async {
    await repository.delete(id);
    await load();
  }

  @override
  Future<void> close() async {
    await _authSubscription?.cancel();
    return super.close();
  }
}
