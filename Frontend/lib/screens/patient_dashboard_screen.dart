import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/dashboard_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/platform_ui.dart';

class PatientDashboardScreen extends ConsumerWidget {
  const PatientDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dashboardProvider);

    return PlatformPage(
      title: 'My Clinical Record',
      subtitle: 'Read-only view of your linked record and biopsy reports',
      scrollable: true,
      child: data.when(
        data: (dashboard) {
          if (dashboard.patients.isEmpty) {
            return const SectionPanel(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Your account has not been linked to a patient record. '
                  'Please contact your clinician.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          final patient = dashboard.patients.first;
          final sessions = dashboard.activities
              .where((item) => item.patient.id == patient.id)
              .toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionPanel(
                title: patient.fullName,
                subtitle: 'Diagnosis: ${patient.diagnosis}',
                trailing: FilledButton.icon(
                  onPressed: () => context.push('/patients/${patient.id}'),
                  icon: const Icon(Icons.folder_shared_outlined, size: 18),
                  label: const Text('Open complete record'),
                ),
                child: Text(
                  'Date of birth: ${patient.dateOfBirth.split('T')[0]}',
                  style: const TextStyle(color: AppPalette.textSecondary),
                ),
              ),
              const SizedBox(height: 20),
              SectionPanel(
                title: 'Biopsy History',
                subtitle: 'Recent pathology sessions',
                padding: EdgeInsets.zero,
                child: sessions.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('No biopsy sessions are available yet.'),
                      )
                    : Column(
                        children: sessions.take(5).map((item) {
                          final color = item.session.isComplete
                              ? AppPalette.secondary
                              : AppPalette.warning;
                          return ListTile(
                            leading: Icon(
                              item.session.isComplete
                                  ? Icons.check_circle_outline
                                  : Icons.hourglass_top,
                              color: color,
                            ),
                            title: Text(item.session.sessionDate
                                .toLocal()
                                .toString()
                                .split(' ')[0]),
                            subtitle: Text(item.session.status.toUpperCase()),
                            trailing: StatusBadge(
                              label: item.session.status.toUpperCase(),
                              color: color,
                            ),
                            onTap: item.session.isComplete
                                ? () => context
                                    .push('/sessions/${item.session.id}')
                                : null,
                          );
                        }).toList(),
                      ),
              ),
            ],
          );
        },
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 80),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (_, __) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 80),
          child: Center(
            child: FilledButton(
              onPressed: () => ref.invalidate(dashboardProvider),
              child: const Text('Retry loading my record'),
            ),
          ),
        ),
      ),
    );
  }
}
