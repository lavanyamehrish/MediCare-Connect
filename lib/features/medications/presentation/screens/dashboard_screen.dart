import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/medication_notifier.dart';
import '../../data/models/medication_model.dart';
import '../../data/models/medication_log_model.dart';

class PatientDosesScreen extends ConsumerWidget {
  const PatientDosesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(medicationProvider);
    final medications = state.medications;
    final logs = state.logs;

    final todayStr = DateTime.now().toIso8601String().substring(0, 10);

    // Filter/extract low stock medications
    final lowStockMedicines = medications.where((m) => m.daysRemaining <= 7).toList();
    final urgentRefills = lowStockMedicines.where((m) => m.daysRemaining <= 3).toList();
    final warningRefills = lowStockMedicines.where((m) => m.daysRemaining > 3).toList();

    // Map medication reminder times to Today's timeline schedule
    final List<TodayScheduledDose> todayDoses = [];
    for (var med in medications) {
      for (var time in med.times) {
        // Look up if a log exists for today for this specific time slot
        final logId = 'log_${med.id}_${todayStr}_${time.replaceAll(" ", "_")}';
        final existingLog = logs.firstWhere(
          (l) => l.id == logId,
          orElse: () => MedicationLog(
            id: '',
            medId: '',
            medName: '',
            dosage: '',
            scheduledTime: DateTime.now(),
            status: 'pending',
            snoozeCount: 0,
            patientId: '',
          ),
        );

        todayDoses.add(TodayScheduledDose(
          medication: med,
          timeSlot: time,
          logStatus: existingLog.id.isEmpty ? 'pending' : existingLog.status,
          snoozeCount: existingLog.snoozeCount,
        ));
      }
    }

    // Sort doses chronologically
    todayDoses.sort((a, b) => _compareTimeString(a.timeSlot, b.timeSlot));

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MediCare Connect',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 26, color: Color(0xFF0747A6)),
            ),
            Text(
              'Elderly-Friendly Assistant',
              style: TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.bold),
            )
          ],
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section 1: Refill Alerts banner block
                  if (lowStockMedicines.isNotEmpty) ...[
                    _buildRefillAlertsBanner(context, urgentRefills, warningRefills),
                    const SizedBox(height: 20),
                  ],

                  // Section 2: Daily Schedule Title & Help Text
                  const Padding(
                    padding: EdgeInsets.only(left: 4.0, bottom: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Today's Medicine Schedule",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          "Tap 'TAKE' once you swallow your tablets",
                          style: TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),

                  // Section 3: Daily Timeline List
                  if (todayDoses.isEmpty)
                    _buildEmptyScheduleCard(context)
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: todayDoses.length,
                      itemBuilder: (context, index) {
                        return _buildScheduleItemCard(context, ref, todayDoses[index]);
                      },
                    ),

                  const SizedBox(height: 24),

                  // Section 4: Shopping Quick Summary Banner
                  _buildShoppingSummaryWidget(context, medications),
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  // Refill helper widgets
  Widget _buildRefillAlertsBanner(
      BuildContext context, List<Medication> urgent, List<Medication> warning) {
    return Card(
      color: urgent.isNotEmpty ? const Color(0xFFFFF0F0) : const Color(0xFFFFF9E6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: urgent.isNotEmpty ? const Color(0xFFFFD1D1) : const Color(0xFFFFE0B2),
          width: 2,
        ),
      ),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: urgent.isNotEmpty ? const Color(0xFFDE350B) : const Color(0xFFFFAB00),
                  size: 28,
                ),
                const SizedBox(width: 8),
                Text(
                  urgent.isNotEmpty ? 'URGENT: Stock Running Out!' : 'Refills Due Soon',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: urgent.isNotEmpty ? const Color(0xFFDE350B) : const Color(0xFFD68000),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...urgent.map((med) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, size: 18, color: Color(0xFFDE350B)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${med.name} (${med.brandName ?? ""}) — ${med.stock} left (${med.daysRemaining} days remaining)',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF172B4D),
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
            ...warning.map((med) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      const Icon(Icons.schedule_rounded, size: 18, color: Color(0xFFFFAB00)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${med.name} — ${med.daysRemaining} days remaining',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF172B4D),
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  // Individual Dose Schedule Item Layout
  Widget _buildScheduleItemCard(BuildContext context, WidgetRef ref, TodayScheduledDose item) {
    final med = item.medication;
    final status = item.logStatus;

    Color cardBorderColor = const Color(0xFFE2E8F0);
    Color statusBgColor = Colors.white;
    Color statusTextColor = Colors.black87;
    IconData statusIcon = Icons.help_outline_rounded;

    if (status == 'taken') {
      cardBorderColor = const Color(0xFFD1E7DD);
      statusBgColor = const Color(0xFFD1E7DD);
      statusTextColor = const Color(0xFF0F5132);
      statusIcon = Icons.check_circle_rounded;
    } else if (status == 'skipped') {
      cardBorderColor = const Color(0xFFF8D7DA);
      statusBgColor = const Color(0xFFF8D7DA);
      statusTextColor = const Color(0xFF842029);
      statusIcon = Icons.cancel_rounded;
    } else if (status == 'snoozed') {
      cardBorderColor = const Color(0xFFFFF3CD);
      statusBgColor = const Color(0xFFFFF3CD);
      statusTextColor = const Color(0xFF664D03);
      statusIcon = Icons.snooze_rounded;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: cardBorderColor, width: 2),
      ),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Time, Med Info, Icons
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Highlighted Time Tag
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0747A6).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    item.timeSlot,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0747A6),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // Medicine details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        med.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if (med.brandName != null && med.brandName!.isNotEmpty)
                        Text(
                          'Brand: ${med.brandName}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(Icons.widgets, size: 14, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(
                            med.dosage ?? '1 pill',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
                // Status indicator pill
                if (status != 'pending')
                  Chip(
                    avatar: Icon(statusIcon, color: statusTextColor, size: 16),
                    label: Text(
                      status.toUpperCase() + (item.snoozeCount > 0 ? ' (${item.snoozeCount})' : ''),
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: statusTextColor),
                    ),
                    backgroundColor: statusBgColor,
                  ),
              ],
            ),

            if (med.instructions != null && med.instructions!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, size: 16, color: Colors.blueGrey),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        med.instructions!,
                        style: const TextStyle(fontSize: 13, color: Colors.black87, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 14),

            // Action Buttons with HUGE touch targets (Min height 56)
            Row(
              children: [
                // Take Button
                Expanded(
                  flex: 3,
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check, size: 24),
                      label: Text(status == 'taken' ? 'TAKEN' : 'TAKE'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: status == 'taken' ? const Color(0xFF00875A) : const Color(0xFF0747A6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        ref.read(medicationProvider.notifier).recordDose(
                              medId: med.id,
                              time: item.timeSlot,
                              status: 'taken',
                            );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Snooze button
                Expanded(
                  flex: 1,
                  child: SizedBox(
                    height: 56,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFFFAB00), width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Icon(Icons.snooze_rounded, color: Color(0xFFD68000), size: 28),
                      onPressed: () {
                        ref.read(medicationProvider.notifier).recordDose(
                              medId: med.id,
                              time: item.timeSlot,
                              status: 'snoozed',
                            );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Snoozing ${med.name} for 15 minutes.'),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Skip Button
                Expanded(
                  flex: 1,
                  child: SizedBox(
                    height: 56,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFDE350B), width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Icon(Icons.close_rounded, color: Color(0xFFDE350B), size: 28),
                      onPressed: () {
                        ref.read(medicationProvider.notifier).recordDose(
                              medId: med.id,
                              time: item.timeSlot,
                              status: 'skipped',
                            );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyScheduleCard(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.calendar_today_rounded, size: 54, color: Colors.blueGrey),
              SizedBox(height: 12),
              Text(
                "No Active Schedules",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              SizedBox(height: 4),
              Text(
                "Add a new medication in the Stocks tab to fill this template.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShoppingSummaryWidget(BuildContext context, List<Medication> meditations) {
    final purchaseNeeded = meditations.where((m) => m.daysRemaining <= 7).length;

    return Card(
      color: const Color(0xFFEFF6FF),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFFBFDBFE), width: 2),
      ),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          // Trigger a change of index to Shopping list if custom callback is bound
        },
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Color(0xFF3B82F6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.shopping_basket_rounded, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Shopping Cart Tracker',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      purchaseNeeded > 0
                          ? '$purchaseNeeded medications need refilling. Tap bottom menu to view details.'
                          : 'All medication stock values are safe. No shopping needed!',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey[700],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Parse time strings (e.g. "08:00 AM" or "21:00") into comparable format
  int _compareTimeString(String timeA, String timeB) {
    final normA = _normalizeToMinutes(timeA);
    final normB = _normalizeToMinutes(timeB);
    return normA.compareTo(normB);
  }

  int _normalizeToMinutes(String timeStr) {
    try {
      final isAm = timeStr.toUpperCase().contains('AM');
      final isPm = timeStr.toUpperCase().contains('PM');
      final clean = timeStr.replaceAll(RegExp(r'[a-zA-Z\s]'), '');
      final parts = clean.split(':');
      int hour = int.parse(parts[0]);
      int minute = int.parse(parts[1]);

      if (isPm && hour < 12) hour += 12;
      if (isAm && hour == 12) hour = 0;

      return hour * 60 + minute;
    } catch (_) {
      return 0; // fallback
    }
  }
}

// Data carrier class representable for daily schedulers
class TodayScheduledDose {
  final Medication medication;
  final String timeSlot;
  final String logStatus; // 'pending' | 'taken' | 'snoozed' | 'skipped'
  final int snoozeCount;

  TodayScheduledDose({
    required this.medication,
    required this.timeSlot,
    required this.logStatus,
    required this.snoozeCount,
  });
}
