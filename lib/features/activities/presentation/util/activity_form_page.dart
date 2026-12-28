import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:farmer/features/activities/presentation/activity_cubit.dart';
import 'package:farmer/features/activities/domain/activity_record.dart';
import 'package:farmer/core/constants/app_constants.dart';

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
        const SnackBar(content: Text('Activity saved successfully.')));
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
