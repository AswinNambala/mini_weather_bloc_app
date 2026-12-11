import 'package:material_ui/material_ui.dart';
import 'package:weather_bloc_app/constant/app_theme.dart';
import 'package:weather_bloc_app/controller/weather_controller.dart';
import 'package:weather_bloc_app/model/weather_exception.dart';
import 'package:weather_bloc_app/view/home_screen.dart';
import 'package:weather_bloc_app/view/weather_loading_screen.dart';
import 'package:weather_bloc_app/view/widget/glass_widgets.dart';

class WeatherErrorScreen extends StatelessWidget {
  final String city;
  final WeatherErrorType? errorType;
  final String? title;
  final String? message;

  const WeatherErrorScreen({
    super.key,
    required this.city,
    this.errorType,
    this.title,
    this.message,
  });

  IconData _iconForError(WeatherErrorType type) {
    switch (type) {
      case WeatherErrorType.noInternet:
        return Icons.wifi_off_rounded;
      case WeatherErrorType.timeout:
        return Icons.timer_off_outlined;
      case WeatherErrorType.cityNotFound:
        return Icons.location_off_rounded;
      case WeatherErrorType.unauthorized:
        return Icons.lock_outline_rounded;
      case WeatherErrorType.rateLimited:
        return Icons.hourglass_empty_rounded;
      case WeatherErrorType.serverError:
        return Icons.cloud_off_rounded;
      case WeatherErrorType.invalidData:
      case WeatherErrorType.unknown:
        return Icons.error_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = WeatherControllerProvider.of(context);
    final resolvedType =
        errorType ?? controller.errorType ?? WeatherErrorType.unknown;
    final fallbackError = WeatherException.unknown();
    final resolvedTitle =
        title ?? controller.errorTitle ?? fallbackError.title;
    final resolvedMessage =
        message ?? controller.errorMessage ?? fallbackError.message;
    final errorIcon = _iconForError(resolvedType);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor =
        isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final onPrimaryColor =
        isDark ? AppColors.darkOnPrimary : AppColors.lightOnPrimary;
    final onSurface =
        isDark ? AppColors.darkOnSurface : AppColors.lightOnSurface;
    final onSurfaceVariant = isDark
        ? AppColors.darkOnSurfaceVariant
        : AppColors.lightOnSurfaceVariant;
    final outlineColor =
        isDark ? AppColors.darkOutline : AppColors.lightOutline;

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
                    AppColors.sunsetOrange.withValues(alpha: 0.24),
                    AppColors.lightSurface,
                    AppColors.sunsetPurple.withValues(alpha: 0.18),
                  ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                // Top Bar: Back + Theme Toggle
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GlassIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Back',
                      onPressed: () {
                        controller.clearWeather();
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (ctx) => const HomePage(),
                          ),
                        );
                      },
                    ),
                    GlassIconButton(
                      icon: isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      tooltip: isDark ? 'Light mode' : 'Dark mode',
                      onPressed: controller.toggleTheme,
                    ),
                  ],
                ),

                // Centered Glass Action Card
                Expanded(
                  child: Center(
                    child: GlassContainer(
                      width: double.infinity,
                      borderRadius: 24,
                      padding: const EdgeInsets.all(24),
                      color: isDark
                          ? AppColors.darkSurfaceContainer
                              .withValues(alpha: 0.88)
                          : AppColors.glassWhite.withValues(alpha: 0.84),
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
                          // 176x176 Rounded Illustration Container
                          Container(
                            width: 176,
                            height: 176,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: LinearGradient(
                                colors: isDark
                                    ? const [
                                        AppColors.nightIndigo,
                                        AppColors.darkSurfaceContainerHigh,
                                      ]
                                    : [
                                        AppColors.skyBlue
                                            .withValues(alpha: 0.32),
                                        AppColors.skyCyan
                                            .withValues(alpha: 0.32),
                                      ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Opacity(
                                  opacity: 0.85,
                                  child: Image.asset(
                                    'assets/cloud.png',
                                    width: 112,
                                    height: 112,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                Positioned(
                                  bottom: 26,
                                  right: 26,
                                  child: Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: primaryColor,
                                      boxShadow: [
                                        BoxShadow(
                                          color: primaryColor.withValues(
                                            alpha: 0.35,
                                          ),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      errorIcon,
                                      color: onPrimaryColor,
                                      size: 24,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          Text(
                            resolvedTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.25,
                              color: onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            resolvedMessage,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              height: 1.45,
                              color: onSurfaceVariant,
                            ),
                          ),

                          const SizedBox(height: 28),

                          // Side-by-side Retry (Primary) & Cancel (Outlined) Buttons
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 52,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      WeatherControllerProvider.of(
                                        context,
                                        listen: false,
                                      ).fetchWeather(city);
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (ctx) =>
                                              const WheatherLoading(),
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryColor,
                                      foregroundColor: onPrimaryColor,
                                      elevation: 4,
                                      shadowColor:
                                          primaryColor.withValues(alpha: 0.3),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                    ),
                                    child: Text(
                                      'Retry',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: onPrimaryColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: SizedBox(
                                  height: 52,
                                  child: OutlinedButton(
                                    onPressed: () {
                                      controller.clearWeather();
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (ctx) => const HomePage(),
                                        ),
                                      );
                                    },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: onSurface,
                                      side: BorderSide(color: outlineColor),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                    ),
                                    child: Text(
                                      'Cancel',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: onSurface,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
