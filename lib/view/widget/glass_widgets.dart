import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:weather_bloc_app/constant/app_theme.dart';

/// Frosted glass surface matching Stitch Atmospheric Glass tokens
class GlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final double blurSigma;
  final Color? color;
  final Color? borderColor;
  final List<BoxShadow>? boxShadow;
  final double? width;
  final double? height;
  final bool forceDark;

  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.padding,
    this.blurSigma = 12,
    this.color,
    this.borderColor,
    this.boxShadow,
    this.width,
    this.height,
    this.forceDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark =
        forceDark || Theme.of(context).brightness == Brightness.dark;
    final resolvedColor = color ??
        (isDark
            ? AppColors.darkSurfaceContainer.withValues(alpha: 0.75)
            : AppColors.glassWhite.withValues(alpha: 0.78));
    final resolvedBorder = borderColor ??
        (isDark
            ? AppColors.darkOutlineVariant.withValues(alpha: 0.45)
            : AppColors.glassWhite.withValues(alpha: 0.65));
    final resolvedShadows = boxShadow ??
        [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ];

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: resolvedShadows,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: resolvedColor,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(color: resolvedBorder, width: 1),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// 48x48 circular frosted icon button used in top bars across all Stitch screens
class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final bool forceDark;
  final bool onGradient;

  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.forceDark = false,
    this.onGradient = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark =
        forceDark || Theme.of(context).brightness == Brightness.dark;

    final Color bgColor;
    final Color borderColor;
    final Color iconColor;

    if (onGradient) {
      bgColor = AppColors.glassWhite.withValues(alpha: 0.22);
      borderColor = AppColors.glassWhite.withValues(alpha: 0.32);
      iconColor = AppColors.glassWhite;
    } else if (isDark) {
      bgColor = AppColors.darkSurfaceContainer.withValues(alpha: 0.78);
      borderColor = AppColors.darkOutlineVariant.withValues(alpha: 0.45);
      iconColor = AppColors.darkOnSurface;
    } else {
      bgColor = AppColors.glassWhite.withValues(alpha: 0.78);
      borderColor = AppColors.glassWhite.withValues(alpha: 0.65);
      iconColor = AppColors.lightOnSurface;
    }

    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: GlassContainer(
            width: 48,
            height: 48,
            borderRadius: 9999,
            color: bgColor,
            borderColor: borderColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
            child: Center(
              child: Icon(icon, size: 22, color: iconColor),
            ),
          ),
        ),
      ),
    );
  }
}

/// Glossy weather condition badge used in hero pedestals, city cards, and forecasts
class WeatherConditionBadge extends StatelessWidget {
  final WeatherConditionTheme conditionTheme;
  final double size;
  final double borderRadius;
  final bool useHeroArtwork;

  const WeatherConditionBadge({
    super.key,
    required this.conditionTheme,
    this.size = 44,
    this.borderRadius = 12,
    this.useHeroArtwork = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          colors: conditionTheme.badgeGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: _buildGlyph(),
      ),
    );
  }

  Widget _buildGlyph() {
    if (useHeroArtwork) {
      switch (conditionTheme.type) {
        case WeatherConditionType.fewClouds:
        case WeatherConditionType.clearDay:
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: size * 0.62,
                height: size * 0.62,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFDE047).withValues(alpha: 0.55),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              if (conditionTheme.type == WeatherConditionType.fewClouds)
                Image.asset(
                  'assets/weather.png',
                  width: size * 0.78,
                  height: size * 0.78,
                  fit: BoxFit.contain,
                )
              else
                Icon(
                  Icons.wb_sunny_rounded,
                  size: size * 0.56,
                  color: const Color(0xFFF59E0B),
                ),
            ],
          );
        case WeatherConditionType.cloudy:
          return Image.asset(
            'assets/cloud.png',
            width: size * 0.78,
            height: size * 0.78,
            fit: BoxFit.contain,
          );
        case WeatherConditionType.clearNight:
        case WeatherConditionType.rain:
        case WeatherConditionType.thunderstorm:
        case WeatherConditionType.snow:
        case WeatherConditionType.mist:
          return Icon(
            conditionTheme.icon,
            size: size * 0.54,
            color: conditionTheme.iconColor,
          );
      }
    }

    return Icon(
      conditionTheme.icon,
      size: size * 0.58,
      color: conditionTheme.iconColor,
    );
  }
}
