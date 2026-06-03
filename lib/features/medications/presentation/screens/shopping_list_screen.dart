import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/medication_notifier.dart';

class ShoppingListScreen extends ConsumerWidget {
  const ShoppingListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(medicationProvider);
    final medications = state.medications;

    // Filter to show ONLY medicines whose stock reaches refill threshold (days <= 7)
    final shoppingNeeded = medications.where((m) => m.daysRemaining <= 7).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pharmacy Shopping',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 26),
        ),
      ),
      body: shoppingNeeded.isEmpty
          ? _buildAllRefilledSuccessCard(context)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  color: const Color(0xFF0747A6).withOpacity(0.06),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.shopping_cart_outlined, color: Color(0xFF0747A6)),
                      const SizedBox(width: 8),
                      Text(
                        '${shoppingNeeded.length} Medicines need purchasing now',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF0747A6)),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: shoppingNeeded.length,
                    itemBuilder: (context, index) {
                      final med = shoppingNeeded[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                          side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Name + Brand Row
                                    Text(
                                      med.name,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    if (med.brandName != null && med.brandName!.isNotEmpty)
                                      Text(
                                        med.brandName!,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                    if (med.dosage != null && med.dosage!.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      _badgeLabel(med.dosage!),
                                    ],
                                    const SizedBox(height: 12),
                                    // Required Buy quantity
                                    Text(
                                      'Buy: ${med.purchaseQty} Tablets',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF00875A), // Emerald green highlight for buy target
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Big Toggle button to mark as Bought and refill virtual levels instantly
                              SizedBox(
                                height: 60,
                                width: 120,
                                child: ElevatedButton.icon(
                                  key: ValueKey('buy_complete_btn_${med.id}'),
                                  icon: const Icon(Icons.check_circle_outline, size: 20),
                                  label: const Text('BOUGHT'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF00875A),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                  ),
                                  onPressed: () {
                                    ref.read(medicationProvider.notifier).refillStock(med.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Successfully replenished stock of ${med.name} with ${med.purchaseQty} pills.'),
                                        backgroundColor: const Color(0xFF00875A),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  },
                                ),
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

  Widget _badgeLabel(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.blueGrey),
      ),
    );
  }

  Widget _buildAllRefilledSuccessCard(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFBBF7D0), width: 4),
              ),
              child: const Icon(Icons.done_all_rounded, size: 60, color: Color(0xFF15803D)),
            ),
            const SizedBox(height: 20),
            const Text(
              '🎉 Shopping list empty!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF15803D)),
            ),
            const SizedBox(height: 8),
            const Text(
              'All medication stock level checks are safe. No purchases required currently.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.grey, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
