import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

/// The primary UI screen for the Weather App.
/// It displays the weather information for a searched city and manages UI states.
class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  // Service instance to fetch data
  final WeatherService _weatherService = WeatherService();
  
  // Controller to retrieve text from the search input field
  final TextEditingController _searchController = TextEditingController();

  // State variables
  Weather? _weather;
  bool _isLoading = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    // Fetch default city weather on app startup so the user doesn't see an empty screen
    _fetchWeather('London');
  }

  /// Fetches weather data for the given city and updates the state.
  Future<void> _fetchWeather(String cityName) async {
    // If input is empty, do nothing
    if (cityName.trim().isEmpty) return;

    // Start loading, clear previous errors
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final weather = await _weatherService.fetchWeather(cityName);
      // Success: update weather data and stop loading
      setState(() {
        _weather = weather;
        _isLoading = false;
      });
    } catch (error) {
      // Failure: set error message and stop loading
      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
        _weather = null; // Clear old weather info on error
      });
    }
  }

  /// Capitalizes the first letter of each word in a string.
  /// Used to format the weather description (e.g. "scattered clouds" -> "Scattered Clouds").
  String _capitalize(String text) {
    if (text.isEmpty) return '';
    return text.split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');
  }

  @override
  void dispose() {
    // Always dispose controllers to release memory when widget is destroyed
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Elegant gradient background covering the full screen
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF1E3C72), // Rich dark blue
              Color(0xFF2A5298), // Indigo blue
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 10),
                // App Title
                const Text(
                  'WEATHER',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 20),

                // Search Bar Section
                _buildSearchBar(),
                const SizedBox(height: 30),

                // Dynamic UI states based on loading/error/data variables
                if (_isLoading)
                  _buildLoadingView()
                else if (_errorMessage.isNotEmpty)
                  _buildErrorView()
                else if (_weather != null)
                  _buildWeatherView()
                else
                  _buildEmptyView(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Widget building the premium styled Search Bar
  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
      ),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        decoration: InputDecoration(
          hintText: 'Search city...',
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
          prefixIcon: const Icon(Icons.search, color: Colors.white70),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          suffixIcon: IconButton(
            icon: const Icon(Icons.clear, color: Colors.white54),
            onPressed: () {
              _searchController.clear();
            },
          ),
        ),
        onSubmitted: (value) {
          _fetchWeather(value);
        },
      ),
    );
  }

  /// Loading Indicator View
  Widget _buildLoadingView() {
    return const Padding(
      padding: EdgeInsets.only(top: 80.0),
      child: Column(
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
          SizedBox(height: 20),
          Text(
            'Fetching latest weather...',
            style: TextStyle(color: Colors.white60, fontSize: 16),
          ),
        ],
      ),
    );
  }

  /// Error Message View
  Widget _buildErrorView() {
    return Padding(
      padding: const EdgeInsets.only(top: 60.0),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.redAccent.withOpacity(0.15),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.redAccent,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _fetchWeather(_searchController.text.isNotEmpty ? _searchController.text : 'London'),
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.2),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Default View when no data is loaded yet (fallback)
  Widget _buildEmptyView() {
    return const Padding(
      padding: EdgeInsets.only(top: 100.0),
      child: Text(
        'Please enter a city name to search.',
        style: TextStyle(color: Colors.white60, fontSize: 16),
      ),
    );
  }

  /// Weather Details View showing City, Temp, Condition, and Details Grid
  Widget _buildWeatherView() {
    final weather = _weather!;
    return Column(
      children: [
        // Main City Info & Temperature Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withOpacity(0.15)),
          ),
          child: Column(
            children: [
              // City Name & Current Date Marker
              Text(
                weather.cityName.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Today',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 20),

              // Weather Icon fetched from OpenWeatherMap CDN
              Image.network(
                'https://openweathermap.org/img/wn/${weather.iconCode}@4x.png',
                height: 120,
                width: 120,
                fit: BoxFit.cover,
                // Loading builder for internet images
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const SizedBox(
                    height: 120,
                    width: 120,
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white54),
                    ),
                  );
                },
                // Fallback icon if network image fails
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.cloud_queue, size: 80, color: Colors.white70);
                },
              ),
              const SizedBox(height: 10),

              // Temperature
              Text(
                '${weather.temperature.round()}°C',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 68,
                  fontWeight: FontWeight.w200,
                ),
              ),
              
              // Condition label
              Text(
                weather.condition.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 4),

              // Detailed Description text
              Text(
                _capitalize(weather.description),
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Extra details grid (Humidity and Wind Speed)
        Row(
          children: [
            // Humidity Card
            Expanded(
              child: _buildInfoCard(
                icon: Icons.water_drop_outlined,
                iconColor: Colors.blueAccent.shade100,
                label: 'Humidity',
                value: '${weather.humidity}%',
              ),
            ),
            const SizedBox(width: 16),
            // Wind Speed Card
            Expanded(
              child: _buildInfoCard(
                icon: Icons.air,
                iconColor: Colors.tealAccent.shade100,
                label: 'Wind Speed',
                value: '${weather.windSpeed.toStringAsFixed(1)} m/s',
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Reusable Card component for displaying grid values (Humidity, Wind)
  Widget _buildInfoCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
