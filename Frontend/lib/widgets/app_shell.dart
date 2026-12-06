import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import 'platform_ui.dart';

class AppShell extends ConsumerWidget {
  final Widget child;
  final String location;

  const AppShell({
    super.key,
    required this.child,
    required this.location,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(userRoleProvider);
    final destinations = _destinationsForRole(role);

    var selectedIndex = destinations.indexWhere(
      (item) => location == item.path || location.startsWith('${item.path}/'),
    );
    if (selectedIndex < 0) selectedIndex = 0;

    if (!isDesktopWidth(context)) {
      return Scaffold(
        body: child,
        bottomNavigationBar: NavigationBar(
          backgroundColor: AppPalette.sidebar,
          indicatorColor: AppPalette.primary.withValues(alpha: 0.18),
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) =>
              context.go(destinations[index].path),
          destinations: destinations
              .map((item) => NavigationDestination(
                    icon: Icon(item.icon),
                    selectedIcon:
                        Icon(item.icon, color: AppPalette.primaryLight),
                    label: item.label,
                  ))
              .toList(),
        ),
      );
    }

    final user = ref.watch(currentUserProvider);
    final displayName =
        user?.userMetadata?['full_name']?.toString().trim().isNotEmpty == true
            ? user!.userMetadata!['full_name'].toString().trim()
            : (user?.email?.split('@').first ?? 'User');
    final currentDest = destinations[selectedIndex];

    return Scaffold(
      body: Row(
        children: [
          _DesktopSidebar(
            destinations: destinations,
            selectedIndex: selectedIndex,
            role: role,
            displayName: displayName,
            onSelect: (path) => context.go(path),
            onSignOut: () =>
                ref.read(authControllerProvider.notifier).logout(),
          ),
          Expanded(
            child: Column(
              children: [
                _DesktopTopBar(
                  sectionTitle: currentDest.label,
                  onNewBiopsy: role == 'clinician'
                      ? () => context.go('/upload')
                      : null,
                ),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static List<_Destination> _destinationsForRole(String role) {
    if (role == 'admin') {
      return const [
        _Destination('Overview', Icons.dashboard_outlined, '/dashboard'),
        _Destination('Users', Icons.manage_accounts_outlined, '/admin/users'),
        _Destination('Analytics', Icons.insights_outlined, '/analytics'),
        _Destination('Profile', Icons.person_outline, '/profile'),
      ];
    }
    if (role == 'patient') {
      return const [
        _Destination('My record', Icons.folder_shared_outlined, '/dashboard'),
        _Destination('Reports', Icons.description_outlined, '/reports'),
        _Destination('Profile', Icons.person_outline, '/profile'),
      ];
    }
    return const [
      _Destination('Home', Icons.grid_view_outlined, '/dashboard'),
      _Destination('Patients', Icons.folder_outlined, '/patients'),
      _Destination('New biopsy', Icons.center_focus_strong_outlined, '/upload'),
      _Destination('Reports', Icons.article_outlined, '/reports'),
      _Destination('Profile', Icons.tune_outlined, '/profile'),
    ];
  }
}

class _DesktopSidebar extends StatelessWidget {
  final List<_Destination> destinations;
  final int selectedIndex;
  final String role;
  final String displayName;
  final ValueChanged<String> onSelect;
  final VoidCallback onSignOut;

  const _DesktopSidebar({
    required this.destinations,
    required this.selectedIndex,
    required this.role,
    required this.displayName,
    required this.onSelect,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    final sectionLabel = role == 'admin'
        ? 'SYSTEM ADMIN'
        : role == 'patient'
            ? 'PATIENT RECORD'
            : 'TME WORKBENCH';

    return Container(
      width: 224,
      decoration: const BoxDecoration(
        color: AppPalette.sidebar,
        border: Border(right: BorderSide(color: AppPalette.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => context.go('/'),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppPalette.border)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppPalette.secondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'TME-INSIGHT',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppPalette.textPrimary,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'v2',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppPalette.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            child: Text(
              sectionLabel,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: AppPalette.textMuted,
                letterSpacing: 0.8,
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              itemCount: destinations.length,
              separatorBuilder: (_, __) => const SizedBox(height: 2),
              itemBuilder: (_, index) {
                final item = destinations[index];
                final selected = index == selectedIndex;
                return _SidebarNavItem(
                  label: item.label,
                  icon: item.icon,
                  selected: selected,
                  onTap: () => onSelect(item.path),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppPalette.textPrimary,
                        ),
                      ),
                      Text(
                        role.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppPalette.textMuted,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Sign out',
                  onPressed: onSignOut,
                  icon: const Icon(
                    Icons.logout,
                    size: 16,
                    color: AppPalette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarNavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SidebarNavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppPalette.surfaceElevated : Colors.transparent,
      borderRadius: BorderRadius.circular(5),
      child: InkWell(
        borderRadius: BorderRadius.circular(5),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            border: selected
                ? const Border(
                    left: BorderSide(color: AppPalette.primary, width: 2.5),
                  )
                : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 17,
                color: selected
                    ? AppPalette.textPrimary
                    : AppPalette.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected
                        ? AppPalette.textPrimary
                        : AppPalette.textSecondary,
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

class _DesktopTopBar extends StatelessWidget {
  final String sectionTitle;
  final VoidCallback? onNewBiopsy;

  const _DesktopTopBar({
    required this.sectionTitle,
    this.onNewBiopsy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: AppPalette.sidebar,
        border: Border(bottom: BorderSide(color: AppPalette.border)),
      ),
      child: Row(
        children: [
          const Text(
            'H&E SPATIAL TME ANALYZER',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppPalette.textMuted,
              letterSpacing: 0.7,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text('/', style: TextStyle(color: AppPalette.textMuted)),
          ),
          Text(
            sectionTitle,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppPalette.textPrimary,
            ),
          ),
          const Spacer(),
          const Text(
            'MODEL: tme_nuclei_v2  •  TILE: 256×256',
            style: TextStyle(
              fontSize: 11,
              color: AppPalette.textMuted,
              letterSpacing: 0.4,
            ),
          ),
          if (onNewBiopsy != null) ...[
            const SizedBox(width: 16),
            FilledButton.icon(
              onPressed: onNewBiopsy,
              icon: const Icon(Icons.add, size: 15),
              label: const Text('Load Biopsy'),
            ),
          ],
        ],
      ),
    );
  }
}

class _Destination {
  final String label;
  final IconData icon;
  final String path;

  const _Destination(this.label, this.icon, this.path);
}
