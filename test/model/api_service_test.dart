import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weather_bloc_app/constant/utils.dart';
import 'package:weather_bloc_app/model/api_service.dart';
import 'package:weather_bloc_app/model/weather_exception.dart';

void main() {
  group('ApiServices', () {
    test('getWeatherData returns WeatherClass on HTTP 200', () async {
      Uri? requestedUri;
      final mockClient = MockClient((request) async {
        requestedUri = request.url;
        return http.Response(
          jsonEncode({
            'name': 'London',
            'dt': 1700000000,
            'main': {'temp': 14.5, 'humidity': 88, 'pressure': 1004},
            'wind': {'speed': 24.0},
            'weather': [
              {'description': 'light rain'},
            ],
          }),
          200,
        );
      });

      final api = ApiServices(client: mockClient);
      final weather = await api.getWeatherData('London');

      expect(requestedUri?.host, 'api.openweathermap.org');
      expect(requestedUri?.queryParameters['q'], 'London');
      expect(requestedUri?.queryParameters['appid'], apiKey);
      expect(requestedUri?.queryParameters['units'], 'metric');
      expect(weather.city, 'London');
      expect(weather.temperature, 14.5);
      expect(weather.humidity, 88);
      expect(weather.pressure, 1004);
      expect(weather.windSpeed, 24.0);
      expect(weather.description, 'light rain');
    });

    test('getWeatherData throws cityNotFound WeatherException on HTTP 404',
        () async {
      final mockClient = MockClient(
        (_) async => http.Response('{"message":"city not found"}', 404),
      );

      final api = ApiServices(client: mockClient);

      expect(
        () => api.getWeatherData('UnknownCity'),
        throwsA(
          isA<WeatherException>()
              .having((e) => e.type, 'type', WeatherErrorType.cityNotFound)
              .having((e) => e.title, 'title', 'City Not Found')
              .having((e) => e.message, 'message', contains('UnknownCity')),
        ),
      );
    });

    test('getWeatherData throws noInternet WeatherException on SocketException',
        () async {
      final mockClient = MockClient(
        (_) async => throw const SocketException('Failed host lookup'),
      );

      final api = ApiServices(client: mockClient);

      expect(
        () => api.getWeatherData('London'),
        throwsA(
          isA<WeatherException>()
              .having((e) => e.type, 'type', WeatherErrorType.noInternet)
              .having((e) => e.title, 'title', 'No Internet Connection'),
        ),
      );
    });

    test('getWeatherData throws timeout WeatherException on TimeoutException',
        () async {
      final mockClient = MockClient(
        (_) async => throw TimeoutException('Request timed out'),
      );

      final api = ApiServices(client: mockClient);

      expect(
        () => api.getWeatherData('London'),
        throwsA(
          isA<WeatherException>()
              .having((e) => e.type, 'type', WeatherErrorType.timeout)
              .having((e) => e.title, 'title', 'Connection Timed Out'),
        ),
      );
    });

    test('getWeatherData throws serverError WeatherException on HTTP 503',
        () async {
      final mockClient = MockClient(
        (_) async => http.Response('Service Unavailable', 503),
      );

      final api = ApiServices(client: mockClient);

      expect(
        () => api.getWeatherData('London'),
        throwsA(
          isA<WeatherException>()
              .having((e) => e.type, 'type', WeatherErrorType.serverError)
              .having((e) => e.title, 'title', 'Weather Service Down'),
        ),
      );
    });

    test('getWeatherData throws rateLimited WeatherException on HTTP 429',
        () async {
      final mockClient = MockClient(
        (_) async => http.Response('Too Many Requests', 429),
      );

      final api = ApiServices(client: mockClient);

      expect(
        () => api.getWeatherData('London'),
        throwsA(
          isA<WeatherException>()
              .having((e) => e.type, 'type', WeatherErrorType.rateLimited)
              .having((e) => e.title, 'title', 'Too Many Requests'),
        ),
      );
    });

    test('getWeatherData throws invalidData WeatherException on malformed JSON',
        () async {
      final mockClient = MockClient(
        (_) async => http.Response('not-valid-json', 200),
      );

      final api = ApiServices(client: mockClient);

      expect(
        () => api.getWeatherData('London'),
        throwsA(
          isA<WeatherException>()
              .having((e) => e.type, 'type', WeatherErrorType.invalidData)
              .having((e) => e.title, 'title', 'Unexpected Response'),
        ),
      );
    });

    test('postSearchCity sends JSON POST request with city name', () async {
      http.Request? capturedRequest;
      final mockClient = MockClient((request) async {
        capturedRequest = request;
        return http.Response('{"id": 101}', 201);
      });

      final api = ApiServices(client: mockClient);
      await api.postSearchCity('Tokyo');

      expect(capturedRequest, isNotNull);
      expect(capturedRequest!.method, 'POST');
      expect(
        capturedRequest!.url.toString(),
        'https://jsonplaceholder.typicode.com/posts',
      );
      expect(
        capturedRequest!.headers['Content-Type'],
        contains('application/json'),
      );
      expect(jsonDecode(capturedRequest!.body), {'city': 'Tokyo'});
    });
  });
}
