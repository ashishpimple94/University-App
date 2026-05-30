import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../features/subscription/subscription_controller.dart';
import '../../../features/subscription/subscription_plan.dart';
import '../../theme/app_palette.dart';

/// Shown once after login + profile — user picks Basic (free) or Pro plan.
class PlanSelectionScreen extends ConsumerStatefulWidget {
  const PlanSelectionScreen({super.key});

  @override
  ConsumerState<PlanSelectionScreen> createState() => _PlanSelectionScreenState();
}

class _PlanSelectionScreenState extends ConsumerState<PlanSelectionScreen> {
  SubscriptionPlan? _selected;
  bool _saving = false;

  Future<void> _confirm() async {
    final plan = _selected;
    if (plan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a plan to continue')),
      );
      return;
    }
    setState(() => _saving = true);
    await ref.read(subscriptionControllerProvider.notifier).selectPlan(plan);
    if (!mounted) return;
    setState(() => _saving = false);
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Choose your plan',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Optional — pick what fits you. You can change this later from Home → Subscription.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                    ),
                    const SizedBox(height: 28),
                    _PlanOptionCard(
                      plan: SubscriptionPlan.free,
                      selected: _selected == SubscriptionPlan.free,
                      icon: Icons.person_outline_rounded,
                      accent: scheme.outline,
                      features: const [
                        'Live exams from admin',
                        'Demo MCQ practice',
                        'Free PDF samples',
                      ],
                      onTap: () => setState(() => _selected = SubscriptionPlan.free),
                    ),
                    const SizedBox(height: 14),
                    _PlanOptionCard(
                      plan: SubscriptionPlan.monthly,
                      selected: _selected == SubscriptionPlan.monthly,
                      icon: Icons.bolt_rounded,
                      accent: AppPalette.vividIndigo,
                      recommended: false,
                      features: const [
                        'Everything in Basic',
                        'Premium PDF library',
                        'Full video course',
                      ],
                      onTap: () => setState(() => _selected = SubscriptionPlan.monthly),
                    ),
                    const SizedBox(height: 14),
                    _PlanOptionCard(
                      plan: SubscriptionPlan.yearly,
                      selected: _selected == SubscriptionPlan.yearly,
                      icon: Icons.workspace_premium_rounded,
                      accent: AppPalette.vividPink,
                      recommended: true,
                      features: const [
                        'All Pro Monthly features',
                        'Save vs monthly',
                        'Best for serious prep',
                      ],
                      onTap: () => setState(() => _selected = SubscriptionPlan.yearly),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(
                    onPressed: _saving ? null : _confirm,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            _selected == null
                                ? 'Continue with selected plan'
                                : 'Continue with ${_selected!.title}',
                          ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: _saving
                        ? null
                        : () async {
                            await ref
                                .read(subscriptionControllerProvider.notifier)
                                .selectPlan(SubscriptionPlan.free);
                            if (context.mounted) context.go('/home');
                          },
                    child: const Text('Skip for now — use Basic (Free)'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanOptionCard extends StatelessWidget {
  const _PlanOptionCard({
    required this.plan,
    required this.selected,
    required this.icon,
    required this.accent,
    required this.features,
    required this.onTap,
    this.recommended = false,
  });

  final SubscriptionPlan plan;
  final bool selected;
  final IconData icon;
  final Color accent;
  final List<String> features;
  final VoidCallback onTap;
  final bool recommended;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isPro = plan.isPro;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? accent : scheme.outlineVariant.withValues(alpha: 0.6),
              width: selected ? 2.5 : 1,
            ),
            color: selected ? accent.withValues(alpha: 0.08) : scheme.surface,
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.2),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: accent, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              plan.title,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            if (recommended) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: accent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'Popular',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          plan.priceLabel,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                                color: isPro ? accent : scheme.onSurface,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked,
                    color: selected ? accent : scheme.outlineVariant,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                plan.subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 12),
              ...features.map(
                (f) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Icon(Icons.check_rounded, size: 16, color: accent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          f,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
