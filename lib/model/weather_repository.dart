import 'package:weather_bloc_app/model/api_service.dart';
import 'package:weather_bloc_app/model/weather_class.dart';

class WeatherRepository {
  final ApiServices apiServices;

  WeatherRepository(this.apiServices);

  Future<WeatherClass> fetchWeatherData(String city) {
    return apiServices.getWeatherData(city);
  }

  Future<void> sendCity(String city) {
    return apiServices.postSearchCity(city);
  }
}
