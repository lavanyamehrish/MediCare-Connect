import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/medication_model.dart';
import '../../data/models/medication_log_model.dart';
import '../../../../core/services/notification_service.dart';

class MedicationState {
  final List<Medication> medications;
  final List<MedicationLog> logs;
  final bool isLoading;

  MedicationState({
    required this.medications,
    required this.logs,
    this.isLoading = false,
  });

  MedicationState copyWith({
    List<Medication>? medications,
    List<MedicationLog>? logs,
    bool? isLoading,
  }) {
    return MedicationState(
      medications: medications ?? this.medications,
      logs: logs ?? this.logs,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class MedicationNotifier extends StateNotifier<MedicationState> {
  MedicationNotifier() : super(MedicationState(medications: [], logs: [], isLoading: true)) {
    _initHive();
  }

  late Box<Medication> _medBox;
  late Box<MedicationLog> _logBox;

  Future<void> _initHive() async {
    _medBox = Hive.box<Medication>('medications_box');
    _logBox = Hive.box<MedicationLog>('logs_box');

    if (_medBox.isEmpty) {
      await _seedInitialData();
    } else {
      _loadFromHive();
    }
  }

  Future<void> _seedInitialData() async {
    final sampleMeds = [
      Medication(
        id: '1',
        name: 'Atorvastatin',
        brandName: 'Lipitor',
        dosage: '10mg',
        frequency: 'Daily',
        times: ['08:00 AM'],
        stock: 5, // Low stock -> "Refill Urgent" <= 3 days (daily usage 1 -> 5 days remaining)
        dailyUsage: 1,
        purchaseQty: 30, // Buy Quantity: 30
        patientId: 'self',
        instructions: 'Take in evening or morning. Avoid grapefruits.',
        startDate: DateTime.now().subtract(const Duration(days: 10)),
        isOngoing: true,
      ),
      Medication(
        id: '2',
        name: 'Metformin',
        brandName: 'Glucophage',
        dosage: '500mg',
        frequency: 'Twice daily',
        times: ['08:00 AM', '08:00 PM'],
        stock: 2, // Low stock -> "Refill Today" 
        dailyUsage: 2,
        purchaseQty: 60, // Buy Quantity: 60
        patientId: 'self',
        instructions: 'Take after meals.',
        startDate: DateTime.now().subtract(const Duration(days: 30)),
        isOngoing: true,
      ),
      Medication(
        id: '3',
        name: 'Amoxicillin',
        brandName: 'Amoxil',
        dosage: '500mg',
        frequency: 'Three times daily',
        times: ['08:00 AM', '02:00 PM', '08:00 PM'],
        stock: 35, // Healthy stock
        dailyUsage: 3,
        purchaseQty: 40,
        patientId: 'self',
        instructions: 'Finish entire prescription.',
        startDate: DateTime.now(),
        isOngoing: false,
        endDate: DateTime.now().add(const Duration(days: 10)),
      ),
    ];

    for (var med in sampleMeds) {
      await _medBox.put(med.id, med);
    }

    // Baseline sample logs for yesterday/today
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);
    final initialLogs = [
      MedicationLog(
        id: 'log_1_${todayStr}_morning',
        medId: '2',
        medName: 'Metformin',
        dosage: '500mg',
        scheduledTime: DateTime.now().copyWith(hour: 8, minute: 0),
        actionTime: DateTime.now().copyWith(hour: 8, minute: 15),
        status: 'taken',
        snoozeCount: 0,
        patientId: 'self',
      )
    ];

    for (var log in initialLogs) {
      await _logBox.put(log.id, log);
    }

    _loadFromHive();
  }

  void _loadFromHive() {
    state = MedicationState(
      medications: _medBox.values.toList(),
      logs: _logBox.values.toList(),
      isLoading: false,
    );
  }

  Future<void> addMedication(Medication med) async {
    final List<int> notificationIds = [];
    for (int i = 0; i < med.times.length; i++) {
      final time = med.times[i];
      final notificationId = (med.id.hashCode & 0xFFFF) * 100 + i;
      notificationIds.add(notificationId);
      
      await NotificationService().scheduleDailyNotification(
        id: notificationId,
        title: 'Medication Reminder',
        body: 'Time to take ${med.name}',
        timeString: time,
        payload: med.id,
      );
    }

    final medWithIds = med.copyWith(notificationIds: notificationIds);
    await _medBox.put(med.id, medWithIds);
    _loadFromHive();
  }

  Future<void> editMedication(Medication med) async {
    final oldMed = _medBox.get(med.id);
    if (oldMed != null) {
      for (final oldId in oldMed.notificationIds) {
        await NotificationService().cancelNotification(oldId);
      }
    }

    final List<int> notificationIds = [];
    for (int i = 0; i < med.times.length; i++) {
      final time = med.times[i];
      final notificationId = (med.id.hashCode & 0xFFFF) * 100 + i;
      notificationIds.add(notificationId);

      await NotificationService().scheduleDailyNotification(
        id: notificationId,
        title: 'Medication Reminder',
        body: 'Time to take ${med.name}',
        timeString: time,
        payload: med.id,
      );
    }

    final medWithIds = med.copyWith(notificationIds: notificationIds);
    await _medBox.put(med.id, medWithIds);
    _loadFromHive();
  }

  Future<void> deleteMedication(String id) async {
    final oldMed = _medBox.get(id);
    if (oldMed != null) {
      for (final oldId in oldMed.notificationIds) {
        await NotificationService().cancelNotification(oldId);
      }
    }
    await _medBox.delete(id);
    _loadFromHive();
  }

  Future<void> refillStock(String id) async {
    final med = _medBox.get(id);
    if (med != null) {
      final updated = med.copyWith(stock: med.stock + med.purchaseQty);
      await _medBox.put(id, updated);
      _loadFromHive();
    }
  }

  Future<void> recordDose({
    required String medId,
    required String time,
    required String status, // 'taken' | 'snoozed' | 'skipped'
  }) async {
    final med = _medBox.get(medId);
    if (med == null) return;

    final todayStr = DateTime.now().toIso8601String().substring(0, 10);
    final logId = 'log_${medId}_${todayStr}_${time.replaceAll(" ", "_")}';

    final existingLog = _logBox.get(logId);
    int currentSnooze = existingLog?.snoozeCount ?? 0;

    DateTime? actionTime;
    String finalStatus = status;

    if (status == 'taken') {
      actionTime = DateTime.now();
      // Only deduct inventory on newly marking as 'taken' from non-taken status
      if (existingLog?.status != 'taken') {
        final updatedMed = med.copyWith(stock: (med.stock - 1).clamp(0, 9999));
        await _medBox.put(medId, updatedMed);
      }
    } else if (status == 'snoozed') {
      currentSnooze += 1;
    } else if (status == 'skipped') {
      actionTime = DateTime.now();
      // If it transitions from 'taken' to 'skipped', add stock back
      if (existingLog?.status == 'taken') {
        final updatedMed = med.copyWith(stock: med.stock + 1);
        await _medBox.put(medId, updatedMed);
      }
    }

    final newLog = MedicationLog(
      id: logId,
      medId: medId,
      medName: med.name,
      dosage: med.dosage ?? '1 Dose',
      scheduledTime: DateTime.now(), // approximation
      actionTime: actionTime,
      status: finalStatus,
      snoozeCount: currentSnooze,
      patientId: 'self',
    );

    await _logBox.put(logId, newLog);
    _loadFromHive();
  }

  Future<void> markTaken(String medicationId) async {
    final med = _medBox.get(medicationId);
    if (med == null) return;

    final logId = 'log_${medicationId}_taken_${DateTime.now().millisecondsSinceEpoch}';

    final updatedStock = (med.stock - med.dailyUsage).clamp(0, 9999);
    final updatedMed = med.copyWith(stock: updatedStock);

    final newLog = MedicationLog(
      id: logId,
      medId: medicationId,
      medName: med.name,
      dosage: med.dosage ?? '1 Dose',
      scheduledTime: DateTime.now(),
      actionTime: DateTime.now(),
      status: 'taken',
      snoozeCount: 0,
      patientId: med.patientId,
    );

    await _medBox.put(medicationId, updatedMed);
    await _logBox.put(logId, newLog);
    _loadFromHive();
  }

  Future<void> markSkipped(String medicationId, String reason) async {
    final med = _medBox.get(medicationId);
    if (med == null) return;

    final logId = 'log_${medicationId}_skipped_${DateTime.now().millisecondsSinceEpoch}';

    final newLog = MedicationLog(
      id: logId,
      medId: medicationId,
      medName: med.name,
      dosage: med.dosage ?? '1 Dose',
      scheduledTime: DateTime.now(),
      actionTime: DateTime.now(),
      status: 'skipped',
      snoozeCount: 0,
      patientId: med.patientId,
      skipReason: reason,
    );

    await _logBox.put(logId, newLog);
    _loadFromHive();
  }

  Future<void> markSnoozed(String medicationId, int minutes) async {
    final med = _medBox.get(medicationId);
    if (med == null) return;

    final logId = 'log_${medicationId}_snoozed_${DateTime.now().millisecondsSinceEpoch}';

    final newLog = MedicationLog(
      id: logId,
      medId: medicationId,
      medName: med.name,
      dosage: med.dosage ?? '1 Dose',
      scheduledTime: DateTime.now(),
      actionTime: DateTime.now(),
      status: 'snoozed',
      snoozeCount: 1,
      patientId: med.patientId,
      snoozeMinutes: minutes,
    );

    await _logBox.put(logId, newLog);
    _loadFromHive();
  }
}

final medicationProvider = StateNotifierProvider<MedicationNotifier, MedicationState>((ref) {
  return MedicationNotifier();
});
