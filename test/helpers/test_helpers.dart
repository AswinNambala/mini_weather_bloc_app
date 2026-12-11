import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weather_bloc_app/constant/app_theme.dart';
import 'package:weather_bloc_app/controller/weather_controller.dart';
import 'package:weather_bloc_app/model/api_service.dart';
import 'package:weather_bloc_app/model/weather_class.dart';
import 'package:weather_bloc_app/model/weather_repository.dart';

class FakeWeatherRepository extends WeatherRepository {
  WeatherClass? weatherToReturn;
  Object? errorToThrow;
  final List<String> fetchedCities = [];
  final List<String> sentCities = [];

  FakeWeatherRepository({
    this.weatherToReturn,
    this.errorToThrow,
  }) : super(ApiServices());

  @override
  Future<WeatherClass> fetchWeatherData(String city) async {
    fetchedCities.add(city);
    if (errorToThrow != null) throw errorToThrow!;
    return weatherToReturn ?? createSampleWeather(city: city);
  }

  @override
  Future<void> sendCity(String city) async {
    sentCities.add(city);
  }
}

WeatherClass createSampleWeather({
  String city = 'Kochi',
  double temperature = 28.4,
  int humidity = 64,
  int dateTime = 1702033200, // Daytime timestamp
  double windSpeed = 14.2,
  String description = 'clear sky',
  int pressure = 1014,
}) {
  return WeatherClass(
    city: city,
    temperature: temperature,
    humidity: humidity,
    dateTime: dateTime,
    windSpeed: windSpeed,
    description: description,
    pressure: pressure,
  );
}

Widget buildTestApp({
  required WeatherController controller,
  required Widget home,
}) {
  GoogleFonts.config.allowRuntimeFetching = false;
  return WeatherControllerProvider(
    controller: controller,
    child: ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: controller.themeMode,
          home: home,
        );
      },
    ),
  );
}
