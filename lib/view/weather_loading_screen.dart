import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:weather_bloc_app/constant/utils.dart';
import 'package:weather_bloc_app/controller/weather_controller.dart';
import 'package:weather_bloc_app/view/weather_detail.dart';
import 'package:weather_bloc_app/view/weather_error.dart';

class WheatherLoading extends StatefulWidget {
  const WheatherLoading({super.key});

  @override
  State<WheatherLoading> createState() => _WheatherLoadingState();
}

class _WheatherLoadingState extends State<WheatherLoading> {
  WeatherController? _controller;
  bool _hasNavigated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = WeatherControllerProvider.of(context, listen: false);
    if (_controller != controller) {
      _controller?.removeListener(_onControllerChanged);
      _controller = controller;
      _controller!.addListener(_onControllerChanged);
    }
  }

  void _onControllerChanged() {
    if (!mounted || _hasNavigated || _controller == null) return;

    if (_controller!.status == WeatherStatus.loaded &&
        _controller!.weather != null) {
      _hasNavigated = true;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => WeatherDetails(
            weatherObject: _controller!.weather!,
          ),
        ),
      );
    } else if (_controller!.status == WeatherStatus.error) {
      _hasNavigated = true;
      log('loading page [${_controller!.errorMessage}]');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => WeatherErrorScreen(
            city: _controller!.errorCity,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_onControllerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = WeatherControllerProvider.of(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Weather App',
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.w500),
        ),
      ),
      backgroundColor: backGroundColor,
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          double progress = 0;
          if (controller.status == WeatherStatus.loading) {
            progress = controller.progress;
          }
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 60,
                      height: 60,
                      child: CircularProgressIndicator(),
                    ),
                    Icon(
                      Icons.cloud,
                      size: 30,
                      color: Colors.blue,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Fetching Weather Data...',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                ),
                const SizedBox(height: 10),
                Text("${(progress * 100).toInt()} %"),
              ],
            ),
          );
        },
      ),
    );
  }
}
