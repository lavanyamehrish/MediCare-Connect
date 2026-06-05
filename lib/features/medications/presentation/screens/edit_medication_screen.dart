import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/medication_notifier.dart';
import '../../data/models/medication_model.dart';

class EditMedicationScreen extends ConsumerStatefulWidget {
  final String medicationId;
  const EditMedicationScreen({super.key, required this.medicationId});

  @override
  ConsumerState<EditMedicationScreen> createState() => _EditMedicationScreenState();
}

class _EditMedicationScreenState extends ConsumerState<EditMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isInitialized = false;

  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _dosageController = TextEditingController();
  final _instructionsController = TextEditingController();
  final _stockController = TextEditingController();
  final _dailyCtrl = TextEditingController();
  final _purchaseController = TextEditingController();

  bool _isOngoing = true;
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  final List<String> _reminderTimes = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      final state = ref.read(medicationProvider);
      final med = state.medications.firstWhere(
        (m) => m.id == widget.medicationId,
        orElse: () => Medication(
          id: '',
          name: '',
          frequency: 'Daily',
          times: const [],
          stock: 30,
          dailyUsage: 1,
          purchaseQty: 30,
          patientId: '',
          startDate: DateTime.now(),
          isOngoing: true,
        ),
      );
      if (med.id.isNotEmpty) {
        _nameController.text = med.name;
        _brandController.text = med.brandName ?? '';
        _dosageController.text = med.dosage ?? '';
        _instructionsController.text = med.instructions ?? '';
        _stockController.text = med.stock.toString();
        _dailyCtrl.text = med.dailyUsage.toString();
        _purchaseController.text = med.purchaseQty.toString();
        _isOngoing = med.isOngoing;
        _startDate = med.startDate;
        _endDate = med.endDate;
        _reminderTimes.clear();
        _reminderTimes.addAll(med.times);
      }
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _dosageController.dispose();
    _instructionsController.dispose();
    _stockController.dispose();
    _dailyCtrl.dispose();
    _purchaseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(medicationProvider);
    final medList = state.medications;
    final hasMed = medList.any((m) => m.id == widget.medicationId);

    if (!hasMed) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Medication')),
        body: const Center(child: Text('Medication not found or was deleted.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit Medication',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Update requirements, reminder schedules and stock counts below.',
                  style: TextStyle(fontSize: 15, color: Colors.blueGrey, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),

                // Medicine Name
                TextFormField(
                  key: const ValueKey('add_medicine_name_field'),
                  controller: _nameController,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    labelText: 'Medicine Name *',
                    labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    hintText: 'e.g., Paracetamol, Metformin',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  validator: (value) => (value?.isEmpty ?? true) ? 'Please enter medicine name.' : null,
                ),
                const SizedBox(height: 16),

                // Brand Name
                TextFormField(
                  controller: _brandController,
                  decoration: InputDecoration(
                    labelText: 'Brand Name (Optional)',
                    hintText: 'e.g., Lipitor, Panadol',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                const SizedBox(height: 16),

                // Dosage
                TextFormField(
                  controller: _dosageController,
                  decoration: InputDecoration(
                    labelText: 'Dosage / Strength (Optional)',
                    hintText: 'e.g., 500mg, 1 Tablet',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                const SizedBox(height: 16),

                // Times Scheduler Section
                const Text(
                  'Reminder Alerts (Multiple Doses)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blueGrey),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ..._reminderTimes.map((time) => Chip(
                          key: ValueKey('chip_time_$time'),
                          avatar: const Icon(Icons.alarm, size: 14),
                          label: Text(time, style: const TextStyle(fontWeight: FontWeight.bold)),
                          onDeleted: _reminderTimes.length > 1
                              ? () {
                                  setState(() {
                                    _reminderTimes.remove(time);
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
                          final localText = picked.format(context);
                          if (!_reminderTimes.contains(localText)) {
                            setState(() {
                              _reminderTimes.add(localText);
                            });
                          }
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Stock/Inventory configuration
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _stockController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Current Stock *',
                          hintText: 'Pills',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        validator: (val) => int.tryParse(val ?? '') == null ? 'Must be a whole number' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _dailyCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Daily Usage *',
                          hintText: 'Pills/day',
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
                const SizedBox(height: 16),

                TextFormField(
                  controller: _purchaseController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Purchase Batch Size * (Pills per Pack)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  validator: (val) {
                    final parsed = int.tryParse(val ?? '');
                    if (parsed == null || parsed <= 0) return 'Must be >= 1';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Special Instructions
                TextFormField(
                  controller: _instructionsController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Special Instructions (Optional)',
                    hintText: 'e.g., Take with warm water before meals.',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                const SizedBox(height: 16),

                // Duration Type Switch
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ongoing Treatment',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text(
                            'No predefined end date',
                            style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                          ),
                        ],
                      ),
                      Switch(
                        value: _isOngoing,
                        onChanged: (val) {
                          setState(() {
                            _isOngoing = val;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Date Picker Selectors
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.calendar_month_outlined, color: Color(0xFF0747A6)),
                      label: Text(
                        'Starts: ${_startDate.toLocal().toIso8601String().substring(0, 10)}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0747A6)),
                      ),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _startDate,
                          firstDate: DateTime.now().subtract(const Duration(days: 365)),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          setState(() {
                            _startDate = picked;
                          });
                        }
                      },
                    ),
                    if (!_isOngoing)
                      TextButton.icon(
                        icon: const Icon(Icons.event_busy_outlined, color: Color(0xFFDE350B)),
                        label: Text(
                          _endDate == null
                              ? 'Tap to Set End Date'
                              : 'Ends: ${_endDate!.toLocal().toIso8601String().substring(0, 10)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFFDE350B)),
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _endDate ?? _startDate.add(const Duration(days: 7)),
                            firstDate: _startDate,
                            lastDate: _startDate.add(const Duration(days: 365)),
                          );
                          if (picked != null) {
                            setState(() {
                              _endDate = picked;
                            });
                          }
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 32),

                // Submit Button
                SizedBox(
                  height: 60,
                  width: double.infinity,
                  child: ElevatedButton(
                    key: const ValueKey('save_medication_submit'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00875A),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 1,
                    ),
                    child: const Text(
                      'SAVE CHANGES',
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                    ),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        final med = Medication(
                          id: widget.medicationId,
                          name: _nameController.text.trim(),
                          brandName: _brandController.text.trim().isEmpty ? null : _brandController.text.trim(),
                          dosage: _dosageController.text.trim().isEmpty ? null : _dosageController.text.trim(),
                          frequency: _reminderTimes.length == 1 ? 'Daily' : '${_reminderTimes.length} times raw',
                          times: _reminderTimes,
                          stock: int.parse(_stockController.text),
                          dailyUsage: int.parse(_dailyCtrl.text),
                          purchaseQty: int.parse(_purchaseController.text),
                          patientId: 'self',
                          instructions: _instructionsController.text.trim().isEmpty ? null : _instructionsController.text.trim(),
                          startDate: _startDate,
                          isOngoing: _isOngoing,
                          endDate: _isOngoing ? null : _endDate,
                        );

                        ref.read(medicationProvider.notifier).editMedication(med);
                        Navigator.of(context).pop();

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Successfully updated ${med.name}'),
                            backgroundColor: const Color(0xFF00875A),
                          ),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
