import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:tracking_cuaca/core/theme/weather_theme.dart';
import 'package:tracking_cuaca/pages/weather_home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // Tetap bisa berjalan bila OPENWEATHER_API_KEY diberikan lewat --dart-define.
  }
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
