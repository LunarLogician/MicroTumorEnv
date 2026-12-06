import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/analytics_provider.dart';
import '../providers/dashboard_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/platform_ui.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analytics = ref.watch(analyticsProvider);
    final users = ref.watch(adminUsersProvider);

    return PlatformPage(
      title: 'Administration Overview',
      subtitle:
          'Monitor clinical operations without becoming the owner of patient care.',
      scrollable: true,
      actions: [
        IconButton(
          tooltip: 'Refresh platform data',
          onPressed: () {
            ref.invalidate(analyticsProvider);
            ref.invalidate(adminUsersProvider);
          },
          icon: const Icon(Icons.refresh),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          analytics.when(
            data: (data) => LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth > 860
                    ? 4
                    : constraints.maxWidth > 540
                        ? 2
                        : 1;
                return GridView(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    mainAxisExtent: 164,
                  ),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    KpiMetricCard(
                      label: 'Sessions',
                      value: data.totalSessions.toString(),
                      icon: Icons.biotech,
                      color: AppPalette.primaryLight,
                    ),
                    KpiMetricCard(
                      label: 'Clinicians',
                      value: data.activeClinicians.toString(),
                      icon: Icons.medical_services,
                      color: AppPalette.secondary,
                    ),
                    KpiMetricCard(
                      label: 'Hot TME',
                      value: data.phenotypeDistribution.hotCount.toString(),
                      icon: Icons.local_fire_department,
                      color: AppPalette.danger,
                    ),
                    KpiMetricCard(
                      label: 'Cold TME',
                      value: data.phenotypeDistribution.coldCount.toString(),
                      icon: Icons.ac_unit,
                      color: AppPalette.info,
                    ),
                  ],
                );
              },
            ),
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, __) => const SectionPanel(
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: AppPalette.danger),
                  SizedBox(width: 12),
                  Text('Analytics are unavailable'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          SectionPanel(
            title: 'Platform Control',
            subtitle: 'Directory and operational analytics',
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.manage_accounts_outlined,
                      color: AppPalette.primaryLight),
                  title: const Text('User directory'),
                  subtitle: Text(users.when(
                    data: (items) => '${items.length} registered accounts',
                    loading: () => 'Loading accounts…',
                    error: (_, __) => 'Directory unavailable',
                  )),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/admin/users'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.insights_outlined,
                      color: AppPalette.secondary),
                  title: const Text('Platform analytics'),
                  subtitle:
                      const Text('Phenotypes and monthly processing volume'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/analytics'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionPanel(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.health_and_safety_outlined,
                  color: AppPalette.secondary),
              title: Text('Operational boundary'),
              subtitle: Text(
                'Administrators supervise users and system-wide activity. '
                'Clinical decisions and patient records remain the responsibility of assigned clinicians.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
