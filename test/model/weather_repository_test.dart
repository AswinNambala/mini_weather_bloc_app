import 'package:flutter_test/flutter_test.dart';
import 'package:weather_bloc_app/model/api_service.dart';
import 'package:weather_bloc_app/model/weather_class.dart';
import 'package:weather_bloc_app/model/weather_repository.dart';

class _FakeApiServices extends ApiServices {
  WeatherClass? weatherToReturn;
  Object? errorToThrow;
  String? lastFetchedCity;
  String? lastPostedCity;

  @override
  Future<WeatherClass> getWeatherData(String city) async {
    lastFetchedCity = city;
    if (errorToThrow != null) throw errorToThrow!;
    return weatherToReturn!;
  }

  @override
  Future<void> postSearchCity(String city) async {
    lastPostedCity = city;
  }
}

void main() {
  group('WeatherRepository', () {
    test('fetchWeatherData delegates to ApiServices.getWeatherData', () async {
      final fakeApi = _FakeApiServices()
        ..weatherToReturn = WeatherClass(
          city: 'Kochi',
          pressure: 1014,
          dateTime: 1700000000,
          humidity: 64,
          windSpeed: 14.0,
          temperature: 28.0,
          description: 'clear sky',
        );
      final repository = WeatherRepository(fakeApi);

      final result = await repository.fetchWeatherData('Kochi');

      expect(fakeApi.lastFetchedCity, 'Kochi');
      expect(result.city, 'Kochi');
      expect(result.temperature, 28.0);
    });

    test('fetchWeatherData propagates errors from ApiServices', () async {
      final fakeApi = _FakeApiServices()
        ..errorToThrow = Exception('network error');
      final repository = WeatherRepository(fakeApi);

      expect(
        () => repository.fetchWeatherData('Invalid'),
        throwsException,
      );
    });

    test('sendCity delegates to ApiServices.postSearchCity', () async {
      final fakeApi = _FakeApiServices();
      final repository = WeatherRepository(fakeApi);

      await repository.sendCity('Berlin');

      expect(fakeApi.lastPostedCity, 'Berlin');
    });
  });
}
