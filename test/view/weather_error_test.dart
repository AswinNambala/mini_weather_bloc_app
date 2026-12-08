import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_bloc_app/controller/weather_controller.dart';
import 'package:weather_bloc_app/view/home_screen.dart';
import 'package:weather_bloc_app/view/weather_detail.dart';
import 'package:weather_bloc_app/view/weather_error.dart';
import '../helpers/test_helpers.dart';

void main() {
  group('WeatherErrorScreen widget tests', () {
    testWidgets('renders error message, Retry, and Cancel buttons',
        (tester) async {
      final controller = WeatherController(FakeWeatherRepository());

      await tester.pumpWidget(
        buildTestApp(
          controller: controller,
          home: const WeatherErrorScreen(city: 'Atlantis'),
        ),
      );

      expect(find.text('City Not Found'), findsOneWidget);
      expect(
        find.text(
          "Please try again. We couldn't find the location you were looking for.",
        ),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('Retry button re-fetches weather and navigates to WeatherDetails on success',
        (tester) async {
      final repo = FakeWeatherRepository(
        weatherToReturn: createSampleWeather(city: 'London', temperature: 14.0),
      );
      final controller = WeatherController(repo);

      await tester.pumpWidget(
        buildTestApp(
          controller: controller,
          home: const WeatherErrorScreen(city: 'London'),
        ),
      );

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(repo.fetchedCities, ['London']);
      expect(find.byType(WeatherDetails), findsOneWidget);
      expect(find.text('London'), findsOneWidget);
    });

    testWidgets('Cancel button clears state and navigates to HomePage',
        (tester) async {
      final controller = WeatherController(FakeWeatherRepository());

      await tester.pumpWidget(
        buildTestApp(
          controller: controller,
          home: const WeatherErrorScreen(city: 'Unknown'),
        ),
      );

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(controller.status, WeatherStatus.initial);
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('back button navigates to HomePage', (tester) async {
      final controller = WeatherController(FakeWeatherRepository());

      await tester.pumpWidget(
        buildTestApp(
          controller: controller,
          home: const WeatherErrorScreen(city: 'Unknown'),
        ),
      );

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(HomePage), findsOneWidget);
    });
  });
}
