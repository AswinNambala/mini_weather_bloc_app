import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;

enum WeatherErrorType {
  noInternet,
  timeout,
  cityNotFound,
  unauthorized,
  rateLimited,
  serverError,
  invalidData,
  unknown,
}

class WeatherException implements Exception {
  final WeatherErrorType type;
  final String title;
  final String message;

  const WeatherException({
    required this.type,
    required this.title,
    required this.message,
  });

  factory WeatherException.noInternet() => const WeatherException(
        type: WeatherErrorType.noInternet,
        title: 'No Internet Connection',
        message:
            'Your internet is turned off or unavailable. Please turn on Wi-Fi or mobile data and try again.',
      );

  factory WeatherException.timeout() => const WeatherException(
        type: WeatherErrorType.timeout,
        title: 'Connection Timed Out',
        message:
            'The weather service took too long to respond. Please check your connection and try again.',
      );

  factory WeatherException.cityNotFound([String city = '']) {
    final trimmed = city.trim();
    final msg = trimmed.isNotEmpty
        ? 'We couldn\'t find weather data for "$trimmed". Please check the spelling and try again.'
        : "We couldn't find that city. Please check the spelling and try again.";
    return WeatherException(
      type: WeatherErrorType.cityNotFound,
      title: 'City Not Found',
      message: msg,
    );
  }

  factory WeatherException.unauthorized() => const WeatherException(
        type: WeatherErrorType.unauthorized,
        title: 'Service Unavailable',
        message:
            'Unable to authenticate with the weather service right now. Please try again later.',
      );

  factory WeatherException.rateLimited() => const WeatherException(
        type: WeatherErrorType.rateLimited,
        title: 'Too Many Requests',
        message:
            'Too many weather requests were made. Please wait a moment and try again.',
      );

  factory WeatherException.serverError() => const WeatherException(
        type: WeatherErrorType.serverError,
        title: 'Weather Service Down',
        message:
            'The weather server is having trouble right now. Please try again in a few moments.',
      );

  factory WeatherException.invalidData() => const WeatherException(
        type: WeatherErrorType.invalidData,
        title: 'Unexpected Response',
        message:
            'We received unreadable data from the weather service. Please try again.',
      );

  factory WeatherException.unknown() => const WeatherException(
        type: WeatherErrorType.unknown,
        title: 'Something Went Wrong',
        message: 'Unable to load weather data right now. Please try again.',
      );

  factory WeatherException.fromHttpStatus(int statusCode, {String city = ''}) {
    if (statusCode == 400 || statusCode == 404) {
      return WeatherException.cityNotFound(city);
    }
    if (statusCode == 401 || statusCode == 403) {
      return WeatherException.unauthorized();
    }
    if (statusCode == 429) {
      return WeatherException.rateLimited();
    }
    if (statusCode >= 500) {
      return WeatherException.serverError();
    }
    return WeatherException.unknown();
  }

  factory WeatherException.fromError(Object error, {String city = ''}) {
    if (error is WeatherException) return error;
    if (error is SocketException || error is HandshakeException) {
      return WeatherException.noInternet();
    }
    if (error is TimeoutException) {
      return WeatherException.timeout();
    }
    if (error is http.ClientException) {
      final lower = error.message.toLowerCase();
      if (lower.contains('socket') ||
          lower.contains('failed host lookup') ||
          lower.contains('network is unreachable') ||
          lower.contains('connection refused') ||
          lower.contains('connection failed') ||
          lower.contains('xmlhttprequest') ||
          lower.contains('failed to fetch')) {
        return WeatherException.noInternet();
      }
      return WeatherException.unknown();
    }
    if (error is FormatException || error is TypeError) {
      return WeatherException.invalidData();
    }
    return WeatherException.unknown();
  }

  @override
  String toString() => message;
}
