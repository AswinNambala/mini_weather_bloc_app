import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_bloc_app/controller/weather_controller.dart';
import 'package:weather_bloc_app/view/home_screen.dart';
import 'package:weather_bloc_app/view/weather_detail.dart';
import 'package:weather_bloc_app/view/weather_loading_screen.dart';
import '../helpers/test_helpers.dart';

void main() {
  group('HomePage widget tests', () {
    testWidgets('renders header, search input, CTA, recent searches, and popular cities',
        (tester) async {
      final controller = WeatherController(FakeWeatherRepository());

      await tester.pumpWidget(
        buildTestApp(controller: controller, home: const HomePage()),
      );

      expect(find.text('Weather App'), findsOneWidget);
      expect(
        find.text('Enter city name (e.g. London, Kochi)'),
        findsOneWidget,
      );
      expect(find.text('Search Weather'), findsOneWidget);
      expect(find.text('Recent searches'), findsOneWidget);
      expect(find.text('Popular cities'), findsOneWidget);

      // Default recent search chips & popular city cards
      expect(find.text('Tokyo'), findsOneWidget);
      expect(find.text('Kochi'), findsNWidgets(2)); // Recent chip + Popular card
      expect(find.text('London'), findsNWidgets(2)); // Recent chip + Popular card
      expect(find.text('Reykjavik'), findsOneWidget);
    });

    testWidgets('shows frosted snackbar when searching with empty input',
        (tester) async {
      final controller = WeatherController(FakeWeatherRepository());

      await tester.pumpWidget(
        buildTestApp(controller: controller, home: const HomePage()),
      );

      await tester.tap(find.text('Search Weather'));
      await tester.pump();

      expect(find.text('City Name Required'), findsOneWidget);
      expect(
        find.text('Please enter a city name to check the weather.'),
        findsOneWidget,
      );

      // Let the 3-second snackbar auto-dismiss timer complete cleanly
      await tester.pump(const Duration(seconds: 3));
      await tester.pump();
      expect(find.text('City Name Required'), findsNothing);
    });

    testWidgets('submitting a city navigates through loading to WeatherDetails',
        (tester) async {
      final repo = FakeWeatherRepository(
        weatherToReturn: createSampleWeather(city: 'Paris', temperature: 19.0),
      );
      final controller = WeatherController(repo);

      await tester.pumpWidget(
        buildTestApp(controller: controller, home: const HomePage()),
      );

      await tester.enterText(find.byType(TextFormField), 'Paris');
      await tester.tap(find.text('Search Weather'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(WheatherLoading), findsOneWidget);

      // Complete controller delays (300ms + 200ms)
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(find.byType(WeatherDetails), findsOneWidget);
      expect(find.text('Paris'), findsOneWidget);
      expect(find.text('19°C'), findsOneWidget);
    });

    testWidgets('tapping a recent search chip triggers search for that city',
        (tester) async {
      final repo = FakeWeatherRepository(
        weatherToReturn: createSampleWeather(city: 'Tokyo', temperature: 12.0),
      );
      final controller = WeatherController(repo);

      await tester.pumpWidget(
        buildTestApp(controller: controller, home: const HomePage()),
      );

      await tester.tap(find.text('Tokyo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(repo.fetchedCities, ['Tokyo']);
      expect(find.byType(WeatherDetails), findsOneWidget);
      expect(find.text('Tokyo'), findsOneWidget);
    });

    testWidgets('tapping a popular city card triggers search for that city',
        (tester) async {
      final repo = FakeWeatherRepository(
        weatherToReturn: createSampleWeather(
          city: 'Reykjavik',
          temperature: -2.0,
          description: 'light snow',
        ),
      );
      final controller = WeatherController(repo);

      await tester.pumpWidget(
        buildTestApp(controller: controller, home: const HomePage()),
      );

      await tester.ensureVisible(find.text('Reykjavik'));
      await tester.tap(find.text('Reykjavik'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(repo.fetchedCities, ['Reykjavik']);
      expect(find.byType(WeatherDetails), findsOneWidget);
      expect(find.text('Reykjavik'), findsOneWidget);
      expect(find.text('-2°C'), findsOneWidget);
    });

    testWidgets('theme toggle switches between light and dark mode',
        (tester) async {
      final controller = WeatherController(FakeWeatherRepository());

      await tester.pumpWidget(
        buildTestApp(controller: controller, home: const HomePage()),
      );

      expect(controller.isDarkMode, isFalse);
      await tester.tap(find.byIcon(Icons.dark_mode_outlined));
      await tester.pumpAndSettle();

      expect(controller.isDarkMode, isTrue);
      expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    });
  });
}
