import 'dart:developer';
import 'package:material_ui/material_ui.dart';
import 'package:weather_bloc_app/constant/app_theme.dart';
import 'package:weather_bloc_app/controller/weather_controller.dart';
import 'package:weather_bloc_app/view/weather_detail.dart';
import 'package:weather_bloc_app/view/weather_error.dart';
import 'package:weather_bloc_app/view/widget/glass_widgets.dart';

class WheatherLoading extends StatefulWidget {
  const WheatherLoading({super.key});

  @override
  State<WheatherLoading> createState() => _WheatherLoadingState();
}

class _WheatherLoadingState extends State<WheatherLoading>
    with SingleTickerProviderStateMixin {
  WeatherController? _controller;
  bool _hasNavigated = false;
  late AnimationController _cloudFloatController;
  late Animation<double> _cloudFloatAnimation;

  @override
  void initState() {
    super.initState();
    _cloudFloatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _cloudFloatAnimation = Tween<double>(begin: -4, end: 4).animate(
      CurvedAnimation(parent: _cloudFloatController, curve: Curves.easeInOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = WeatherControllerProvider.of(context, listen: false);
    if (_controller != controller) {
      _controller?.removeListener(_onControllerChanged);
      _controller = controller;
      _controller!.addListener(_onControllerChanged);
    }
  }

  void _onControllerChanged() {
    if (!mounted || _hasNavigated || _controller == null) return;

    final loadedWeather = _controller!.weather;
    if (_controller!.status == WeatherStatus.loaded && loadedWeather != null) {
      _hasNavigated = true;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => WeatherDetails(
            weatherObject: loadedWeather,
          ),
        ),
      );
    } else if (_controller!.status == WeatherStatus.error) {
      _hasNavigated = true;
      final failedCity = _controller!.errorCity;
      log('loading page [${_controller!.errorMessage}]');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => WeatherErrorScreen(
            city: failedCity,
            errorType: _controller!.errorType,
            title: _controller!.errorTitle,
            message: _controller!.errorMessage,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_onControllerChanged);
    _cloudFloatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = WeatherControllerProvider.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor =
        isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final onSurface =
        isDark ? AppColors.darkOnSurface : AppColors.lightOnSurface;
    final onSurfaceVariant = isDark
        ? AppColors.darkOnSurfaceVariant
        : AppColors.lightOnSurfaceVariant;
    final trackColor =
        isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? const [
                    AppColors.nightNavy,
                    AppColors.nightIndigo,
                    AppColors.darkSurface,
                  ]
                : [
                    AppColors.skyBlue.withValues(alpha: 0.25),
                    AppColors.lightSurface,
                    AppColors.skyCyan.withValues(alpha: 0.20),
                  ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Subtle background wireframe skeleton mirroring Weather Details
              Opacity(
                opacity: isDark ? 0.28 : 0.55,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _SkeletonBox(
                            width: 44,
                            height: 44,
                            radius: 9999,
                            isDark: isDark,
                          ),
                          Column(
                            children: [
                              _SkeletonBox(
                                width: 96,
                                height: 14,
                                radius: 9999,
                                isDark: isDark,
                              ),
                              const SizedBox(height: 8),
                              _SkeletonBox(
                                width: 132,
                                height: 10,
                                radius: 9999,
                                isDark: isDark,
                              ),
                            ],
                          ),
                          const SizedBox(width: 44),
                        ],
                      ),
                      const SizedBox(height: 36),
                      _SkeletonBox(
                        width: double.infinity,
                        height: 176,
                        radius: 24,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _SkeletonBox(
                              height: 96,
                              radius: 24,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _SkeletonBox(
                              height: 96,
                              radius: 24,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _SkeletonBox(
                              height: 96,
                              radius: 24,
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Expanded(
                        child: _SkeletonBox(
                          width: double.infinity,
                          radius: 24,
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Foreground controls & centered Glass Loading Card
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: GlassIconButton(
                        icon: isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        tooltip: isDark ? 'Light mode' : 'Dark mode',
                        onPressed: controller.toggleTheme,
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: ListenableBuilder(
                          listenable: controller,
                          builder: (context, _) {
                            final double progress =
                                controller.status == WeatherStatus.loading
                                    ? controller.progress
                                    : 0.0;
                            final int pct = (progress * 100).toInt();

                            return GlassContainer(
                              width: double.infinity,
                              borderRadius: 24,
                              padding: const EdgeInsets.all(24),
                              color: isDark
                                  ? AppColors.darkSurfaceContainer
                                      .withValues(alpha: 0.88)
                                  : AppColors.glassWhite
                                      .withValues(alpha: 0.84),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black
                                      .withValues(alpha: isDark ? 0.35 : 0.12),
                                  blurRadius: 28,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // 128x128 Circular Progress Ring + Floating Cloud
                                  SizedBox(
                                    width: 128,
                                    height: 128,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        SizedBox(
                                          width: 112,
                                          height: 112,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 6,
                                            strokeCap: StrokeCap.round,
                                            backgroundColor: trackColor,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              primaryColor,
                                            ),
                                          ),
                                        ),
                                        AnimatedBuilder(
                                          animation: _cloudFloatAnimation,
                                          builder: (context, child) {
                                            return Transform.translate(
                                              offset: Offset(
                                                0,
                                                _cloudFloatAnimation.value,
                                              ),
                                              child: child,
                                            );
                                          },
                                          child: Container(
                                            width: 80,
                                            height: 80,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: isDark
                                                  ? AppColors
                                                      .darkSurfaceContainerHigh
                                                  : AppColors.lightSurface,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.08),
                                                  blurRadius: 12,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ],
                                            ),
                                            padding: const EdgeInsets.all(14),
                                            child: Image.asset(
                                              'assets/cloud.png',
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 24),

                                  Text(
                                    'Fetching Weather Data...',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: -0.25,
                                      color: onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Syncing live atmospheric readings',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w400,
                                      color: onSurfaceVariant,
                                    ),
                                  ),

                                  const SizedBox(height: 24),

                                  // Progress label + tabular percentage
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Progress',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: onSurfaceVariant,
                                        ),
                                      ),
                                      Text(
                                        '$pct%',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: primaryColor,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),

                                  // Smooth gradient linear progress bar
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(9999),
                                    child: Container(
                                      height: 12,
                                      width: double.infinity,
                                      color: trackColor,
                                      child: TweenAnimationBuilder<double>(
                                        tween: Tween<double>(
                                          begin: 0,
                                          end: progress.clamp(0.0, 1.0),
                                        ),
                                        duration:
                                            const Duration(milliseconds: 350),
                                        curve: Curves.easeOutCubic,
                                        builder: (context, value, _) {
                                          return FractionallySizedBox(
                                            alignment: Alignment.centerLeft,
                                            widthFactor: value,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(9999),
                                                gradient: LinearGradient(
                                                  colors: [
                                                    primaryColor,
                                                    AppColors.skyCyan,
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 10),

                                  // Milestone labels: 20% / 50% / 90%
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      _MilestoneLabel(
                                        label: '20%',
                                        isActive: pct >= 20 && pct < 50,
                                        activeColor: primaryColor,
                                        inactiveColor: onSurfaceVariant,
                                      ),
                                      _MilestoneLabel(
                                        label: '50%',
                                        isActive: pct >= 50 && pct < 90,
                                        activeColor: primaryColor,
                                        inactiveColor: onSurfaceVariant,
                                      ),
                                      _MilestoneLabel(
                                        label: '90%',
                                        isActive: pct >= 90,
                                        activeColor: primaryColor,
                                        inactiveColor: onSurfaceVariant,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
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

class _MilestoneLabel extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color activeColor;
  final Color inactiveColor;

  const _MilestoneLabel({
    required this.label,
    required this.isActive,
    required this.activeColor,
    required this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 11,
        fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
        color: isActive ? activeColor : inactiveColor,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  final double? width;
  final double? height;
  final double radius;
  final bool isDark;

  const _SkeletonBox({
    this.width,
    this.height,
    required this.radius,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: isDark
            ? AppColors.darkSurfaceContainer.withValues(alpha: 0.55)
            : AppColors.glassWhite.withValues(alpha: 0.50),
      ),
    );
  }
}
