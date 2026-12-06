import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'platform_ui.dart';

/// Shared split-screen pathology workstation layout for Login & Register on web/desktop,
/// collapsing cleanly to a centered card on narrow screens.
class AuthSplitLayout extends StatelessWidget {
  final Widget formCard;
  final PreferredSizeWidget? mobileAppBar;

  const AuthSplitLayout({
    super.key,
    required this.formCard,
    this.mobileAppBar,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = isDesktopWidth(context);

    if (!isDesktop) {
      return Scaffold(
        appBar: mobileAppBar,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: formCard,
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          Expanded(
            flex: 6,
            child: Container(
              decoration: const BoxDecoration(
                color: AppPalette.sidebar,
                border: Border(right: BorderSide(color: AppPalette.border)),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: const Padding(
                    padding: EdgeInsets.all(48),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _BrandHeader(),
                        SizedBox(height: 28),
                        Text(
                          'Pathologist-Assisted\nH&E Spatial TME Analyzer',
                          style: TextStyle(
                            fontSize: 32,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                            color: AppPalette.textPrimary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        SizedBox(height: 14),
                        Text(
                          'Preserves original biopsy bytes, runs localized tme_nuclei_v2 inference over overlapping 256×256 tiles, and requires pathologist tumor-context confirmation before spatial TME scoring.',
                          style: TextStyle(
                            fontSize: 14.5,
                            height: 1.55,
                            color: AppPalette.textSecondary,
                          ),
                        ),
                        SizedBox(height: 32),
                        Divider(),
                        SizedBox(height: 24),
                        _SpecRow(
                          code: '01',
                          title: 'Localized TorchScript Pipeline',
                          subtitle:
                              'Checksum-verified segmentation, 132-D typing, and global stitching.',
                        ),
                        SizedBox(height: 14),
                        _SpecRow(
                          code: '02',
                          title: 'Interactive Slide & Cell Review',
                          subtitle:
                              'Nuclei overlay explorer, uncertainty abstention, and tumor ROI tools.',
                        ),
                        SizedBox(height: 14),
                        _SpecRow(
                          code: '03',
                          title: 'Role-Isolated Clinical Records',
                          subtitle:
                              'JWT ownership enforcement with deterministic clinical PDF export.',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(40),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: formCard,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: const BoxDecoration(
            color: AppPalette.secondary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'TME-INSIGHT  •  DIGITAL PATHOLOGY WORKSTATION',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppPalette.textSecondary,
            letterSpacing: 0.9,
          ),
        ),
      ],
    );
  }
}

class _SpecRow extends StatelessWidget {
  final String code;
  final String title;
  final String subtitle;

  const _SpecRow({
    required this.code,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          code,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppPalette.primaryLight,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(width: 14),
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
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppPalette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
