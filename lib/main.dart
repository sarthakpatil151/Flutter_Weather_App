import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/weather_screen.dart';

/// The entry point of the Dart and Flutter application execution.
void main() {
  // Ensure that widget binding is initialized before configuring system preferences
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set system UI navigation bar and status bar colors to be transparent/matching
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  // Run the application root widget
  runApp(const WeatherApp());
}

/// The root widget of the Flutter Weather Application.
/// Configures MaterialApp properties including titles, themes, and home routes.
class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Weather App',
      
      // Hide the default "Debug" banner shown by Flutter in debug builds
      debugShowCheckedModeBanner: false,

      // Configure a consistent dark theme matching our UI design
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.indigo,
        
        // Define the default typography theme
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontFamily: 'Roboto', color: Colors.white),
          bodyMedium: TextStyle(fontFamily: 'Roboto', color: Colors.white70),
        ),
        
        // Optimize visuals for different platform densities
        useMaterial3: true,
      ),

      // Set the WeatherScreen as the initial landing screen
      home: const WeatherScreen(),
    );
  }
}
