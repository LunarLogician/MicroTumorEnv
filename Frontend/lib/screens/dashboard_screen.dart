import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../config/app_config.dart';
import '../models/dashboard_data.dart';
import '../providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/platform_ui.dart';
import 'admin_dashboard_screen.dart';
import 'patient_dashboard_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(userRoleProvider);
    if (role == 'admin') return const AdminDashboardScreen();
    if (role == 'patient') return const PatientDashboardScreen();

    final user = ref.watch(currentUserProvider);
    final dashboard = ref.watch(dashboardProvider);
    final name = user?.userMetadata?['full_name'] ?? 'Clinician';
    final isDesktop = isDesktopWidth(context);

    return PlatformPage(
      title: 'Welcome, $name',
      subtitle: '${_todayLabel()} • Spatial TME & Nuclei Review Workbench',
      scrollable: true,
      actions: [
        OutlinedButton.icon(
          onPressed: () => context.push('/add-patient'),
          icon: const Icon(Icons.person_add_alt_1, size: 16),
          label: const Text('Add Patient'),
        ),
        IconButton(
          tooltip: 'Refresh dashboard',
          onPressed: () => ref.invalidate(dashboardProvider),
          icon: const Icon(Icons.refresh, size: 19),
        ),
      ],
      child: dashboard.when(
        data: (data) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth > 760 ? 3 : 1;
                return GridView(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    mainAxisExtent: 104,
                  ),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    KpiMetricCard(
                      label: 'Total Patients',
                      value: data.totalPatients.toString(),
                      icon: Icons.folder_outlined,
                      color: AppPalette.primaryLight,
                      helper: 'Registered cases',
                      onTap: () => context.go('/patients'),
                    ),
                    KpiMetricCard(
                      label: 'Completed Sessions',
                      value: data.completedSessions.toString(),
                      icon: Icons.check_circle_outline,
                      color: AppPalette.success,
                      helper: 'Analyzed H&E slides',
                      onTap: () => context.go('/reports'),
                    ),
                    KpiMetricCard(
                      label: 'Processing',
                      value: data.processingSessions.toString(),
                      icon: Icons.hourglass_top,
                      color: AppPalette.warning,
                      helper: 'Active inference queue',
                      onTap: () => context.go('/patients'),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 18),
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 7,
                    child: _RecentActivityPanel(activities: data.activities),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 4,
                    child: _WorkbenchSidebarPanel(),
                  ),
                ],
              )
            else ...[
              _WorkbenchSidebarPanel(),
              const SizedBox(height: 16),
              _RecentActivityPanel(activities: data.activities),
            ],
          ],
        ),
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 80),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (err, _) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'API: ${AppConfig.apiBaseUrl}\n$err',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppPalette.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => ref.invalidate(dashboardProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry dashboard'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _todayLabel() {
    final now = DateTime.now();
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[now.month - 1]} ${now.day}, ${now.year}';
  }
}

class _RecentActivityPanel extends StatelessWidget {
  final List<SessionActivity> activities;

  const _RecentActivityPanel({required this.activities});

  @override
  Widget build(BuildContext context) {
    final isDesktop = isDesktopWidth(context);
    final recent = activities.take(6).toList();

    return SectionPanel(
      title: 'Biopsy Slide & TME Session Log',
      subtitle: 'Click any run to inspect nuclei overlay, tumor ROI, and TME score',
      trailing: TextButton(
        onPressed: () => context.go('/reports'),
        child: const Text('View all'),
      ),
      padding: EdgeInsets.zero,
      child: recent.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No biopsy sessions recorded yet. Load an H&E slide to begin.',
                style: TextStyle(color: AppPalette.textSecondary),
              ),
            )
          : isDesktop
              ? LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minWidth: constraints.maxWidth),
                      child: DataTable(
                        showCheckboxColumn: false,
                        columns: const [
                          DataColumn(label: Text('PATIENT / CASE')),
                          DataColumn(label: Text('DIAGNOSIS')),
                          DataColumn(label: Text('DATE')),
                          DataColumn(label: Text('STATUS')),
                          DataColumn(label: Text('REVIEW')),
                        ],
                        rows: recent.map((activity) {
                          final statusColor = activity.session.isComplete
                              ? AppPalette.success
                              : activity.session.isFailed
                                  ? AppPalette.danger
                                  : AppPalette.warning;
                          return DataRow(
                            onSelectChanged: (_) => context
                                .push('/sessions/${activity.session.id}'),
                            cells: [
                              DataCell(Text(
                                activity.patient.fullName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                              )),
                              DataCell(Text(
                                activity.patient.diagnosis,
                                style: const TextStyle(
                                    color: AppPalette.textSecondary),
                              )),
                              DataCell(Text(
                                activity.session.sessionDate
                                    .toLocal()
                                    .toString()
                                    .split(' ')[0],
                              )),
                              DataCell(StatusBadge(
                                label: activity.session.status.toUpperCase(),
                                color: statusColor,
                              )),
                              DataCell(
                                TextButton(
                                  onPressed: () => context.push(
                                      '/sessions/${activity.session.id}'),
                                  child: const Text('Open Slide'),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                )
              : Column(
                  children: recent.map((activity) {
                    final statusColor = activity.session.isComplete
                        ? AppPalette.success
                        : activity.session.isFailed
                            ? AppPalette.danger
                            : AppPalette.warning;
                    return ListTile(
                      leading: Icon(
                        activity.session.isComplete
                            ? Icons.check_circle_outline
                            : activity.session.isFailed
                                ? Icons.error_outline
                                : Icons.hourglass_top,
                        color: statusColor,
                      ),
                      title: Text(activity.patient.fullName),
                      subtitle: Text(
                        '${activity.session.sessionDate.toLocal().toString().split(' ')[0]} • '
                        '${activity.session.status.toUpperCase()}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          context.push('/sessions/${activity.session.id}'),
                    );
                  }).toList(),
                ),
    );
  }
}

class _WorkbenchSidebarPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionPanel(
          title: 'Analyzer Actions',
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _ActionRow(
                title: 'Start New Biopsy',
                subtitle: 'Upload H&E patch for tme_nuclei_v2',
                icon: Icons.center_focus_strong_outlined,
                onTap: () => context.go('/upload'),
              ),
              const Divider(height: 1),
              _ActionRow(
                title: 'Add New Patient',
                subtitle: 'Create a clinical case record',
                icon: Icons.person_add_alt_1_outlined,
                onTap: () => context.push('/add-patient'),
              ),
              const Divider(height: 1),
              _ActionRow(
                title: 'View Patient List',
                subtitle: 'Browse cases and session history',
                icon: Icons.folder_outlined,
                onTap: () => context.go('/patients'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SectionPanel(
          title: 'Nuclei Classification Key',
          subtitle: 'PanNuke 5-class + abstained uncertainty',
          child: Wrap(
            spacing: 14,
            runSpacing: 10,
            children: [
              _ClassDot(label: 'Neoplastic', color: Color(0xFFFF6B81)),
              _ClassDot(label: 'Inflammatory', color: Color(0xFF55B7FF)),
              _ClassDot(label: 'Connective', color: Color(0xFF52D6A6)),
              _ClassDot(label: 'Epithelial', color: Color(0xFFC792EA)),
              _ClassDot(label: 'Dead', color: Color(0xFFB7B7C9)),
              _ClassDot(label: 'Uncertain', color: Color(0xFFFFC857)),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _ActionRow({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppPalette.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppPalette.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppPalette.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right,
                size: 16, color: AppPalette.textMuted),
          ],
        ),
      ),
    );
  }
}

class _ClassDot extends StatelessWidget {
  final String label;
  final Color color;

  const _ClassDot({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppPalette.textSecondary,
          ),
        ),
      ],
    );
  }
}
