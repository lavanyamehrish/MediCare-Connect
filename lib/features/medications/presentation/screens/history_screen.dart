import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/medication_notifier.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(medicationProvider);
    final logs = state.logs;

    final sortedLogs = List.of(logs)
      ..sort((a, b) => b.scheduledTime.compareTo(a.scheduledTime)); // reverse chronological

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Dose History',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 26),
        ),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : sortedLogs.isEmpty
              ? _buildEmptyHistoryState(context)
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: sortedLogs.length,
                  itemBuilder: (context, index) {
                    final log = sortedLogs[index];

                    Color statusColor = Colors.grey;
                    IconData icon = Icons.help_outline;

                    if (log.status == 'taken') {
                      statusColor = const Color(0xFF00875A); // Emerald green
                      icon = Icons.check_circle_rounded;
                    } else if (log.status == 'skipped') {
                      statusColor = const Color(0xFFDE350B); // Red
                      icon = Icons.cancel_rounded;
                    } else if (log.status == 'snoozed') {
                      statusColor = const Color(0xFFFFAB00); // Amber
                      icon = Icons.snooze_rounded;
                    }

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(color: statusColor.withOpacity(0.3), width: 1.5),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: statusColor.withOpacity(0.1),
                              child: Icon(icon, color: statusColor, size: 24),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    log.medName,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Dose: ${log.dosage}',
                                    style: TextStyle(fontSize: 14, color: Colors.grey[700], fontWeight: FontWeight.bold),
                                  ),
                                  if (log.actionTime != null)
                                    Text(
                                      'Recorded: ${log.actionTime!.toLocal().toIso8601String().substring(11, 16)}',
                                      style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                                    ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  log.status.toUpperCase(),
                                  style: TextStyle(
                                    color: statusColor,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                  ),
                                ),
                                if (log.snoozeCount > 0)
                                  Text(
                                    'Snoozed: ${log.snoozeCount}x',
                                    style: TextStyle(fontSize: 12, color: Colors.orange[800], fontWeight: FontWeight.bold),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildEmptyHistoryState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_toggle_off_rounded, size: 72, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text(
            'No History Logged Yet',
            style: TextStyle(fontSize: 18, color: Colors.blueGrey, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          const Text(
            'Your taken and skipped dosages will display here.',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
