import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Design tokens
// Near-black ink canvas, hematoxylin-violet / eosin-rose atmosphere (the two
// H&E stains) and a single emerald action colour.
// ─────────────────────────────────────────────────────────────────────────────
const _bg = Color(0xFF06080C);
const _panel = Color(0xFF0A0F15);
const _card = Color(0xFF0F151D);
const _line = Color(0xFF1B2430);
const _emerald = Color(0xFF10B981);
const _mint = Color(0xFF6EE7B7);
const _violet = Color(0xFF8B7CF6);
const _rose = Color(0xFFF472B6);
const _sky = Color(0xFF38BDF8);
const _amber = Color(0xFFF59E0B);
const _ink = Color(0xFFF4F7FB);
const _sub = Color(0xFF9AA8BA);
const _dim = Color(0xFF66758A);

// Nuclei class colours – identical to the analysis workspace overlay.
const _cNeoplastic = Color(0xFFFF6B81);
const _cInflammatory = Color(0xFF55B7FF);
const _cConnective = Color(0xFF52D6A6);
const _cDead = Color(0xFFB7B7C9);
const _cEpithelial = Color(0xFFC792EA);
const _cUncertain = Color(0xFFFFC857);

const _imgHe = 'assets/images/he_biopsy_sample.jpg';
const _imgOverlay = 'assets/images/nuclei_overlay_sample.jpg';
const _imgTme = 'assets/images/tme_spatial_sample.jpg';

bool _wide(BuildContext c) => MediaQuery.sizeOf(c).width >= 980;
double _hpad(BuildContext c) => _wide(c) ? 40 : 20;

enum _Sec { home, product, workflow, benchmarks, architecture, defence }

extension on _Sec {
  String get label => switch (this) {
        _Sec.home => 'Home',
        _Sec.product => 'Product',
        _Sec.workflow => 'Workflow',
        _Sec.benchmarks => 'Benchmarks',
        _Sec.architecture => 'Architecture',
        _Sec.defence => 'Defence',
      };
}

/// Public landing page served at `/`.
class ProjectOverviewScreen extends ConsumerStatefulWidget {
  const ProjectOverviewScreen({super.key});

  @override
  ConsumerState<ProjectOverviewScreen> createState() =>
      _ProjectOverviewScreenState();
}

class _ProjectOverviewScreenState extends ConsumerState<ProjectOverviewScreen> {
  final _scroll = ScrollController();
  final _keys = {for (final s in _Sec.values) s: GlobalKey()};
  final _active = ValueNotifier<_Sec>(_Sec.home);
  final _scrolled = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _active.dispose();
    _scrolled.dispose();
    super.dispose();
  }

  void _onScroll() {
    var current = _Sec.home;
    for (final s in _Sec.values) {
      final ctx = _keys[s]!.currentContext;
      final box = ctx?.findRenderObject();
      if (box is! RenderBox || !box.attached) continue;
      if (box.localToGlobal(Offset.zero).dy <= 220) current = s;
    }
    if (_active.value != current) _active.value = current;
    final scrolled = _scroll.hasClients && _scroll.offset > 24;
    if (_scrolled.value != scrolled) _scrolled.value = scrolled;
  }

  void _goto(_Sec s) {
    final ctx = _keys[s]!.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSignedIn = ref.watch(currentUserProvider) != null;

    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scroll,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Hero(
                  key: _keys[_Sec.home],
                  isSignedIn: isSignedIn,
                  onBenchmarks: () => _goto(_Sec.benchmarks),
                ),
                const _TechMarquee(),
                const _StatsBand(),
                _ProductSection(key: _keys[_Sec.product]),
                const _TmeProfilesSection(),
                _WorkflowSection(key: _keys[_Sec.workflow]),
                _BenchmarksSection(key: _keys[_Sec.benchmarks]),
                _ArchitectureSection(key: _keys[_Sec.architecture]),
                _CtaSection(key: _keys[_Sec.defence], isSignedIn: isSignedIn),
                _Footer(isSignedIn: isSignedIn),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _FloatingNav(
              isSignedIn: isSignedIn,
              active: _active,
              scrolled: _scrolled,
              onSelect: _goto,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Navigation
// ─────────────────────────────────────────────────────────────────────────────
class _FloatingNav extends StatelessWidget {
  const _FloatingNav({
    required this.isSignedIn,
    required this.active,
    required this.scrolled,
    required this.onSelect,
  });

  final bool isSignedIn;
  final ValueNotifier<_Sec> active;
  final ValueNotifier<bool> scrolled;
  final ValueChanged<_Sec> onSelect;

  static const _items = [
    _Sec.product,
    _Sec.workflow,
    _Sec.benchmarks,
    _Sec.architecture,
    _Sec.defence,
  ];

  @override
  Widget build(BuildContext context) {
    final wide = _wide(context);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: AnimatedBuilder(
              animation: Listenable.merge([active, scrolled]),
              builder: (context, _) {
                final solid = scrolled.value;
                return ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                      decoration: BoxDecoration(
                        color: (solid ? _bg : Colors.black)
                            .withValues(alpha: solid ? 0.72 : 0.28),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color:
                              Colors.white.withValues(alpha: solid ? 0.12 : 0.08),
                        ),
                      ),
                      child: Row(
                        children: [
                          Flexible(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => onSelect(_Sec.home),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _LogoMark(size: 30),
                                  SizedBox(width: 10),
                                  Flexible(
                                    child: Text(
                                      'TME-Insight',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: _ink,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (wide)
                            Flexible(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (final s in _items)
                                      _NavItem(
                                        label: s.label,
                                        selected: active.value == s,
                                        onTap: () => onSelect(s),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          if (wide) const SizedBox(width: 10),
                          if (!wide)
                            PopupMenuButton<_Sec>(
                              tooltip: 'Menu',
                              color: _panel,
                              icon: const Icon(Icons.menu_rounded,
                                  color: _sub, size: 22),
                              onSelected: onSelect,
                              itemBuilder: (_) => [
                                for (final s in _items)
                                  PopupMenuItem(
                                    value: s,
                                    child: Text(s.label,
                                        style: const TextStyle(color: _ink)),
                                  ),
                              ],
                            ),
                          _NavCta(isSignedIn: isSignedIn, compact: !wide),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final on = widget.selected || _hover;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: widget.selected ? 0.09 : (_hover ? 0.05 : 0)),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: on ? _ink : _sub,
            ),
          ),
        ),
      ),
    );
  }
}

class _NavCta extends StatelessWidget {
  const _NavCta({required this.isSignedIn, required this.compact});

  final bool isSignedIn;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!isSignedIn && !compact)
          TextButton(
            onPressed: () => context.go('/register'),
            style: TextButton.styleFrom(foregroundColor: _sub),
            child: const Text('Register'),
          ),
        const SizedBox(width: 4),
        _PrimaryButton(
          label: isSignedIn ? 'Workbench' : 'Sign in',
          dense: true,
          onTap: () => context.go(isSignedIn ? '/dashboard' : '/login'),
        ),
      ],
    );
  }
}

/// A stylised nucleus: a violet-rose rounded tile with an elliptical
/// membrane and an off-centre nucleolus.
class _LogoMark extends StatelessWidget {
  const _LogoMark({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _LogoPainter());
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.width * 0.3),
    );
    canvas.drawRRect(
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_violet, _rose],
        ).createShader(Offset.zero & size),
    );
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.5);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: size.width * 0.66,
        height: size.height * 0.42,
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.075
        ..color = Colors.white.withValues(alpha: 0.95),
    );
    canvas.drawCircle(
      Offset(size.width * 0.06, 0),
      size.width * 0.085,
      Paint()..color = Colors.white,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero
// ─────────────────────────────────────────────────────────────────────────────
class _Hero extends StatefulWidget {
  const _Hero({super.key, required this.isSignedIn, required this.onBenchmarks});

  final bool isSignedIn;
  final VoidCallback onBenchmarks;

  @override
  State<_Hero> createState() => _HeroState();
}

class _HeroState extends State<_Hero> with SingleTickerProviderStateMixin {
  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 60),
  )..repeat();
  final _particles = _makeParticles();

  @override
  void dispose() {
    _ambient.dispose();
    super.dispose();
  }

  Widget _glow({
    double? left,
    double? right,
    double? top,
    double? bottom,
    required double size,
    required Color color,
    required double alpha,
  }) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: alpha), color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = _wide(context);
    final headSize = wide ? 66.0 : 40.0;

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Reveal(child: _AnnouncePill()),
        const SizedBox(height: 26),
        _Reveal(
          delay: const Duration(milliseconds: 90),
          child: Text(
            'From H&E slide to',
            style: TextStyle(
              fontSize: headSize,
              height: 1.04,
              fontWeight: FontWeight.w800,
              letterSpacing: -2.2,
              color: _ink,
            ),
          ),
        ),
        _Reveal(
          delay: const Duration(milliseconds: 170),
          child: _GradientText(
            'spatial TME profile.',
            colors: const [_mint, _sky, _violet],
            style: TextStyle(
              fontSize: headSize,
              height: 1.06,
              fontWeight: FontWeight.w800,
              letterSpacing: -2.2,
            ),
          ),
        ),
        const SizedBox(height: 24),
        _Reveal(
          delay: const Duration(milliseconds: 250),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: const Text(
              'TME-Insight segments nuclei, classifies them into five categories and — once a pathologist confirms tumour context — profiles the spatial microenvironment as HOT, COLD or EXCLUDED.',
              style: TextStyle(fontSize: 17, height: 1.65, color: _sub),
            ),
          ),
        ),
        const SizedBox(height: 34),
        _Reveal(
          delay: const Duration(milliseconds: 330),
          child: Wrap(
            spacing: 14,
            runSpacing: 12,
            children: [
              _PrimaryButton(
                label: widget.isSignedIn ? 'Open workbench' : 'Sign in to platform',
                onTap: () => context
                    .go(widget.isSignedIn ? '/dashboard' : '/login'),
              ),
              _GhostButton(
                label: 'See benchmarks',
                onTap: widget.onBenchmarks,
              ),
            ],
          ),
        ),
        const SizedBox(height: 36),
        const _Reveal(
          delay: Duration(milliseconds: 410),
          child: Wrap(
            spacing: 24,
            runSpacing: 10,
            children: [
              _Check('Original H&E preserved'),
              _Check('Pathologist-in-the-loop'),
              _Check('Decision support only'),
            ],
          ),
        ),
      ],
    );

    return ClipRect(
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _ambient,
                builder: (context, _) {
                  final t = _ambient.value * 2 * math.pi;
                  return Stack(
                    children: [
                      _glow(
                        left: -180 + math.sin(t * 2) * 50,
                        top: -140 + math.cos(t * 2) * 30,
                        size: 720,
                        color: _violet,
                        alpha: 0.24,
                      ),
                      _glow(
                        right: -160 + math.cos(t * 3) * 40,
                        top: 60 + math.sin(t * 3) * 40,
                        size: 640,
                        color: _rose,
                        alpha: 0.15,
                      ),
                      _glow(
                        left: 260 + math.sin(t * 4) * 60,
                        bottom: -260,
                        size: 640,
                        color: _emerald,
                        alpha: 0.13,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _ParticlePainter(_ambient, _particles)),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 170,
            child: const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x0006080C), _bg],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              _hpad(context),
              wide ? 150 : 118,
              _hpad(context),
              wide ? 120 : 72,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(flex: 11, child: copy),
                          const SizedBox(width: 56),
                          const Expanded(flex: 12, child: _HeroViewer()),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          copy,
                          const SizedBox(height: 48),
                          const _HeroViewer(),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnnouncePill extends StatelessWidget {
  const _AnnouncePill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 7, 16, 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PulseDot(color: _emerald),
          SizedBox(width: 10),
          Flexible(
            child: Text(
              'Final External Defence  ·  Bahria University Islamabad',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: _sub,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.check_rounded, size: 16, color: _emerald),
        const SizedBox(width: 7),
        Text(text, style: const TextStyle(fontSize: 13, color: _sub)),
      ],
    );
  }
}

/// The hero product window: a before/after slider that reveals the nuclei
/// overlay on top of the raw H&E, with an analysis scan-line.
class _HeroViewer extends StatelessWidget {
  const _HeroViewer();

  @override
  Widget build(BuildContext context) {
    final wide = _wide(context);
    return _Reveal(
      delay: const Duration(milliseconds: 220),
      dy: 0.08,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              color: _card.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
              boxShadow: [
                BoxShadow(
                  color: _violet.withValues(alpha: 0.26),
                  blurRadius: 100,
                  offset: const Offset(0, 36),
                ),
                BoxShadow(
                  color: _emerald.withValues(alpha: 0.10),
                  blurRadius: 70,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    children: [
                      const _WindowDots(),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Text(
                          'tme_nuclei_v2  ·  overlapping 256×256 tiles',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: _dim),
                        ),
                      ),
                      if (wide) const _Pill('ILLUSTRATIVE SAMPLE', _sky),
                    ],
                  ),
                ),
                const Divider(height: 1, color: _line),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: const AspectRatio(
                      aspectRatio: 1.28,
                      child: _CompareSlider(),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(18, 4, 18, 16),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _LegendDot('Neoplastic', _cNeoplastic),
                      _LegendDot('Inflammatory', _cInflammatory),
                      _LegendDot('Connective', _cConnective),
                      _LegendDot('Epithelial', _cEpithelial),
                      _LegendDot('Dead', _cDead),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: -20,
            right: wide ? -18 : 4,
            child: const _Bob(
              child: _FloatStat(
                label: 'DETECTION F1',
                value: '0.7906',
                color: _mint,
              ),
            ),
          ),
          Positioned(
            bottom: 70,
            left: wide ? -34 : -6,
            child: const _Bob(
              phase: 0.5,
              child: _FloatStat(
                label: 'BINARY PQ',
                value: '0.6503',
                color: _violet,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WindowDots extends StatelessWidget {
  const _WindowDots();

  @override
  Widget build(BuildContext context) {
    Widget dot(Color c) => Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.only(right: 6),
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        dot(const Color(0xFFEF4444)),
        dot(const Color(0xFFF59E0B)),
        dot(_emerald),
      ],
    );
  }
}

class _FloatStat extends StatelessWidget {
  const _FloatStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 20, 12),
      decoration: BoxDecoration(
        color: _panel.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.25),
            blurRadius: 36,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'REPORTED · $label',
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: _dim,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: -0.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _FractionClipper extends CustomClipper<Rect> {
  const _FractionClipper(this.fraction);
  final double fraction;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(covariant _FractionClipper oldClipper) =>
      oldClipper.fraction != fraction;
}

class _CompareSlider extends StatefulWidget {
  const _CompareSlider();

  @override
  State<_CompareSlider> createState() => _CompareSliderState();
}

class _CompareSliderState extends State<_CompareSlider>
    with TickerProviderStateMixin {
  static final _sweep = TweenSequence<double>([
    TweenSequenceItem(tween: ConstantTween(0.5), weight: 1.2),
    TweenSequenceItem(
      tween: Tween(begin: 0.5, end: 0.18)
          .chain(CurveTween(curve: Curves.easeInOutCubic)),
      weight: 1.4,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 0.18, end: 0.8)
          .chain(CurveTween(curve: Curves.easeInOutCubic)),
      weight: 2.6,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 0.8, end: 0.55)
          .chain(CurveTween(curve: Curves.easeInOutCubic)),
      weight: 1.2,
    ),
  ]);

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );
  late final AnimationController _scan = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4600),
  )..repeat();

  double _t = 0.5;
  bool _touched = false;

  @override
  void initState() {
    super.initState();
    _intro.addListener(() {
      if (!_touched) setState(() => _t = _sweep.evaluate(_intro));
    });
    _intro.forward();
  }

  @override
  void dispose() {
    _intro.dispose();
    _scan.dispose();
    super.dispose();
  }

  void _setFromDx(double dx, double w) {
    setState(() {
      _touched = true;
      _t = (dx / w).clamp(0.04, 0.96);
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;
        final x = w * _t;

        return MouseRegion(
          cursor: SystemMouseCursors.resizeLeftRight,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => _setFromDx(d.localPosition.dx, w),
            onHorizontalDragStart: (d) => _setFromDx(d.localPosition.dx, w),
            onHorizontalDragUpdate: (d) => _setFromDx(d.localPosition.dx, w),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(_imgOverlay, fit: BoxFit.cover),
                ClipRect(
                  clipper: _FractionClipper(_t),
                  child: Image.asset(_imgHe, fit: BoxFit.cover),
                ),
                IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _scan,
                    builder: (context, _) {
                      final y = _scan.value * h;
                      return Stack(
                        children: [
                          Positioned(
                            left: 0,
                            right: 0,
                            top: y - 46,
                            height: 46,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    _mint.withValues(alpha: 0),
                                    _mint.withValues(alpha: 0.16),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            top: y,
                            height: 1.5,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: _mint.withValues(alpha: 0.9),
                                boxShadow: [
                                  BoxShadow(
                                    color: _mint.withValues(alpha: 0.7),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Positioned(
                  left: x - 1,
                  top: 0,
                  bottom: 0,
                  width: 2,
                  child: const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(color: Color(0x66000000), blurRadius: 8),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: x - 21,
                  top: h / 2 - 21,
                  width: 42,
                  height: 42,
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.4),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.unfold_more_rounded,
                        size: 22,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
                const Positioned(
                  top: 12,
                  left: 12,
                  child: IgnorePointer(child: _GlassTag('H&E INPUT')),
                ),
                const Positioned(
                  top: 12,
                  right: 12,
                  child: IgnorePointer(child: _GlassTag('NUCLEI · 5-CLASS')),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GlassTag extends StatelessWidget {
  const _GlassTag(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: 0.9,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Ambient painters
// ─────────────────────────────────────────────────────────────────────────────
class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const step = 30.0;
    final paint = Paint();
    final cx = size.width / 2;
    for (var y = step / 2; y < size.height; y += step) {
      for (var x = step / 2; x < size.width; x += step) {
        final dx = (x - cx) / (size.width * 0.62);
        final dy = y / (size.height * 0.95);
        final d = math.sqrt(dx * dx + dy * dy);
        final a = (1 - d).clamp(0.0, 1.0) * 0.22;
        if (a <= 0.01) continue;
        paint.color = Colors.white.withValues(alpha: a);
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Nucleus {
  const _Nucleus({
    required this.x,
    required this.y,
    required this.size,
    required this.aspect,
    required this.rot,
    required this.dir,
    required this.phase,
    required this.freq,
    required this.color,
    required this.blurred,
  });

  final double x, y, size, aspect, rot, dir, phase;
  final int freq;
  final Color color;
  final bool blurred;
}

List<_Nucleus> _makeParticles() {
  final rnd = math.Random(11);
  const colors = [_violet, _rose, _mint, _sky];
  return List.generate(
    34,
    (i) => _Nucleus(
      x: rnd.nextDouble(),
      y: rnd.nextDouble(),
      size: 10 + rnd.nextDouble() * 28,
      aspect: 0.62 + rnd.nextDouble() * 0.3,
      rot: rnd.nextDouble() * math.pi,
      dir: rnd.nextBool() ? 1 : -1,
      phase: rnd.nextDouble() * math.pi * 2,
      freq: 1 + rnd.nextInt(3),
      color: colors[rnd.nextInt(colors.length)],
      blurred: rnd.nextDouble() < 0.45,
    ),
  );
}

/// Slowly drifting nuclei silhouettes behind the hero (loops seamlessly).
class _ParticlePainter extends CustomPainter {
  _ParticlePainter(this.t, this.particles) : super(repaint: t);

  final Animation<double> t;
  final List<_Nucleus> particles;

  @override
  void paint(Canvas canvas, Size size) {
    final tv = t.value;
    for (final p in particles) {
      final x = ((((p.x + p.dir * tv) % 1) + 1) % 1) * size.width;
      final y = p.y * size.height +
          math.sin(tv * 2 * math.pi * p.freq + p.phase) * 18;
      final fill = Paint()..color = p.color.withValues(alpha: 0.07);
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = p.color.withValues(alpha: 0.28);
      final core = Paint()..color = p.color.withValues(alpha: 0.24);
      if (p.blurred) {
        const blur = MaskFilter.blur(BlurStyle.normal, 5);
        fill.maskFilter = blur;
        stroke.maskFilter = blur;
        core.maskFilter = blur;
      }
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rot);
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: p.size,
        height: p.size * p.aspect,
      );
      canvas.drawOval(rect, fill);
      canvas.drawOval(rect, stroke);
      canvas.drawCircle(Offset(p.size * 0.08, 0), p.size * 0.12, core);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Tech marquee + stats
// ─────────────────────────────────────────────────────────────────────────────
class _TechMarquee extends StatefulWidget {
  const _TechMarquee();

  @override
  State<_TechMarquee> createState() => _TechMarqueeState();
}

class _TechMarqueeState extends State<_TechMarquee>
    with SingleTickerProviderStateMixin {
  static const _items = [
    'tme_nuclei_v2 TorchScript',
    'ResNet34 encoder',
    'Transformer context',
    '256×256 overlapping tiles',
    'Watershed instance separation',
    '132-D typing descriptor',
    'Uncertainty abstention',
    'Pathologist tumour-context gate',
    'FastAPI · JWT · RBAC',
    'Supabase Row Level Security',
    'Flutter · Riverpod',
    'Deterministic PDF reports',
  ];

  final _controller = ScrollController();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  double _offset = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      final dt = (elapsed - _last).inMicroseconds / 1e6;
      _last = elapsed;
      if (!_controller.hasClients || !_controller.position.hasContentDimensions) {
        return;
      }
      _offset += 42 * dt;
      _controller.jumpTo(_offset);
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      decoration: const BoxDecoration(
        color: _panel,
        border: Border.symmetric(horizontal: BorderSide(color: _line)),
      ),
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => const LinearGradient(
          colors: [
            Colors.transparent,
            Colors.white,
            Colors.white,
            Colors.transparent,
          ],
          stops: [0, 0.08, 0.92, 1],
        ).createShader(bounds),
        child: ListView.builder(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, i) {
            final text = _items[i % _items.length];
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 26),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: [_violet, _rose, _mint, _sky][i % 4],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      text,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: _sub,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StatsBand extends StatelessWidget {
  const _StatsBand();

  @override
  Widget build(BuildContext context) {
    const stats = [
      _StatData(0.6503, 4, 'Reported binary PQ (bPQ)'),
      _StatData(0.7906, 4, 'Reported detection F1'),
      _StatData(5, 0, 'Nuclei categories'),
      _StatData(3, 0, 'TME profiles · HOT · COLD · EXCLUDED'),
    ];

    return _OnVisible(
      builder: (context, seen) {
        final cells = [
          for (final s in stats) _StatCell(data: s, run: seen),
        ];
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: _hpad(context),
            vertical: _wide(context) ? 72 : 48,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: _wide(context)
                  ? Row(
                      children: [
                        for (var i = 0; i < cells.length; i++) ...[
                          Expanded(child: cells[i]),
                          if (i < cells.length - 1)
                            Container(width: 1, height: 64, color: _line),
                        ],
                      ],
                    )
                  : Column(
                      children: [
                        Row(children: [
                          Expanded(child: cells[0]),
                          Expanded(child: cells[1]),
                        ]),
                        const SizedBox(height: 32),
                        Row(children: [
                          Expanded(child: cells[2]),
                          Expanded(child: cells[3]),
                        ]),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _StatData {
  const _StatData(this.value, this.decimals, this.label);
  final double value;
  final int decimals;
  final String label;
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.data, required this.run});
  final _StatData data;
  final bool run;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: run ? data.value : 0),
          duration: const Duration(milliseconds: 1700),
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => _GradientText(
            v.toStringAsFixed(data.decimals),
            colors: const [_mint, _sky],
            style: TextStyle(
              fontSize: _wide(context) ? 54 : 40,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.8,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            data.label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13.5, color: _sub, height: 1.4),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Product (bento)
// ─────────────────────────────────────────────────────────────────────────────
class _ProductSection extends StatelessWidget {
  const _ProductSection({super.key});

  @override
  Widget build(BuildContext context) {
    return _Band(
      color: _panel,
      border: true,
      child: Column(
        children: [
          const _Reveal(
            child: _Heading(
              eyebrow: 'THE PLATFORM',
              title: 'Everything between the slide',
              highlight: 'and the spatial profile.',
              subtitle:
                  'Each stage preserves source fidelity and keeps uncertain nuclei reviewable by the pathologist.',
            ),
          ),
          const SizedBox(height: 56),
          LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth >= 900;
              final cards = <Widget>[
                const _BentoSource(),
                const _BentoClasses(),
                const _BentoReview(),
                const _BentoTme(),
                const _BentoReport(),
              ];
              if (!wide) {
                const heights = [460.0, 535.0, 415.0, 380.0, 380.0];
                return Column(
                  children: [
                    for (var i = 0; i < cards.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _Reveal(
                          child: SizedBox(height: heights[i], child: cards[i]),
                        ),
                      ),
                  ],
                );
              }
              return Column(
                children: [
                  SizedBox(
                    height: 510,
                    child: Row(
                      children: [
                        Expanded(
                          flex: 7,
                          child: _Reveal(child: cards[0]),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 5,
                          child: _Reveal(
                            delay: const Duration(milliseconds: 100),
                            child: cards[1],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 410,
                    child: Row(
                      children: [
                        Expanded(child: _Reveal(child: cards[2])),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _Reveal(
                            delay: const Duration(milliseconds: 100),
                            child: cards[3],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _Reveal(
                            delay: const Duration(milliseconds: 200),
                            child: cards[4],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _BentoSource extends StatelessWidget {
  const _BentoSource();

  @override
  Widget build(BuildContext context) {
    return _SpotlightCard(
      glow: _violet,
      padding: EdgeInsets.zero,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(_imgHe, fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [_card, Color(0xE60F151D), Color(0x000F151D)],
                stops: [0, 0.42, 1],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Eyebrow('SOURCE FIDELITY', _violet),
                SizedBox(height: 10),
                Text(
                  'Original H&E, never altered.',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                    letterSpacing: -0.8,
                    height: 1.1,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'The uploaded slide is stored as an immutable asset. Channels and stain compatibility are validated before any inference runs.',
                  style: TextStyle(fontSize: 14, height: 1.55, color: _sub),
                ),
                SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Pill('Channel check', _violet),
                    _Pill('Stain compatibility', _violet),
                    _Pill('Immutable asset', _violet),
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

class _BentoClasses extends StatelessWidget {
  const _BentoClasses();

  @override
  Widget build(BuildContext context) {
    const rows = [
      ('Neoplastic', _cNeoplastic),
      ('Inflammatory', _cInflammatory),
      ('Connective', _cConnective),
      ('Epithelial', _cEpithelial),
      ('Dead', _cDead),
    ];
    return _SpotlightCard(
      glow: _rose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Eyebrow('CLASSIFICATION', _rose),
          const SizedBox(height: 10),
          const Text(
            'Five nuclei categories',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: _ink,
              letterSpacing: -0.7,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '132-D typing fused with the pixel prediction, with calibrated abstention.',
            style: TextStyle(fontSize: 14, height: 1.5, color: _sub),
          ),
          const Spacer(),
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: _ClassRow(name: r.$1, color: r.$2),
            ),
          const SizedBox(height: 2),
          const _ClassRow(
            name: 'Uncertain',
            color: _cUncertain,
            trailing: 'abstained · sent to review',
          ),
        ],
      ),
    );
  }
}

class _ClassRow extends StatelessWidget {
  const _ClassRow({required this.name, required this.color, this.trailing});
  final String name;
  final Color color;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Text(
            name,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: _ink,
            ),
          ),
          if (trailing != null) ...[
            const Spacer(),
            Flexible(
              child: Text(
                trailing!,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11.5, color: _dim),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BentoReview extends StatelessWidget {
  const _BentoReview();

  @override
  Widget build(BuildContext context) {
    return _SpotlightCard(
      glow: _amber,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Eyebrow('HUMAN-IN-THE-LOOP', _amber),
          const SizedBox(height: 10),
          const Text(
            'Pathologist confirms context',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: _ink,
              letterSpacing: -0.5,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tumour presence is never inferred from neoplastic nuclei alone.',
            style: TextStyle(fontSize: 13.5, height: 1.5, color: _sub),
          ),
          const Spacer(),
          const _GateRow('Low-confidence nuclei', 'Review', _amber),
          const SizedBox(height: 8),
          const _GateRow('Tumour context', 'Confirm', _violet),
          const SizedBox(height: 8),
          const _GateRow('TME interpretation', 'Locked', _dim),
        ],
      ),
    );
  }
}

class _GateRow extends StatelessWidget {
  const _GateRow(this.label, this.status, this.color);
  final String label;
  final String status;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: _ink),
            ),
          ),
          _Pill(status, color),
        ],
      ),
    );
  }
}

class _BentoTme extends StatelessWidget {
  const _BentoTme();

  @override
  Widget build(BuildContext context) {
    return _SpotlightCard(
      glow: _emerald,
      padding: EdgeInsets.zero,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(_imgTme, fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [_card, Color(0xD90F151D), Color(0x000F151D)],
                stops: [0, 0.5, 1],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Eyebrow('SPATIAL ANALYSIS', _emerald),
                SizedBox(height: 10),
                Text(
                  'Spatial TME map',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Immune-to-tumour distribution drives HOT, COLD or EXCLUDED profiling. Illustrative visual.',
                  style: TextStyle(fontSize: 13.5, height: 1.5, color: _sub),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BentoReport extends StatelessWidget {
  const _BentoReport();

  @override
  Widget build(BuildContext context) {
    Widget bar(double w, {Color? color}) => Container(
          height: 7,
          width: w,
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: color ?? Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(4),
          ),
        );

    return _SpotlightCard(
      glow: _sky,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Eyebrow('REPORTING', _sky),
          const SizedBox(height: 10),
          const Text(
            'Deterministic PDF',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: _ink,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Case summary, overlays and the derived TME profile.',
            style: TextStyle(fontSize: 13.5, height: 1.5, color: _sub),
          ),
          const Spacer(),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bar(110, color: _sky.withValues(alpha: 0.5)),
                bar(190),
                bar(150),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 38,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        gradient: const LinearGradient(
                          colors: [Color(0x558B7CF6), Color(0x55F472B6)],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const _Pill('PROFILE', _emerald),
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

// ─────────────────────────────────────────────────────────────────────────────
// TME profiles
// ─────────────────────────────────────────────────────────────────────────────
enum _TmeMode { hot, cold, excluded }

class _TmeProfilesSection extends StatelessWidget {
  const _TmeProfilesSection();

  @override
  Widget build(BuildContext context) {
    const profiles = [
      (
        _TmeMode.hot,
        'HOT',
        _cNeoplastic,
        'Immune cells present within tumour regions.',
      ),
      (
        _TmeMode.cold,
        'COLD',
        _sky,
        'Low immune presence in the analysed region.',
      ),
      (
        _TmeMode.excluded,
        'EXCLUDED',
        _amber,
        'Immune cells concentrate outside tumour regions.',
      ),
    ];

    final cards = [
      for (final p in profiles)
        _SpotlightCard(
          glow: p.$3,
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 210,
                child: CustomPaint(painter: _TmeDiagramPainter(p.$1)),
              ),
              const Divider(height: 1, color: _line),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Pill(p.$2, p.$3),
                    const SizedBox(height: 12),
                    Text(
                      p.$4,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.5,
                        color: _ink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    ];

    return _Band(
      child: Column(
        children: [
          const _Reveal(
            child: _Heading(
              eyebrow: 'SPATIAL PROFILING',
              title: 'Three microenvironment',
              highlight: 'profiles, in one glance.',
              subtitle:
                  'After tumour context is confirmed, the spatial distribution of immune cells is summarised into one of three profiles.',
            ),
          ),
          const SizedBox(height: 52),
          LayoutBuilder(
            builder: (context, c) {
              if (c.maxWidth < 900) {
                return Column(
                  children: [
                    for (final card in cards)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _Reveal(child: card),
                      ),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < cards.length; i++) ...[
                    Expanded(
                      child: _Reveal(
                        delay: Duration(milliseconds: 100 * i),
                        child: cards[i],
                      ),
                    ),
                    if (i < cards.length - 1) const SizedBox(width: 16),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 26),
          const Wrap(
            spacing: 24,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              _LegendDot('Tumour region & cells', _cNeoplastic),
              _LegendDot('Immune cells', _sky),
              Text(
                'Conceptual illustration',
                style: TextStyle(fontSize: 12.5, color: _dim),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TmeDiagramPainter extends CustomPainter {
  _TmeDiagramPainter(this.mode);
  final _TmeMode mode;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final base = size.shortestSide * 0.31;

    final path = Path();
    const n = 120;
    for (var i = 0; i <= n; i++) {
      final a = i / n * math.pi * 2;
      final r = base * (1 + 0.12 * math.sin(3 * a + 0.6) + 0.07 * math.sin(5 * a + 1.9));
      final p = c + Offset(math.cos(a) * r * 1.25, math.sin(a) * r);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();

    canvas.drawPath(
      path,
      Paint()..color = _cNeoplastic.withValues(alpha: 0.10),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = _cNeoplastic.withValues(alpha: 0.85),
    );

    final rnd = math.Random(5);
    bool inBounds(Offset o) =>
        o.dx > 8 && o.dx < size.width - 8 && o.dy > 8 && o.dy < size.height - 8;

    // Tumour cells.
    final tumourPaint = Paint()..color = _cNeoplastic.withValues(alpha: 0.6);
    var placed = 0;
    var tries = 0;
    while (placed < 44 && tries < 4000) {
      tries++;
      final o = c +
          Offset((rnd.nextDouble() - 0.5) * base * 2.9,
              (rnd.nextDouble() - 0.5) * base * 2.4);
      if (!path.contains(o)) continue;
      canvas.drawCircle(o, 2.4, tumourPaint);
      placed++;
    }

    // Immune cells (placement defines the profile).
    final immuneCount = switch (mode) {
      _TmeMode.hot => 34,
      _TmeMode.cold => 5,
      _TmeMode.excluded => 32,
    };
    final immuneRnd = math.Random(switch (mode) {
      _TmeMode.hot => 21,
      _TmeMode.cold => 8,
      _TmeMode.excluded => 33,
    });
    final immunePaint = Paint()..color = _sky.withValues(alpha: 0.95);
    final glowPaint = Paint()
      ..color = _sky.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    placed = 0;
    tries = 0;
    while (placed < immuneCount && tries < 9000) {
      tries++;
      final o = Offset(
        8 + immuneRnd.nextDouble() * (size.width - 16),
        8 + immuneRnd.nextDouble() * (size.height - 16),
      );
      if (!inBounds(o)) continue;
      final inside = path.contains(o);
      final fromCentre = (o - c).distance;
      final ok = switch (mode) {
        _TmeMode.hot => inside,
        _TmeMode.cold => true,
        _TmeMode.excluded => !inside && fromCentre > base * 1.5 && fromCentre < base * 2.15,
      };
      if (!ok) continue;
      canvas.drawCircle(o, 5, glowPaint);
      canvas.drawCircle(o, 3, immunePaint);
      placed++;
    }
  }

  @override
  bool shouldRepaint(covariant _TmeDiagramPainter oldDelegate) =>
      oldDelegate.mode != mode;
}

// ─────────────────────────────────────────────────────────────────────────────
// Workflow
// ─────────────────────────────────────────────────────────────────────────────
class _WorkflowSection extends StatelessWidget {
  const _WorkflowSection({super.key});

  @override
  Widget build(BuildContext context) {
    const steps = [
      ('Upload', 'Select the H&E image and assign it to a patient case.'),
      ('Validate', 'Channel and stain-compatibility checks before inference.'),
      ('Analyse', 'Overlapping tiles → segmentation, typing and stitching.'),
      ('Review', 'Inspect overlays, resolve uncertain nuclei, confirm tumour.'),
      ('Report', 'Generate the deterministic case report with the TME profile.'),
    ];

    return _Band(
      color: _panel,
      border: true,
      child: Column(
        children: [
          const _Reveal(
            child: _Heading(
              eyebrow: 'WORKFLOW',
              title: 'Five steps from upload',
              highlight: 'to a reviewable report.',
              subtitle:
                  'One continuous workflow — no export, re-import or manual stitching between tools.',
            ),
          ),
          const SizedBox(height: 60),
          LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth >= 900;
              if (!wide) {
                return Column(
                  children: [
                    for (var i = 0; i < steps.length; i++)
                      _Reveal(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 22),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _StepBadge(i + 1),
                              const SizedBox(width: 18),
                              Expanded(
                                child: _StepText(steps[i].$1, steps[i].$2),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              }
              return Stack(
                children: [
                  Positioned(
                    left: c.maxWidth / 10,
                    right: c.maxWidth / 10,
                    top: 22,
                    child: Container(
                      height: 1.5,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [_violet, _rose, _emerald],
                        ),
                      ),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < steps.length; i++)
                        Expanded(
                          child: _Reveal(
                            delay: Duration(milliseconds: 90 * i),
                            child: Column(
                              children: [
                                _StepBadge(i + 1),
                                const SizedBox(height: 20),
                                _StepText(
                                  steps[i].$1,
                                  steps[i].$2,
                                  center: true,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StepBadge extends StatelessWidget {
  const _StepBadge(this.n);
  final int n;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _bg,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.18), width: 1.5),
        boxShadow: [
          BoxShadow(color: _violet.withValues(alpha: 0.35), blurRadius: 24),
        ],
      ),
      child: Text(
        '$n',
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: _ink,
        ),
      ),
    );
  }
}

class _StepText extends StatelessWidget {
  const _StepText(this.title, this.body, {this.center = false});
  final String title;
  final String body;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final align = center ? TextAlign.center : TextAlign.start;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: center ? 14 : 0),
      child: Column(
        crossAxisAlignment:
            center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          Text(
            title,
            textAlign: align,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            textAlign: align,
            style: const TextStyle(fontSize: 13.5, height: 1.55, color: _sub),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Benchmarks
// ─────────────────────────────────────────────────────────────────────────────
class _Metric {
  const _Metric(this.name, this.base, this.tme, this.delta);
  final String name;
  final double base;
  final double tme;
  final String delta;
  bool get positive => delta.startsWith('+');
}

const _metrics = [
  _Metric('Mean Panoptic Quality', 49.80, 50.27, '+0.47 pp'),
  _Metric('Neoplastic PQ', 58.10, 60.00, '+1.90 pp'),
  _Metric('Inflammatory PQ', 41.70, 57.23, '+15.53 pp'),
  _Metric('Connective PQ', 42.30, 47.12, '+4.82 pp'),
  _Metric('Dead PQ', 14.90, 26.58, '+11.68 pp'),
  _Metric('Epithelial PQ', 58.30, 60.42, '+2.12 pp'),
  _Metric('Binary PQ', 67.93, 65.03, '-2.90 pp'),
];

class _BenchmarksSection extends StatelessWidget {
  const _BenchmarksSection({super.key});

  @override
  Widget build(BuildContext context) {
    return _Band(
      child: Column(
        children: [
          const _Reveal(
            child: _Heading(
              eyebrow: 'EXPERIMENTAL RESULTS',
              title: 'CellViT-SAM-H vs TME-V2',
              highlight: 'reported benchmark.',
              subtitle:
                  'Panoptic quality across nuclei categories, as reported for this project.',
            ),
          ),
          const SizedBox(height: 52),
          LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth >= 900;
              final highlights = Column(
                children: const [
                  _Highlight(
                    value: '+15.53 pp',
                    label: 'Inflammatory PQ',
                    note: '57.23% vs 41.70%',
                    color: _cInflammatory,
                  ),
                  SizedBox(height: 14),
                  _Highlight(
                    value: '+11.68 pp',
                    label: 'Dead PQ',
                    note: '26.58% vs 14.90%',
                    color: _cDead,
                  ),
                  SizedBox(height: 14),
                  _Highlight(
                    value: '−2.90 pp',
                    label: 'Binary PQ',
                    note: '65.03% vs 67.93%',
                    color: _amber,
                  ),
                ],
              );
              const panel = _BenchmarkPanel();
              if (!wide) {
                return Column(
                  children: [
                    _Reveal(child: panel),
                    const SizedBox(height: 16),
                    _Reveal(child: highlights),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 7, child: _Reveal(child: panel)),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 4,
                    child: _Reveal(
                      delay: const Duration(milliseconds: 120),
                      child: highlights,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 28),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: const Text(
              'Values are reported benchmark figures, not proof of general superiority. Evaluation conditions are to be confirmed.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, height: 1.6, color: _dim),
            ),
          ),
        ],
      ),
    );
  }
}

class _Highlight extends StatelessWidget {
  const _Highlight({
    required this.value,
    required this.label,
    required this.note,
    required this.color,
  });

  final String value;
  final String label;
  final String note;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return _SpotlightCard(
      glow: color,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: _ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(note, style: const TextStyle(fontSize: 12.5, color: _dim)),
        ],
      ),
    );
  }
}

class _BenchmarkPanel extends StatefulWidget {
  const _BenchmarkPanel();

  @override
  State<_BenchmarkPanel> createState() => _BenchmarkPanelState();
}

class _BenchmarkPanelState extends State<_BenchmarkPanel> {
  bool _chart = true;

  @override
  Widget build(BuildContext context) {
    return _OnVisible(
      builder: (context, seen) => Container(
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _line),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    _LegendDot('CellViT-SAM-H', Color(0xFF64748B)),
                    SizedBox(width: 18),
                    _LegendDot('TME-V2', _emerald),
                  ],
                ),
                _Segmented(
                  chart: _chart,
                  onChanged: (v) => setState(() => _chart = v),
                ),
              ],
            ),
            const SizedBox(height: 24),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: _chart
                  ? Column(
                      key: const ValueKey('chart'),
                      children: [
                        for (var i = 0; i < _metrics.length; i++)
                          _MetricBars(
                            metric: _metrics[i],
                            run: seen,
                            delay: Duration(milliseconds: 80 * i),
                          ),
                      ],
                    )
                  : _MetricTable(key: const ValueKey('table')),
            ),
          ],
        ),
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.chart, required this.onChanged});
  final bool chart;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget seg(String text, bool value) {
      final on = chart == value;
      return GestureDetector(
        onTap: () => onChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: on ? Colors.white.withValues(alpha: 0.10) : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: on ? _ink : _dim,
            ),
          ),
        ),
      );
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: _line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [seg('Chart', true), seg('Table', false)],
        ),
      ),
    );
  }
}

class _MetricBars extends StatelessWidget {
  const _MetricBars({
    required this.metric,
    required this.run,
    required this.delay,
  });

  final _Metric metric;
  final bool run;
  final Duration delay;

  Widget _bar(double value, Color color, bool animate, Duration d) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(999),
            ),
            alignment: Alignment.centerLeft,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: animate ? value / 100 : 0),
              duration: const Duration(milliseconds: 1100) + d,
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => FractionallySizedBox(
                widthFactor: v.clamp(0.0, 1.0),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          width: 58,
          child: Text(
            '${value.toStringAsFixed(2)}%',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12,
              color: color == _emerald ? _ink : _dim,
              fontWeight: color == _emerald ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  metric.name,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: _ink,
                  ),
                ),
              ),
              _Pill(metric.delta, metric.positive ? _emerald : _amber),
            ],
          ),
          const SizedBox(height: 10),
          _bar(metric.base, const Color(0xFF64748B), run, delay),
          const SizedBox(height: 6),
          _bar(metric.tme, _emerald, run, delay),
        ],
      ),
    );
  }
}

class _MetricTable extends StatelessWidget {
  const _MetricTable({super.key});

  @override
  Widget build(BuildContext context) {
    Widget cell(String t, {int flex = 1, bool head = false, bool bold = false, TextAlign align = TextAlign.right}) {
      return Expanded(
        flex: flex,
        child: Text(
          t,
          textAlign: align,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: head ? 11 : 13.5,
            fontWeight: head || bold ? FontWeight.w700 : FontWeight.w500,
            letterSpacing: head ? 0.8 : 0,
            color: head ? _dim : (bold ? _ink : _sub),
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              cell('METRIC', flex: 4, head: true, align: TextAlign.left),
              cell('CELLVIT-SAM-H', flex: 3, head: true),
              cell('TME-V2', flex: 3, head: true),
              cell('DIFF', flex: 3, head: true),
            ],
          ),
        ),
        for (final m in _metrics) ...[
          const Divider(height: 1, color: _line),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Row(
              children: [
                cell(m.name, flex: 4, bold: true, align: TextAlign.left),
                cell('${m.base.toStringAsFixed(2)}%', flex: 3),
                cell('${m.tme.toStringAsFixed(2)}%', flex: 3, bold: true),
                Expanded(
                  flex: 3,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: _Pill(m.delta, m.positive ? _emerald : _amber),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Architecture
// ─────────────────────────────────────────────────────────────────────────────
class _ArchitectureSection extends StatelessWidget {
  const _ArchitectureSection({super.key});

  @override
  Widget build(BuildContext context) {
    const layers = [
      (
        'PRESENTATION',
        'Flutter + Riverpod',
        _violet,
        ['Upload & real-stage progress', 'Uncertainty & cell review', 'Tumour-context annotation'],
      ),
      (
        'APPLICATION',
        'FastAPI · JWT · RBAC',
        _rose,
        ['Ownership enforcement', 'Immutable source assets', 'Paginated analysis API'],
      ),
      (
        'ANALYSIS',
        'tme_nuclei_v2 TorchScript',
        _mint,
        ['Checksum-verified bundle', 'Watershed + 132-D typing', 'Calibration & abstention'],
      ),
      (
        'DATA',
        'Supabase PostgreSQL',
        _sky,
        ['Row Level Security', 'Persisted runs & nuclei', 'Deterministic reports'],
      ),
    ];

    final cards = [
      for (final l in layers)
        _SpotlightCard(
          glow: l.$3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 3,
                width: 38,
                decoration: BoxDecoration(
                  color: l.$3,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l.$1,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: l.$3,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l.$2,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: _ink,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 16),
              for (final b in l.$4)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: l.$3,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          b,
                          style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.4,
                            color: _sub,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
    ];

    const flow = [
      'Flutter client',
      'FastAPI + JWT',
      'RQ worker queue',
      'TorchScript model',
      'Supabase + RLS',
    ];

    return _Band(
      color: _panel,
      border: true,
      child: Column(
        children: [
          const _Reveal(
            child: _Heading(
              eyebrow: 'SYSTEM ARCHITECTURE',
              title: 'Four layers,',
              highlight: 'one reviewable pipeline.',
              subtitle:
                  'Localized TorchScript inference, role-isolated data access and deterministic reporting.',
            ),
          ),
          const SizedBox(height: 52),
          LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth >= 1000;
              final twoCol = c.maxWidth >= 640;
              if (wide) {
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < cards.length; i++) ...[
                        Expanded(
                          child: _Reveal(
                            delay: Duration(milliseconds: 90 * i),
                            child: cards[i],
                          ),
                        ),
                        if (i < cards.length - 1) const SizedBox(width: 16),
                      ],
                    ],
                  ),
                );
              }
              if (twoCol) {
                return Column(
                  children: [
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _Reveal(child: cards[0])),
                          const SizedBox(width: 16),
                          Expanded(child: _Reveal(child: cards[1])),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _Reveal(child: cards[2])),
                          const SizedBox(width: 16),
                          Expanded(child: _Reveal(child: cards[3])),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  for (final card in cards)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _Reveal(child: card),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 32),
          _Reveal(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                for (var i = 0; i < flow.length; i++) ...[
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: _line),
                    ),
                    child: Text(
                      flow[i],
                      style: const TextStyle(fontSize: 12.5, color: _sub),
                    ),
                  ),
                  if (i < flow.length - 1)
                    const Icon(Icons.arrow_forward_rounded,
                        size: 15, color: _dim),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CTA + footer
// ─────────────────────────────────────────────────────────────────────────────
class _CtaSection extends StatelessWidget {
  const _CtaSection({super.key, required this.isSignedIn});
  final bool isSignedIn;

  @override
  Widget build(BuildContext context) {
    final wide = _wide(context);

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Eyebrow('FINAL EXTERNAL DEFENCE', _mint),
        const SizedBox(height: 16),
        Text(
          'Review nuclei.\nConfirm context.\nProfile the TME.',
          style: TextStyle(
            fontSize: wide ? 48 : 34,
            fontWeight: FontWeight.w800,
            color: _ink,
            letterSpacing: -1.6,
            height: 1.06,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Decision support only — final clinical interpretation always remains with the pathologist.',
          style: TextStyle(fontSize: 15.5, height: 1.6, color: _sub),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 14,
          runSpacing: 12,
          children: [
            _PrimaryButton(
              label: isSignedIn ? 'Open workbench' : 'Sign in to platform',
              onTap: () => context.go(isSignedIn ? '/dashboard' : '/login'),
            ),
            if (!isSignedIn)
              _GhostButton(
                label: 'Create account',
                onTap: () => context.go('/register'),
              ),
          ],
        ),
      ],
    );

    Widget person(String name, String id) => Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.28),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [_violet, _rose]),
                ),
                child: Text(
                  name.substring(name.indexOf(' ') + 1, name.indexOf(' ') + 2),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(id, style: const TextStyle(fontSize: 12.5, color: _dim)),
                  ],
                ),
              ),
            ],
          ),
        );

    final people = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'PRESENTERS',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: _dim,
            letterSpacing: 1.3,
          ),
        ),
        const SizedBox(height: 12),
        person('Muhammad Talha Younus', '01-135231-067'),
        const SizedBox(height: 12),
        person('Muhammad Zubair', '01-135231-096'),
        const SizedBox(height: 14),
        const Text(
          'Department of Information Technology\nBahria University Islamabad',
          style: TextStyle(fontSize: 13, height: 1.6, color: _sub),
        ),
      ],
    );

    return _Band(
      child: _Reveal(
        child: Container(
          padding: EdgeInsets.all(wide ? 56 : 26),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _violet.withValues(alpha: 0.22),
                _card,
                _emerald.withValues(alpha: 0.16),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: _violet.withValues(alpha: 0.18),
                blurRadius: 120,
                offset: const Offset(0, 40),
              ),
            ],
          ),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 6, child: copy),
                    const SizedBox(width: 56),
                    Expanded(flex: 4, child: people),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [copy, const SizedBox(height: 36), people],
                ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.isSignedIn});
  final bool isSignedIn;

  @override
  Widget build(BuildContext context) {
    final wide = _wide(context);

    final brand = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LogoMark(size: 28),
            SizedBox(width: 10),
            Text(
              'TME-Insight',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _ink,
              ),
            ),
          ],
        ),
        SizedBox(height: 14),
        SizedBox(
          width: 320,
          child: Text(
            'Pathologist-assisted H&E nuclei and spatial TME decision support.',
            style: TextStyle(fontSize: 13.5, height: 1.6, color: _dim),
          ),
        ),
      ],
    );

    final platform = _FooterColumn(
      title: 'PLATFORM',
      links: [
        _FooterLink(
          isSignedIn ? 'Open workbench' : 'Sign in',
          () => context.go(isSignedIn ? '/dashboard' : '/login'),
        ),
        if (!isSignedIn) _FooterLink('Register', () => context.go('/register')),
        if (isSignedIn) _FooterLink('Reports', () => context.go('/reports')),
      ],
    );

    const project = _FooterColumn(
      title: 'PROJECT',
      links: [
        _FooterLink('Final External Defence', null),
        _FooterLink('Dept. of Information Technology', null),
        _FooterLink('Bahria University Islamabad', null),
      ],
    );

    return Container(
      decoration: const BoxDecoration(
        color: _panel,
        border: Border(top: BorderSide(color: _line)),
      ),
      padding: EdgeInsets.fromLTRB(_hpad(context), 56, _hpad(context), 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 5, child: brand),
                        Expanded(flex: 2, child: platform),
                        Expanded(flex: 3, child: project),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        brand,
                        const SizedBox(height: 32),
                        platform,
                        const SizedBox(height: 28),
                        project,
                      ],
                    ),
              const SizedBox(height: 40),
              const Divider(height: 1, color: _line),
              const SizedBox(height: 22),
              const Text(
                'Muhammad Talha Younus (01-135231-067)  ·  Muhammad Zubair (01-135231-096)  ·  Decision support only',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, height: 1.6, color: _dim),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterColumn extends StatelessWidget {
  const _FooterColumn({required this.title, required this.links});
  final String title;
  final List<_FooterLink> links;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: _dim,
            letterSpacing: 1.3,
          ),
        ),
        const SizedBox(height: 14),
        ...links.map((l) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: l,
            )),
      ],
    );
  }
}

class _FooterLink extends StatefulWidget {
  const _FooterLink(this.text, this.onTap);
  final String text;
  final VoidCallback? onTap;

  @override
  State<_FooterLink> createState() => _FooterLinkState();
}

class _FooterLinkState extends State<_FooterLink> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final clickable = widget.onTap != null;
    return MouseRegion(
      cursor: clickable ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hover = clickable),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 140),
          style: TextStyle(
            fontSize: 13.5,
            color: _hover ? _ink : _sub,
          ),
          child: Text(widget.text),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared building blocks
// ─────────────────────────────────────────────────────────────────────────────
class _Band extends StatelessWidget {
  const _Band({
    required this.child,
    this.color,
    this.border = false,
  });

  final Widget child;
  final Color? color;
  final bool border;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: color,
        border: border
            ? const Border.symmetric(horizontal: BorderSide(color: _line))
            : null,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: _hpad(context),
        vertical: _wide(context) ? 112 : 72,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: child,
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({
    required this.eyebrow,
    required this.title,
    required this.highlight,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String highlight;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final size = _wide(context) ? 48.0 : 30.0;
    final style = TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.6,
      height: 1.08,
    );
    return Column(
      children: [
        _Eyebrow(eyebrow, _emerald),
        const SizedBox(height: 18),
        Text(
          title,
          textAlign: TextAlign.center,
          style: style.copyWith(color: _ink),
        ),
        _GradientText(
          highlight,
          colors: const [_mint, _sky, _violet],
          style: style,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16.5, height: 1.65, color: _sub),
          ),
        ),
      ],
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text, this.color);
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 18, height: 1.5, color: color),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _GradientText extends StatelessWidget {
  const _GradientText(
    this.text, {
    required this.colors,
    required this.style,
    this.textAlign,
  });

  final String text;
  final List<Color> colors;
  final TextStyle style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => LinearGradient(colors: colors)
          .createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
      child: Text(
        text,
        textAlign: textAlign,
        style: style.copyWith(color: Colors.white),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, this.color);
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot(this.label, this.color);
  final String label;
  final Color color;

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
        const SizedBox(width: 7),
        Text(label, style: const TextStyle(fontSize: 12.5, color: _sub)),
      ],
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot({required this.color});
  final Color color;

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 14,
      height: 14,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 14 * (0.5 + _c.value * 0.5),
              height: 14 * (0.5 + _c.value * 0.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.withValues(alpha: 0.4 * (1 - _c.value)),
              ),
            ),
            Container(
              width: 7,
              height: 7,
              decoration:
                  BoxDecoration(color: widget.color, shape: BoxShape.circle),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gentle vertical bobbing for floating badges.
class _Bob extends StatefulWidget {
  const _Bob({required this.child, this.phase = 0});
  final Widget child;
  final double phase;

  @override
  State<_Bob> createState() => _BobState();
}

class _BobState extends State<_Bob> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final v = Curves.easeInOut.transform((_c.value + widget.phase) % 1);
        return Transform.translate(offset: Offset(0, (v - 0.5) * 14), child: child);
      },
      child: widget.child,
    );
  }
}

/// A card whose surface is lit by a soft spotlight following the cursor.
class _SpotlightCard extends StatefulWidget {
  const _SpotlightCard({
    required this.child,
    required this.glow,
    this.padding = const EdgeInsets.all(26),
  });

  final Widget child;
  final Color glow;
  final EdgeInsetsGeometry padding;

  @override
  State<_SpotlightCard> createState() => _SpotlightCardState();
}

class _SpotlightCardState extends State<_SpotlightCard> {
  Offset? _pos;
  Size _size = Size.zero;

  @override
  Widget build(BuildContext context) {
    final pos = _pos;
    return MouseRegion(
      onHover: (e) {
        final box = context.findRenderObject();
        if (box is RenderBox && box.hasSize) _size = box.size;
        setState(() => _pos = e.localPosition);
      },
      onExit: (_) => setState(() => _pos = null),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: pos == null ? _line : widget.glow.withValues(alpha: 0.45),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            if (pos != null && _size.width > 0 && _size.height > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(
                          (pos.dx / _size.width) * 2 - 1,
                          (pos.dy / _size.height) * 2 - 1,
                        ),
                        radius: 0.85,
                        colors: [
                          widget.glow.withValues(alpha: 0.16),
                          widget.glow.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Padding(padding: widget.padding, child: widget.child),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Buttons
// ─────────────────────────────────────────────────────────────────────────────
class _PrimaryButton extends StatefulWidget {
  const _PrimaryButton({
    required this.label,
    required this.onTap,
    this.dense = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool dense;

  @override
  State<_PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<_PrimaryButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.dense;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _hover ? 1.04 : 1,
          duration: const Duration(milliseconds: 160),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: EdgeInsets.symmetric(
              horizontal: d ? 20 : 28,
              vertical: d ? 11 : 17,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(d ? 999 : 14),
              gradient: const LinearGradient(colors: [_emerald, Color(0xFF34D399)]),
              boxShadow: [
                BoxShadow(
                  color: _emerald.withValues(alpha: _hover ? 0.55 : 0.28),
                  blurRadius: _hover ? 34 : 22,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    widget.label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: d ? 13.5 : 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                ),
                if (!d) ...[
                  const SizedBox(width: 10),
                  const Icon(Icons.arrow_forward_rounded,
                      size: 18, color: Colors.black),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GhostButton extends StatefulWidget {
  const _GhostButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  State<_GhostButton> createState() => _GhostButtonState();
}

class _GhostButtonState extends State<_GhostButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 17),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: _hover ? 0.09 : 0.04),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: _hover ? 0.28 : 0.14),
            ),
          ),
          child: Text(
            widget.label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: _ink,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Scroll-reveal helpers
// ─────────────────────────────────────────────────────────────────────────────
/// Builds [builder] with `seen == true` once the widget has scrolled into view.
class _OnVisible extends StatefulWidget {
  const _OnVisible({required this.builder});
  final Widget Function(BuildContext context, bool seen) builder;

  @override
  State<_OnVisible> createState() => _OnVisibleState();
}

class _OnVisibleState extends State<_OnVisible> {
  bool _seen = false;
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_check);
    _position = Scrollable.maybeOf(context)?.position;
    _position?.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    super.dispose();
  }

  void _check() {
    if (_seen || !mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final height = MediaQuery.sizeOf(context).height;
    if (top < height * 0.92) {
      _position?.removeListener(_check);
      setState(() => _seen = true);
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _seen);
}

/// Fade + rise on first visibility, with an optional stagger [delay].
class _Reveal extends StatefulWidget {
  const _Reveal({
    required this.child,
    this.delay = Duration.zero,
    this.dy = 0.05,
  });

  final Widget child;
  final Duration delay;
  final double dy;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> {
  bool _show = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _trigger() {
    if (_show || _timer != null) return;
    _timer = Timer(widget.delay, () {
      if (mounted) setState(() => _show = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return _OnVisible(
      builder: (context, seen) {
        if (seen) _trigger();
        return AnimatedOpacity(
          opacity: _show ? 1 : 0,
          duration: const Duration(milliseconds: 750),
          curve: Curves.easeOutCubic,
          child: AnimatedSlide(
            offset: _show ? Offset.zero : Offset(0, widget.dy),
            duration: const Duration(milliseconds: 750),
            curve: Curves.easeOutCubic,
            child: widget.child,
          ),
        );
      },
    );
  }
}
