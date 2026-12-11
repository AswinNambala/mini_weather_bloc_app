import 'package:material_ui/material_ui.dart';
import 'package:weather_bloc_app/constant/app_theme.dart';
import 'package:weather_bloc_app/controller/weather_controller.dart';
import 'package:weather_bloc_app/model/api_service.dart';
import 'package:weather_bloc_app/model/weather_repository.dart';
import 'package:weather_bloc_app/view/splash_screen.dart';

void main() {
  final repository = WeatherRepository(ApiServices());
  final controller = WeatherController(repository);
  runApp(WeatherControllerProvider(
    controller: controller,
    child: MyApp(controller),
  ));
}

class MyApp extends StatelessWidget {
  final WeatherController? controller;
  const MyApp(this.controller, {super.key});

  @override
  Widget build(BuildContext context) {
    final activeController = controller;
    if (activeController == null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: const SplashScreen(),
      );
    }

    return ListenableBuilder(
      listenable: activeController,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: activeController.themeMode,
          home: const SplashScreen(),
        );
      },
    );
  }
}
