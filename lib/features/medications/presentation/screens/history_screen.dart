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

    // Compute adherence percentage
    final totalLogs = logs.length;
    final takenLogs = logs.where((l) => l.status == 'taken').length;
    final int adherence = totalLogs == 0 ? 100 : ((takenLogs / totalLogs) * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Dose History',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 26),
        ),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Adherence Card at Top
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Card(
                    elevation: 0,
                    color: const Color(0xFF0747A6).withOpacity(0.05),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                      side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0747A6).withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.insights_rounded,
                              color: Color(0xFF0747A6),
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Adherence Score',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blueGrey,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$adherence%',
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF0747A6),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Optional status indicator
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: adherence >= 85
                                  ? const Color(0xFFDEF7EC)
                                  : adherence >= 70
                                      ? const Color(0xFFFEF3C7)
                                      : const Color(0xFFFDE8E8),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              adherence >= 85
                                  ? 'Excellent'
                                  : adherence >= 70
                                      ? 'Good'
                                      : 'Needs Work',
                              style: TextStyle(
                                color: adherence >= 85
                                    ? const Color(0xFF03543F)
                                    : adherence >= 70
                                        ? const Color(0xFF92400E)
                                        : const Color(0xFF9B1C1C),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Main Scrollable List of Logs
                Expanded(
                  child: sortedLogs.isEmpty
                      ? _buildEmptyHistoryState(context)
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: sortedLogs.length,
                          itemBuilder: (context, index) {
                            final log = sortedLogs[index];

                            Color statusColor = Colors.grey;
                            String statusLabel = log.status.toUpperCase();
                            IconData icon = Icons.help_outline;

                            if (log.status == 'taken') {
                              statusColor = const Color(0xFF00875A); // Emerald green
                              statusLabel = 'TAKEN';
                              icon = Icons.check_circle_rounded;
                            } else if (log.status == 'skipped') {
                              statusColor = const Color(0xFFDE350B); // Red
                              statusLabel = 'SKIPPED';
                              icon = Icons.cancel_rounded;
                            } else if (log.status == 'snoozed') {
                              statusColor = const Color(0xFFFFAB00); // Amber
                              statusLabel = 'SNOOZED';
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
                                            style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.grey[700],
                                                fontWeight: FontWeight.bold),
                                          ),
                                          const SizedBox(height: 4),
                                          // Display Scheduled Time or Recorded/Action Time
                                          // Make sure it displays date as well as time beautifully
                                          Text(
                                            'Time: ${_formatDateTime(log.actionTime ?? log.scheduledTime)}',
                                            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                                          ),
                                          if (log.status == 'skipped' && log.skipReason != null) ...[
                                            const SizedBox(height: 6),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFDE8E8),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                'Reason: ${log.skipReason}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF9B1C1C),
                                                ),
                                              ),
                                            ),
                                          ],
                                          if (log.status == 'snoozed' && log.snoozeMinutes != null) ...[
                                            const SizedBox(height: 6),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFEF3C7),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                'Duration: ${log.snoozeMinutes} Minutes',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF92400E),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: statusColor.withOpacity(0.12),
                                            borderRadius: BorderRadius.circular(30),
                                          ),
                                          child: Text(
                                            statusLabel,
                                            style: TextStyle(
                                              color: statusColor,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                        if (log.snoozeCount > 0 && log.status != 'snoozed') ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            'Snoozed: ${log.snoozeCount}x',
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.orange[800],
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  String _formatDateTime(DateTime dt) {
    final localDt = dt.toLocal();
    final year = localDt.year;
    final month = localDt.month.toString().padLeft(2, '0');
    final day = localDt.day.toString().padLeft(2, '0');
    
    int hour = localDt.hour;
    final ampm = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    final hourStr = hour.toString().padLeft(2, '0');
    final minStr = localDt.minute.toString().padLeft(2, '0');

    return '$year-$month-$day $hourStr:$minStr $ampm';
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
            'Your taken, snoozed, and skipped dosages will display here.',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
