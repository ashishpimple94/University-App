import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../features/subscription/subscription_controller.dart';
import '../../../features/subscription/subscription_plan.dart';

class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subAsync = ref.watch(subscriptionControllerProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Subscription')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Your plan',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Basic = free tier. Pro = premium PDFs & videos (demo — local only).',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 20),
              subAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (e, _) => Text('Error: $e'),
                data: (state) {
                  return Column(
                    children: [
                      Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: state.isPro
                                ? scheme.primaryContainer
                                : scheme.surfaceContainerHighest,
                            child: Icon(
                              state.isPro
                                  ? Icons.workspace_premium_rounded
                                  : Icons.person_outline,
                              color: state.isPro
                                  ? scheme.onPrimaryContainer
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                          title: Text(state.tierLabel),
                          subtitle: Text(state.statusText),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _ChangePlanTile(
                        plan: SubscriptionPlan.free,
                        current: state.plan,
                        onSelect: () => _select(ref, context, SubscriptionPlan.free),
                      ),
                      const SizedBox(height: 10),
                      _ChangePlanTile(
                        plan: SubscriptionPlan.monthly,
                        current: state.plan,
                        onSelect: () => _select(ref, context, SubscriptionPlan.monthly),
                      ),
                      const SizedBox(height: 10),
                      _ChangePlanTile(
                        plan: SubscriptionPlan.yearly,
                        current: state.plan,
                        recommended: true,
                        onSelect: () => _select(ref, context, SubscriptionPlan.yearly),
                      ),
                      const SizedBox(height: 24),
                      TextButton(
                        onPressed: () => context.push('/home/paywall'),
                        child: const Text('Paid notes unlock (legacy demo toggle)'),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _select(
    WidgetRef ref,
    BuildContext context,
    SubscriptionPlan plan,
  ) async {
    await ref.read(subscriptionControllerProvider.notifier).selectPlan(plan);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Plan updated: ${plan.title}')),
      );
    }
  }
}

class _ChangePlanTile extends StatelessWidget {
  const _ChangePlanTile({
    required this.plan,
    required this.current,
    required this.onSelect,
    this.recommended = false,
  });

  final SubscriptionPlan plan;
  final SubscriptionPlan current;
  final VoidCallback onSelect;
  final bool recommended;

  @override
  Widget build(BuildContext context) {
    final selected = plan == current;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      elevation: selected ? 1 : 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: ListTile(
        title: Row(
          children: [
            Text(plan.title, style: const TextStyle(fontWeight: FontWeight.w700)),
            if (recommended) ...[
              const SizedBox(width: 8),
              Text(
                'Popular',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                ),
              ),
            ],
          ],
        ),
        subtitle: Text('${plan.priceLabel} · ${plan.subtitle}'),
        trailing: selected
            ? Icon(Icons.check_circle, color: scheme.primary)
            : OutlinedButton(
                onPressed: onSelect,
                child: const Text('Switch'),
              ),
        onTap: selected ? null : onSelect,
      ),
    );
  }
}
