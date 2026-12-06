import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/patient.dart';
import '../providers/patient_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/platform_ui.dart';

class PatientListScreen extends ConsumerStatefulWidget {
  const PatientListScreen({super.key});

  @override
  ConsumerState<PatientListScreen> createState() => _PatientListScreenState();
}

class _PatientListScreenState extends ConsumerState<PatientListScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final patientsAsync = ref.watch(patientListProvider);
    final isDesktop = isDesktopWidth(context);

    return PlatformPage(
      title: 'Patient Roster',
      subtitle: 'Search, inspect, and manage clinical patient records',
      actions: [
        FilledButton.icon(
          onPressed: () => context.push('/add-patient'),
          icon: const Icon(Icons.person_add_alt_1, size: 17),
          label: const Text('Add Patient'),
        ),
        IconButton(
          tooltip: 'Refresh roster',
          onPressed: () => ref.invalidate(patientListProvider),
          icon: const Icon(Icons.refresh),
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/add-patient'),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Patient'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: TextField(
                    key: const Key('patient-search'),
                    onChanged: (value) =>
                        setState(() => _query = value.toLowerCase().trim()),
                    decoration: const InputDecoration(
                      hintText: 'Search by patient name or diagnosis',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: patientsAsync.when(
              data: (patients) {
                final filtered = patients.where((patient) {
                  return _query.isEmpty ||
                      patient.fullName.toLowerCase().contains(_query) ||
                      patient.diagnosis.toLowerCase().contains(_query);
                }).toList();
                if (patients.isEmpty) return const _PatientEmptyState();
                if (filtered.isEmpty) {
                  return const Center(
                    child: Text(
                      'No patients match your search',
                      style: TextStyle(color: AppPalette.textSecondary),
                    ),
                  );
                }

                if (isDesktop) {
                  return SectionPanel(
                    title: 'Registered Cases (${filtered.length})',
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
                                DataColumn(label: Text('GENDER')),
                                DataColumn(label: Text('DATE OF BIRTH')),
                                DataColumn(label: Text('DIAGNOSIS')),
                                DataColumn(label: Text('ACTIONS')),
                              ],
                              rows: filtered.map((patient) {
                                return DataRow(
                                  onSelectChanged: (_) =>
                                      context.push('/patients/${patient.id}'),
                                  cells: [
                                    DataCell(Text(
                                      patient.fullName,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600),
                                    )),
                                    DataCell(Text(patient.gender)),
                                    DataCell(
                                        Text(patient.dateOfBirth.split('T')[0])),
                                    DataCell(Text(patient.diagnosis)),
                                    DataCell(
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          TextButton(
                                            onPressed: () => context.push(
                                                '/patients/${patient.id}'),
                                            child: const Text('View record'),
                                          ),
                                          const SizedBox(width: 6),
                                          OutlinedButton(
                                            onPressed: () => context.go(
                                                '/upload',
                                                extra: patient.id),
                                            child: const Text('Load biopsy'),
                                          ),
                                        ],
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
                    ref.invalidate(patientListProvider);
                    await ref.read(patientListProvider.future);
                  },
                  child: ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (_, index) =>
                        _PatientCard(patient: filtered[index]),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => _PatientLoadError(
                onRetry: () => ref.invalidate(patientListProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PatientCard extends StatelessWidget {
  final Patient patient;
  const _PatientCard({required this.patient});

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: CircleAvatar(
            backgroundColor: AppPalette.primary.withValues(alpha: .18),
            child: Icon(
              patient.gender.toLowerCase() == 'female'
                  ? Icons.female
                  : Icons.male,
              color: AppPalette.primaryLight,
            ),
          ),
          title: Text(patient.fullName,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Diagnosis: ${patient.diagnosis}'),
                const SizedBox(height: 3),
                Text('DOB: ${patient.dateOfBirth.split('T')[0]}'),
              ],
            ),
          ),
          isThreeLine: true,
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/patients/${patient.id}'),
        ),
      );
}

class _PatientEmptyState extends StatelessWidget {
  const _PatientEmptyState();
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.people_outline,
                  size: 56, color: AppPalette.textMuted),
              const SizedBox(height: 12),
              const Text('No patients registered yet'),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => context.push('/add-patient'),
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Add your first patient'),
              ),
            ],
          ),
        ),
      );
}

class _PatientLoadError extends StatelessWidget {
  final VoidCallback onRetry;
  const _PatientLoadError({required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 52, color: AppPalette.danger),
              const SizedBox(height: 12),
              const Text('Could not load patient roster'),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
}
