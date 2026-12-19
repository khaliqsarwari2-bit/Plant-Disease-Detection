import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_constants.dart';
import '../domain/activity_record.dart';
import 'activity_cubit.dart';

class ActivityHubPage extends StatelessWidget {
  final ActivityType type;
  const ActivityHubPage({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final image = type == ActivityType.planting
        ? AppConstants.plantingImage
        : AppConstants.harvestImage;
    return Scaffold(
      appBar: AppBar(title: Text('Manage ${type.label}')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _HubCard(
            image: image,
            title: 'Create ${type.label}',
            subtitle: 'Record a new ${type.label.toLowerCase()} activity.',
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => ActivityFormPage(type: type)))),
        _HubCard(
            image: type == ActivityType.planting
                ? AppConstants.plantingViewImage
                : image,
            title: 'View ${type.label}',
            subtitle: 'Take a look at all your previous records.',
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => ActivityRecordsPage(type: type)))),
      ]),
    );
  }
}

class _HubCard extends StatelessWidget {
  final String image, title, subtitle;
  final VoidCallback onTap;
  const _HubCard(
      {required this.image,
      required this.title,
      required this.subtitle,
      required this.onTap});
  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.only(bottom: 22),
        child: InkWell(
            onTap: onTap,
            child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(image,
                              height: 190,
                              width: double.infinity,
                              fit: BoxFit.cover)),
                      ListTile(
                          contentPadding:
                              const EdgeInsets.only(left: 8, top: 8),
                          title: Text(title,
                              style: const TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                  color: AppConstants.ink)),
                          subtitle: Text(subtitle),
                          trailing: const Icon(Icons.arrow_forward, size: 30)),
                    ]))),
      );
}

class ActivityFormPage extends StatefulWidget {
  final ActivityType type;
  const ActivityFormPage({super.key, required this.type});
  @override
  State<ActivityFormPage> createState() => _ActivityFormPageState();
}

class _ActivityFormPageState extends State<ActivityFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _crop = TextEditingController();
  final _field = TextEditingController();
  final _quantity = TextEditingController();
  final _notes = TextEditingController();
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _crop.dispose();
    _field.dispose();
    _quantity.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final record = ActivityRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: widget.type,
      crop: _crop.text.trim(),
      field: _field.text.trim(),
      quantity: _quantity.text.trim(),
      date: _date,
      notes: _notes.text.trim(),
    );
    await context.read<ActivityCubit>().add(record);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Activity saved on this device.')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('Create ${widget.type.label}')),
        body: Form(
            key: _formKey,
            child: ListView(padding: const EdgeInsets.all(20), children: [
              Text('New ${widget.type.label} record',
                  style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.ink)),
              const SizedBox(height: 20),
              TextFormField(
                  controller: _crop,
                  decoration: const InputDecoration(
                      labelText: 'Crop name', prefixIcon: Icon(Icons.grass)),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Enter crop name' : null),
              const SizedBox(height: 14),
              TextFormField(
                  controller: _field,
                  decoration: const InputDecoration(
                      labelText: 'Field / farm name',
                      prefixIcon: Icon(Icons.landscape)),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Enter field name'
                      : null),
              const SizedBox(height: 14),
              TextFormField(
                controller: _quantity,
                decoration: InputDecoration(
                    labelText: widget.type == ActivityType.planting
                        ? 'Area / quantity planted'
                        : 'Harvest quantity',
                    prefixIcon: const Icon(Icons.scale)),
              ),
              const SizedBox(height: 14),
              TextFormField(
                  controller: _notes,
                  maxLines: 3,
                  decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      prefixIcon: Icon(Icons.notes))),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100));
                    if (picked != null) setState(() => _date = picked);
                  },
                  icon: const Icon(Icons.calendar_month),
                  label: Text(DateFormat.yMMMd().format(_date))),
              const SizedBox(height: 22),
              FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save activity'),
                  style: FilledButton.styleFrom(
                      backgroundColor: AppConstants.brandGreen,
                      padding: const EdgeInsets.all(16))),
            ])),
      );
}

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
