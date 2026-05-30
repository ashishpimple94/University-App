import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../features/auth/auth_controller.dart';
import '../../../features/profile/profile_controller.dart';
import '../../../features/subscription/subscription_controller.dart';
import '../../theme/app_palette.dart';
import '../../widgets/section_header.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _search = TextEditingController();
  int? _phaseIndex;

  static const _subjects = [
    ('Physics', Icons.bubble_chart_outlined),
    ('Chemistry', Icons.science_outlined),
    ('Mathematics', Icons.functions),
    ('Biology', Icons.biotech_outlined),
    ('English', Icons.translate),
    ('Logical reasoning', Icons.psychology_outlined),
    ('General knowledge', Icons.public),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _initial(String? name) {
    final n = (name ?? '').trim();
    if (n.isEmpty) return 'S';
    return n[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider).valueOrNull;
    final profile = ref.watch(profileControllerProvider).valueOrNull;
    final sub = ref.watch(subscriptionControllerProvider).valueOrNull;
    final scheme = Theme.of(context).colorScheme;

    final displayName =
        profile?.name.isNotEmpty == true ? profile!.name : 'Student';

    final q = _search.text.trim().toLowerCase();
    final filtered = q.isEmpty
        ? _subjects
        : _subjects.where((s) => s.$1.toLowerCase().contains(q)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Study hub'),
        actions: [
          IconButton.filledTonal(
            onPressed: () => context.push('/home/profile'),
            icon: const Icon(Icons.person_outline),
            tooltip: 'My profile',
          ),
          IconButton(
            onPressed: () async {
              await ref.read(profileControllerProvider.notifier).clear();
              await ref.read(authControllerProvider.notifier).signOut();
            },
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: _HomeHero(
                displayName: displayName,
                initial: _initial(profile?.name),
                subscription: sub,
                greetingLine: auth != null ? 'Keep your streak going.' : null,
                onProfileTap: () => context.push('/home/profile'),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        colors: [
                          AppPalette.vividIndigo,
                          AppPalette.vividPink,
                          AppPalette.vividCyan,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppPalette.vividIndigo.withValues(alpha: 0.28),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(2.5),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        borderRadius: BorderRadius.circular(21.5),
                      ),
                      child: TextField(
                        controller: _search,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Search subjects, topics…',
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: AppPalette.vividIndigo,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SectionHeader(
                    eyebrow: 'Explore',
                    title: 'Subjects',
                    subtitle: 'Tap a subject to jump into materials (demo).',
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (var i = 0; i < filtered.length; i++)
                        ActionChip(
                          avatar: Icon(
                            filtered[i].$2,
                            size: 18,
                            color: AppPalette.actionPairs[i % AppPalette.actionPairs.length][0],
                          ),
                          label: Text(filtered[i].$1),
                          backgroundColor: AppPalette.chipPastels[i % AppPalette.chipPastels.length],
                          side: BorderSide(
                            color: AppPalette.actionPairs[i % AppPalette.actionPairs.length][0]
                                .withValues(alpha: 0.4),
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Opening ${filtered[i].$1} (demo)'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const SectionHeader(
                    eyebrow: 'Plan',
                    title: 'Your phase',
                    subtitle: 'Choose where you are in the syllabus.',
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: List.generate(3, (i) {
                      final labels = ['Phase 1', 'Phase 2', 'Phase 3'];
                      final selected = _phaseIndex == i;
                      return FilterChip(
                        selected: selected,
                        showCheckmark: false,
                        selectedColor: AppPalette.vividIndigo.withValues(alpha: 0.22),
                        checkmarkColor: AppPalette.vividIndigo,
                        avatar: Icon(
                          selected ? Icons.check_circle : Icons.flag_outlined,
                          size: 18,
                          color: selected ? AppPalette.vividIndigo : scheme.onSurfaceVariant,
                        ),
                        label: Text(labels[i]),
                        side: BorderSide(
                          color: selected
                              ? AppPalette.vividIndigo.withValues(alpha: 0.65)
                              : scheme.outlineVariant.withValues(alpha: 0.7),
                        ),
                        onSelected: (v) => setState(() => _phaseIndex = v ? i : null),
                      );
                    }),
                  ),
                  const SizedBox(height: 22),
                  const SectionHeader(
                    eyebrow: 'Learn',
                    title: 'Quick actions',
                    subtitle: 'Documents, video, tests & tools.',
                  ),
                  // Live Exams banner — prominent entry point
                  _LiveExamsBanner(
                    onTap: () => context.go('/home/exams'),
                  ),
                  const SizedBox(height: 14),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final cross = width >= 560 ? 3 : 2;
                      return GridView.count(
                        crossAxisCount: cross,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 1.05,
                        children: [
                          _ActionCard(
                            index: 0,
                            title: 'Document',
                            subtitle: 'Notes, MCQ, PYQ',
                            icon: Icons.folder_special_rounded,
                            onTap: () => context.go('/home/document'),
                          ),
                          _ActionCard(
                            index: 1,
                            title: 'Video',
                            subtitle: 'Demo & premium',
                            icon: Icons.play_circle_fill_rounded,
                            onTap: () => context.go('/home/video'),
                          ),
                          _ActionCard(
                            index: 2,
                            title: 'MCQ Practice',
                            subtitle: 'Demo sets',
                            icon: Icons.quiz,
                            onTap: () => context.go('/home/document/mcq'),
                          ),
                          _ActionCard(
                            index: 3,
                            title: 'PDF library',
                            subtitle: 'First PDF free',
                            icon: Icons.picture_as_pdf_rounded,
                            onTap: () => context.go('/home/pdf-library'),
                          ),
                          _ActionCard(
                            index: 4,
                            title: 'Interview',
                            subtitle: 'HR & technical',
                            icon: Icons.record_voice_over_rounded,
                            onTap: () => context.go('/home/interview'),
                          ),
                          _ActionCard(
                            index: 5,
                            title: 'Analytics',
                            subtitle: 'Scores & accuracy',
                            icon: Icons.insights_rounded,
                            onTap: () => context.go('/home/analytics'),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 22),
                  const SectionHeader(
                    eyebrow: 'Account',
                    title: 'Subscription & billing',
                  ),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: scheme.tertiaryContainer,
                            child: Icon(
                              Icons.person_rounded,
                              color: scheme.onTertiaryContainer,
                            ),
                          ),
                          title: const Text('My profile'),
                          subtitle: Text(
                            profile?.name.isNotEmpty == true
                                ? profile!.name
                                : 'View & edit your details',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.push('/home/profile'),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: scheme.primaryContainer,
                            child: Icon(
                              Icons.workspace_premium_rounded,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                          title: const Text('Subscription plans'),
                          subtitle: const Text('Basic · Pro Monthly · Pro Yearly'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.go('/home/subscription'),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: scheme.secondaryContainer,
                            child: Icon(
                              Icons.lock_open_rounded,
                              color: scheme.onSecondaryContainer,
                            ),
                          ),
                          title: const Text('Unlock paid notes'),
                          subtitle: const Text('Demo paywall toggle'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.go('/home/paywall'),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: scheme.tertiaryContainer,
                            child: Icon(
                              Icons.admin_panel_settings_outlined,
                              color: scheme.onTertiaryContainer,
                            ),
                          ),
                          title: const Text('Admin'),
                          subtitle: const Text('PIN-protected demo'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.go('/home/admin'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const SectionHeader(
                    eyebrow: 'More',
                    title: 'Coming up',
                  ),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.school_rounded),
                          title: const Text('Courses'),
                          subtitle: const Text('Structured tracks'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _soon(context),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.chat_bubble_outline_rounded),
                          title: const Text('Chats'),
                          subtitle: const Text('Peer & mentor'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _soon(context),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.auto_stories_rounded),
                          title: const Text('Free demo notes'),
                          subtitle: const Text('Sample notes'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.go('/home/document/notes'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _soon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Coming soon'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

class _HomeHero extends StatelessWidget {
  const _HomeHero({
    required this.displayName,
    required this.initial,
    required this.subscription,
    this.greetingLine,
    this.onProfileTap,
  });

  final String displayName;
  final String initial;
  final SubscriptionState? subscription;
  final String? greetingLine;
  final VoidCallback? onProfileTap;

  static const _onHero = Colors.white;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: AppPalette.heroGradient,
        boxShadow: [
          BoxShadow(
            color: AppPalette.heroShadowTint(scheme).withValues(alpha: 0.42),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
          BoxShadow(
            color: AppPalette.vividOrange.withValues(alpha: 0.18),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onProfileTap,
                    customBorder: const CircleBorder(),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: _onHero.withValues(alpha: 0.45), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 30,
                        backgroundColor: _onHero.withValues(alpha: 0.22),
                        child: Text(
                          initial,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: _onHero,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                if (subscription != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: _onHero.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: _onHero.withValues(alpha: 0.45)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          subscription!.isPro
                              ? Icons.verified_rounded
                              : Icons.person_outline_rounded,
                          size: 18,
                          color: _onHero,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          subscription!.homeBadgeLabel,
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: _onHero,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Hello,',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: _onHero.withValues(alpha: 0.92),
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              displayName,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: _onHero,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
            ),
            if (subscription != null) ...[
              const SizedBox(height: 8),
              Text(
                subscription!.statusText,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: _onHero.withValues(alpha: 0.92),
                      height: 1.35,
                    ),
              ),
            ],
            if (greetingLine != null) ...[
              const SizedBox(height: 10),
              Text(
                greetingLine!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _onHero.withValues(alpha: 0.85),
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LiveExamsBanner extends StatelessWidget {
  const _LiveExamsBanner({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF6366F1), Color(0xFF8B5CF6), Color(0xFF06B6D4)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6366F1).withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.assignment_turned_in_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Live Exams',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.3,
                        ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'PDF-extracted MCQ exams — tap to start',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.4),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.play_arrow_rounded, color: Colors.white, size: 16),
                  SizedBox(width: 4),
                  Text(
                    'Start',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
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

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.index,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final int index;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pair = AppPalette.actionPairs[index % AppPalette.actionPairs.length];
    final a = pair[0];
    final b = pair[1];
    final shadow = Color.lerp(a, Colors.black, 0.55)!.withValues(alpha: 0.12);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: Color.lerp(scheme.surface, a, 0.06),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: a.withValues(alpha: 0.35),
            ),
            boxShadow: [
              BoxShadow(
                color: shadow,
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: a.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        a.withValues(alpha: 0.95),
                        b.withValues(alpha: 0.88),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: a.withValues(alpha: 0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 26),
                ),
                const Spacer(),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.2,
                        color: Color.lerp(scheme.onSurface, a, 0.12),
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.3,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
