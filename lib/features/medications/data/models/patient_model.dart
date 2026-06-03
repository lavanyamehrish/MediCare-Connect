import 'package:hive/hive.dart';

@HiveType(typeId: 2)
class PatientProfile extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String relationship;

  @HiveField(3)
  final String? avatarUrl;

  @HiveField(4)
  final double adherenceRate;

  PatientProfile({
    required this.id,
    required this.name,
    required this.relationship,
    this.avatarUrl,
    required this.adherenceRate,
  });

  PatientProfile copyWith({
    String? id,
    String? name,
    String? relationship,
    String? avatarUrl,
    double? adherenceRate,
  }) {
    return PatientProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      relationship: relationship ?? this.relationship,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      adherenceRate: adherenceRate ?? this.adherenceRate,
    );
  }
}

class PatientProfileAdapter extends TypeAdapter<PatientProfile> {
  @override
  final int typeId = 2;

  @override
  PatientProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PatientProfile(
      id: fields[0] as String,
      name: fields[1] as String,
      relationship: fields[2] as String,
      avatarUrl: fields[3] as String?,
      adherenceRate: fields[4] as double,
    );
  }

  @override
  void write(BinaryWriter writer, PatientProfile obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.relationship)
      ..writeByte(3)
      ..write(obj.avatarUrl)
      ..writeByte(4)
      ..write(obj.adherenceRate);
  }
}
