import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/medication_notifier.dart';
import '../../data/models/medication_model.dart';
import 'add_medication_screen.dart';
import 'medication_details_screen.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(medicationProvider);
    final medications = state.medications;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Medications',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 26),
        ),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Highlight Action: Add Medication Big Target
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton.icon(
                    key: const ValueKey('add_medicine_btn'),
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 28),
                    label: const Text('Add New Medicine'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(64), // ultra-accessible size
                      backgroundColor: const Color(0xFF0747A6),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      context.push('/patient/inventory/add');
                    },
                  ),
                ),

                // Main Scrollable List
                Expanded(
                  child: medications.isEmpty
                      ? _buildEmptyInventoryState(context)
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          itemCount: medications.length,
                          itemBuilder: (context, index) {
                            final med = medications[index];
                            return _buildMedicationInventoryCard(context, ref, med);
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildEmptyInventoryState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.healing_outlined, size: 72, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text(
            'Keep Track of Medication Stocks',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.blueGrey),
          ),
          const SizedBox(height: 6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40.0),
            child: Text(
              'Add medicines, enter your current stock levels, and customize times to get started.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildMedicationInventoryCard(BuildContext context, WidgetRef ref, Medication med) {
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

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          context.push('/patient/inventory/details/${med.id}');
        },
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title / Core Info
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          med.name,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                        ),
                        if (med.brandName != null && med.brandName!.isNotEmpty)
                          Text(
                            med.brandName!,
                            style: TextStyle(fontSize: 15, color: Colors.grey[700], fontWeight: FontWeight.bold),
                          ),
                      ],
                    ),
                  ),

                  // Stock indicator chip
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

              const SizedBox(height: 12),

              // Progress metric
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Stored Pill Stock: ${med.stock} pcs',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.grey[800]),
                  ),
                  Text(
                    'Buy pack of: ${med.purchaseQty}',
                    style: const TextStyle(fontSize: 13, color: Colors.blueGrey, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 12,
                  backgroundColor: Colors.grey[100],
                  color: refillStatus == 'Refill Today' || refillStatus == 'Refill Urgent'
                      ? const Color(0xFFDE350B)
                      : refillStatus == 'Refill Due Soon'
                          ? const Color(0xFFFFAB00)
                          : const Color(0xFF00875A),
                ),
              ),

              const SizedBox(height: 14),

              // Times & Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.alarm_on_rounded, size: 18, color: Color(0xFF0747A6)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Times: ${med.times.join(", ")}',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0747A6)),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Quick Refill Button
                  ElevatedButton.icon(
                    key: ValueKey('refill_btn_${med.id}'),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Add Pack'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(120, 44),
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF00875A),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Color(0xFF00875A), width: 1.5),
                      ),
                      textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
                    ),
                    onPressed: () {
                      ref.read(medicationProvider.notifier).refillStock(med.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Added ${med.purchaseQty} pills of ${med.name} into virtual inventory.'),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}