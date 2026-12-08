import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weather_bloc_app/controller/weather_controller.dart';
import 'package:weather_bloc_app/main.dart';
import 'package:weather_bloc_app/view/home_screen.dart';
import 'package:weather_bloc_app/view/splash_screen.dart';
import 'helpers/test_helpers.dart';

void main() {
  testWidgets('MyApp launches SplashScreen and transitions to HomePage',
      (WidgetTester tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    final controller = WeatherController(FakeWeatherRepository());

    await tester.pumpWidget(
      WeatherControllerProvider(
        controller: controller,
        child: MyApp(controller),
      ),
    );

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Weather App'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Search Weather'), findsOneWidget);
  });
}
