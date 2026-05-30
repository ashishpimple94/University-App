import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/payments/entitlement_controller.dart';

class PaywallScreen extends ConsumerWidget {
  const PaywallScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unlockedAsync = ref.watch(paidNotesUnlockedProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Unlock Paid Notes')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Paid notes security', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              const Text(
                'This is a demo unlock switch.\n'
                'For digital content on Play Store, use Google Play Billing.\n'
                'Next step: in_app_purchase + server-side verification + Firestore/Storage rules.',
              ),
              const SizedBox(height: 16),
              unlockedAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error: $e'),
                data: (unlocked) {
                  return Card(
                    child: SwitchListTile(
                      title: const Text('Paid Notes Unlocked'),
                      subtitle: Text(unlocked ? 'Unlocked' : 'Locked'),
                      value: unlocked,
                      onChanged: (v) async {
                        await ref.read(paidNotesUnlockedProvider.notifier).setUnlocked(v);
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

