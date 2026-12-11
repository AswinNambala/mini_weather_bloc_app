import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens extracted from Google Stitch "Weather App — Atmospheric Glass"
class AppColors {
  // Weather-Reactive & Atmospheric Colors
  static const Color skyBlue = Color(0xFF4FACFE);
  static const Color skyCyan = Color(0xFF00F2FE);
  static const Color sunsetOrange = Color(0xFFFF7E5F);
  static const Color sunsetPurple = Color(0xFF7B4397);
  static const Color nightNavy = Color(0xFF0F172A);
  static const Color nightIndigo = Color(0xFF1E293B);
  static const Color overcastBlue = Color(0xFF7B93A8);
  static const Color overcastGrey = Color(0xFFCBD5E1);
  static const Color slateBlue = Color(0xFF3B556E);
  static const Color slateDeep = Color(0xFF1E293B);
  static const Color stormIndigo = Color(0xFF4C1D95);
  static const Color stormPurple = Color(0xFF2E1A47);
  static const Color icyBlue = Color(0xFFBAE6FD);
  static const Color icyPale = Color(0xFFE0F2FE);
  static const Color fogGrey = Color(0xFFCBD5E1);
  static const Color fogPale = Color(0xFFF1F5F9);
  static const Color glassWhite = Color(0xFFFFFFFF);

  // Light Mode Semantic Tokens
  static const Color lightPrimary = Color(0xFF00629F);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFF4FACFE);
  static const Color lightOnPrimaryContainer = Color(0xFF003E68);
  static const Color lightSurface = Color(0xFFF8F9FF);
  static const Color lightOnSurface = Color(0xFF181C21);
  static const Color lightSurfaceVariant = Color(0xFFDBE3EF);
  static const Color lightOnSurfaceVariant = Color(0xFF404751);
  static const Color lightOutline = Color(0xFF707882);
  static const Color lightOutlineVariant = Color(0xFFBFC7D3);

  // Dark Mode Semantic Tokens
  static const Color darkPrimary = Color(0xFF9BCBFF);
  static const Color darkOnPrimary = Color(0xFF003256);
  static const Color darkSurface = Color(0xFF101419);
  static const Color darkOnSurface = Color(0xFFE0E2E9);
  static const Color darkSurfaceContainer = Color(0xFF1C2025);
  static const Color darkSurfaceContainerLow = Color(0xFF181C21);
  static const Color darkSurfaceContainerHigh = Color(0xFF262A30);
  static const Color darkSurfaceVariant = Color(0xFF404751);
  static const Color darkOnSurfaceVariant = Color(0xFFBFC7D3);
  static const Color darkOutline = Color(0xFF8A919C);
  static const Color darkOutlineVariant = Color(0xFF404751);
}

class AppTheme {
  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.lightSurface,
      colorScheme: const ColorScheme.light(
        primary: AppColors.lightPrimary,
        onPrimary: AppColors.lightOnPrimary,
        primaryContainer: AppColors.lightPrimaryContainer,
        onPrimaryContainer: AppColors.lightOnPrimaryContainer,
        surface: AppColors.lightSurface,
        onSurface: AppColors.lightOnSurface,
        surfaceContainerHighest: AppColors.lightSurfaceVariant,
        onSurfaceVariant: AppColors.lightOnSurfaceVariant,
        outline: AppColors.lightOutline,
        outlineVariant: AppColors.lightOutlineVariant,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
        bodyColor: AppColors.lightOnSurface,
        displayColor: AppColors.lightOnSurface,
      ),
    );
  }

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.darkSurface,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.darkPrimary,
        onPrimary: AppColors.darkOnPrimary,
        primaryContainer: AppColors.lightPrimaryContainer,
        onPrimaryContainer: AppColors.lightOnPrimaryContainer,
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkOnSurface,
        surfaceContainerHighest: AppColors.darkSurfaceVariant,
        onSurfaceVariant: AppColors.darkOnSurfaceVariant,
        outline: AppColors.darkOutline,
        outlineVariant: AppColors.darkOutlineVariant,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
        bodyColor: AppColors.darkOnSurface,
        displayColor: AppColors.darkOnSurface,
      ),
    );
  }
}

enum WeatherConditionType {
  clearDay,
  clearNight,
  fewClouds,
  cloudy,
  rain,
  thunderstorm,
  snow,
  mist,
}

class WeatherConditionTheme {
  final WeatherConditionType type;
  final List<Color> lightGradient;
  final List<Color> darkGradient;
  final bool prefersDarkSurface;
  final IconData icon;
  final Color iconColor;
  final List<Color> badgeGradient;

  const WeatherConditionTheme({
    required this.type,
    required this.lightGradient,
    required this.darkGradient,
    required this.prefersDarkSurface,
    required this.icon,
    required this.iconColor,
    required this.badgeGradient,
  });

  static WeatherConditionTheme fromDescription(
    String description, {
    bool isNight = false,
  }) {
    final lower = description.toLowerCase();
    if (lower.contains('thunder') || lower.contains('storm')) {
      return const WeatherConditionTheme(
        type: WeatherConditionType.thunderstorm,
        lightGradient: [
          AppColors.stormIndigo,
          AppColors.stormPurple,
          AppColors.nightNavy,
        ],
        darkGradient: [
          AppColors.stormIndigo,
          AppColors.stormPurple,
          AppColors.nightNavy,
        ],
        prefersDarkSurface: true,
        icon: Icons.thunderstorm_rounded,
        iconColor: Color(0xFFFFD166),
        badgeGradient: [Color(0xFF5B21B6), Color(0xFF2E1A47)],
      );
    }
    if (lower.contains('rain') || lower.contains('drizzle') || lower.contains('shower')) {
      return const WeatherConditionTheme(
        type: WeatherConditionType.rain,
        lightGradient: [
          AppColors.slateBlue,
          AppColors.slateDeep,
          AppColors.darkSurface,
        ],
        darkGradient: [
          AppColors.slateBlue,
          AppColors.slateDeep,
          AppColors.darkSurface,
        ],
        prefersDarkSurface: true,
        icon: Icons.grain_rounded,
        iconColor: Color(0xFF7DD3FC),
        badgeGradient: [Color(0xFF476985), Color(0xFF1E293B)],
      );
    }
    if (lower.contains('snow') || lower.contains('sleet') || lower.contains('blizzard')) {
      return const WeatherConditionTheme(
        type: WeatherConditionType.snow,
        lightGradient: [
          AppColors.icyBlue,
          AppColors.icyPale,
          AppColors.lightSurface,
        ],
        darkGradient: [
          AppColors.nightNavy,
          AppColors.slateBlue,
          AppColors.darkSurface,
        ],
        prefersDarkSurface: false,
        icon: Icons.ac_unit_rounded,
        iconColor: Color(0xFF0284C7),
        badgeGradient: [Color(0xFFE0F2FE), Color(0xFFBAE6FD)],
      );
    }
    if (lower.contains('mist') ||
        lower.contains('fog') ||
        lower.contains('haze') ||
        lower.contains('smoke')) {
      return const WeatherConditionTheme(
        type: WeatherConditionType.mist,
        lightGradient: [
          AppColors.fogGrey,
          AppColors.fogPale,
          AppColors.lightSurface,
        ],
        darkGradient: [
          AppColors.nightIndigo,
          AppColors.darkSurfaceContainerHigh,
          AppColors.darkSurface,
        ],
        prefersDarkSurface: false,
        icon: Icons.foggy,
        iconColor: Color(0xFF64748B),
        badgeGradient: [Color(0xFFF1F5F9), Color(0xFFCBD5E1)],
      );
    }
    if (lower.contains('few cloud') || lower.contains('scattered') || lower.contains('partly')) {
      return WeatherConditionTheme(
        type: WeatherConditionType.fewClouds,
        lightGradient: [
          AppColors.skyBlue.withValues(alpha: 0.30),
          AppColors.lightSurface,
          AppColors.skyCyan.withValues(alpha: 0.20),
        ],
        darkGradient: const [
          AppColors.nightNavy,
          AppColors.nightIndigo,
          AppColors.darkSurface,
        ],
        prefersDarkSurface: false,
        icon: Icons.wb_cloudy_rounded,
        iconColor: const Color(0xFFF59E0B),
        badgeGradient: const [Color(0xFFE0F2FE), Color(0xFFBAE6FD)],
      );
    }
    if (lower.contains('cloud') || lower.contains('overcast')) {
      return WeatherConditionTheme(
        type: WeatherConditionType.cloudy,
        lightGradient: [
          AppColors.overcastBlue.withValues(alpha: 0.40),
          AppColors.overcastGrey.withValues(alpha: 0.40),
          AppColors.lightSurface,
        ],
        darkGradient: const [
          AppColors.slateDeep,
          AppColors.darkSurfaceContainerHigh,
          AppColors.darkSurface,
        ],
        prefersDarkSurface: false,
        icon: Icons.cloud_rounded,
        iconColor: const Color(0xFF64748B),
        badgeGradient: const [Color(0xFFE2E8F0), Color(0xFFCBD5E1)],
      );
    }
    if (isNight || lower.contains('night')) {
      return const WeatherConditionTheme(
        type: WeatherConditionType.clearNight,
        lightGradient: [
          AppColors.nightNavy,
          AppColors.stormPurple,
          AppColors.nightIndigo,
        ],
        darkGradient: [
          AppColors.nightNavy,
          AppColors.stormPurple,
          AppColors.nightIndigo,
        ],
        prefersDarkSurface: true,
        icon: Icons.nightlight_round,
        iconColor: Color(0xFFFDE68A),
        badgeGradient: [Color(0xFF1E293B), Color(0xFF2E1A47)],
      );
    }
    // Default: Clear Sky (Day)
    return WeatherConditionTheme(
      type: WeatherConditionType.clearDay,
      lightGradient: [
        AppColors.skyBlue.withValues(alpha: 0.30),
        AppColors.lightSurface,
        AppColors.skyCyan.withValues(alpha: 0.25),
      ],
      darkGradient: const [
        AppColors.nightNavy,
        AppColors.stormPurple,
        AppColors.nightIndigo,
      ],
      prefersDarkSurface: false,
      icon: Icons.wb_sunny_rounded,
      iconColor: const Color(0xFFF59E0B),
      badgeGradient: const [Color(0xFFFEF3C7), Color(0xFFBAE6FD)],
    );
  }
}
