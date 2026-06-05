import 'package:hive/hive.dart';

@HiveType(typeId: 1)
class MedicationLog extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String medId;

  @HiveField(2)
  final String medName;

  @HiveField(3)
  final String dosage;

  @HiveField(4)
  final DateTime scheduledTime;

  @HiveField(5)
  final DateTime? actionTime;

  @HiveField(6)
  final String status; // 'pending' | 'taken' | 'skipped' | 'snoozed' | 'missed'

  @HiveField(7)
  final int snoozeCount;

  @HiveField(8)
  final String patientId;

  @HiveField(9)
  final String? skipReason;

  @HiveField(10)
  final int? snoozeMinutes;

  MedicationLog({
    required this.id,
    required this.medId,
    required this.medName,
    required this.dosage,
    required this.scheduledTime,
    this.actionTime,
    required this.status,
    required this.snoozeCount,
    required this.patientId,
    this.skipReason,
    this.snoozeMinutes,
  });

  MedicationLog copyWith({
    String? id,
    String? medId,
    String? medName,
    String? dosage,
    DateTime? scheduledTime,
    DateTime? actionTime,
    String? status,
    int? snoozeCount,
    String? patientId,
    String? skipReason,
    int? snoozeMinutes,
  }) {
    return MedicationLog(
      id: id ?? this.id,
      medId: medId ?? this.medId,
      medName: medName ?? this.medName,
      dosage: dosage ?? this.dosage,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      actionTime: actionTime ?? this.actionTime,
      status: status ?? this.status,
      snoozeCount: snoozeCount ?? this.snoozeCount,
      patientId: patientId ?? this.patientId,
      skipReason: skipReason ?? this.skipReason,
      snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
    );
  }
}

class MedicationLogAdapter extends TypeAdapter<MedicationLog> {
  @override
  final int typeId = 1;

  @override
  MedicationLog read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MedicationLog(
      id: fields[0] as String,
      medId: fields[1] as String,
      medName: fields[2] as String,
      dosage: fields[3] as String,
      scheduledTime: fields[4] as DateTime,
      actionTime: fields[5] as DateTime?,
      status: fields[6] as String,
      snoozeCount: fields[7] as int,
      patientId: fields[8] as String,
      skipReason: fields[9] as String?,
      snoozeMinutes: fields[10] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, MedicationLog obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.medId)
      ..writeByte(2)
      ..write(obj.medName)
      ..writeByte(3)
      ..write(obj.dosage)
      ..writeByte(4)
      ..write(obj.scheduledTime)
      ..writeByte(5)
      ..write(obj.actionTime)
      ..writeByte(6)
      ..write(obj.status)
      ..writeByte(7)
      ..write(obj.snoozeCount)
      ..writeByte(8)
      ..write(obj.patientId)
      ..writeByte(9)
      ..write(obj.skipReason)
      ..writeByte(10)
      ..write(obj.snoozeMinutes);
  }
}
