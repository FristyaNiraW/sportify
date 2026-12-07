import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../models/activity_model.dart';
import '../services/database_service.dart';
import '../services/location_service.dart';
import '../services/saw_recommendation_service.dart';
import '../services/weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  final LocationService _locationService = LocationService();
  final WeatherService _weatherService = WeatherService();
  final SawRecommendationService _sawService = SawRecommendationService();
  final DatabaseService _databaseService = DatabaseService();

  WeatherData? _weatherData;
  List<Activity> _recommendations = [];
  List<ScheduleRecommendation> _topScheduleRecommendations = [];
  List<EliminatedSlot> _eliminatedSlots = [];
  List<SavedSchedule> _savedSchedules = [];

  bool _isLoading = false;
  String? _errorMessage;
  String? _locationNotice; // Pesan ramah pengguna saat fallback Kota Malang (BB2)
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  String _activeLocationMode = 'GPS'; // 'GPS' atau nama kota
  String _sortMode = 'Cocok (Skor SAW)'; // 'Cocok (Skor SAW)', 'Kalori', 'Nama'

  WeatherData? get weatherData => _weatherData;
  List<Activity> get recommendations => _recommendations;
  List<ScheduleRecommendation> get topScheduleRecommendations =>
      _topScheduleRecommendations;
  List<EliminatedSlot> get eliminatedSlots => _eliminatedSlots;
  List<SavedSchedule> get savedSchedules => _savedSchedules;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get locationNotice => _locationNotice;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  String get activeLocationMode => _activeLocationMode;
  String get sortMode => _sortMode;

  /// Kategori filter sesuai KF5, Tabel 2, Gambar 3, dan Gambar 4
  List<String> get availableCategories => const [
        'Semua',
        'Jogging',
        'Bersepeda',
        'Senam',
      ];

  /// Skor SAW tertinggi (untuk banner Kelayakan Outdoor di WeatherCard)
  double? get bestSawScorePercent => _topScheduleRecommendations.isNotEmpty
      ? _topScheduleRecommendations.first.scorePercent
      : null;

  /// Daftar rekomendasi jadwal Top-3 yang sudah difilter kategori, pencarian, & urutan (KF5 / BB7)
  List<ScheduleRecommendation> get filteredScheduleRecommendations {
    var list = List<ScheduleRecommendation>.from(_topScheduleRecommendations);

    // Filter cabang olahraga (mis. 'Bersepeda' menyembunyikan slot PoP > 20%)
    if (_selectedCategory != 'Semua') {
      list = list.where((rec) => rec.supportsCategory(_selectedCategory)).toList();
    }

    // Filter kata kunci pencarian
    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.toLowerCase().trim();
      list = list.where((rec) {
        final act = rec.activityForCategory(_selectedCategory);
        return act.name.toLowerCase().contains(q) ||
            act.category.toLowerCase().contains(q) ||
            rec.slot.slotLabel.toLowerCase().contains(q) ||
            rec.reasonText.toLowerCase().contains(q);
      }).toList();
    }

    // Pengurutan
    if (_sortMode == 'Kalori') {
      list.sort(
        (a, b) => b
            .activityForCategory(_selectedCategory)
            .caloriesPerHour
            .compareTo(a.activityForCategory(_selectedCategory).caloriesPerHour),
      );
    } else if (_sortMode == 'Nama') {
      list.sort(
        (a, b) => a
            .activityForCategory(_selectedCategory)
            .name
            .compareTo(b.activityForCategory(_selectedCategory).name),
      );
    } else {
      list.sort((a, b) => b.sawScore.compareTo(a.sawScore));
    }

    return list;
  }

  /// Kompatibilitas daftar Activity terfilter
  List<Activity> get filteredRecommendations {
    return filteredScheduleRecommendations
        .map((rec) => rec.activityForCategory(_selectedCategory))
        .toList();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    _databaseService.saveSelectedCategory(category);
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortMode(String sort) {
    _sortMode = sort;
    notifyListeners();
  }

  void clearLocationNotice() {
    _locationNotice = null;
    notifyListeners();
  }

  /// Memuat jadwal & riwayat tersimpan dari SQLite (bisa dipanggil secara offline - KF6 / BB8)
  Future<void> loadSavedSchedules() async {
    try {
      _savedSchedules = await _databaseService.getSchedules();
      final savedCat = await _databaseService.loadSelectedCategory();
      if (availableCategories.contains(savedCat)) {
        _selectedCategory = savedCat;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading SQLite schedules: $e');
    }
  }

  /// Menyimpan slot rekomendasi jadwal ke SQLite lokal (T5 / BB8)
  Future<int?> saveScheduleRecommendation({
    required ScheduleRecommendation recommendation,
    Activity? overrideActivity,
  }) async {
    try {
      final act =
          overrideActivity ?? recommendation.activityForCategory(_selectedCategory);
      final entry = SavedSchedule(
        activityName: act.name,
        category: act.category,
        icon: act.icon,
        slotLabel: recommendation.slot.slotLabel,
        cityName: recommendation.slot.cityName,
        sawScore: recommendation.sawScore,
        temperature: recommendation.slot.temperature,
        reasonText: recommendation.reasonText,
        status: 'Aktif',
        createdAt: DateTime.now(),
      );
      final id = await _databaseService.insertSchedule(entry);
      await loadSavedSchedules();
      return id;
    } catch (e) {
      debugPrint('Error saving schedule to SQLite: $e');
      return null;
    }
  }

  /// Menyimpan hasil sesi WorkoutTimerDialog (durasi & kalori) ke SQLite lokal
  Future<void> saveCompletedWorkout({
    required Activity activity,
    required String slotLabel,
    required double sawScore,
    required int durationSeconds,
    required int caloriesBurned,
  }) async {
    try {
      final entry = SavedSchedule(
        activityName: activity.name,
        category: activity.category,
        icon: activity.icon,
        slotLabel: slotLabel,
        cityName: _weatherData?.cityName ?? 'Lowokwaru, Malang',
        sawScore: sawScore,
        temperature: _weatherData?.temperature ?? 25.0,
        reasonText: 'Sesi latihan selesai ($caloriesBurned kkal terbakar).',
        status: 'Selesai',
        durationSeconds: durationSeconds,
        caloriesBurned: caloriesBurned,
        createdAt: DateTime.now(),
      );
      await _databaseService.insertSchedule(entry);
      await loadSavedSchedules();
    } catch (e) {
      debugPrint('Error saving completed workout to SQLite: $e');
    }
  }

  Future<void> deleteSavedSchedule(int id) async {
    try {
      await _databaseService.deleteSchedule(id);
      await loadSavedSchedules();
    } catch (e) {
      debugPrint('Error deleting schedule: $e');
    }
  }

  /// Akuisisi GPS -> Cuaca + Prakiraan 3 jam -> Mesin Rule-Based SAW
  /// Dilengkapi fallback otomatis ke Kota Malang bila izin GPS ditolak (BB2).
  Future<void> fetchWeatherAndRecommendations() async {
    _isLoading = true;
    _errorMessage = null;
    _locationNotice = null;
    notifyListeners();

    await loadSavedSchedules();

    try {
      // 1. Akuisisi lokasi GPS
      final position = await _locationService.getCurrentLocation();

      // 2. Tarik cuaca saat ini & prakiraan 3 jam OpenWeatherMap
      final weather = await _weatherService.fetchWeatherByLocation(position);
      final forecastSlots = await _weatherService.fetchForecastByLocation(
        position,
        fallbackCity: weather.cityName,
      );

      _weatherData = weather;
      _activeLocationMode = 'GPS';
      _runSawEngine(weather, forecastSlots);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      final rawMsg = e.toString().replaceFirst('Exception: ', '');
      final isLocationError = rawMsg.toLowerCase().contains('gps') ||
          rawMsg.toLowerCase().contains('izin') ||
          rawMsg.toLowerCase().contains('lokasi');

      // BB2: Penolakan izin lokasi / GPS mati -> fallback aman ke Kota Malang tanpa crash
      if (isLocationError) {
        _locationNotice =
            'Izin lokasi/GPS tidak aktif. Menampilkan lokasi bawaan Kota Malang.';
        await fetchWeatherByCity('Malang', keepLocationNotice: true);
        return;
      }

      _errorMessage = rawMsg;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchWeatherByCity(
    String cityName, {
    bool keepLocationNotice = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    if (!keepLocationNotice) {
      _locationNotice = null;
    }
    notifyListeners();

    await loadSavedSchedules();

    try {
      final weather = await _weatherService.fetchWeatherByCity(cityName);
      final forecastSlots = await _weatherService.fetchForecastByCity(cityName);

      _weatherData = weather;
      _activeLocationMode = cityName;
      _runSawEngine(weather, forecastSlots);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      String message = e.toString();
      if (message.startsWith('Exception: ')) {
        message = message.substring('Exception: '.length);
      }
      _errorMessage = message;
      _isLoading = false;
      notifyListeners();
    }
  }

  void _runSawEngine(WeatherData currentWeather, List<WeatherData> forecastSlots) {
    final slotsToEvaluate =
        forecastSlots.isNotEmpty ? forecastSlots : [currentWeather];
    final result = _sawService.evaluateSlots(slotsToEvaluate);

    _topScheduleRecommendations = result.topThree;
    _eliminatedSlots = result.eliminatedSlots;
    _recommendations =
        result.topThree.map((rec) => rec.primaryActivity).toList();
  }

  // Untuk mengecek perubahan cuaca
  Future<void> checkWeatherChangeAndNotify() async {
    try {
      final position = await _locationService.getCurrentLocation();
      final newWeather = await _weatherService.fetchWeatherByLocation(position);
      if (_weatherData != null && _weatherData!.condition != newWeather.condition) {
        final forecastSlots = await _weatherService.fetchForecastByLocation(
          position,
          fallbackCity: newWeather.cityName,
        );
        _weatherData = newWeather;
        _runSawEngine(newWeather, forecastSlots);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error checking weather change: $e');
    }
  }
}
