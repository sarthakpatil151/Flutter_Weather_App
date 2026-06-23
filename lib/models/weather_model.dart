/// A data model representing weather information fetched from the OpenWeatherMap API.
/// This model is designed for null safety and handles data parsing defensively.
class Weather {
  final String cityName;
  final double temperature;
  final String condition;
  final String description;
  final int humidity;
  final double windSpeed;
  final String iconCode;

  // Constructor
  Weather({
    required this.cityName,
    required this.temperature,
    required this.condition,
    required this.description,
    required this.humidity,
    required this.windSpeed,
    required this.iconCode,
  });

  /// Factory constructor to parse raw JSON data from OpenWeatherMap into a Weather object.
  /// Handles numeric conversions carefully using `.toDouble()` to prevent type errors
  /// if the API returns an integer for fields expected to be double.
  factory Weather.fromJson(Map<String, dynamic> json) {
    // Weather condition and icon are nested inside the 'weather' list
    final weatherList = json['weather'] as List;
    final firstWeather = weatherList.isNotEmpty ? weatherList[0] : {};

    return Weather(
      // Retrieve city name
      cityName: json['name'] ?? 'Unknown',
      
      // OpenWeatherMap might return temp as int or double.
      // Casting to double via .toDouble() prevents runtime type exceptions.
      temperature: (json['main']?['temp'] as num?)?.toDouble() ?? 0.0,
      
      // Main condition (e.g. 'Clouds', 'Rain', 'Clear')
      condition: firstWeather['main'] ?? 'Clear',
      
      // Detailed description (e.g. 'broken clouds', 'light rain')
      description: firstWeather['description'] ?? '',
      
      // Humidity percentage
      humidity: json['main']?['humidity'] ?? 0,
      
      // Wind speed in m/s (metric) or mph (imperial).
      // Again, cast safely to double.
      windSpeed: (json['wind']?['speed'] as num?)?.toDouble() ?? 0.0,
      
      // Icon code used to fetch the corresponding graphic from OpenWeatherMap
      iconCode: firstWeather['icon'] ?? '01d',
    );
  }
}
