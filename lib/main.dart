import 'package:flutter/material.dart';
import 'package:tracking_cuaca/core/theme/weather_theme.dart';
import 'package:tracking_cuaca/pages/weather_home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tracking Cuaca',
      debugShowCheckedModeBanner: false,
      theme: WeatherTheme.buildTheme(),
      home: const WeatherHomePage(),
    );
  }
}
