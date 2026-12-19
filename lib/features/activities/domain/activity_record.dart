import 'package:equatable/equatable.dart';

enum ActivityType { planting, harvesting }

extension ActivityTypeLabel on ActivityType {
  String get label => this == ActivityType.planting ? 'Planting' : 'Harvesting';
  String get storageKey =>
      this == ActivityType.planting ? 'planting' : 'harvesting';
}

class ActivityRecord extends Equatable {
  final String id;
  final ActivityType type;
  final String crop;
  final String field;
  final String quantity;
  final DateTime date;
  final String notes;

  const ActivityRecord(
      {required this.id,
      required this.type,
      required this.crop,
      required this.field,
      required this.quantity,
      required this.date,
      this.notes = ''});

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'crop': crop,
        'field': field,
        'quantity': quantity,
        'date': date.toIso8601String(),
        'notes': notes,
      };

  factory ActivityRecord.fromJson(Map<String, dynamic> json) => ActivityRecord(
        id: json['id'] as String,
        type: ActivityType.values.firstWhere((e) => e.name == json['type']),
        crop: json['crop'] as String,
        field: json['field'] as String,
        quantity: json['quantity'] as String? ?? '',
        date: DateTime.parse(json['date'] as String),
        notes: json['notes'] as String? ?? '',
      );

  @override
  List<Object?> get props => [id, type, crop, field, quantity, date, notes];
}
