import 'package:flutter_test/flutter_test.dart';
import 'package:weather_bloc_app/model/weather_class.dart';

void main() {
  group('WeatherClass', () {
    test('fromJson parses complete OpenWeatherMap payload accurately', () {
      final json = {
        'name': 'Kochi',
        'dt': 1700000000,
        'main': {
          'temp': 28.4,
          'humidity': 64,
          'pressure': 1014,
        },
        'wind': {
          'speed': 14.2,
        },
        'weather': [
          {'description': 'clear sky'},
        ],
      };

      final weather = WeatherClass.fromJson(json);

      expect(weather.city, 'Kochi');
      expect(weather.temperature, 28.4);
      expect(weather.humidity, 64);
      expect(weather.pressure, 1014);
      expect(weather.dateTime, 1700000000);
      expect(weather.windSpeed, 14.2);
      expect(weather.description, 'clear sky');
    });

    test('fromJson converts integer temperature and wind speed to double', () {
      final json = {
        'name': 'Reykjavik',
        'dt': 1700003600,
        'main': {
          'temp': -2,
          'humidity': 81,
          'pressure': 1012,
        },
        'wind': {
          'speed': 18,
        },
        'weather': [
          {'description': 'light snow'},
        ],
      };

      final weather = WeatherClass.fromJson(json);

      expect(weather.temperature, -2.0);
      expect(weather.temperature, isA<double>());
      expect(weather.windSpeed, 18.0);
      expect(weather.windSpeed, isA<double>());
      expect(weather.description, 'light snow');
    });
  });
}
