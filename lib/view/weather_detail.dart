import 'dart:developer';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:weather_bloc_app/constant/app_theme.dart';
import 'package:weather_bloc_app/controller/weather_controller.dart';
import 'package:weather_bloc_app/model/weather_class.dart';
import 'package:weather_bloc_app/view/home_screen.dart';
import 'package:weather_bloc_app/view/widget/glass_widgets.dart';

class WeatherDetails extends StatelessWidget {
  const WeatherDetails({super.key, required this.weatherObject});
  final WeatherClass weatherObject;

  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final controller = WeatherControllerProvider.of(context);
    final DateTime date =
        DateTime.fromMillisecondsSinceEpoch(weatherObject.dateTime * 1000);
    final formattedDate = DateFormat('EEEE, MMMM d').format(date);
    log('date is $date');

    final bool isNightHour = date.hour < 6 || date.hour >= 19;
    final conditionTheme = WeatherConditionTheme.fromDescription(
      weatherObject.description,
      isNight: isNightHour,
    );

    final bool appDarkMode = Theme.of(context).brightness == Brightness.dark;
    final bool useDarkSurface =
        appDarkMode || conditionTheme.prefersDarkSurface;

    final List<Color> backgroundGradient = appDarkMode
        ? conditionTheme.darkGradient
        : conditionTheme.lightGradient;

    final Color primaryColor =
        useDarkSurface ? AppColors.darkPrimary : AppColors.lightPrimary;
    final Color onPrimaryColor =
        useDarkSurface ? AppColors.darkOnPrimary : AppColors.lightOnPrimary;
    final Color onSurface =
        useDarkSurface ? AppColors.darkOnSurface : AppColors.lightOnSurface;
    final Color onSurfaceVariant = useDarkSurface
        ? AppColors.darkOnSurfaceVariant
        : AppColors.lightOnSurfaceVariant;

    final int baseTemp = weatherObject.temperature.round();

    // Derived hourly slots matching Stitch 4-tile strip
    final List<_HourlyItem> hourlyItems = [
      _HourlyItem(label: 'Now', temp: baseTemp, isActive: true),
      _HourlyItem(
        label: DateFormat('HH:00').format(date.add(const Duration(hours: 3))),
        temp: baseTemp + 1,
      ),
      _HourlyItem(
        label: DateFormat('HH:00').format(date.add(const Duration(hours: 6))),
        temp: baseTemp - 1,
      ),
      _HourlyItem(
        label: DateFormat('HH:00').format(date.add(const Duration(hours: 9))),
        temp: baseTemp - 2,
      ),
    ];

    // Derived upcoming forecast rows matching Stitch 5-Day Forecast card
    final List<_DailyItem> forecastItems = [
      _DailyItem(
        day: DateFormat('EEE').format(date.add(const Duration(days: 1))),
        condition: _capitalize(weatherObject.description.split(' ').first),
        high: baseTemp + 1,
        low: baseTemp - 5,
        theme: conditionTheme,
      ),
      _DailyItem(
        day: DateFormat('EEE').format(date.add(const Duration(days: 2))),
        condition: 'Breezy',
        high: baseTemp,
        low: baseTemp - 6,
        theme: WeatherConditionTheme.fromDescription('few clouds'),
      ),
      _DailyItem(
        day: DateFormat('EEE').format(date.add(const Duration(days: 3))),
        condition: 'Showers',
        high: baseTemp - 2,
        low: baseTemp - 6,
        theme: WeatherConditionTheme.fromDescription('rain'),
      ),
      _DailyItem(
        day: DateFormat('EEE').format(date.add(const Duration(days: 4))),
        condition: 'Clear',
        high: baseTemp + 1,
        low: baseTemp - 5,
        theme: WeatherConditionTheme.fromDescription('clear sky'),
      ),
    ];

    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        WeatherControllerProvider.of(context, listen: false).clearWeather();
        return true;
      },
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: backgroundGradient,
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Bar: Back Button + City & Date + Theme Toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GlassIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: 'Back',
                        forceDark: useDarkSurface,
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
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            children: [
                              Text(
                                weatherObject.city,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                formattedDate,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.2,
                                  color: onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      GlassIconButton(
                        icon: appDarkMode
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        tooltip: appDarkMode ? 'Light mode' : 'Dark mode',
                        forceDark: useDarkSurface,
                        onPressed: controller.toggleTheme,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Hero Section: 160x160 Glass Pedestal + Temp + Description
                  Center(
                    child: Column(
                      children: [
                        GlassContainer(
                          width: 160,
                          height: 160,
                          borderRadius: 24,
                          padding: const EdgeInsets.all(8),
                          forceDark: useDarkSurface,
                          color: useDarkSurface
                              ? AppColors.darkSurfaceContainer
                                  .withValues(alpha: 0.72)
                              : AppColors.glassWhite.withValues(alpha: 0.65),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: useDarkSurface ? 0.35 : 0.14,
                              ),
                              blurRadius: 28,
                              offset: const Offset(0, 12),
                            ),
                          ],
                          child: WeatherConditionBadge(
                            conditionTheme: conditionTheme,
                            size: 144,
                            borderRadius: 18,
                            useHeroArtwork: true,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          '$baseTemp°C',
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                            color: onSurface,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _capitalize(weatherObject.description),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 3-Column Glass Metric Cards: Humidity, Wind Speed, Pressure
                  Row(
                    children: [
                      Expanded(
                        child: _MetricGlassCard(
                          icon: Icons.water_drop_outlined,
                          label: 'Humidity',
                          value: '${weatherObject.humidity}%',
                          iconColor: primaryColor,
                          textColor: onSurface,
                          mutedColor: onSurfaceVariant,
                          forceDark: useDarkSurface,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MetricGlassCard(
                          icon: Icons.air_rounded,
                          label: 'Wind Speed',
                          value:
                              '${weatherObject.windSpeed.toStringAsFixed(1)} km/h',
                          iconColor: primaryColor,
                          textColor: onSurface,
                          mutedColor: onSurfaceVariant,
                          forceDark: useDarkSurface,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MetricGlassCard(
                          icon: Icons.speed_rounded,
                          label: 'Pressure',
                          value: '${weatherObject.pressure} hPa',
                          iconColor: primaryColor,
                          textColor: onSurface,
                          mutedColor: onSurfaceVariant,
                          forceDark: useDarkSurface,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Hourly Strip ("Today" / "Tonight")
                  Text(
                    isNightHour ? 'Tonight' : 'Today',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: hourlyItems.asMap().entries.map((entry) {
                      final index = entry.key;
                      final item = entry.value;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(left: index == 0 ? 0 : 8),
                          child: item.isActive
                              ? Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                    horizontal: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: primaryColor,
                                    borderRadius: BorderRadius.circular(22),
                                    boxShadow: [
                                      BoxShadow(
                                        color: primaryColor.withValues(
                                          alpha: 0.35,
                                        ),
                                        blurRadius: 12,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        item.label,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: onPrimaryColor,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Icon(
                                        conditionTheme.icon,
                                        size: 22,
                                        color: onPrimaryColor,
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        '${item.temp}°',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: onPrimaryColor,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : GlassContainer(
                                  borderRadius: 22,
                                  forceDark: useDarkSurface,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                    horizontal: 6,
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        item.label,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Icon(
                                        conditionTheme.icon,
                                        size: 22,
                                        color: conditionTheme.iconColor,
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        '${item.temp}°',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: onSurface,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  // 5-Day Forecast Glass Card
                  Text(
                    '5-Day Forecast',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GlassContainer(
                    borderRadius: 24,
                    forceDark: useDarkSurface,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Column(
                      children: forecastItems.asMap().entries.map((entry) {
                        final item = entry.value;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 48,
                                child: Text(
                                  item.day,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: onSurface,
                                  ),
                                ),
                              ),
                              WeatherConditionBadge(
                                conditionTheme: item.theme,
                                size: 30,
                                borderRadius: 8,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  item.condition,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: onSurfaceVariant,
                                  ),
                                ),
                              ),
                              Text(
                                '${item.high}° / ${item.low}°',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: onSurface,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricGlassCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;
  final Color textColor;
  final Color mutedColor;
  final bool forceDark;

  const _MetricGlassCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
    required this.textColor,
    required this.mutedColor,
    required this.forceDark,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 24,
      forceDark: forceDark,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 22, color: iconColor),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: mutedColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: textColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _HourlyItem {
  final String label;
  final int temp;
  final bool isActive;

  const _HourlyItem({
    required this.label,
    required this.temp,
    this.isActive = false,
  });
}

class _DailyItem {
  final String day;
  final String condition;
  final int high;
  final int low;
  final WeatherConditionTheme theme;

  const _DailyItem({
    required this.day,
    required this.condition,
    required this.high,
    required this.low,
    required this.theme,
  });
}
