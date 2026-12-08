import 'package:flutter_test/flutter_test.dart';
import 'package:weather_bloc_app/constant/app_theme.dart';

void main() {
  group('WeatherConditionTheme.fromDescription', () {
    test('maps clear sky during day to clearDay with light surface', () {
      final theme = WeatherConditionTheme.fromDescription('clear sky');
      expect(theme.type, WeatherConditionType.clearDay);
      expect(theme.prefersDarkSurface, isFalse);
    });

    test('maps clear sky at night to clearNight with dark surface', () {
      final theme = WeatherConditionTheme.fromDescription(
        'clear sky',
        isNight: true,
      );
      expect(theme.type, WeatherConditionType.clearNight);
      expect(theme.prefersDarkSurface, isTrue);
    });

    test('maps few/scattered/partly clouds to fewClouds', () {
      expect(
        WeatherConditionTheme.fromDescription('few clouds').type,
        WeatherConditionType.fewClouds,
      );
      expect(
        WeatherConditionTheme.fromDescription('scattered clouds').type,
        WeatherConditionType.fewClouds,
      );
      expect(
        WeatherConditionTheme.fromDescription('Partly cloudy').type,
        WeatherConditionType.fewClouds,
      );
    });

    test('maps overcast/cloudy to cloudy', () {
      expect(
        WeatherConditionTheme.fromDescription('overcast clouds').type,
        WeatherConditionType.cloudy,
      );
      expect(
        WeatherConditionTheme.fromDescription('broken clouds').type,
        WeatherConditionType.cloudy,
      );
    });

    test('maps rain/drizzle/showers to rain with dark surface', () {
      final theme = WeatherConditionTheme.fromDescription('light rain');
      expect(theme.type, WeatherConditionType.rain);
      expect(theme.prefersDarkSurface, isTrue);
      expect(
        WeatherConditionTheme.fromDescription('heavy drizzle').type,
        WeatherConditionType.rain,
      );
    });

    test('maps thunderstorm to thunderstorm with dark surface', () {
      final theme = WeatherConditionTheme.fromDescription('thunderstorm');
      expect(theme.type, WeatherConditionType.thunderstorm);
      expect(theme.prefersDarkSurface, isTrue);
    });

    test('maps snow/sleet to snow with light surface', () {
      final theme = WeatherConditionTheme.fromDescription('light snow');
      expect(theme.type, WeatherConditionType.snow);
      expect(theme.prefersDarkSurface, isFalse);
    });

    test('maps mist/fog/haze to mist with light surface', () {
      expect(
        WeatherConditionTheme.fromDescription('mist').type,
        WeatherConditionType.mist,
      );
      expect(
        WeatherConditionTheme.fromDescription('dense fog').type,
        WeatherConditionType.mist,
      );
      expect(
        WeatherConditionTheme.fromDescription('haze').type,
        WeatherConditionType.mist,
      );
    });
  });
}
