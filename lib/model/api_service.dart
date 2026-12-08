import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:weather_bloc_app/constant/utils.dart';
import 'package:weather_bloc_app/model/weather_class.dart';

class ApiServices {
  final http.Client client;

  ApiServices({http.Client? client}) : client = client ?? http.Client();

  Future<WeatherClass> getWeatherData(String city) async {
    final String url =
        "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric";
    final response = await client.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return WeatherClass.fromJson(data);
    } else {
      throw Exception('failed to load weather data');
    }
  }

  Future<void> postSearchCity(String city) async {
    const String url = "https://jsonplaceholder.typicode.com/posts";
    await client.post(
      Uri.parse(url),
      body: jsonEncode({'city': city}),
      headers: {'Content-Type': 'application/json'},
    );
  }
}
