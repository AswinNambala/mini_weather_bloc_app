import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:weather_bloc_app/constant/utils.dart';
import 'package:weather_bloc_app/model/weather_class.dart';
import 'package:weather_bloc_app/model/weather_exception.dart';

class ApiServices {
  final http.Client client;
  final Duration requestTimeout;

  ApiServices({
    http.Client? client,
    this.requestTimeout = const Duration(seconds: 15),
  }) : client = client ?? http.Client();

  Future<WeatherClass> getWeatherData(String city) async {
    final uri = Uri.https(
      'api.openweathermap.org',
      '/data/2.5/weather',
      {
        'q': city,
        'appid': apiKey,
        'units': 'metric',
      },
    );

    try {
      final response = await client.get(uri).timeout(requestTimeout);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return WeatherClass.fromJson(data);
      }
      throw WeatherException.fromHttpStatus(response.statusCode, city: city);
    } on WeatherException {
      rethrow;
    } on SocketException {
      throw WeatherException.noInternet();
    } on HandshakeException {
      throw WeatherException.noInternet();
    } on TimeoutException {
      throw WeatherException.timeout();
    } on http.ClientException catch (e) {
      throw WeatherException.fromError(e, city: city);
    } on FormatException {
      throw WeatherException.invalidData();
    } on TypeError {
      throw WeatherException.invalidData();
    }
  }

  Future<void> postSearchCity(String city) async {
    const String url = "https://jsonplaceholder.typicode.com/posts";
    await client
        .post(
          Uri.parse(url),
          body: jsonEncode({'city': city}),
          headers: {'Content-Type': 'application/json'},
        )
        .timeout(requestTimeout);
  }
}
