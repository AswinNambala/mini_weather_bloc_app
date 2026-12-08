import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:weather_bloc_app/model/weather_class.dart';
import 'package:weather_bloc_app/model/weather_repository.dart';

enum WeatherStatus { initial, loading, loaded, error }

class WeatherController extends ChangeNotifier {
  final WeatherRepository repository;

  WeatherController(this.repository);

  WeatherStatus _status = WeatherStatus.initial;
  double _progress = 0;
  WeatherClass? _weather;
  String? _errorMessage;
  String _errorCity = '';

  WeatherStatus get status => _status;
  double get progress => _progress;
  WeatherClass? get weather => _weather;
  String? get errorMessage => _errorMessage;
  String get errorCity => _errorCity;

  Future<void> fetchWeather(String city) async {
    _status = WeatherStatus.loading;
    _progress = 0.2;
    notifyListeners();
    log('error form controller .2 $city');

    await Future.delayed(const Duration(milliseconds: 300));
    _progress = 0.5;
    notifyListeners();
    log('error form controller .5 $city');

    try {
      final fetchedWeather = await repository.fetchWeatherData(city);
      _progress = 0.9;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 200));
      log('error form controller .9 $city');
      await repository.sendCity(city);
      _weather = fetchedWeather;
      _status = WeatherStatus.loaded;
      notifyListeners();
      log('from controller class ${fetchedWeather.toString()}');
    } catch (e) {
      _errorMessage = e.toString();
      _errorCity = city;
      _status = WeatherStatus.error;
      notifyListeners();
    }
  }

  void clearWeather() {
    _status = WeatherStatus.initial;
    _progress = 0;
    _weather = null;
    _errorMessage = null;
    _errorCity = '';
    notifyListeners();
  }
}

class WeatherControllerProvider extends InheritedNotifier<WeatherController> {
  const WeatherControllerProvider({
    super.key,
    required WeatherController controller,
    required super.child,
  }) : super(notifier: controller);

  static WeatherController of(BuildContext context, {bool listen = true}) {
    final provider = listen
        ? context
            .dependOnInheritedWidgetOfExactType<WeatherControllerProvider>()
        : context.getInheritedWidgetOfExactType<WeatherControllerProvider>();
    assert(provider != null, 'No WeatherControllerProvider found in context');
    return provider!.notifier!;
  }
}
