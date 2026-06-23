import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

/// A service class that communicates with the OpenWeatherMap API
/// to retrieve current weather conditions for a specified city.
class WeatherService {
  // Base URL for the OpenWeatherMap Current Weather Data API
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5/weather';
  
  // The API key provided by the user
  final String apiKey = '48cffee17a8c6c0d0b3c08f6a7d0fd56';

  /// Fetches weather data for [cityName].
  ///
  /// Throws an [Exception] if the network call fails or the city is not found.
  Future<Weather> fetchWeather(String cityName) async {
    // Construct the request URL with metric units (Celsius, m/s)
    final uri = Uri.parse('$_baseUrl?q=${Uri.encodeComponent(cityName)}&appid=$apiKey&units=metric');

    try {
      // Perform the HTTP GET request
      final response = await http.get(uri);

      // Check HTTP status code
      if (response.statusCode == 200) {
        // Decode the JSON string into a Dart Map
        final Map<String, dynamic> data = jsonDecode(response.body);
        // Use our Weather model factory to parse it
        return Weather.fromJson(data);
      } else if (response.statusCode == 404) {
        // OpenWeatherMap returns a 404 status if the city name is not recognized
        throw Exception('City not found. Please check spelling.');
      } else {
        // Handle other API failures (e.g. invalid API key, server issues)
        throw Exception('Failed to load weather data. Error code: ${response.statusCode}');
      }
    } on http.ClientException {
      // Handle network connection failures
      throw Exception('Network error. Please check your internet connection.');
    } catch (e) {
      // Re-throw any other errors (such as parsed exceptions) to be caught by the UI
      rethrow;
    }
  }
}
