import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/medication_notifier.dart';
import '../../data/models/medication_model.dart';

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
                    onPressed: () => _showAddEditMedicineSheet(context, ref, null),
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
        onTap: () => _showMedicationDetailsDialog(context, ref, med),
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

  // Large Interactive Modal Dialog for Viewing Detailed Medication Information
  void _showMedicationDetailsDialog(BuildContext context, WidgetRef ref, Medication med) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  med.name,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              )
            ],
          ),
          content: SingleChildScrollView(
            child: ListBody(
              children: [
                if (med.brandName != null && med.brandName!.isNotEmpty) ...[
                  _detailHeading('Brand Name'),
                  _detailText(med.brandName!),
                  const SizedBox(height: 12),
                ],
                if (med.dosage != null && med.dosage!.isNotEmpty) ...[
                  _detailHeading('Dosage / Strength'),
                  _detailText(med.dosage!),
                  const SizedBox(height: 12),
                ],
                _detailHeading('Schedules / Reminder Times'),
                Wrap(
                  spacing: 6,
                  children: med.times
                      .map((t) => Chip(
                            avatar: const Icon(Icons.access_time_filled_rounded, size: 14),
                            label: Text(t, style: const TextStyle(fontWeight: FontWeight.bold)),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 12),
                _detailHeading('Supply Details'),
                _detailText('Current Stock: ${med.stock} pills (lasts ~${med.daysRemaining} days)'),
                _detailText('Daily Requirements: ${med.dailyUsage} pill(s)/day'),
                _detailText('Reorder Batch Size: ${med.purchaseQty} pills'),
                const SizedBox(height: 12),
                _detailHeading('Prescription Duration'),
                _detailText(med.isOngoing
                    ? 'Ongoing Medication (No fixed end date)'
                    : 'Fixed Duration (Ends: ${med.endDate != null ? med.endDate!.toLocal().toIso8601String().substring(0, 10) : "N/A"})'),
                _detailText('Planned Starts: ${med.startDate.toLocal().toIso8601String().substring(0, 10)}'),
                if (med.instructions != null && med.instructions!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _detailHeading('Special Instructions'),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber[200]!),
                    ),
                    child: Text(
                      med.instructions!,
                      style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            // Delete Action
            TextButton.icon(
              icon: const Icon(Icons.delete_forever_rounded, color: Color(0xFFDE350B)),
              label: const Text('Delete', style: TextStyle(color: Color(0xFFDE350B), fontWeight: FontWeight.bold)),
              onPressed: () {
                _confirmDeleteMedication(context, ref, med);
              },
            ),
            // Edit Action
            ElevatedButton.icon(
              key: const ValueKey('edit_med_btn'),
              icon: const Icon(Icons.edit_rounded, size: 16),
              label: const Text('Edit Medication'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(140, 48),
                backgroundColor: const Color(0xFF0747A6),
              ),
              onPressed: () {
                Navigator.pop(context); // close details
                _showAddEditMedicineSheet(context, ref, med); // open editor
              },
            ),
          ],
        );
      },
    );
  }

  Widget _detailHeading(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey),
      ),
    );
  }

  Widget _detailText(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF172B4D)),
      ),
    );
  }

  void _confirmDeleteMedication(BuildContext context, WidgetRef ref, Medication med) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Medication?'),
          content: Text('Are you sure you want to completely erase ${med.name} and all associated reminders? This cannot be undone.'),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDE350B)),
              child: const Text('Confirm Delete'),
              onPressed: () {
                ref.read(medicationProvider.notifier).deleteMedication(med.id);
                Navigator.pop(context); // close confirm
                Navigator.pop(context); // close details
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Permanently deleted ${med.name}')),
                );
              },
            ),
          ],
        );
      },
    );
  }

  // Gorgeous Senior-friendly CRUD Form Sheet supporting Add & Edit states
  void _showAddEditMedicineSheet(BuildContext context, WidgetRef ref, Medication? existing) {
    final bool isEdit = existing != null;

    final TextEditingController nameCtrl = TextEditingController(text: existing?.name ?? '');
    final TextEditingController brandCtrl = TextEditingController(text: existing?.brandName ?? '');
    final TextEditingController doseCtrl = TextEditingController(text: existing?.dosage ?? '');
    final TextEditingController instructCtrl = TextEditingController(text: existing?.instructions ?? '');
    final TextEditingController stockCtrl = TextEditingController(text: existing?.stock.toString() ?? '30');
    final TextEditingController dailyCtrl = TextEditingController(text: existing?.dailyUsage.toString() ?? '1');
    final TextEditingController purchaseCtrl = TextEditingController(text: existing?.purchaseQty.toString() ?? '30');

    bool isOngoing = existing?.isOngoing ?? true;
    DateTime startDate = existing?.startDate ?? DateTime.now();
    DateTime? endDate = existing?.endDate;

    List<String> reminderTimes = List.of(existing?.times ?? ['08:00 AM']);

    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AnimatedPadding(
              padding: MediaQuery.of(context).viewInsets + const EdgeInsets.all(24),
              duration: const Duration(milliseconds: 100),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 48,
                          height: 6,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isEdit ? 'Modify Medication' : 'Add New Medication',
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 18),

                      // Name Field
                      TextFormField(
                        key: const ValueKey('add_medicine_name_field'),
                        controller: nameCtrl,
                        decoration: InputDecoration(
                          labelText: 'Medicine Name *',
                          hintText: 'e.g. Paracetamol, Metformin',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) => (value?.isEmpty ?? true) ? 'Please enter medication name.' : null,
                      ),
                      const SizedBox(height: 12),

                      // Brand Field
                      TextFormField(
                        controller: brandCtrl,
                        decoration: InputDecoration(
                          labelText: 'Brand / Manufacturer Name (Optional)',
                          hintText: 'e.g. Lipitor, Panadol',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Dosage & Instructions row
                      TextFormField(
                        controller: doseCtrl,
                        decoration: InputDecoration(
                          labelText: 'Dosage Strength (Optional)',
                          hintText: 'e.g. 500 milligram, 1 Tablet',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Times Scheduler Section
                      const Text(
                        'Reminder Alerts (Multiple Doses supported)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blueGrey),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: [
                          ...reminderTimes.map((time) => Chip(
                                key: ValueKey('chip_time_$time'),
                                avatar: const Icon(Icons.alarm, size: 14),
                                label: Text(time, style: const TextStyle(fontWeight: FontWeight.bold)),
                                onDeleted: reminderTimes.length > 1
                                    ? () {
                                        setState(() {
                                          reminderTimes.remove(time);
                                        });
                                      }
                                    : null,
                              )),
                          ActionChip(
                            key: const ValueKey('add_time_chip'),
                            avatar: const Icon(Icons.add, size: 14, color: Colors.white),
                            label: const Text('Add Time', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white)),
                            backgroundColor: const Color(0xFF00875A),
                            onPressed: () async {
                              final TimeOfDay? picked = await showTimePicker(
                                context: context,
                                initialTime: const TimeOfDay(hour: 8, minute: 0),
                              );
                              if (picked != null) {
                                final localText = picked.format(context); // e.g. "08:00 AM" or "8:00 AM"
                                if (!reminderTimes.contains(localText)) {
                                  setState(() {
                                    reminderTimes.add(localText);
                                  });
                                }
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Inventory Setup Rows
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: stockCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Current Stock *',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              validator: (val) => int.tryParse(val ?? '') == null ? 'Must be whole number' : null,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: dailyCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Daily Usage *',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              validator: (val) {
                                final parsed = int.tryParse(val ?? '');
                                if (parsed == null || parsed <= 0) return 'Must be >= 1';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: purchaseCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Purchase Batch Size * (Buy Quantity)',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        validator: (val) {
                          final parsed = int.tryParse(val ?? '');
                          if (parsed == null || parsed <= 0) return 'Must be >= 1';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Specials Instructions
                      TextFormField(
                        controller: instructCtrl,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: 'Special Intakes/Instructions (Optional)',
                          hintText: 'e.g. Take with warm water before meals.',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Duration Picker Switch (Ongoing vs Fixed)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Ongoing Treatment',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Switch(
                            value: isOngoing,
                            onChanged: (val) {
                              setState(() {
                                isOngoing = val;
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Date pickers row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton.icon(
                            icon: const Icon(Icons.calendar_month_outlined),
                            label: Text('Starts: ${startDate.toLocal().toIso8601String().substring(0, 10)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: startDate,
                                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                                lastDate: DateTime.now().add(const Duration(days: 365)),
                              );
                              if (picked != null) {
                                setState(() {
                                  startDate = picked;
                                });
                              }
                            },
                          ),
                          if (!isOngoing)
                            TextButton.icon(
                              icon: const Icon(Icons.event_busy_outlined, color: Color(0xFFDE350B)),
                              label: Text(
                                endDate == null
                                    ? 'Tap to Set End'
                                    : 'Ends: ${endDate!.toLocal().toIso8601String().substring(0, 10)}',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFDE350B)),
                              ),
                              onPressed: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: endDate ?? startDate.add(const Duration(days: 7)),
                                  firstDate: startDate,
                                  lastDate: startDate.add(const Duration(days: 365)),
                                );
                                if (picked != null) {
                                  setState(() {
                                    endDate = picked;
                                  });
                                }
                              },
                            ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Submit Area
                      SizedBox(
                        height: 58,
                        child: ElevatedButton(
                          key: const ValueKey('save_medication_submit'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00875A), // Soft emerald success button
                            minimumSize: const Size.fromHeight(56),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: Text(
                            isEdit ? 'SAVE CHANGES' : 'CREATE MEDICINE',
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                          ),
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              final finalMed = Medication(
                                id: isEdit ? existing.id : DateTime.now().millisecondsSinceEpoch.toString(),
                                name: nameCtrl.text.trim(),
                                brandName: brandCtrl.text.trim().isEmpty ? null : brandCtrl.text.trim(),
                                dosage: doseCtrl.text.trim().isEmpty ? null : doseCtrl.text.trim(),
                                frequency: reminderTimes.length == 1 ? 'Daily' : '${reminderTimes.length} times raw',
                                times: reminderTimes,
                                stock: int.parse(stockCtrl.text),
                                dailyUsage: int.parse(dailyCtrl.text),
                                purchaseQty: int.parse(purchaseCtrl.text),
                                patientId: 'self',
                                instructions: instructCtrl.text.trim().isEmpty ? null : instructCtrl.text.trim(),
                                startDate: startDate,
                                isOngoing: isOngoing,
                                endDate: isOngoing ? null : endDate,
                              );

                              if (isEdit) {
                                ref.read(medicationProvider.notifier).editMedication(finalMed);
                              } else {
                                ref.read(medicationProvider.notifier).addMedication(finalMed);
                              }

                              Navigator.pop(context); // close bottom sheet
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(isEdit
                                      ? 'Successfully updated ${finalMed.name}'
                                      : 'Added ${finalMed.name} to list of Medications.'),
                                  backgroundColor: const Color(0xFF00875A),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
