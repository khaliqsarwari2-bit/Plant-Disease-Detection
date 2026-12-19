import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/activity_repository.dart';
import '../domain/activity_record.dart';

class ActivityState {
  final List<ActivityRecord> records;
  final bool loading;
  final String? error;
  const ActivityState(
      {this.records = const [], this.loading = false, this.error});
  List<ActivityRecord> recordsOf(ActivityType type) =>
      records.where((e) => e.type == type).toList();
}

class ActivityCubit extends Cubit<ActivityState> {
  final ActivityRepository repository;
  ActivityCubit(this.repository) : super(const ActivityState());

  Future<void> load() async {
    emit(ActivityState(records: state.records, loading: true));
    try {
      emit(ActivityState(records: await repository.getAll()));
    } catch (e) {
      emit(ActivityState(records: state.records, error: e.toString()));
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
}
