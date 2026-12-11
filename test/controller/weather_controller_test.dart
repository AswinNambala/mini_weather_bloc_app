import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_bloc_app/controller/weather_controller.dart';
import 'package:weather_bloc_app/model/weather_exception.dart';
import '../helpers/test_helpers.dart';

void main() {
  group('WeatherController', () {
    test('starts with initial state, light theme, and default recent searches', () {
      final repo = FakeWeatherRepository();
      final controller = WeatherController(repo);

      expect(controller.status, WeatherStatus.initial);
      expect(controller.progress, 0);
      expect(controller.weather, isNull);
      expect(controller.errorMessage, isNull);
      expect(controller.errorCity, '');
      expect(controller.themeMode, ThemeMode.light);
      expect(controller.isDarkMode, isFalse);
      expect(controller.recentSearches, ['London', 'Kochi', 'Tokyo']);
    });

    test('fetchWeather transitions through 0.2 -> 0.5 -> 0.9 -> loaded', () async {
      final sample = createSampleWeather(city: 'Barcelona', temperature: 21.0);
      final repo = FakeWeatherRepository(weatherToReturn: sample);
      final controller = WeatherController(repo);

      final recordedProgress = <double>[];
      final recordedStatuses = <WeatherStatus>[];
      controller.addListener(() {
        recordedProgress.add(controller.progress);
        recordedStatuses.add(controller.status);
      });

      await controller.fetchWeather('  Barcelona  ');

      expect(repo.fetchedCities, ['Barcelona']);
      expect(repo.sentCities, ['Barcelona']);
      expect(recordedProgress, [0.2, 0.5, 0.9, 0.9]);
      expect(
        recordedStatuses,
        [
          WeatherStatus.loading,
          WeatherStatus.loading,
          WeatherStatus.loading,
          WeatherStatus.loaded,
        ],
      );
      expect(controller.status, WeatherStatus.loaded);
      expect(controller.weather?.city, 'Barcelona');
      expect(controller.recentSearches.first, 'Barcelona');
    });

    test('fetchWeather deduplicates recent searches case-insensitively and caps at 5', () async {
      final repo = FakeWeatherRepository();
      final controller = WeatherController(repo);

      // Existing defaults: ['London', 'Kochi', 'Tokyo']
      await controller.fetchWeather('kochi');
      expect(controller.recentSearches, ['kochi', 'London', 'Tokyo']);

      await controller.fetchWeather('Paris');
      await controller.fetchWeather('Berlin');
      await controller.fetchWeather('Miami');

      expect(controller.recentSearches.length, 5);
      expect(
        controller.recentSearches,
        ['Miami', 'Berlin', 'Paris', 'kochi', 'London'],
      );
    });

    test('fetchWeather transitions to error state on repository failure', () async {
      final repo = FakeWeatherRepository(
        errorToThrow: WeatherException.cityNotFound('Atlantis'),
      );
      final controller = WeatherController(repo);

      await controller.fetchWeather('  Atlantis  ');

      expect(controller.status, WeatherStatus.error);
      expect(controller.errorCity, 'Atlantis');
      expect(controller.errorType, WeatherErrorType.cityNotFound);
      expect(controller.errorTitle, 'City Not Found');
      expect(controller.errorMessage, contains('Atlantis'));
      expect(controller.weather, isNull);
      expect(repo.sentCities, isEmpty);
    });

    test('fetchWeather maps SocketException to noInternet error', () async {
      final repo = FakeWeatherRepository(
        errorToThrow: const SocketException('Network is unreachable'),
      );
      final controller = WeatherController(repo);

      await controller.fetchWeather('London');

      expect(controller.status, WeatherStatus.error);
      expect(controller.errorType, WeatherErrorType.noInternet);
      expect(controller.errorTitle, 'No Internet Connection');
      expect(
        controller.errorMessage,
        contains('Your internet is turned off or unavailable'),
      );
    });

    test('clearWeather resets state back to initial', () async {
      final repo = FakeWeatherRepository(
        weatherToReturn: createSampleWeather(city: 'Kochi'),
      );
      final controller = WeatherController(repo);

      await controller.fetchWeather('Kochi');
      expect(controller.status, WeatherStatus.loaded);
      expect(controller.weather, isNotNull);

      controller.clearWeather();

      expect(controller.status, WeatherStatus.initial);
      expect(controller.progress, 0);
      expect(controller.weather, isNull);
      expect(controller.errorMessage, isNull);
      expect(controller.errorCity, '');
    });

    test('toggleTheme alternates between light and dark mode and notifies listeners', () {
      final repo = FakeWeatherRepository();
      final controller = WeatherController(repo);
      int notifications = 0;
      controller.addListener(() => notifications++);

      controller.toggleTheme();
      expect(controller.themeMode, ThemeMode.dark);
      expect(controller.isDarkMode, isTrue);
      expect(notifications, 1);

      controller.toggleTheme();
      expect(controller.themeMode, ThemeMode.light);
      expect(controller.isDarkMode, isFalse);
      expect(notifications, 2);
    });
  });
}
