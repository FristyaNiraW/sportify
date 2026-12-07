class WeatherData {
  final String cityName;
  final double temperature;
  final String condition;
  final String icon;
  final int humidity;
  final double windSpeed; // m/s dari OpenWeatherMap
  final String description;

  final double feelsLike;
  final double uvIndex;
  final double precipitationProbability; // 0.0 - 100.0 (%)
  final DateTime updatedAt;
  final DateTime? slotTime; // waktu slot prakiraan (untuk forecast 3 jam)

  WeatherData({
    required this.cityName,
    required this.temperature,
    required this.condition,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
    required this.description,
    required this.feelsLike,
    this.uvIndex = 2.0,
    this.precipitationProbability = 5.0,
    DateTime? updatedAt,
    this.slotTime,
  }) : updatedAt = updatedAt ?? DateTime.now();

  /// Kecepatan angin dalam satuan km/jam (C3 pada metode SAW)
  double get windSpeedKmh => windSpeed * 3.6;

  /// Label jam slot waktu (mis. "06.00 WIB")
  String get slotLabel {
    final dt = slotTime ?? updatedAt;
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h.$m WIB';
  }

  /// Estimasi UV Index berdasarkan jam lokal dan tutupan awan ketika
  /// endpoint gratis OpenWeatherMap 2.5 tidak menyertakan field `uvi`.
  static double estimateUvIndex({
    required int localHour,
    required int cloudsPercent,
    required String condition,
  }) {
    double baseUv;
    if (localHour < 6 || localHour >= 18) {
      baseUv = 0.1;
    } else if (localHour < 8) {
      baseUv = 2.0;
    } else if (localHour < 10) {
      baseUv = 6.0;
    } else if (localHour < 14) {
      baseUv = 10.5;
    } else if (localHour < 16) {
      baseUv = 4.5;
    } else {
      baseUv = 2.0;
    }

    final condLower = condition.toLowerCase();
    double cloudFactor = 1.0 - (cloudsPercent.clamp(0, 100) / 100.0) * 0.45;
    if (condLower.contains('rain') || condLower.contains('thunderstorm')) {
      cloudFactor *= 0.4;
    }
    return double.parse((baseUv * cloudFactor).clamp(0.1, 12.0).toStringAsFixed(1));
  }

  /// Parsing endpoint Current Weather (`/data/2.5/weather`)
  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final weatherList = json['weather'] as List<dynamic>?;
    final weatherItem = (weatherList != null && weatherList.isNotEmpty)
        ? weatherList[0] as Map<String, dynamic>
        : <String, dynamic>{};

    final mainData = json['main'] as Map<String, dynamic>? ?? {};
    final windData = json['wind'] as Map<String, dynamic>? ?? {};
    final cloudsData = json['clouds'] as Map<String, dynamic>? ?? {};

    final tempValue = mainData['temp'];
    final double tempCelsius = tempValue != null
        ? (tempValue as num).toDouble() - 273.15
        : 0.0;

    final feelsLikeValue = mainData['feels_like'];
    final double feelsLikeCelsius = feelsLikeValue != null
        ? (feelsLikeValue as num).toDouble() - 273.15
        : tempCelsius;

    final rawName = json['name'] as String?;
    final cityName = (rawName != null && rawName.trim().isNotEmpty)
        ? rawName.trim()
        : 'Lowokwaru, Malang';

    final condition = weatherItem['main']?.toString() ?? 'Clear';
    final cloudsPercent = (cloudsData['all'] as num?)?.toInt() ?? 20;
    final now = DateTime.now();

    final double? apiUvi = (json['uvi'] as num?)?.toDouble();
    final uv = apiUvi ??
        estimateUvIndex(
          localHour: now.hour,
          cloudsPercent: cloudsPercent,
          condition: condition,
        );

    double pop = ((json['pop'] as num?)?.toDouble() ?? -1.0) * 100.0;
    if (pop < 0) {
      final condLower = condition.toLowerCase();
      if (condLower.contains('thunderstorm')) {
        pop = 85.0;
      } else if (condLower.contains('rain')) {
        pop = 70.0;
      } else if (condLower.contains('drizzle')) {
        pop = 45.0;
      } else if (condLower.contains('clouds')) {
        pop = (cloudsPercent * 0.25).clamp(5.0, 35.0);
      } else {
        pop = 5.0;
      }
    }

    return WeatherData(
      cityName: cityName,
      temperature: tempCelsius,
      condition: condition,
      icon: weatherItem['icon']?.toString() ?? '01d',
      humidity: (mainData['humidity'] as num?)?.toInt() ?? 0,
      windSpeed: (windData['speed'] as num?)?.toDouble() ?? 0.0,
      description: weatherItem['description']?.toString() ?? '',
      feelsLike: feelsLikeCelsius,
      uvIndex: uv,
      precipitationProbability: double.parse(pop.clamp(0.0, 100.0).toStringAsFixed(1)),
      updatedAt: now,
      slotTime: now,
    );
  }

  /// Parsing satu elemen list dari endpoint 5-Day / 3-Hour Forecast (`/data/2.5/forecast`)
  factory WeatherData.fromForecastItemJson(
    Map<String, dynamic> item, {
    required String cityName,
  }) {
    final weatherList = item['weather'] as List<dynamic>?;
    final weatherItem = (weatherList != null && weatherList.isNotEmpty)
        ? weatherList[0] as Map<String, dynamic>
        : <String, dynamic>{};

    final mainData = item['main'] as Map<String, dynamic>? ?? {};
    final windData = item['wind'] as Map<String, dynamic>? ?? {};
    final cloudsData = item['clouds'] as Map<String, dynamic>? ?? {};

    final tempValue = mainData['temp'];
    final double tempCelsius = tempValue != null
        ? (tempValue as num).toDouble() - 273.15
        : 0.0;

    final feelsLikeValue = mainData['feels_like'];
    final double feelsLikeCelsius = feelsLikeValue != null
        ? (feelsLikeValue as num).toDouble() - 273.15
        : tempCelsius;

    final dtSeconds = (item['dt'] as num?)?.toInt();
    final DateTime slotDt = dtSeconds != null
        ? DateTime.fromMillisecondsSinceEpoch(dtSeconds * 1000).toLocal()
        : DateTime.now();

    final condition = weatherItem['main']?.toString() ?? 'Clear';
    final cloudsPercent = (cloudsData['all'] as num?)?.toInt() ?? 20;
    final double pop = (((item['pop'] as num?)?.toDouble() ?? 0.0) * 100.0)
        .clamp(0.0, 100.0);

    final double? apiUvi = (item['uvi'] as num?)?.toDouble();
    final uv = apiUvi ??
        estimateUvIndex(
          localHour: slotDt.hour,
          cloudsPercent: cloudsPercent,
          condition: condition,
        );

    return WeatherData(
      cityName: cityName,
      temperature: tempCelsius,
      condition: condition,
      icon: weatherItem['icon']?.toString() ?? '01d',
      humidity: (mainData['humidity'] as num?)?.toInt() ?? 0,
      windSpeed: (windData['speed'] as num?)?.toDouble() ?? 0.0,
      description: weatherItem['description']?.toString() ?? '',
      feelsLike: feelsLikeCelsius,
      uvIndex: uv,
      precipitationProbability: double.parse(pop.toStringAsFixed(1)),
      updatedAt: DateTime.now(),
      slotTime: slotDt,
    );
  }

  /// Status kelayakan cuaca outdoor ('Sangat Ideal', 'Cukup Baik', 'Kurang Mendukung')
  String get outdoorStatus {
    final cond = condition.toLowerCase();
    if (cond.contains('rain') ||
        cond.contains('thunderstorm') ||
        cond.contains('snow') ||
        precipitationProbability > 60) {
      return 'Kurang Mendukung';
    }
    if (temperature > 35 || temperature < 15 || windSpeedKmh > 30 || uvIndex >= 11) {
      return 'Tidak Layak (Ekstrem)';
    }
    if (temperature >= 22 &&
        temperature <= 27 &&
        humidity >= 45 &&
        humidity <= 70 &&
        windSpeedKmh <= 15 &&
        precipitationProbability <= 20) {
      return 'Sangat Ideal';
    }
    return 'Cukup Baik';
  }

  /// Saran kebugaran berdasarkan parameter cuaca
  String get outdoorAdvice {
    final cond = condition.toLowerCase();
    if (cond.contains('rain') ||
        cond.contains('thunderstorm') ||
        precipitationProbability > 60) {
      return 'Peluang hujan tinggi. Disarankan olahraga indoor atau pilih slot jadwal aman.';
    }
    if (temperature > 35 || uvIndex >= 11) {
      return 'Suhu/UV ekstrem! Hindari olahraga outdoor pada jam ini untuk mencegah heat stroke.';
    }
    if (windSpeedKmh > 30) {
      return 'Angin kencang (>30 km/jam). Tunda aktivitas outdoor demi keselamatan.';
    }
    if (humidity > 85) {
      return 'Kelembapan cukup tinggi, keringat lebih lambat menguap. Istirahat berkala.';
    }
    return 'Cuaca sangat mendukung untuk berolahraga!';
  }
}
