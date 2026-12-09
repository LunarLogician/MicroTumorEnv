import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/patient_provider.dart';
import '../providers/session_provider.dart';
import '../theme/app_theme.dart';
import '../utils/web_image_picker_stub.dart'
    if (dart.library.html) '../utils/web_image_picker_web.dart';
import '../widgets/platform_ui.dart';

class UploadScreen extends ConsumerStatefulWidget {
  final String? patientId;

  const UploadScreen({super.key, this.patientId});

  @override
  ConsumerState<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends ConsumerState<UploadScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mppController = TextEditingController();
  String? _selectedPatientId;
  String? _selectedFileName;
  Uint8List? _selectedImageBytes;
  String _analysisMode = 'NUCLEI_ONLY';

  @override
  void initState() {
    super.initState();
    _selectedPatientId = widget.patientId;
  }

  @override
  void dispose() {
    _mppController.dispose();
    super.dispose();
  }

  void _handleUploadAndAnalyze() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedPatientId == null || _selectedPatientId!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a patient'),
            backgroundColor: AppPalette.danger,
          ),
        );
        return;
      }
      if (_selectedFileName == null || _selectedImageBytes == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Choose the original biopsy image to continue.'),
            backgroundColor: AppPalette.danger,
          ),
        );
        return;
      }

      final notifier = ref.read(sessionNotifierProvider.notifier);
      final parsedMpp = _mppController.text.trim().isEmpty
          ? null
          : double.tryParse(_mppController.text.trim());
      final launch = await notifier.uploadAndAnalyzeV2(
        patientId: _selectedPatientId!,
        bytes: _selectedImageBytes!,
        filename: _selectedFileName!,
        analysisMode: _analysisMode,
        mpp: parsedMpp,
      );

      if (!mounted) return;

      if (launch != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Image accepted. Analysis is now processing.'),
            backgroundColor: AppPalette.secondary,
          ),
        );
        context.go('/v2/analysis/${launch.analysisRunId}');
      } else {
        final error = ref.read(sessionNotifierProvider).error;
        final errorString = error?.toString().toLowerCase() ?? '';
        final isTimeout = errorString.contains('timeout') ||
            errorString.contains('connection');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isTimeout
                  ? 'Connection lost, please try again'
                  : _analysisErrorMessage(error),
            ),
            backgroundColor: AppPalette.danger,
          ),
        );
      }
    }
  }

  void _handlePickedBytes(String fileName, Uint8List bytes) {
    if (!mounted) return;
    if (bytes.length > 100 * 1024 * 1024) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image must be smaller than 100 MB.')),
      );
      return;
    }
    setState(() {
      _selectedFileName = fileName;
      _selectedImageBytes = bytes;
    });
  }

  Future<void> _loadBundledSample() async {
    try {
      final data = await rootBundle.load('assets/images/he_biopsy_sample.jpg');
      _handlePickedBytes('he_biopsy_sample.jpg', data.buffer.asUint8List());
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not load sample H&E image: $e'),
          backgroundColor: AppPalette.danger,
        ),
      );
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      // Do not resize or recompress: V2 persists and analyzes the original bytes.
      final image = await ImagePicker().pickImage(source: source);
      if (image == null) return;
      final bytes = await image.readAsBytes();
      _handlePickedBytes(image.name, bytes);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not read selected image: $e'),
          backgroundColor: AppPalette.danger,
        ),
      );
    }
  }

  Future<void> _chooseImageSource() async {
    if (kIsWeb) {
      await _pickImage(ImageSource.gallery);
      return;
    }
    if (isDesktopWidth(context)) {
      await _pickImage(ImageSource.gallery);
      return;
    }
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Capture with camera'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source != null) await _pickImage(source);
  }

  @override
  Widget build(BuildContext context) {
    final patientListAsync = ref.watch(patientListProvider);
    final sessionState = ref.watch(sessionNotifierProvider);
    final isLoading = sessionState.isLoading;
    final isDesktop = isDesktopWidth(context);

    final configPanel = SectionPanel(
      title: 'Analysis Configuration',
      subtitle: 'Assign patient record and tumor-context policy',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          patientListAsync.when(
            data: (patients) {
              if (_selectedPatientId == null && patients.isNotEmpty) {
                _selectedPatientId = patients.first.id;
              }
              return DropdownButtonFormField<String>(
                initialValue: _selectedPatientId,
                decoration: const InputDecoration(
                  labelText: 'Select Patient',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                dropdownColor: AppPalette.surfaceElevated,
                items: patients.map((patient) {
                  return DropdownMenuItem<String>(
                    value: patient.id,
                    child: Text(
                        '${patient.fullName} (ID: ${patient.id.substring(0, 8)}...)'),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedPatientId = val),
                validator: (val) =>
                    val == null ? 'Please select a patient' : null,
              );
            },
            loading: () =>
                const LinearProgressIndicator(color: AppPalette.primary),
            error: (e, _) => Text(
              'Error loading patient roster: $e',
              style: const TextStyle(color: AppPalette.danger),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _analysisMode,
            decoration: const InputDecoration(
              labelText: 'Analysis mode',
              prefixIcon: Icon(Icons.fact_check_outlined),
            ),
            dropdownColor: AppPalette.surfaceElevated,
            items: const [
              DropdownMenuItem(
                value: 'NUCLEI_ONLY',
                child: Text('Nuclei only — tumor unconfirmed'),
              ),
              DropdownMenuItem(
                value: 'PATHOLOGIST_CONFIRMED_TME',
                child: Text('Confirm tumor in whole ROI'),
              ),
              DropdownMenuItem(
                value: 'NO_TUMOR',
                child: Text('Confirm no tumor'),
              ),
            ],
            onChanged: _selectedFileName == null
                ? null
                : (value) => setState(() => _analysisMode = value!),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _mppController,
            enabled: _selectedFileName != null,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Microns per pixel (optional)',
              hintText: 'Leave blank to use detected metadata',
              prefixIcon: Icon(Icons.straighten),
            ),
            validator: (value) {
              if (_selectedFileName == null ||
                  value == null ||
                  value.trim().isEmpty) {
                return null;
              }
              final parsed = double.tryParse(value.trim());
              return parsed == null || parsed <= 0
                  ? 'Enter a positive MPP value'
                  : null;
            },
          ),
          const SizedBox(height: 22),
          if (sessionState.hasError)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppPalette.danger.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border:
                    Border.all(color: AppPalette.danger.withValues(alpha: 0.4)),
              ),
              child: Column(
                children: [
                  const Text(
                    'Analysis could not be started.',
                    style: TextStyle(
                      color: AppPalette.danger,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _analysisErrorMessage(sessionState.error),
                    style: TextStyle(
                      color: AppPalette.danger.withValues(alpha: 0.9),
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: isLoading ? null : _handleUploadAndAnalyze,
                    icon: const Icon(Icons.refresh, color: AppPalette.danger),
                    label: const Text('Retry Analysis',
                        style: TextStyle(color: AppPalette.danger)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppPalette.danger),
                    ),
                  ),
                ],
              ),
            )
          else
            FilledButton.icon(
              onPressed: isLoading ? null : _handleUploadAndAnalyze,
              icon: isLoading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : const Icon(Icons.play_arrow_rounded),
              label: Text(
                isLoading
                    ? 'Running ML Analysis...'
                    : 'Start TME-Insight Analysis',
              ),
            ),
        ],
      ),
    );

    final imagePanel = SectionPanel(
      title: 'Upload H&E Biopsy Patch',
      subtitle:
          'Preserves original bytes over overlapping 256×256 tiles without recompression',
      trailing: _selectedFileName != null
          ? TextButton.icon(
              onPressed: () => setState(() {
                _selectedFileName = null;
                _selectedImageBytes = null;
              }),
              icon: const Icon(Icons.close, size: 16),
              label: const Text('Remove'),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WebFileInputOverlay(
            enabled: !isLoading,
            onFilePicked: (picked) =>
                _handlePickedBytes(picked.name, picked.bytes),
            child: InkWell(
              onTap: isLoading ? null : (kIsWeb ? () {} : _chooseImageSource),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                height: _selectedImageBytes != null ? 320 : 220,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppPalette.surfaceElevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _selectedImageBytes != null
                        ? AppPalette.primary.withValues(alpha: 0.45)
                        : AppPalette.borderStrong,
                  ),
                ),
                child: _selectedImageBytes != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Image.memory(
                          _selectedImageBytes!,
                          fit: BoxFit.contain,
                        ),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.cloud_upload_outlined,
                              size: 44, color: AppPalette.primaryLight),
                          SizedBox(height: 12),
                          Text(
                            'Click to select H&E biopsy image',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppPalette.textPrimary,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'PNG, TIFF, or JPEG up to 100 MB',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppPalette.textSecondary,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: WebFileInputOverlay(
                  enabled: !isLoading,
                  onFilePicked: (picked) =>
                      _handlePickedBytes(picked.name, picked.bytes),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: isLoading
                          ? null
                          : (kIsWeb ? () {} : _chooseImageSource),
                      icon: const Icon(Icons.upload_file, size: 17),
                      label: Text(_selectedFileName == null
                          ? 'Choose biopsy image from device'
                          : 'Change image'),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: isLoading ? null : _loadBundledSample,
                icon: const Icon(Icons.biotech_outlined, size: 17),
                label: const Text('Use Sample H&E'),
              ),
            ],
          ),
          if (_selectedFileName != null && _selectedImageBytes != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.insert_drive_file_outlined,
                    size: 16, color: AppPalette.secondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _selectedFileName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                StatusBadge(
                  label:
                      '${(_selectedImageBytes!.length / (1024 * 1024)).toStringAsFixed(2)} MB',
                  color: AppPalette.secondary,
                ),
              ],
            ),
          ],
        ],
      ),
    );

    return PlatformPage(
      title: 'New Biopsy Analysis',
      subtitle:
          'TME-Insight preserves the original H&E source, analyzes overlapping tiles, and keeps uncertain nuclei available for review.',
      scrollable: true,
      child: Form(
        key: _formKey,
        child: isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: configPanel),
                  const SizedBox(width: 20),
                  Expanded(flex: 6, child: imagePanel),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  imagePanel,
                  const SizedBox(height: 18),
                  configPanel,
                ],
              ),
      ),
    );
  }
}

String _analysisErrorMessage(Object? error) {
  Object? detail;
  if (error is DioException) {
    final body = error.response?.data;
    detail = body is Map ? body['detail'] : body;
  }
  final code = (detail ?? error ?? '').toString();
  if (code.contains('UNSUPPORTED_NON_HE_IMAGE')) {
    return 'This image was rejected because it does not appear to be an '
        'H&E-stained biopsy sample.';
  }
  if (code.contains('IMAGE_DECODE_FAILED') ||
      code.contains('UNSUPPORTED_CHANNELS')) {
    return 'The selected file could not be decoded as a supported colour image.';
  }
  return 'Please check the image and network connection, then try again.';
}
