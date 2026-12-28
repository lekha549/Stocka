import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/stocka_logo_mark.dart';

/// Animated blue-and-white splash screen featuring Stocka's custom inventory box logo,
/// brand tagline, illustrated backdrop, and smooth loading bar animation.
class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    required this.onFinished,
    this.duration = const Duration(milliseconds: 2200),
    this.isPreview = false,
  });

  final VoidCallback onFinished;
  final Duration duration;
  final bool isPreview;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _loaderProgress;
  late final Animation<double> _pulseHalo;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _logoScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.38, curve: Curves.easeOutBack),
    );
    _logoFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.24, curve: Curves.easeOut),
    );
    _textFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.22, 0.55, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.28),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.22, 0.58, curve: Curves.easeOutCubic),
      ),
    );
    _loaderProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.28, 0.96, curve: Curves.easeInOutCubic),
    );
    _pulseHalo = Tween<double>(begin: 0.92, end: 1.12).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.15, 0.95, curve: Curves.easeInOut),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_completed && mounted) {
        _completed = true;
        widget.onFinished();
      }
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Bundled vertical blue-and-white background illustration
          Image.asset(
            AppConstants.splashBgAsset,
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
          ),
          // Soft top luminance wash to guarantee high-contrast text on every screen size
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: 0.80),
                  Colors.white.withValues(alpha: 0.42),
                  AppColors.primaryDeep.withValues(alpha: 0.10),
                  AppColors.primaryDeep.withValues(alpha: 0.34),
                ],
                stops: const [0.0, 0.42, 0.72, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spaceXl,
                vertical: AppConstants.spaceXl,
              ),
              child: Column(
                children: [
                  if (widget.isPreview)
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton.filledTonal(
                        tooltip: 'Close preview',
                        onPressed: widget.onFinished,
                        icon: const Icon(Icons.close_rounded),
                      ),
                    )
                  else
                    const SizedBox(height: 16),
                  const Spacer(flex: 3),
                  // Animated logo mark with pulsing radial halo
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          Transform.scale(
                            scale: _pulseHalo.value,
                            child: Container(
                              width: 158,
                              height: 158,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.seed.withValues(alpha: 0.09),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.65),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                          Opacity(
                            opacity: _logoFade.value,
                            child: Transform.scale(
                              scale: 0.75 + (_logoScale.value * 0.25),
                              child: const StockaLogoMark(size: 114),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: AppConstants.spaceXl + 4),
                  // Brand wordmark + tagline
                  SlideTransition(
                    position: _textSlide,
                    child: FadeTransition(
                      opacity: _textFade,
                      child: Column(
                        children: [
                          Text(
                            AppStrings.appName,
                            style: theme.textTheme.displaySmall?.copyWith(
                              color: AppColors.primaryDeep,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1.1,
                            ),
                          ),
                          const SizedBox(height: AppConstants.spaceSm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppConstants.spaceLg,
                              vertical: AppConstants.spaceXs + 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.82),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.seed.withValues(alpha: 0.14),
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: AppColors.lightShadow,
                                  blurRadius: 16,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Text(
                              AppStrings.appTagline,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: AppColors.seed,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(flex: 4),
                  // Animated loading pill at bottom
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final pct = (_loaderProgress.value * 100).round();
                      return Container(
                        width: 248,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.spaceLg,
                          vertical: AppConstants.spaceMd,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.90),
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusLg,
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.95),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryDeep
                                  .withValues(alpha: 0.16),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                _PulsingDot(progress: _controller.value),
                                const SizedBox(width: AppConstants.spaceSm),
                                Expanded(
                                  child: Text(
                                    pct >= 96
                                        ? 'Ready'
                                        : 'Preparing workspace...',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: AppColors.primaryDeep,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  '$pct%',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.seed,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppConstants.spaceSm),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: _loaderProgress.value,
                                minHeight: 6,
                                color: AppColors.seed,
                                backgroundColor: AppColors.softBlueWash,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  Text(
                    'v${AppConstants.appVersion}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.90),
                      letterSpacing: 0.6,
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

class _PulsingDot extends StatelessWidget {
  const _PulsingDot({required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) {
    final wave = ((progress * 6) % 1.0);
    final opacity = wave < 0.5 ? 0.4 + (wave * 1.2) : 1.0 - ((wave - 0.5) * 1.2);

    return Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.seed.withValues(alpha: opacity.clamp(0.35, 1.0)),
        boxShadow: [
          BoxShadow(
            color: AppColors.seed.withValues(alpha: 0.35 * opacity),
            blurRadius: 6,
          ),
        ],
      ),
    );
  }
}
