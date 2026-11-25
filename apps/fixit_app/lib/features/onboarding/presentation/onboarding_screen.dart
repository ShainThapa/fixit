import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../common/fixit_ui.dart';
import '../../../router/app_stage.dart';

/// Three skippable intro slides. Finishing (or skipping) marks onboarding as
/// seen; the router then moves on to the welcome screen.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _slideCount = 3;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() => ref.read(settingsProvider.notifier).completeOnboarding();

  /// Existing users skip the role choice and go straight to sign-in.
  void _signIn() {
    final router = GoRouter.of(context);
    _finish();
    // Wait for the router to leave onboarding, then open sign-in.
    WidgetsBinding.instance.addPostFrameCallback((_) => router.go(Routes.signIn));
  }

  void _go(int page) =>
      _controller.animateToPage(page, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final slides = [
      (l10n.onboarding1Title, l10n.onboarding1Body),
      (l10n.onboarding2Title, l10n.onboarding2Body),
      (l10n.onboarding3Title, l10n.onboarding3Body),
    ];
    final isLast = _page == _slideCount - 1;
    final (title, body) = slides[_page];

    return Scaffold(
      body: FixitBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              FixitTopBar(
                onBack: _page > 0 ? () => _go(_page - 1) : null,
                showBack: _page > 0,
                trailing: TextButton(
                  onPressed: _finish,
                  style: TextButton.styleFrom(foregroundColor: theme.colorScheme.onSurfaceVariant),
                  child: Text(l10n.skip),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: const [
                    _Illustration(child: _HouseHero()),
                    _Illustration(child: _TrackingCard()),
                    _Illustration(child: _RecordCard()),
                  ],
                ),
              ),
              _BottomCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Column(
                        key: ValueKey(_page),
                        children: [
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontSize: 28,
                              height: 36 / 28,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.7,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            body,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 22.75 / 14,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: FixitSpacing.lg),
                    ActionButton(
                      pill: true,
                      label: isLast ? l10n.getStarted : l10n.continueLabel,
                      onPressed: isLast ? _finish : () => _go(_page + 1),
                    ),
                    const SizedBox(height: 6),
                    _SignInLink(onTap: _signIn),
                    const SizedBox(height: FixitSpacing.md),
                    StepDots(count: _slideCount, index: _page),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// White sheet with rounded top corners that holds the slide text.
class _BottomCard extends StatelessWidget {
  const _BottomCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.6),
      margin: const EdgeInsets.symmetric(horizontal: FixitSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: const Border(top: BorderSide(color: Color(0x4DC5C6CD))),
        boxShadow: const [BoxShadow(color: Color(0x0F0B192C), blurRadius: 15, offset: Offset(0, -8))],
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 28, 16, FixitSpacing.lg + bottomInset),
        child: child,
      ),
    );
  }
}

class _SignInLink extends StatelessWidget {
  const _SignInLink({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500);
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.onSurface),
      child: Text.rich(
        TextSpan(
          style: style,
          children: [
            TextSpan(text: '${l10n.alreadyHaveAccount} '),
            TextSpan(
              text: l10n.signIn,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
                decorationColor: FixitColors.primary,
                decorationThickness: 2,
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// Centres a fixed-size illustration and scales it down on small screens.
/// Illustrations are decorative: the slide title carries the meaning.
class _Illustration extends StatelessWidget {
  const _Illustration({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.all(FixitSpacing.md),
        child: Center(
          // Fixed text scale inside the drawing so it keeps its proportions.
          child: MediaQuery.withNoTextScaling(
            child: FittedBox(fit: BoxFit.scaleDown, child: child),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Slide 1: house with floating service badges.

class _HouseHero extends StatelessWidget {
  const _HouseHero();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox.square(
      dimension: 320,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: CustomPaint(painter: _DashedCirclePainter()),
            ),
          ),
          Positioned.fill(
            child: Container(
              margin: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.7),
                border: Border.all(color: FixitColors.outlineSoft),
              ),
            ),
          ),
          Center(child: SvgPicture.asset('assets/onboarding/house.svg', width: 208, height: 208)),
          Positioned(
            left: 7,
            top: 30,
            child: Transform.rotate(
              angle: -3 * math.pi / 180,
              child: _FloatingBadge(
                icon: Icons.water_drop_outlined,
                iconBg: FixitColors.surfaceTint,
                label: l10n.illoPlumbing,
              ),
            ),
          ),
          Positioned(
            right: -6,
            bottom: 60,
            child: Transform.rotate(
              angle: 2 * math.pi / 180,
              child: _FloatingBadge(icon: Icons.bolt, iconBg: FixitColors.mint, label: l10n.illoElectrical),
            ),
          ),
          Positioned(
            left: 24,
            bottom: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
              decoration: BoxDecoration(
                color: FixitColors.ink,
                borderRadius: BorderRadius.circular(FixitRadius.pill),
                boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 15, offset: Offset(0, 10))],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.verified_outlined, size: 15, color: FixitColors.mint),
                  const SizedBox(width: 8),
                  Text(l10n.illoVerifiedPros, style: _tiny(color: const Color(0xFFF8F9FF))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingBadge extends StatelessWidget {
  const _FloatingBadge({required this.icon, required this.iconBg, required this.label});
  final IconData icon;
  final Color iconBg;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(FixitRadius.pill),
        border: Border.all(color: const Color(0x4DC5C6CD)),
        boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 6, offset: Offset(0, 4))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, size: 14, color: FixitColors.textPrimary),
          ),
          const SizedBox(width: 6),
          Text(label, style: _tiny(weight: FontWeight.w700)),
          const SizedBox(width: 6),
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(color: FixitColors.primary, shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = FixitColors.primary.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final radius = size.shortestSide / 2;
    final center = size.center(Offset.zero);
    const dashes = 90;
    const sweep = 2 * math.pi / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), i * sweep, sweep * 0.5, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Slide 2: a booking being tracked live.

class _TrackingCard extends StatelessWidget {
  const _TrackingCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _IlloCard(
      width: 340,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: FixitColors.mint.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(FixitRadius.pill),
              border: Border.all(color: FixitColors.primary.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _Dot(size: 8),
                const SizedBox(width: 6),
                Text(l10n.stepOnTheWay, style: _tiny(color: FixitColors.onMint)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: FixitColors.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0x4DC5C6CD)),
            ),
            child: Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset('assets/onboarding/pro_photo.png', width: 56, height: 56, fit: BoxFit.cover),
                    ),
                    Positioned(
                      right: -4,
                      bottom: -4,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(color: FixitColors.primary, shape: BoxShape.circle),
                        child: const Icon(Icons.verified, size: 12, color: Colors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.illoVerifiedPros, style: _tiny(size: 13, weight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          for (var i = 0; i < 5; i++)
                            const Icon(Icons.star_rounded, size: 14, color: Color(0xFFF5A623)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _Stepper(
            labels: [l10n.stepRequested, l10n.stepAccepted, l10n.stepOnTheWay, l10n.stepRepairing, l10n.stepDone],
            active: 2,
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.labels, required this.active});
  final List<String> labels;
  final int active;

  @override
  Widget build(BuildContext context) {
    final icons = [Icons.check, Icons.check, Icons.directions_car, Icons.build, Icons.task_alt];
    return Stack(
      children: [
        Positioned(
          left: 24,
          right: 24,
          top: 11,
          child: Row(
            children: [
              Expanded(
                flex: active,
                child: Container(height: 2, color: FixitColors.primary),
              ),
              Expanded(
                flex: labels.length - 1 - active,
                child: Container(height: 2, color: FixitColors.outlineSoft),
              ),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < labels.length; i++)
              SizedBox(
                width: 60,
                child: Column(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i <= active ? FixitColors.primary : const Color(0xFFDCE9FF),
                        border: i <= active ? null : Border.all(color: FixitColors.outline),
                        boxShadow: i == active
                            ? [BoxShadow(color: FixitColors.primary.withValues(alpha: 0.3), spreadRadius: 4)]
                            : null,
                      ),
                      child: Icon(icons[i], size: 12, color: i <= active ? Colors.white : FixitColors.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _tiny(
                        size: 10,
                        weight: i == active ? FontWeight.w700 : FontWeight.w400,
                        color: i == active
                            ? FixitColors.primary
                            : i < active
                            ? FixitColors.textPrimary
                            : FixitColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Slide 3: the finished job saved as a record.

class _RecordCard extends StatelessWidget {
  const _RecordCard();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -8,
          top: -8,
          right: -8,
          bottom: -8,
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Opacity(
              opacity: 0.7,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                    colors: [
                      const Color(0xFF6FFBBE).withValues(alpha: 0.4),
                      const Color(0xFFD3E4FE).withValues(alpha: 0.5),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        _IlloCard(
          width: 340,
          radius: 28,
          padding: 15,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 220,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/onboarding/sink_photo.png', fit: BoxFit.cover),
                  const Padding(padding: EdgeInsets.all(12), child: _CornerBrackets()),
                  Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: FixitColors.primary.withValues(alpha: 0.1),
                        border: Border.all(color: FixitColors.primary.withValues(alpha: 0.7)),
                      ),
                      child: const Center(child: _Dot(size: 10)),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(FixitRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle, size: 14, color: FixitColors.primary),
                          const SizedBox(width: 6),
                          Text(context.l10n.illoRecordSaved, style: _tiny(weight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CornerBrackets extends StatelessWidget {
  const _CornerBrackets();

  @override
  Widget build(BuildContext context) {
    const side = BorderSide(color: Color(0xFF4EDEA3), width: 2);
    Widget corner({bool top = false, bool left = false}) => SizedBox.square(
      dimension: 16,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: top ? side : BorderSide.none,
            bottom: top ? BorderSide.none : side,
            left: left ? side : BorderSide.none,
            right: left ? BorderSide.none : side,
          ),
        ),
      ),
    );
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [corner(top: true, left: true), corner(top: true)],
        ),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [corner(left: true), corner()]),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Shared illustration bits.

class _IlloCard extends StatelessWidget {
  const _IlloCard({required this.child, required this.width, this.radius = 16, this.padding = 17});
  final Widget child;
  final double width;
  final double radius;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: FixitColors.outlineSoft),
        boxShadow: const [BoxShadow(color: Color(0x0F0B192C), blurRadius: 20, offset: Offset(0, 4))],
      ),
      child: child,
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(color: FixitColors.primary, shape: BoxShape.circle),
  );
}

TextStyle _tiny({double size = 11, FontWeight weight = FontWeight.w600, Color color = FixitColors.textPrimary}) =>
    TextStyle(fontSize: size, fontWeight: weight, color: color, letterSpacing: 0.44, height: 1.3);
