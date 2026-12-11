import 'package:material_ui/material_ui.dart';
import 'package:weather_bloc_app/constant/app_theme.dart';
import 'package:weather_bloc_app/controller/weather_controller.dart';
import 'package:weather_bloc_app/view/weather_loading_screen.dart';
import 'package:weather_bloc_app/view/widget/glass_widgets.dart';
import 'package:weather_bloc_app/view/widget/snack_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController searchCtrl = TextEditingController();

  static const List<_PopularCityItem> _popularCities = [
    _PopularCityItem(
      name: 'Kochi',
      condition: 'Clear sky',
      temp: '28°C',
    ),
    _PopularCityItem(
      name: 'London',
      condition: 'Light rain',
      temp: '14°C',
    ),
    _PopularCityItem(
      name: 'Reykjavik',
      condition: 'Partly cloudy',
      temp: '4°C',
    ),
  ];

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  void _triggerSearch(String city) {
    final trimmed = city.trim();
    if (trimmed.isNotEmpty) {
      WeatherControllerProvider.of(context, listen: false)
          .fetchWeather(trimmed);
      searchCtrl.clear();
      FocusScope.of(context).unfocus();
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => const WheatherLoading()),
      );
    } else {
      showGlassSnackBar(
        context,
        'City Name Required',
        'Please enter a city name to check the weather.',
      );
    }
  }

  void loading() => _triggerSearch(searchCtrl.text);

  @override
  Widget build(BuildContext context) {
    final controller = WeatherControllerProvider.of(context);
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

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Atmospheric mountain sky backdrop
          Opacity(
            opacity: isDark ? 0.14 : 0.28,
            child: Image.asset(
              'assets/mountain.png',
              fit: BoxFit.cover,
            ),
          ),

          // Atmospheric gradient scrim matching Stitch Home screen
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [
                        AppColors.nightNavy.withValues(alpha: 0.90),
                        AppColors.nightIndigo.withValues(alpha: 0.85),
                        AppColors.darkSurface.withValues(alpha: 0.96),
                      ]
                    : [
                        AppColors.skyBlue.withValues(alpha: 0.22),
                        AppColors.lightSurface.withValues(alpha: 0.82),
                        AppColors.skyCyan.withValues(alpha: 0.18),
                      ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Scrollable content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: Greeting + Weather App + Dark Mode Toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _greeting(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.2,
                              color: onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Weather App',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.25,
                              color: onSurface,
                              height: 1.2,
                            ),
                          ),
                        ],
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

                  const SizedBox(height: 24),

                  // Frosted Glass Search Input
                  GlassContainer(
                    borderRadius: 24,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    color: isDark
                        ? AppColors.darkSurfaceContainer.withValues(alpha: 0.82)
                        : AppColors.glassWhite.withValues(alpha: 0.85),
                    child: SizedBox(
                      height: 56,
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            size: 22,
                            color: onSurfaceVariant,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: searchCtrl,
                              textInputAction: TextInputAction.search,
                              onFieldSubmitted: (_) => loading(),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: onSurface,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Enter city name (e.g. London, Kochi)',
                                hintStyle: TextStyle(
                                  fontSize: 14,
                                  color: onSurfaceVariant.withValues(
                                    alpha: 0.8,
                                  ),
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Primary CTA Button: Search Weather
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: loading,
                      icon: Icon(
                        Icons.location_on_outlined,
                        size: 20,
                        color: onPrimaryColor,
                      ),
                      label: Text(
                        'Search Weather',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.1,
                          color: onPrimaryColor,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: onPrimaryColor,
                        elevation: 6,
                        shadowColor: primaryColor.withValues(alpha: 0.35),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Recent Searches Section
                  Text(
                    'Recent searches',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: controller.recentSearches.map((city) {
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _triggerSearch(city),
                          borderRadius: BorderRadius.circular(9999),
                          child: GlassContainer(
                            borderRadius: 9999,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 11,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black
                                    .withValues(alpha: isDark ? 0.2 : 0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.history_rounded,
                                  size: 16,
                                  color: primaryColor,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  city,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 0.2,
                                    color: onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 28),

                  // Popular Cities Section
                  Text(
                    'Popular cities',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._popularCities.map((cityItem) {
                    final conditionTheme = WeatherConditionTheme.fromDescription(
                      cityItem.condition,
                    );
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _triggerSearch(cityItem.name),
                          borderRadius: BorderRadius.circular(24),
                          child: GlassContainer(
                            borderRadius: 24,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              children: [
                                WeatherConditionBadge(
                                  conditionTheme: conditionTheme,
                                  size: 44,
                                  borderRadius: 12,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cityItem.name,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        cityItem.condition,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  cityItem.temp,
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.25,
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
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PopularCityItem {
  final String name;
  final String condition;
  final String temp;

  const _PopularCityItem({
    required this.name,
    required this.condition,
    required this.temp,
  });
}
