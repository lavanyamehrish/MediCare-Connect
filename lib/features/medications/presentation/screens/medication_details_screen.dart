import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/medication_notifier.dart';
import '../../data/models/medication_model.dart';
import 'edit_medication_screen.dart';

class MedicationDetailsScreen extends ConsumerWidget {
  final String medicationId;
  const MedicationDetailsScreen({super.key, required this.medicationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(medicationProvider);
    final medications = state.medications;
    
    // Find matching medication
    final hasMed = medications.any((m) => m.id == medicationId);
    if (!hasMed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          context.go('/patient/inventory');
        }
      });

      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final med = medications.firstWhere((m) => m.id == medicationId);
    final days = med.daysRemaining;
    final refillStatus = med.refillStatus;

    Color badgeColor = Colors.grey[100]!;
    Color badgeTextColor = Colors.black87;
    IconData warningIcon = Icons.check_circle_outline;

    if (refillStatus == 'Refill Today') {
      badgeColor = const Color(0xFFFDE8E8);
      badgeTextColor = const Color(0xFF9B1C1C);
      warningIcon = Icons.error_rounded;
    } else if (refillStatus == 'Refill Urgent') {
      badgeColor = const Color(0xFFFDF2E9);
      badgeTextColor = const Color(0xFF9A3412);
      warningIcon = Icons.report_problem_rounded;
    } else if (refillStatus == 'Refill Due Soon') {
      badgeColor = const Color(0xFFFEF3C7);
      badgeTextColor = const Color(0xFF92400E);
      warningIcon = Icons.assignment_late_rounded;
    } else {
      badgeColor = const Color(0xFFDEF7EC);
      badgeTextColor = const Color(0xFF03543F);
      warningIcon = Icons.done_all_rounded;
    }

    final double progress = (med.stock / (med.purchaseQty > 0 ? med.purchaseQty * 1.5 : 60)).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Medication Details',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            if (GoRouter.of(context).canPop()) {
              context.pop();
            } else {
              context.go('/patient/inventory');
            }
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Broad general medication block
              Card(
                elevation: 0,
                color: const Color(0xFF0747A6).withOpacity(0.05),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  med.name,
                                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -0.5, color: Color(0xFF0747A6)),
                                ),
                                if (med.brandName != null && med.brandName!.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    med.brandName!,
                                    style: TextStyle(fontSize: 18, color: Colors.grey[700], fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: badgeColor,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(warningIcon, color: badgeTextColor, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  '$days Days Left',
                                  style: TextStyle(
                                    color: badgeTextColor,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (med.dosage != null && med.dosage!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.widgets_rounded, size: 18, color: Colors.blueGrey),
                            const SizedBox(width: 6),
                            Text(
                              'Dosage: ${med.dosage}',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Supply progress indicators
              _sectionHeading('Inventory & Stock'),
              const SizedBox(height: 8),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Current Stock: ${med.stock} pills',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF172B4D)),
                          ),
                          Text(
                            'Daily: ${med.dailyUsage}/day',
                            style: const TextStyle(fontSize: 14, color: Colors.blueGrey, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 14,
                          backgroundColor: Colors.grey[100],
                          color: refillStatus == 'Refill Today' || refillStatus == 'Refill Urgent'
                              ? const Color(0xFFDE350B)
                              : refillStatus == 'Refill Due Soon'
                                  ? const Color(0xFFFFAB00)
                                  : const Color(0xFF00875A),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Reorder batch size: ${med.purchaseQty} pills',
                              style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.add_shopping_cart_rounded, size: 16),
                              label: const Text('Add Pack Now'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF00875A),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () {
                                ref.read(medicationProvider.notifier).refillStock(med.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Successfully added ${med.purchaseQty} pills to stock.'),
                                    backgroundColor: const Color(0xFF00875A),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Alert / Reminder times
              _sectionHeading('Reminder Schedule'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: med.times
                    .map((time) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0747A6).withOpacity(0.08),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFF0747A6).withOpacity(0.2)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.alarm, size: 18, color: Color(0xFF0747A6)),
                              const SizedBox(width: 8),
                              Text(
                                time,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0747A6)),
                              ),
                            ],
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 24),

              // Duration details
              _sectionHeading('Duration Details'),
              const SizedBox(height: 8),
              _detailRow('Start Date:', med.startDate.toLocal().toIso8601String().substring(0, 10)),
              const SizedBox(height: 4),
              _detailRow(
                'Treatment Plan:',
                med.isOngoing
                    ? 'Ongoing Medication (No fixed end date)'
                    : 'Fixed Duration (Ends: ${med.endDate != null ? med.endDate!.toLocal().toIso8601String().substring(0, 10) : "N/A"})',
                valueColor: med.isOngoing ? const Color(0xFF15803D) : const Color(0xFFDE350B),
              ),
              const SizedBox(height: 24),

              // Special Instructions
              if (med.instructions != null && med.instructions!.isNotEmpty) ...[
                _sectionHeading('Special Instructions'),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.amber[50],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.amber[200]!),
                  ),
                  child: Text(
                    med.instructions!,
                    style: const TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.bold, height: 1.4),
                  ),
                ),
                const SizedBox(height: 40),
              ] else ...[
                const SizedBox(height: 24),
              ],

              // Edit and Delete buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.delete_forever_rounded, color: Color(0xFFDE350B)),
                      label: const Text('DELETE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(60),
                        side: const BorderSide(color: Color(0xFFDE350B), width: 2),
                        foregroundColor: const Color(0xFFDE350B),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () => _confirmDelete(context, ref, med),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      key: const ValueKey('edit_med_btn'),
                      icon: const Icon(Icons.edit_rounded, color: Colors.white),
                      label: const Text('EDIT', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0747A6),
                        minimumSize: const Size.fromHeight(60),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        context.push('/patient/inventory/edit/${med.id}');
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeading(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey),
    );
  }

  Widget _detailRow(String label, String value, {Color? valueColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label ',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.blueGrey),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: valueColor ?? const Color(0xFF172B4D)),
          ),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Medication med) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Medication?'),
          content: Text('Are you sure you want to completely erase ${med.name}? This will stop all alerts and history logging.'),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDE350B)),
              child: const Text('Confirm Delete'),
              onPressed: () {
                Navigator.of(context).pop(); // close dialog first

                ref.read(medicationProvider.notifier).deleteMedication(med.id);
              },
            ),
          ],
        );
      },
    );
  }
}