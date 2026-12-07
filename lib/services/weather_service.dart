import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import '../models/weather_model.dart';
import '../utils/constants.dart';

class WeatherService {
  static const String _currentUrl =
      'https://api.openweathermap.org/data/2.5/weather';
  static const String _forecastUrl =
      'https://api.openweathermap.org/data/2.5/forecast';

  /// Mengambil cuaca saat ini berdasarkan koordinat GPS
  Future<WeatherData> fetchWeatherByLocation(Position position) async {
    final url = Uri.parse(
      '$_currentUrl?lat=${position.latitude}'
      '&lon=${position.longitude}'
      '&appid=${AppConstants.openWeatherApiKey}'
      '&lang=id',
    );
    return _getCurrentWeather(url);
  }

  /// Mengambil cuaca saat ini berdasarkan nama kota
  Future<WeatherData> fetchWeatherByCity(String cityName) async {
    final url = Uri.parse(
      '$_currentUrl?q=${Uri.encodeComponent(cityName)}'
      '&appid=${AppConstants.openWeatherApiKey}'
      '&lang=id',
    );
    return _getCurrentWeather(url, cityLabel: cityName);
  }

  /// Mengambil prakiraan cuaca per 3 jam (jendela aktif 06.00–18.00) berdasarkan GPS
  Future<List<WeatherData>> fetchForecastByLocation(
    Position position, {
    String fallbackCity = 'Lokasi Anda',
  }) async {
    final url = Uri.parse(
      '$_forecastUrl?lat=${position.latitude}'
      '&lon=${position.longitude}'
      '&appid=${AppConstants.openWeatherApiKey}'
      '&lang=id',
    );
    return _getForecast(url, fallbackCity: fallbackCity);
  }

  /// Mengambil prakiraan cuaca per 3 jam (jendela aktif 06.00–18.00) berdasarkan nama kota
  Future<List<WeatherData>> fetchForecastByCity(String cityName) async {
    final url = Uri.parse(
      '$_forecastUrl?q=${Uri.encodeComponent(cityName)}'
      '&appid=${AppConstants.openWeatherApiKey}'
      '&lang=id',
    );
    return _getForecast(url, fallbackCity: cityName);
  }

  Future<WeatherData> _getCurrentWeather(Uri url, {String? cityLabel}) async {
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        return WeatherData.fromJson(jsonData);
      } else if (response.statusCode == 404) {
        throw Exception(
          'Kota "${cityLabel ?? ''}" tidak ditemukan. Periksa ejaan nama kota.',
        );
      } else if (response.statusCode == 401) {
        throw Exception(
          'API Key OpenWeather tidak valid. Periksa konfigurasi API Key.',
        );
      } else if (response.statusCode == 429) {
        throw Exception(
          'Batas kuota harian API tercapai. Silakan coba lagi nanti.',
        );
      } else {
        throw Exception(
          'Gagal mengambil data cuaca dari server (Kode ${response.statusCode}).',
        );
      }
    } on SocketException {
      throw Exception(
        'Tidak ada koneksi internet. Periksa koneksi data atau Wi-Fi Anda.',
      );
    } on http.ClientException {
      throw Exception(
        'Gagal menghubungi server cuaca. Pastikan perangkat terhubung ke internet.',
      );
    }
  }

  Future<List<WeatherData>> _getForecast(
    Uri url, {
    required String fallbackCity,
  }) async {
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        return const [];
      }

      final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
      final cityObj = jsonData['city'] as Map<String, dynamic>?;
      final cityName = (cityObj?['name'] as String?)?.trim().isNotEmpty == true
          ? (cityObj!['name'] as String).trim()
          : fallbackCity;

      final list = jsonData['list'] as List<dynamic>? ?? [];
      final slots = <WeatherData>[];

      for (final raw in list) {
        final item = raw as Map<String, dynamic>;
        final slot = WeatherData.fromForecastItemJson(item, cityName: cityName);
        final hour = (slot.slotTime ?? DateTime.now()).hour;
        // Ambil slot pada jendela aktif olahraga outdoor 06.00–18.00 waktu setempat
        if (hour >= 6 && hour <= 18) {
          slots.add(slot);
        }
        // Cukup ambil 5 slot jendela terdekat (mis. 06.00, 09.00, 12.00, 15.00, 18.00)
        if (slots.length >= 5) break;
      }

      return slots;
    } catch (_) {
      return const [];
    }
  }
}
