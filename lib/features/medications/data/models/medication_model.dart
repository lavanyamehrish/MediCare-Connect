import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class Medication extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String? dosage; // Optional

  @HiveField(3)
  final String frequency;

  @HiveField(4)
  final List<String> times; // e.g. ["08:00 AM", "01:00 PM"]

  @HiveField(5)
  final int stock; // currentStock

  @HiveField(6)
  final int dailyUsage;

  @HiveField(7)
  final int purchaseQty; // purchaseBatchQuantity

  @HiveField(8)
  final String patientId;

  @HiveField(9)
  final String? instructions; // Optional

  @HiveField(10)
  final String? brandName; // Optional

  @HiveField(11)
  final DateTime startDate; // Required

  @HiveField(12)
  final bool isOngoing; // Required

  @HiveField(13)
  final DateTime? endDate; // Optional

  @HiveField(14)
  final List<int> notificationIds; // Optional, defaults to []

  Medication({
    required this.id,
    required this.name,
    this.dosage,
    required this.frequency,
    required this.times,
    required this.stock,
    required this.dailyUsage,
    required this.purchaseQty,
    required this.patientId,
    this.instructions,
    this.brandName,
    required this.startDate,
    required this.isOngoing,
    this.endDate,
    this.notificationIds = const [],
  });

  int get daysRemaining {
    if (dailyUsage <= 0) return 365; // Practically infinite
    if (stock <= 0) return 0;
    return stock ~/ dailyUsage;
  }

  String get refillStatus {
    final days = daysRemaining;
    if (stock <= 0 || days == 0) return 'Refill Today';
    if (days <= 3) return 'Refill Urgent';
    if (days <= 7) return 'Refill Due Soon';
    return 'Normal';
  }

  Medication copyWith({
    String? id,
    String? name,
    String? dosage,
    String? frequency,
    List<String>? times,
    int? stock,
    int? dailyUsage,
    int? purchaseQty,
    String? patientId,
    String? instructions,
    String? brandName,
    DateTime? startDate,
    bool? isOngoing,
    DateTime? endDate,
    List<int>? notificationIds,
  }) {
    return Medication(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      times: times ?? this.times,
      stock: stock ?? this.stock,
      dailyUsage: dailyUsage ?? this.dailyUsage,
      purchaseQty: purchaseQty ?? this.purchaseQty,
      patientId: patientId ?? this.patientId,
      instructions: instructions ?? this.instructions,
      brandName: brandName ?? this.brandName,
      startDate: startDate ?? this.startDate,
      isOngoing: isOngoing ?? this.isOngoing,
      endDate: endDate ?? this.endDate,
      notificationIds: notificationIds ?? this.notificationIds,
    );
  }
}

// Manual Adapter to bypass build_runner code generation requirements for direct compilation
class MedicationAdapter extends TypeAdapter<Medication> {
  @override
  final int typeId = 0;

  @override
  Medication read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Medication(
      id: fields[0] as String,
      name: fields[1] as String,
      dosage: fields[2] as String?,
      frequency: fields[3] as String,
      times: (fields[4] as List).cast<String>(),
      stock: fields[5] as int,
      dailyUsage: fields[6] as int,
      purchaseQty: fields[7] as int,
      patientId: fields[8] as String,
      instructions: fields[9] as String?,
      brandName: fields[10] as String?,
      startDate: fields[11] as DateTime? ?? DateTime.now(),
      isOngoing: fields[12] as bool? ?? true,
      endDate: fields[13] as DateTime?,
      notificationIds: (fields[14] as List?)?.cast<int>() ?? const [],
    );
  }

  @override
  void write(BinaryWriter writer, Medication obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.dosage)
      ..writeByte(3)
      ..write(obj.frequency)
      ..writeByte(4)
      ..write(obj.times)
      ..writeByte(5)
      ..write(obj.stock)
      ..writeByte(6)
      ..write(obj.dailyUsage)
      ..writeByte(7)
      ..write(obj.purchaseQty)
      ..writeByte(8)
      ..write(obj.patientId)
      ..writeByte(9)
      ..write(obj.instructions)
      ..writeByte(10)
      ..write(obj.brandName)
      ..writeByte(11)
      ..write(obj.startDate)
      ..writeByte(12)
      ..write(obj.isOngoing)
      ..writeByte(13)
      ..write(obj.endDate)
      ..writeByte(14)
      ..write(obj.notificationIds);
  }
}
