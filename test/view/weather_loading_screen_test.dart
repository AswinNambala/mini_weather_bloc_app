import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_bloc_app/controller/weather_controller.dart';
import 'package:weather_bloc_app/model/weather_exception.dart';
import 'package:weather_bloc_app/view/home_screen.dart';
import 'package:weather_bloc_app/view/weather_detail.dart';
import 'package:weather_bloc_app/view/weather_error.dart';
import 'package:weather_bloc_app/view/weather_loading_screen.dart';
import '../helpers/test_helpers.dart';

void main() {
  group('WheatherLoading widget tests', () {
    testWidgets('renders progress UI and navigates to WeatherDetails on success',
        (tester) async {
      final repo = FakeWeatherRepository(
        weatherToReturn: createSampleWeather(city: 'Kochi', temperature: 28.0),
      );
      final controller = WeatherController(repo);

      await tester.pumpWidget(
        buildTestApp(controller: controller, home: const WheatherLoading()),
      );

      // Start fetch
      controller.fetchWeather('Kochi');
      await tester.pump();

      expect(find.text('Fetching Weather Data...'), findsOneWidget);
      expect(find.text('Syncing live atmospheric readings'), findsOneWidget);
      expect(find.text('Progress'), findsOneWidget);
      expect(find.text('20%'), findsWidgets);
      expect(find.text('50%'), findsWidgets);
      expect(find.text('90%'), findsWidgets);

      // Complete delays
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(find.byType(WeatherDetails), findsOneWidget);
      expect(find.text('Kochi'), findsOneWidget);

      // Verify back button clears weather without throwing a null-check error
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(HomePage), findsOneWidget);
      expect(controller.weather, isNull);
      expect(controller.status, WeatherStatus.initial);
    });

    testWidgets('navigates to WeatherErrorScreen with city not found error',
        (tester) async {
      final repo = FakeWeatherRepository(
        errorToThrow: WeatherException.cityNotFound('InvalidCity'),
      );
      final controller = WeatherController(repo);

      await tester.pumpWidget(
        buildTestApp(controller: controller, home: const WheatherLoading()),
      );

      controller.fetchWeather('InvalidCity');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(find.byType(WeatherErrorScreen), findsOneWidget);
      expect(find.text('City Not Found'), findsOneWidget);
      expect(find.byIcon(Icons.location_off_rounded), findsOneWidget);
    });

    testWidgets('navigates to WeatherErrorScreen with no internet error',
        (tester) async {
      final repo = FakeWeatherRepository(
        errorToThrow: WeatherException.noInternet(),
      );
      final controller = WeatherController(repo);

      await tester.pumpWidget(
        buildTestApp(controller: controller, home: const WheatherLoading()),
      );

      controller.fetchWeather('London');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(find.byType(WeatherErrorScreen), findsOneWidget);
      expect(find.text('No Internet Connection'), findsOneWidget);
      expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
    });
  });
}
