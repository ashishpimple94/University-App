import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../features/auth/auth_controller.dart';
import '../../../features/profile/profile.dart';
import '../../../features/profile/profile_controller.dart';
import '../../../features/subscription/subscription_controller.dart';

class ProfileFormScreen extends ConsumerStatefulWidget {
  const ProfileFormScreen({super.key});

  @override
  ConsumerState<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends ConsumerState<ProfileFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _city = TextEditingController();
  final _college = TextEditingController();
  final _batch = TextEditingController();
  bool _prefilled = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _college.dispose();
    _batch.dispose();
    super.dispose();
  }

  void _prefillIfNeeded(Profile p) {
    if (_prefilled) return;
    _prefilled = true;
    _name.text = p.name;
    _city.text = p.city;
    _college.text = p.collegeName;
    _batch.text = p.batch;
  }

  bool _isOnboarding(Profile? profile) =>
      profile == null || !profile.isComplete;

  Future<void> _save({required bool onboarding}) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final profile = Profile(
      name: _name.text.trim(),
      city: _city.text.trim(),
      collegeName: _college.text.trim(),
      batch: _batch.text.trim(),
    );

    try {
      await ref.read(profileControllerProvider.notifier).save(profile);
      if (!mounted) return;

      if (onboarding) {
        final hasPlan =
            ref.read(subscriptionControllerProvider).valueOrNull?.hasChosenPlan ??
                false;
        if (!hasPlan) {
          context.go('/choose-plan');
        } else {
          context.go('/home');
        }
      } else if (context.canPop()) {
        final messenger = ScaffoldMessenger.of(context);
        context.pop();
        messenger.showSnackBar(
          const SnackBar(content: Text('Profile updated')),
        );
      } else {
        context.go('/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileControllerProvider);
    final auth = ref.watch(authControllerProvider).valueOrNull;
    final sub = ref.watch(subscriptionControllerProvider).valueOrNull;
    final scheme = Theme.of(context).colorScheme;

    return profileAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, size: 48, color: scheme.error),
                const SizedBox(height: 12),
                Text('Could not load profile', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text('$e', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () =>
                      ref.read(profileControllerProvider.notifier).load(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (profile) {
        _prefillIfNeeded(profile);
        final onboarding = _isOnboarding(profile);
        final canGoBack = !onboarding && context.canPop();

        return Scaffold(
          appBar: AppBar(
            title: Text(onboarding ? 'Complete profile' : 'My profile'),
            automaticallyImplyLeading: canGoBack,
            leading: canGoBack
                ? IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => context.pop(),
                  )
                : null,
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _ProfileHeaderCard(
                  name: profile.name.isNotEmpty ? profile.name : 'Student',
                  identifier: auth?.identifier,
                  planLabel: sub?.tierLabel ?? '—',
                  planStatus: sub?.statusText ?? '',
                  isPro: sub?.isPro ?? false,
                ),
                if (!onboarding) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.workspace_premium_outlined),
                      title: const Text('Subscription plan'),
                      subtitle: Text(sub?.statusText ?? 'Not set'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push('/home/subscription'),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                if (onboarding)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      'Fill your details to continue using the app.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _Field(
                        controller: _name,
                        label: 'Full name',
                        icon: Icons.badge_outlined,
                        hint: 'e.g. Rahul Sharma',
                        validator: (v) =>
                            (v ?? '').trim().isEmpty ? 'Name is required' : null,
                      ),
                      const SizedBox(height: 14),
                      _Field(
                        controller: _city,
                        label: 'City',
                        icon: Icons.location_city_outlined,
                        hint: 'e.g. Pune',
                        validator: (v) =>
                            (v ?? '').trim().isEmpty ? 'City is required' : null,
                      ),
                      const SizedBox(height: 14),
                      _Field(
                        controller: _college,
                        label: 'College / institution',
                        icon: Icons.school_outlined,
                        hint: 'e.g. MIT College of Engineering',
                        validator: (v) => (v ?? '').trim().isEmpty
                            ? 'College is required'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      _Field(
                        controller: _batch,
                        label: 'Batch year',
                        icon: Icons.calendar_today_outlined,
                        hint: 'e.g. 2023–2026',
                        validator: (v) =>
                            (v ?? '').trim().isEmpty ? 'Batch is required' : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: _saving ? null : () => _save(onboarding: onboarding),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : Text(
                          onboarding ? 'Save & continue' : 'Save changes',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
                if (!onboarding) ...[
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: canGoBack ? () => context.pop() : () => context.go('/home'),
                    child: const Text('Back to home'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({
    required this.name,
    required this.identifier,
    required this.planLabel,
    required this.planStatus,
    required this.isPro,
  });

  final String name;
  final String? identifier;
  final String planLabel;
  final String planStatus;
  final bool isPro;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'S';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: scheme.primaryContainer,
              child: Text(
                initial,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: scheme.onPrimaryContainer,
                    ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  if (identifier != null && identifier!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      identifier!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: [
                      Chip(
                        label: Text(
                          isPro ? 'Pro' : 'Basic',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        backgroundColor: isPro
                            ? scheme.primaryContainer
                            : scheme.surfaceContainerHighest,
                      ),
                      Text(
                        planLabel,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ],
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

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    required this.icon,
    required this.hint,
    required this.validator,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String hint;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      ),
    );
  }
}
