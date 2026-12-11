import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_bloc_app/controller/weather_controller.dart';
import 'package:weather_bloc_app/view/home_screen.dart';
import 'package:weather_bloc_app/view/weather_detail.dart';
import '../helpers/test_helpers.dart';

void main() {
  group('WeatherDetails widget tests', () {
    testWidgets('displays city, temperature, description, real metrics, hourly, and forecast',
        (tester) async {
      final controller = WeatherController(FakeWeatherRepository());
      final weather = createSampleWeather(
        city: 'Kochi',
        temperature: 28.4,
        humidity: 64,
        windSpeed: 14.2,
        pressure: 1014,
        description: 'clear sky',
      );

      await tester.pumpWidget(
        buildTestApp(
          controller: controller,
          home: WeatherDetails(weatherObject: weather),
        ),
      );

      expect(find.text('Kochi'), findsOneWidget);
      expect(find.text('28°C'), findsOneWidget);
      expect(find.text('Clear sky'), findsOneWidget);

      // Metric cards display real humidity, wind speed, and pressure
      expect(find.text('Humidity'), findsOneWidget);
      expect(find.text('64%'), findsOneWidget);
      expect(find.text('Wind Speed'), findsOneWidget);
      expect(find.text('14.2 km/h'), findsOneWidget);
      expect(find.text('Pressure'), findsOneWidget);
      expect(find.text('1014 hPa'), findsOneWidget);

      // Hourly strip & 5-Day Forecast
      expect(find.text('Now'), findsOneWidget);
      expect(find.text('5-Day Forecast'), findsOneWidget);
    });

    testWidgets('renders dark-surface weather conditions (thunderstorm) cleanly',
        (tester) async {
      final controller = WeatherController(FakeWeatherRepository());
      final stormWeather = createSampleWeather(
        city: 'Miami',
        temperature: 23.0,
        humidity: 92,
        windSpeed: 38.0,
        pressure: 998,
        description: 'thunderstorm',
      );

      await tester.pumpWidget(
        buildTestApp(
          controller: controller,
          home: WeatherDetails(weatherObject: stormWeather),
        ),
      );

      expect(find.text('Miami'), findsOneWidget);
      expect(find.text('23°C'), findsOneWidget);
      expect(find.text('Thunderstorm'), findsWidgets);
      expect(find.text('92%'), findsOneWidget);
      expect(find.text('38.0 km/h'), findsOneWidget);
      expect(find.text('998 hPa'), findsOneWidget);
    });

    testWidgets('back button clears weather and navigates to HomePage',
        (tester) async {
      final controller = WeatherController(FakeWeatherRepository());
      final weather = createSampleWeather(city: 'London');

      await tester.pumpWidget(
        buildTestApp(
          controller: controller,
          home: WeatherDetails(weatherObject: weather),
        ),
      );

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      expect(controller.status, WeatherStatus.initial);
      expect(controller.weather, isNull);
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('theme toggle works on WeatherDetails screen', (tester) async {
      final controller = WeatherController(FakeWeatherRepository());
      final weather = createSampleWeather(city: 'Barcelona');

      await tester.pumpWidget(
        buildTestApp(
          controller: controller,
          home: WeatherDetails(weatherObject: weather),
        ),
      );

      expect(controller.isDarkMode, isFalse);
      await tester.tap(find.byIcon(Icons.dark_mode_outlined));
      await tester.pumpAndSettle();

      expect(controller.isDarkMode, isTrue);
      expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    });
  });
}
