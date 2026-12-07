class AppConstants {
  // Dapatkan API Key gratis di https://openweathermap.org/api
  // Jalankan dengan: flutter run --dart-define=OPENWEATHER_API_KEY=your_key
  static const String openWeatherApiKey = String.fromEnvironment(
    'OPENWEATHER_API_KEY',
    defaultValue: 'YOUR_OPENWEATHER_API_KEY',
  );
}