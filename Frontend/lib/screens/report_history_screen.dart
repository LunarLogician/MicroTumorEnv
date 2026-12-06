import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/dashboard_data.dart';
import '../providers/dashboard_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/platform_ui.dart';

class ReportHistoryScreen extends ConsumerStatefulWidget {
  const ReportHistoryScreen({super.key});

  @override
  ConsumerState<ReportHistoryScreen> createState() =>
      _ReportHistoryScreenState();
}

class _ReportHistoryScreenState extends ConsumerState<ReportHistoryScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final dashboard = ref.watch(dashboardProvider);
    final isDesktop = isDesktopWidth(context);

    return PlatformPage(
      title: 'Clinical Report History',
      subtitle:
          'Completed H&E slide analyses available for TME review and deterministic PDF export',
      actions: [
        IconButton(
          tooltip: 'Refresh report history',
          onPressed: () => ref.invalidate(dashboardProvider),
          icon: const Icon(Icons.refresh, size: 19),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: TextField(
                    onChanged: (value) =>
                        setState(() => _query = value.toLowerCase().trim()),
                    decoration: const InputDecoration(
                      hintText: 'Filter reports by patient name or diagnosis',
                      prefixIcon: Icon(Icons.search, size: 18),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: dashboard.when(
              data: (data) {
                final completed = data.activities.where((activity) {
                  if (!activity.session.isComplete) return false;
                  if (_query.isEmpty) return true;
                  return activity.patient.fullName
                          .toLowerCase()
                          .contains(_query) ||
                      activity.patient.diagnosis.toLowerCase().contains(_query);
                }).toList();

                if (data.activities.where((a) => a.session.isComplete).isEmpty) {
                  return const _ReportsEmptyState();
                }
                if (completed.isEmpty) {
                  return const Center(
                    child: Text(
                      'No reports match your filter',
                      style: TextStyle(color: AppPalette.textSecondary),
                    ),
                  );
                }

                if (isDesktop) {
                  return SectionPanel(
                    title: 'Analyzed Slides & Reports (${completed.length})',
                    subtitle: 'Select a row to open the slide review workspace',
                    padding: EdgeInsets.zero,
                    child: LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: ConstrainedBox(
                            constraints:
                                BoxConstraints(minWidth: constraints.maxWidth),
                            child: DataTable(
                              showCheckboxColumn: false,
                              columns: const [
                                DataColumn(label: Text('PATIENT / CASE')),
                                DataColumn(label: Text('DIAGNOSIS')),
                                DataColumn(label: Text('BIOPSY DATE')),
                                DataColumn(label: Text('STATUS')),
                                DataColumn(label: Text('REVIEW')),
                              ],
                              rows: completed.map((activity) {
                                return DataRow(
                                  onSelectChanged: (_) => context.push(
                                      '/sessions/${activity.session.id}'),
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
                                    const DataCell(StatusBadge(
                                      label: 'COMPLETE',
                                      color: AppPalette.success,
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
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(dashboardProvider);
                    await ref.read(dashboardProvider.future);
                  },
                  child: ListView.builder(
                    itemCount: completed.length,
                    itemBuilder: (_, index) => _ReportHistoryCard(
                      activity: completed[index],
                    ),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(
                child: FilledButton.icon(
                  onPressed: () => ref.invalidate(dashboardProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry report history'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportHistoryCard extends StatelessWidget {
  final SessionActivity activity;
  const _ReportHistoryCard({required this.activity});

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.article_outlined,
                      size: 18, color: AppPalette.textSecondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(activity.patient.fullName,
                        style: const TextStyle(
                            fontSize: 15.5, fontWeight: FontWeight.w600)),
                  ),
                  const StatusBadge(
                    label: 'COMPLETE',
                    color: AppPalette.success,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Biopsy date: ${activity.session.sessionDate.toLocal().toString().split(' ')[0]}',
                style: const TextStyle(color: AppPalette.textSecondary),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () =>
                      context.push('/sessions/${activity.session.id}'),
                  child: const Text('Open analysis'),
                ),
              ),
            ],
          ),
        ),
      );
}

class _ReportsEmptyState extends StatelessWidget {
  const _ReportsEmptyState();
  @override
  Widget build(BuildContext context) => const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.article_outlined,
                  size: 48, color: AppPalette.textMuted),
              SizedBox(height: 12),
              Text('No completed biopsy reports yet'),
            ],
          ),
        ),
      );
}
