import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/profile_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    final authUser = ref.watch(authProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text(ref.read(apiClientProvider).getErrorMessage(error))),
        data: (profile) => ListView(padding: const EdgeInsets.all(20), children: [
          const CircleAvatar(radius: 42, backgroundColor: AppTheme.indigo, child: Icon(Icons.person, size: 44, color: Colors.white)),
          const SizedBox(height: 14),
          Text(profile?.name ?? authUser?.name ?? '', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          Text(profile?.email ?? authUser?.email ?? '', textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.outline)),
          const SizedBox(height: 24),
          ListTile(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Theme.of(context).dividerColor)), leading: const Icon(Icons.edit_outlined), title: const Text('Update name'), trailing: const Icon(Icons.chevron_right), onTap: () => showNameDialog(context, ref, profile?.name ?? '')),
          const SizedBox(height: 10),
          ListTile(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Theme.of(context).dividerColor)), leading: const Icon(Icons.password), title: const Text('Change password'), trailing: const Icon(Icons.chevron_right), onTap: () => showPasswordDialog(context, ref)),
          const SizedBox(height: 10),
          ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.red.withValues(alpha: 0.25))),
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () => showLogoutDialog(context, ref),
          ),
        ]),
      ),
    );
  }

  void showNameDialog(BuildContext context, WidgetRef ref, String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(context: context, builder: (_) => AlertDialog(title: const Text('Update name'), content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Full name')), actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: () async {
        try {
          await ref.read(profileProvider.notifier).updateName(controller.text.trim());
          await ref.read(authProvider.notifier).restoreSession();
          if (context.mounted) Navigator.pop(context);
        } catch (error) {
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ref.read(apiClientProvider).getErrorMessage(error))));
        }
      }, child: const Text('Save')),
    ]));
  }

  void showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.logout, color: Colors.red),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout from GetFly Tasks?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(dialogContext);
              await ref.read(authProvider.notifier).logout();
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void showPasswordDialog(BuildContext context, WidgetRef ref) {
    final current = TextEditingController();
    final next = TextEditingController();
    final confirm = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(title: const Text('Change password'), content: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: current, obscureText: true, decoration: const InputDecoration(labelText: 'Current password')),
      const SizedBox(height: 12),
      TextField(controller: next, obscureText: true, decoration: const InputDecoration(labelText: 'New password')),
      const SizedBox(height: 12),
      TextField(controller: confirm, obscureText: true, decoration: const InputDecoration(labelText: 'Confirm new password')),
    ]), actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: () async {
        if (next.text != confirm.text) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('New passwords do not match')));
          return;
        }
        if (next.text.length < 8) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('New password must be at least 8 characters')));
          return;
        }
        try {
          await ref.read(profileProvider.notifier).changePassword(current.text, next.text);
          if (context.mounted) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password changed')));
          }
        } catch (error) {
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ref.read(apiClientProvider).getErrorMessage(error))));
        }
      }, child: const Text('Change')),
    ]));
  }
}
