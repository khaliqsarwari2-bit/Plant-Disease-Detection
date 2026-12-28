import 'package:farmer/features/activities/domain/activity_record.dart';
import 'package:farmer/features/activities/presentation/activity_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class ActivityRecordsPage extends StatelessWidget {
  final ActivityType type;
  const ActivityRecordsPage({super.key, required this.type});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('${type.label} Records')),
        body: BlocBuilder<ActivityCubit, ActivityState>(
            builder: (context, state) {
          final records = state.recordsOf(type);
          if (state.loading && records.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (records.isEmpty) {
            return const Center(
                child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No records yet. Create your first activity.',
                        textAlign: TextAlign.center)));
          }
          return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: records.length,
              itemBuilder: (context, index) {
                final record = records[index];
                return Card(
                    child: ListTile(
                  leading: const CircleAvatar(
                      backgroundColor: Color(0xFFE3F7EA),
                      child: Icon(Icons.eco, color: Colors.green)),
                  title: Text(record.crop,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      '${record.field} • ${DateFormat.yMMMd().format(record.date)}${record.quantity.isEmpty ? '' : ' • ${record.quantity}'}'),
                  trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => _confirmDelete(context, record.id)),
                  onTap: () => showModalBottomSheet(
                      context: context,
                      showDragHandle: true,
                      builder: (_) => Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(record.crop,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall),
                                Text('Field: ${record.field}'),
                                Text(
                                    'Date: ${DateFormat.yMMMd().format(record.date)}'),
                                Text(
                                    'Quantity: ${record.quantity.isEmpty ? 'Not specified' : record.quantity}'),
                                if (record.notes.isNotEmpty)
                                  Text('Notes: ${record.notes}'),
                                const SizedBox(height: 20)
                              ]))),
                ));
              });
        }),
      );

  void _confirmDelete(BuildContext context, String id) {
    showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
              title: const Text('Delete activity?'),
              content:
                  const Text('This record will be removed from this device.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Cancel')),
                TextButton(
                    onPressed: () {
                      context.read<ActivityCubit>().remove(id);
                      Navigator.pop(dialogContext);
                    },
                    child: const Text('Delete',
                        style: TextStyle(color: Colors.red)))
              ],
            ));
  }
}
