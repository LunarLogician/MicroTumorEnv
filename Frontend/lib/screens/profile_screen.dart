import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/platform_ui.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final role = ref.watch(userRoleProvider);
    final name = user?.userMetadata?['full_name']?.toString().trim();
    final displayName =
        name == null || name.isEmpty ? 'TME-Insight user' : name;
    final initials = displayName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    return PlatformPage(
      title: 'Profile & Security',
      subtitle: 'Account identity, RBAC permissions, and session details',
      maxWidth: 920,
      scrollable: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionPanel(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: AppPalette.primary.withValues(alpha: 0.2),
                  child: Text(
                    initials.isEmpty ? 'U' : initials,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppPalette.primaryLight,
                    ),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppPalette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.email ?? '',
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppPalette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _RoleChip(role: role),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SectionPanel(
            title: 'Access & Session Security',
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined,
                      color: AppPalette.secondary),
                  title: const Text('Account role'),
                  subtitle: Text(_roleDescription(role)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.lock_clock_outlined,
                      color: AppPalette.primaryLight),
                  title: const Text('Session security'),
                  subtitle: Text(user?.lastSignInAt == null
                      ? 'Authenticated with Supabase'
                      : 'Last sign-in: ${_formatDate(user!.lastSignInAt!)}'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => _confirmLogout(context, ref),
              icon: const Icon(Icons.logout, color: AppPalette.danger),
              label: const Text('Sign out',
                  style: TextStyle(color: AppPalette.danger)),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDate(String value) {
    final parsed = DateTime.tryParse(value)?.toLocal();
    return parsed == null ? value : parsed.toString().split('.')[0];
  }

  static String _roleDescription(String role) {
    if (role == 'admin') {
      return 'Platform oversight, analytics, and user management';
    }
    if (role == 'patient') return 'Read-only access to your record and reports';
    return 'Patient care, biopsy analysis, and clinical reporting';
  }

  static Future<void> _confirmLogout(
      BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out'),
        content:
            const Text('Sign out of TME-Insight on this device?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }
}

class _RoleChip extends StatelessWidget {
  final String role;
  const _RoleChip({required this.role});

  @override
  Widget build(BuildContext context) {
    final color = role == 'admin'
        ? AppPalette.warning
        : role == 'patient'
            ? AppPalette.secondary
            : AppPalette.primaryLight;
    return StatusBadge(
      label: role.toUpperCase(),
      color: color,
    );
  }
}
