import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../features/subscription/subscription_controller.dart';

class VideoScreen extends ConsumerWidget {
  const VideoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sub = ref.watch(subscriptionControllerProvider).valueOrNull;
    final hasAccess = sub?.isPro == true;

    return Scaffold(
      appBar: AppBar(title: const Text('Video lectures')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Free samples for Basic plan. Pro Monthly or Pro Yearly unlocks the full course.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.ondemand_video),
                title: const Text('Intro clip — free'),
                subtitle: const Text('2 min overview (placeholder)'),
                trailing: const Icon(Icons.play_arrow),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Demo: would open free intro player.')),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.video_library,
                  color: hasAccess ? null : Theme.of(context).disabledColor,
                ),
                title: const Text('Full course — premium'),
                subtitle: Text(
                  hasAccess
                      ? 'Unlocked in this demo build'
                      : 'Subscribe to watch (or use subscription demo toggle)',
                ),
                trailing: hasAccess ? const Icon(Icons.play_arrow) : const Icon(Icons.lock_outline),
                onTap: () {
                  if (hasAccess) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Demo: would open premium stream.')),
                    );
                  } else {
                    context.push('/home/subscription');
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
