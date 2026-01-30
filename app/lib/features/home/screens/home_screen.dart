// Home Screen
// Main dashboard screen (placeholder for now)

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../auth/providers/auth_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('GoalMate'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) {
                context.go('/auth/login');
              }
            },
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (user?.avatarUrl != null)
                CircleAvatar(
                  radius: 50,
                  backgroundImage: NetworkImage(user!.avatarUrl!),
                )
              else
                CircleAvatar(
                  radius: 50,
                  child: Text(
                    user?.name.substring(0, 1).toUpperCase() ?? 'U',
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
              const SizedBox(height: 24),
              Text(
                'Welcome, ${user?.name ?? 'User'}!',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                user?.email ?? '',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 48),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Phase 01 Complete!',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Core authentication system is now functional. Future phases will add:',
                      ),
                      const SizedBox(height: 8),
                      const ListTile(
                        leading: Icon(Icons.chat_bubble_outline),
                        title: Text('AI Chat Interface'),
                        dense: true,
                      ),
                      const ListTile(
                        leading: Icon(Icons.note_outlined),
                        title: Text('Notes Management'),
                        dense: true,
                      ),
                      const ListTile(
                        leading: Icon(Icons.task_outlined),
                        title: Text('Task Management'),
                        dense: true,
                      ),
                      const ListTile(
                        leading: Icon(Icons.restaurant_menu_outlined),
                        title: Text('Diet Tracking'),
                        dense: true,
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.analytics_outlined, color: Colors.blue),
                        title: const Text('View Analytics Dashboard', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                        trailing: const Icon(Icons.chevron_right, color: Colors.blue),
                        onPressed: () => context.push('/analytics'),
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
