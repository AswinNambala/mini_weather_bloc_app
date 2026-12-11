import 'dart:collection';
import 'dart:developer';
import 'package:material_ui/material_ui.dart';
import 'package:weather_bloc_app/model/weather_class.dart';
import 'package:weather_bloc_app/model/weather_exception.dart';
import 'package:weather_bloc_app/model/weather_repository.dart';

enum WeatherStatus { initial, loading, loaded, error }

class WeatherController extends ChangeNotifier {
  final WeatherRepository repository;

  WeatherController(this.repository);

  WeatherStatus _status = WeatherStatus.initial;
  double _progress = 0;
  WeatherClass? _weather;
  WeatherErrorType? _errorType;
  String? _errorTitle;
  String? _errorMessage;
  String _errorCity = '';
  ThemeMode _themeMode = ThemeMode.light;
  final List<String> _recentSearches = ['London', 'Kochi', 'Tokyo'];

  WeatherStatus get status => _status;
  double get progress => _progress;
  WeatherClass? get weather => _weather;
  WeatherErrorType? get errorType => _errorType;
  String? get errorTitle => _errorTitle;
  String? get errorMessage => _errorMessage;
  String get errorCity => _errorCity;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  UnmodifiableListView<String> get recentSearches =>
      UnmodifiableListView(_recentSearches);

  void toggleTheme() {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void _recordRecentSearch(String city) {
    final trimmed = city.trim();
    if (trimmed.isEmpty) return;
    _recentSearches.removeWhere(
      (item) => item.toLowerCase() == trimmed.toLowerCase(),
    );
    _recentSearches.insert(0, trimmed);
    if (_recentSearches.length > 5) {
      _recentSearches.removeLast();
    }
  }

  Future<void> fetchWeather(String city) async {
    final trimmedCity = city.trim();
    _status = WeatherStatus.loading;
    _progress = 0.2;
    _errorType = null;
    _errorTitle = null;
    _errorMessage = null;
    _errorCity = '';
    notifyListeners();
    log('fetching weather (20%) for $trimmedCity');

    await Future.delayed(const Duration(milliseconds: 300));
    _progress = 0.5;
    notifyListeners();
    log('fetching weather (50%) for $trimmedCity');

    try {
      final fetchedWeather = await repository.fetchWeatherData(trimmedCity);
      _progress = 0.9;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 200));
      log('fetching weather (90%) for $trimmedCity');
      try {
        await repository.sendCity(trimmedCity);
      } catch (e) {
        log('postSearchCity failed (non-fatal): $e');
      }
      _recordRecentSearch(fetchedWeather.city);
      _weather = fetchedWeather;
      _status = WeatherStatus.loaded;
      notifyListeners();
      log('from controller class ${fetchedWeather.toString()}');
    } catch (e) {
      final weatherError = WeatherException.fromError(e, city: trimmedCity);
      _errorType = weatherError.type;
      _errorTitle = weatherError.title;
      _errorMessage = weatherError.message;
      _errorCity = trimmedCity;
      _status = WeatherStatus.error;
      notifyListeners();
    }
  }

  void clearWeather() {
    _status = WeatherStatus.initial;
    _progress = 0;
    _weather = null;
    _errorType = null;
    _errorTitle = null;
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
