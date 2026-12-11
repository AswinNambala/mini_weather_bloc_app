import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:weather_bloc_app/constant/app_theme.dart';
import 'package:weather_bloc_app/controller/weather_controller.dart';
import 'package:weather_bloc_app/view/home_screen.dart';
import 'package:weather_bloc_app/view/widget/glass_widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late Animation<double> _floatAnimation;
  late AnimationController _dotsController;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _navTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    });
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _floatController.dispose();
    _dotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = WeatherControllerProvider.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? const [AppColors.nightNavy, AppColors.nightIndigo]
                : const [AppColors.skyBlue, AppColors.skyCyan],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            // Decorative atmospheric blurred orbs
            Positioned(
              top: -96,
              right: -96,
              child: _BlurredOrb(
                size: 288,
                color: AppColors.glassWhite
                    .withValues(alpha: isDark ? 0.08 : 0.22),
              ),
            ),
            Positioned(
              bottom: -96,
              left: -96,
              child: _BlurredOrb(
                size: 288,
                color: AppColors.glassWhite
                    .withValues(alpha: isDark ? 0.06 : 0.16),
              ),
            ),

            // Main content
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top-right theme toggle
                    Align(
                      alignment: Alignment.topRight,
                      child: GlassIconButton(
                        icon: isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        tooltip: isDark ? 'Light mode' : 'Dark mode',
                        onGradient: true,
                        onPressed: controller.toggleTheme,
                      ),
                    ),

                    // Center floating hero + dark navy frosted badge
                    AnimatedBuilder(
                      animation: _floatAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, _floatAnimation.value),
                          child: child,
                        );
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GlassContainer(
                            width: 176,
                            height: 176,
                            borderRadius: 24,
                            padding: const EdgeInsets.all(10),
                            color: AppColors.glassWhite.withValues(
                              alpha: isDark ? 0.12 : 0.25,
                            ),
                            borderColor: AppColors.glassWhite.withValues(
                              alpha: isDark ? 0.2 : 0.42,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.22),
                                blurRadius: 32,
                                offset: const Offset(0, 14),
                              ),
                            ],
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.asset(
                                'assets/weather.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          GlassContainer(
                            borderRadius: 24,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 28,
                              vertical: 16,
                            ),
                            color: AppColors.lightOnPrimaryContainer
                                .withValues(alpha: isDark ? 0.72 : 0.82),
                            borderColor:
                                AppColors.glassWhite.withValues(alpha: 0.25),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.20),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                            child: Column(
                              children: [
                                const Text(
                                  'Weather App',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.glassWhite,
                                    letterSpacing: -0.25,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Live Weather Updates',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.glassWhite
                                        .withValues(alpha: 0.92),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Footer pulsing dots pill + status caption
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GlassContainer(
                          borderRadius: 9999,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          color: AppColors.lightOnPrimaryContainer
                              .withValues(alpha: isDark ? 0.45 : 0.24),
                          borderColor:
                              AppColors.glassWhite.withValues(alpha: 0.28),
                          boxShadow: const [],
                          child: AnimatedBuilder(
                            animation: _dotsController,
                            builder: (context, _) {
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(3, (index) {
                                  final phase =
                                      (_dotsController.value - index * 0.2) %
                                          1.0;
                                  final wave =
                                      0.45 + 0.55 * math.sin(phase * math.pi);
                                  return Container(
                                    margin: EdgeInsets.only(
                                      left: index == 0 ? 0 : 8,
                                    ),
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.glassWhite.withValues(
                                        alpha: wave.clamp(0.35, 1.0),
                                      ),
                                    ),
                                  );
                                }),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Preparing forecast...',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.2,
                            color: isDark
                                ? AppColors.darkOnSurfaceVariant
                                : AppColors.lightOnPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlurredOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _BlurredOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
      ),
    );
  }
}
