import 'package:flutter/material.dart';
import 'package:weather_bloc_app/controller/weather_controller.dart';
import 'package:weather_bloc_app/model/api_service.dart';
import 'package:weather_bloc_app/model/weather_repository.dart';
import 'package:weather_bloc_app/view/home_screen.dart';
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
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}
