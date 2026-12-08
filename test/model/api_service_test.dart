import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weather_bloc_app/constant/utils.dart';
import 'package:weather_bloc_app/model/api_service.dart';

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

    test('getWeatherData throws exception on non-200 response', () async {
      final mockClient = MockClient(
        (_) async => http.Response('{"message":"city not found"}', 404),
      );

      final api = ApiServices(client: mockClient);

      expect(
        () => api.getWeatherData('UnknownCity'),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('failed to load weather data'),
          ),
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
