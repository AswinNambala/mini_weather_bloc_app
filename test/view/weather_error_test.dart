import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_bloc_app/controller/weather_controller.dart';
import 'package:weather_bloc_app/model/weather_exception.dart';
import 'package:weather_bloc_app/view/home_screen.dart';
import 'package:weather_bloc_app/view/weather_detail.dart';
import 'package:weather_bloc_app/view/weather_error.dart';
import '../helpers/test_helpers.dart';

void main() {
  group('WeatherErrorScreen widget tests', () {
    testWidgets('renders city not found error, Retry, and Cancel buttons',
        (tester) async {
      final controller = WeatherController(FakeWeatherRepository());
      final cityError = WeatherException.cityNotFound('Atlantis');

      await tester.pumpWidget(
        buildTestApp(
          controller: controller,
          home: WeatherErrorScreen(
            city: 'Atlantis',
            errorType: cityError.type,
            title: cityError.title,
            message: cityError.message,
          ),
        ),
      );

      expect(find.byIcon(Icons.location_off_rounded), findsOneWidget);
      expect(find.text('City Not Found'), findsOneWidget);
      expect(
        find.text(
          'We couldn\'t find weather data for "Atlantis". Please check the spelling and try again.',
        ),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('renders no internet error with wifi off icon and proper message',
        (tester) async {
      final controller = WeatherController(FakeWeatherRepository());
      final internetError = WeatherException.noInternet();

      await tester.pumpWidget(
        buildTestApp(
          controller: controller,
          home: WeatherErrorScreen(
            city: 'London',
            errorType: internetError.type,
            title: internetError.title,
            message: internetError.message,
          ),
        ),
      );

      expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
      expect(find.text('No Internet Connection'), findsOneWidget);
      expect(
        find.text(
          'Your internet is turned off or unavailable. Please turn on Wi-Fi or mobile data and try again.',
        ),
        findsOneWidget,
      );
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
