import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_bloc_app/controller/weather_controller.dart';
import 'package:weather_bloc_app/view/home_screen.dart';
import 'package:weather_bloc_app/view/splash_screen.dart';
import '../helpers/test_helpers.dart';

void main() {
  group('SplashScreen widget tests', () {
    testWidgets('renders branding, subtitle, loading caption, and theme toggle',
        (tester) async {
      final controller = WeatherController(FakeWeatherRepository());

      await tester.pumpWidget(
        buildTestApp(controller: controller, home: const SplashScreen()),
      );

      expect(find.text('Weather App'), findsOneWidget);
      expect(find.text('Live Weather Updates'), findsOneWidget);
      expect(find.text('Preparing forecast...'), findsOneWidget);
      expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);

      // Toggle dark mode on splash screen
      await tester.tap(find.byIcon(Icons.dark_mode_outlined));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(controller.isDarkMode, isTrue);
      expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);

      // Advance past the 3-second splash timer so no timer stays pending
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('automatically navigates to HomePage after 3 seconds',
        (tester) async {
      final controller = WeatherController(FakeWeatherRepository());

      await tester.pumpWidget(
        buildTestApp(controller: controller, home: const SplashScreen()),
      );

      expect(find.byType(SplashScreen), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.byType(HomePage), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
    });
  });
}
