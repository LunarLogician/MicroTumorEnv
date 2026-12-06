import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../widgets/platform_ui.dart';

// Inspired by modern AI SaaS aesthetics (deep zinc-slate + crisp #10B981 emerald)
const _bg = Color(0xFF090D12);
const _surface = Color(0xFF10161F);
const _surfaceCard = Color(0xFF131B26);
const _border = Color(0xFF1E293B);
const _emerald = Color(0xFF10B981);
const _cyan = Color(0xFF06B6D4);
const _textMain = Color(0xFFF8FAFC);
const _textSub = Color(0xFF94A3B8);
const _textDim = Color(0xFF64748B);

/// Public SaaS-grade landing page served directly at `http://localhost:3000/`.
class ProjectOverviewScreen extends ConsumerStatefulWidget {
  const ProjectOverviewScreen({super.key});

  @override
  ConsumerState<ProjectOverviewScreen> createState() =>
      _ProjectOverviewScreenState();
}

class _ProjectOverviewScreenState
    extends ConsumerState<ProjectOverviewScreen> {
  final _homeKey = GlobalKey();
  final _productKey = GlobalKey();
  final _benchmarksKey = GlobalKey();
  final _architectureKey = GlobalKey();
  final _defenceKey = GlobalKey();

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final isSignedIn = user != null;
    final isDesktop = isDesktopWidth(context);

    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          _TopNav(
            isSignedIn: isSignedIn,
            onHome: () => _scrollTo(_homeKey),
            onProduct: () => _scrollTo(_productKey),
            onBenchmarks: () => _scrollTo(_benchmarksKey),
            onArchitecture: () => _scrollTo(_architectureKey),
            onDefence: () => _scrollTo(_defenceKey),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // HERO SECTION
                  Container(
                    key: _homeKey,
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, -0.7),
                        radius: 1.15,
                        colors: [
                          _emerald.withValues(alpha: 0.14),
                          _cyan.withValues(alpha: 0.05),
                          _bg,
                        ],
                      ),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 40 : 20,
                      vertical: isDesktop ? 64 : 36,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1180),
                        child: Column(
                          children: [
                            const _EyebrowPill(
                              text:
                                  'BAHRIA UNIVERSITY ISLAMABAD  •  FINAL EXTERNAL DEFENCE',
                            ),
                            const SizedBox(height: 22),
                            Text(
                              'Spatial Tumour Microenvironment',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: isDesktop ? 54 : 32,
                                height: 1.1,
                                fontWeight: FontWeight.w800,
                                color: _textMain,
                                letterSpacing: -1.2,
                              ),
                            ),
                            ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                colors: [_emerald, _cyan],
                              ).createShader(bounds),
                              child: Text(
                                'Intelligence for Pathology.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: isDesktop ? 54 : 32,
                                  height: 1.15,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -1.2,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 700),
                              child: const Text(
                                'TME-Insight unifies H&E nuclei instance segmentation, five-class biological classification, and pathologist-confirmed spatial TME profiling (HOT, COLD, EXCLUDED) in one reproducible clinical workflow.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 17,
                                  height: 1.6,
                                  color: _textSub,
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                            Wrap(
                              spacing: 14,
                              runSpacing: 12,
                              alignment: WrapAlignment.center,
                              children: [
                                FilledButton.icon(
                                  onPressed: () => context.go(
                                      isSignedIn ? '/dashboard' : '/login'),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: _emerald,
                                    foregroundColor: Colors.black,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 26, vertical: 16),
                                    textStyle: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  icon: Icon(
                                    isSignedIn
                                        ? Icons.arrow_forward_rounded
                                        : Icons.login_rounded,
                                    size: 18,
                                  ),
                                  label: Text(isSignedIn
                                      ? 'Open Clinical Workbench'
                                      : 'Sign In to Platform'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () => _scrollTo(_benchmarksKey),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: _textMain,
                                    side: const BorderSide(color: _border),
                                    backgroundColor: _surface,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24, vertical: 16),
                                    textStyle: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  icon: const Icon(Icons.bar_chart_rounded,
                                      size: 18),
                                  label: const Text('View Benchmarks'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 52),
                            _ProductPreviewMockup(isDesktop: isDesktop),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // PRODUCT & CAPABILITIES
                  Container(
                    key: _productKey,
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 40 : 20,
                      vertical: isDesktop ? 64 : 40,
                    ),
                    decoration: const BoxDecoration(
                      color: _surface,
                      border: Border.symmetric(
                        horizontal: BorderSide(color: _border),
                      ),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1180),
                        child: Column(
                          children: [
                            const _SectionHeading(
                              eyebrow: 'HOW IT WORKS',
                              title:
                                  'From Raw H&E Slide to Spatial TME Profile',
                              subtitle:
                                  'Every stage preserves source fidelity and keeps uncertain nuclei reviewable by the pathologist.',
                            ),
                            const SizedBox(height: 40),
                            _VisualPipelineShowcase(isDesktop: isDesktop),
                            const SizedBox(height: 44),
                            _CapabilitiesGrid(isDesktop: isDesktop),
                            const SizedBox(height: 44),
                            _TmeProfilesStrip(isDesktop: isDesktop),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // BENCHMARKS SECTION
                  Container(
                    key: _benchmarksKey,
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 40 : 20,
                      vertical: isDesktop ? 64 : 40,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1180),
                        child: Column(
                          children: [
                            const _SectionHeading(
                              eyebrow: 'EXPERIMENTAL RESULTS',
                              title: 'CellViT-SAM-H vs TME-V2 Benchmarking',
                              subtitle:
                                  'Reported benchmark values across panoptic quality (PQ) and instance detection.',
                            ),
                            const SizedBox(height: 36),
                            _BenchmarkHeroStats(isDesktop: isDesktop),
                            const SizedBox(height: 24),
                            const _BenchmarkVisualBars(),
                            const SizedBox(height: 24),
                            const _BenchmarkTableCard(),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ARCHITECTURE & DEFENCE SECTION
                  Container(
                    key: _architectureKey,
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 40 : 20,
                      vertical: isDesktop ? 64 : 40,
                    ),
                    decoration: const BoxDecoration(
                      color: _surface,
                      border: Border(top: BorderSide(color: _border)),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1180),
                        child: Column(
                          children: [
                            const _SectionHeading(
                              eyebrow: 'SYSTEM ARCHITECTURE',
                              title: 'Four-Layer Clinical Software Stack',
                              subtitle:
                                  'Built for localized TorchScript inference, role-isolated data access, and deterministic reporting.',
                            ),
                            const SizedBox(height: 36),
                            _ArchitectureGrid(isDesktop: isDesktop),
                            const SizedBox(height: 56),
                            Container(
                              key: _defenceKey,
                              child: _DefenceCreditsBanner(
                                isDesktop: isDesktop,
                                isSignedIn: isSignedIn,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // FOOTER
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 24),
                    decoration: const BoxDecoration(
                      color: _bg,
                      border: Border(top: BorderSide(color: _border)),
                    ),
                    child: const Center(
                      child: Text(
                        'TME-Insight  •  Muhammad Talha Younus (01-135231-067) & Muhammad Zubair (01-135231-096)  •  Bahria University Islamabad',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12.5, color: _textDim),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopNav extends StatelessWidget {
  final bool isSignedIn;
  final VoidCallback onHome;
  final VoidCallback onProduct;
  final VoidCallback onBenchmarks;
  final VoidCallback onArchitecture;
  final VoidCallback onDefence;

  const _TopNav({
    required this.isSignedIn,
    required this.onHome,
    required this.onProduct,
    required this.onBenchmarks,
    required this.onArchitecture,
    required this.onDefence,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = isDesktopWidth(context);

    return Container(
      height: 66,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 36 : 16),
      decoration: BoxDecoration(
        color: _bg.withValues(alpha: 0.94),
        border: const Border(bottom: BorderSide(color: _border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1220),
          child: Row(
            children: [
              InkWell(
                onTap: onHome,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [_emerald, _cyan],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.biotech_rounded,
                          color: Colors.black, size: 19),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'TME-Insight',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: _textMain,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
              if (isDesktop) ...[
                const Spacer(),
                _NavLink('Home', onHome),
                _NavLink('Product', onProduct),
                _NavLink('Benchmarks', onBenchmarks),
                _NavLink('Architecture', onArchitecture),
                _NavLink('Defence', onDefence),
              ],
              const Spacer(),
              if (isSignedIn) ...[
                if (isDesktop) ...[
                  TextButton(
                    onPressed: () => context.go('/reports'),
                    style: TextButton.styleFrom(foregroundColor: _textSub),
                    child: const Text('Reports'),
                  ),
                  const SizedBox(width: 8),
                ],
                FilledButton(
                  onPressed: () => context.go('/dashboard'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _emerald,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Open Workbench',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ] else ...[
                if (isDesktop) ...[
                  TextButton(
                    onPressed: () => context.go('/register'),
                    style: TextButton.styleFrom(foregroundColor: _textSub),
                    child: const Text('Register'),
                  ),
                  const SizedBox(width: 8),
                ],
                FilledButton(
                  onPressed: () => context.go('/login'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _emerald,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Sign In',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _NavLink(this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: _textSub,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
    );
  }
}

class _EyebrowPill extends StatelessWidget {
  final String text;
  const _EyebrowPill({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: _emerald.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _emerald.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: _emerald,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _ProductPreviewMockup extends StatefulWidget {
  final bool isDesktop;
  const _ProductPreviewMockup({required this.isDesktop});

  @override
  State<_ProductPreviewMockup> createState() => _ProductPreviewMockupState();
}

class _ProductPreviewMockupState extends State<_ProductPreviewMockup> {
  int _selectedSlide = 1;

  static const _slides = [
    (
      'Raw H&E Biopsy',
      'assets/images/he_biopsy_sample.jpg',
      'Original brightfield H&E histopathology tile preserved without lossy recompression.',
    ),
    (
      'Nuclei Segmentation & 5-Class Overlay',
      'assets/images/nuclei_overlay_sample.jpg',
      'Instance boundaries and biological class contours from tme_nuclei_v2 over 256×256 tiles.',
    ),
    (
      'Spatial TME Infiltration Map',
      'assets/images/tme_spatial_sample.jpg',
      'Spatial immune-to-tumour distribution driving HOT, COLD, or EXCLUDED profiling.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final active = _slides[_selectedSlide];

    return Container(
      decoration: BoxDecoration(
        color: _surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: _emerald.withValues(alpha: 0.12),
            blurRadius: 54,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        children: [
          // Window title bar + interactive stage switcher
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: _border)),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _dot(const Color(0xFFEF4444)),
                    const SizedBox(width: 7),
                    _dot(const Color(0xFFF59E0B)),
                    const SizedBox(width: 7),
                    _dot(_emerald),
                    const SizedBox(width: 14),
                    const Text(
                      'TME-Insight  •  Interactive Slide Preview',
                      style: TextStyle(fontSize: 12, color: _textDim),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 6,
                  children: [
                    for (var i = 0; i < _slides.length; i++)
                      ChoiceChip(
                        label: Text(_slides[i].$1),
                        selected: _selectedSlide == i,
                        onSelected: (_) => setState(() => _selectedSlide = i),
                        selectedColor: _emerald.withValues(alpha: 0.18),
                        backgroundColor: _surface,
                        side: BorderSide(
                          color: _selectedSlide == i ? _emerald : _border,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: _selectedSlide == i ? _emerald : _textSub,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(widget.isDesktop ? 24 : 16),
            child: widget.isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 6,
                        child: _VisualSlideCard(
                          imagePath: active.$2,
                          title: active.$1,
                          caption: active.$3,
                        ),
                      ),
                      const SizedBox(width: 22),
                      const Expanded(
                        flex: 5,
                        child: _PreviewMetricsColumn(),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      _VisualSlideCard(
                        imagePath: active.$2,
                        title: active.$1,
                        caption: active.$3,
                      ),
                      const SizedBox(height: 18),
                      const _PreviewMetricsColumn(),
                    ],
                  ),
          ),
          // 3-panel thumbnail strip
          Container(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: widget.isDesktop
                ? Row(
                    children: [
                      for (var i = 0; i < _slides.length; i++) ...[
                        Expanded(
                          child: _ThumbTile(
                            index: i,
                            selected: _selectedSlide == i,
                            title: _slides[i].$1,
                            imagePath: _slides[i].$2,
                            onTap: () => setState(() => _selectedSlide = i),
                          ),
                        ),
                        if (i < _slides.length - 1) const SizedBox(width: 12),
                      ],
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  static Widget _dot(Color c) => Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      );
}

class _VisualSlideCard extends StatelessWidget {
  final String imagePath;
  final String title;
  final String caption;

  const _VisualSlideCard({
    required this.imagePath,
    required this.title,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Image.asset(
              imagePath,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: _textMain,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  caption,
                  style: const TextStyle(fontSize: 12, color: _textSub),
                ),
                const SizedBox(height: 10),
                const Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    _LegendDot(label: 'Neoplastic', color: Color(0xFFFF6B81)),
                    _LegendDot(label: 'Inflammatory', color: Color(0xFF38BDF8)),
                    _LegendDot(label: 'Connective', color: _emerald),
                    _LegendDot(label: 'Epithelial', color: Color(0xFFC084FC)),
                    _LegendDot(label: 'Dead', color: Color(0xFF94A3B8)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendDot({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11, color: _textSub)),
      ],
    );
  }
}

class _ThumbTile extends StatelessWidget {
  final int index;
  final bool selected;
  final String title;
  final String imagePath;
  final VoidCallback onTap;

  const _ThumbTile({
    required this.index,
    required this.selected,
    required this.title,
    required this.imagePath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? _emerald : _border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.asset(
                imagePath,
                width: 56,
                height: 40,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'STAGE 0${index + 1}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: selected ? _emerald : _textDim,
                      letterSpacing: 0.6,
                    ),
                  ),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _textMain,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewMetricsColumn extends StatelessWidget {
  const _PreviewMetricsColumn();

  @override
  Widget build(BuildContext context) {
    const bars = [
      ('Neoplastic PQ', 0.6000, '60.00% (+1.90 pp)', Color(0xFFFF6B81)),
      ('Inflammatory PQ', 0.5723, '57.23% (+15.53 pp)', Color(0xFF38BDF8)),
      ('Connective PQ', 0.4712, '47.12% (+4.82 pp)', _emerald),
      ('Epithelial PQ', 0.6042, '60.42% (+2.12 pp)', Color(0xFFC084FC)),
      ('Mean Panoptic Quality', 0.5027, '50.27% (+0.47 pp)', _cyan),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TME-V2 REPORTED PERFORMANCE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _textSub,
                  letterSpacing: 0.7,
                ),
              ),
              Text(
                'bPQ 0.6503  •  F1 0.7906',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _emerald,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          for (final bar in bars) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(bar.$1,
                    style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: _textMain)),
                Text(bar.$3,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: bar.$4)),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: bar.$2,
                minHeight: 7,
                backgroundColor: _bg,
                color: bar.$4,
              ),
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;

  const _SectionHeading({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          eyebrow,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: _emerald,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w700,
            color: _textMain,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, color: _textSub, height: 1.5),
          ),
        ),
      ],
    );
  }
}

class _CapabilitiesGrid extends StatelessWidget {
  final bool isDesktop;
  const _CapabilitiesGrid({required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    const features = [
      (
        Icons.image_outlined,
        'Original H&E Preservation',
        'Stores unmodified biopsy bytes and validates channel and H&E compatibility before running inference.'
      ),
      (
        Icons.grid_on_rounded,
        'Overlapping 256×256 Tiling',
        'Processes overlapping patches with manifest-sourced normalization and seamless global stitching.'
      ),
      (
        Icons.hub_outlined,
        'ResNet34 + Transformer',
        'Combines local cellular morphology with broader tissue context for instance segmentation and typing.'
      ),
      (
        Icons.bubble_chart_outlined,
        '5-Class + Uncertainty Review',
        '132-D typing across five nuclei categories while flagging low-confidence cells for human review.'
      ),
      (
        Icons.fact_check_outlined,
        'Tumor Context Confirmation',
        'Pathologists confirm tumor ROI before spatial scoring—never inferring tumor from neoplastic counts alone.'
      ),
      (
        Icons.description_outlined,
        'Deterministic PDF Reports',
        'Exports structured case summaries, overlays, and HOT / COLD / EXCLUDED TME profiles.'
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: features.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isDesktop ? 3 : 1,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: 175,
      ),
      itemBuilder: (_, i) {
        final f = features[i];
        return _HoverCard(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: _emerald.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(f.$1, size: 20, color: _emerald),
              ),
              const SizedBox(height: 14),
              Text(
                f.$2,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: _textMain,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                f.$3,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: _textSub,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TmeProfilesStrip extends StatelessWidget {
  final bool isDesktop;
  const _TmeProfilesStrip({required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    const cards = [
      (
        'HOT TME',
        Color(0xFFEF4444),
        'Immune cells present within confirmed tumour regions.'
      ),
      (
        'COLD TME',
        Color(0xFF38BDF8),
        'Low immune presence in the analysed tissue region.'
      ),
      (
        'EXCLUDED TME',
        Color(0xFFF59E0B),
        'Immune cells concentrate outside confirmed tumour regions.'
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cards.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isDesktop ? 3 : 1,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: 120,
      ),
      itemBuilder: (_, i) {
        final c = cards[i];
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.$2.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                c.$1,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: c.$2,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                c.$3,
                style: const TextStyle(fontSize: 13.5, color: _textSub),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BenchmarkHeroStats extends StatelessWidget {
  final bool isDesktop;
  const _BenchmarkHeroStats({required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    const stats = [
      ('0.6503', 'Reported Binary PQ (bPQ)', _emerald),
      ('0.7906', 'Reported Detection F1', _cyan),
      ('+15.53 pp', 'Inflammatory PQ Gain vs Baseline', _emerald),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: stats.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isDesktop ? 3 : 1,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: 118,
      ),
      itemBuilder: (_, i) {
        final s = stats[i];
        return Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: _surfaceCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                s.$1,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: s.$3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                s.$2,
                style: const TextStyle(fontSize: 13.5, color: _textSub),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BenchmarkTableCard extends StatelessWidget {
  const _BenchmarkTableCard();

  @override
  Widget build(BuildContext context) {
    const rows = [
      ('Mean Panoptic Quality', '49.80%', '50.27%', '+0.47 pp', true),
      ('Neoplastic PQ', '58.10%', '60.00%', '+1.90 pp', true),
      ('Inflammatory PQ', '41.70%', '57.23%', '+15.53 pp', true),
      ('Connective PQ', '42.30%', '47.12%', '+4.82 pp', true),
      ('Dead / 4th Category PQ', '14.90%', '26.58%', '+11.68 pp', true),
      ('Epithelial PQ', '58.30%', '60.42%', '+2.12 pp', true),
      ('Binary PQ', '67.93%', '65.03%', '-2.90 pp', false),
    ];

    return Container(
      decoration: BoxDecoration(
        color: _surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(_surface),
              columns: const [
                DataColumn(label: Text('METRIC')),
                DataColumn(label: Text('CELLVIT-SAM-H')),
                DataColumn(label: Text('TME-V2')),
                DataColumn(label: Text('DIFFERENCE')),
              ],
              rows: rows.map((row) {
                return DataRow(
                  cells: [
                    DataCell(Text(row.$1,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, color: _textMain))),
                    DataCell(
                        Text(row.$2, style: const TextStyle(color: _textSub))),
                    DataCell(Text(row.$3,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, color: _textMain))),
                    DataCell(StatusBadge(
                      label: row.$4,
                      color: row.$5 ? _emerald : const Color(0xFFF59E0B),
                    )),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArchitectureGrid extends StatelessWidget {
  final bool isDesktop;
  const _ArchitectureGrid({required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    const layers = [
      (
        'PRESENTATION',
        'Flutter + Riverpod',
        'Web & mobile workstation, slide viewer, uncertainty review, and PDF export.'
      ),
      (
        'APPLICATION',
        'FastAPI + JWT / RBAC',
        'Role-isolated endpoints (Clinician, Admin, Patient) and RQ background worker.'
      ),
      (
        'ANALYSIS',
        'tme_nuclei_v2 TorchScript',
        'Checksum-verified models, watershed, 132-D typing, calibration, and stitching.'
      ),
      (
        'DATA',
        'Supabase PostgreSQL + RLS',
        'Row-level security per clinician, immutable slide assets, and persisted runs.'
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: layers.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isDesktop ? 2 : 1,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: 138,
      ),
      itemBuilder: (_, i) {
        final l = layers[i];
        return Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: _surfaceCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l.$1,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _emerald,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l.$2,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _textMain,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l.$3,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: _textSub),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DefenceCreditsBanner extends StatelessWidget {
  final bool isDesktop;
  final bool isSignedIn;

  const _DefenceCreditsBanner({
    required this.isDesktop,
    required this.isSignedIn,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isDesktop ? 32 : 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _emerald.withValues(alpha: 0.14),
            _cyan.withValues(alpha: 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _emerald.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FINAL EXTERNAL DEFENCE  •  BAHRIA UNIVERSITY ISLAMABAD',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: _emerald,
                    letterSpacing: 0.8,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Muhammad Talha Younus (01-135231-067)  •  Muhammad Zubair (01-135231-096)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _textMain,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Department of Information Technology — Decision support only; final clinical interpretation remains with the pathologist.',
                  style: TextStyle(fontSize: 13, color: _textSub),
                ),
              ],
            ),
          ),
          if (isDesktop) ...[
            const SizedBox(width: 24),
            FilledButton(
              onPressed: () =>
                  context.go(isSignedIn ? '/dashboard' : '/login'),
              style: FilledButton.styleFrom(
                backgroundColor: _emerald,
                foregroundColor: Colors.black,
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                isSignedIn ? 'Launch Workbench' : 'Sign In',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HoverCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _HoverCard({
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  State<_HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<_HoverCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: _hovered ? const Color(0xFF172130) : _surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _hovered ? _emerald.withValues(alpha: 0.5) : _border,
          ),
        ),
        child: widget.child,
      ),
    );
  }
}

class _VisualPipelineShowcase extends StatelessWidget {
  final bool isDesktop;
  const _VisualPipelineShowcase({required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    const stages = [
      (
        'STAGE 01',
        'Input H&E Biopsy Slide',
        'assets/images/he_biopsy_sample.jpg',
        'Original brightfield H&E patch preserved without recompression.',
      ),
      (
        'STAGE 02',
        '5-Class Nuclei Segmentation',
        'assets/images/nuclei_overlay_sample.jpg',
        'Instance masks & 132-D typing with abstention for uncertain cells.',
      ),
      (
        'STAGE 03',
        'Spatial TME Profile Map',
        'assets/images/tme_spatial_sample.jpg',
        'Tumour-immune spatial distribution mapped to HOT, COLD, or EXCLUDED.',
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: stages.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isDesktop ? 3 : 1,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: 315,
      ),
      itemBuilder: (_, i) {
        final s = stages[i];
        return _HoverCard(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 190,
                  child: Image.asset(s.$3, fit: BoxFit.cover),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.$1,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: _emerald,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.$2,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: _textMain,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.$4,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: _textSub,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BenchmarkVisualBars extends StatelessWidget {
  const _BenchmarkVisualBars();

  @override
  Widget build(BuildContext context) {
    const items = [
      ('Mean Panoptic Quality', 0.4980, 0.5027, '+0.47 pp'),
      ('Neoplastic PQ', 0.5810, 0.6000, '+1.90 pp'),
      ('Inflammatory PQ', 0.4170, 0.5723, '+15.53 pp'),
      ('Connective PQ', 0.4230, 0.4712, '+4.82 pp'),
      ('Epithelial PQ', 0.5830, 0.6042, '+2.12 pp'),
      ('Binary PQ', 0.6793, 0.6503, '-2.90 pp'),
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Wrap(
            spacing: 18,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'VISUAL BENCHMARK COMPARISON',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: _textMain,
                  letterSpacing: 0.8,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 10,
                    height: 10,
                    child: DecoratedBox(
                        decoration: BoxDecoration(color: Color(0xFF475569))),
                  ),
                  SizedBox(width: 6),
                  Text('CellViT-SAM-H',
                      style: TextStyle(fontSize: 12, color: _textSub)),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 10,
                    height: 10,
                    child: DecoratedBox(decoration: BoxDecoration(color: _emerald)),
                  ),
                  SizedBox(width: 6),
                  Text('TME-V2',
                      style: TextStyle(fontSize: 12, color: _textMain)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          for (final item in items) ...[
            Row(
              children: [
                SizedBox(
                  width: 165,
                  child: Text(
                    item.$1,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: _textMain,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: item.$2,
                          minHeight: 6,
                          backgroundColor: _bg,
                          color: const Color(0xFF475569),
                        ),
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: item.$3,
                          minHeight: 6,
                          backgroundColor: _bg,
                          color: _emerald,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                SizedBox(
                  width: 78,
                  child: Text(
                    item.$4,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: item.$4.startsWith('+')
                          ? _emerald
                          : const Color(0xFFF59E0B),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
