import 'dart:math';
import '../models/activity_model.dart';
import '../models/weather_model.dart';

/// Hasil evaluasi satu slot yang dieliminasi pada Tahap 1 (Rule-Based Safety Threshold)
class EliminatedSlot {
  final WeatherData slot;
  final String reason;

  const EliminatedSlot({
    required this.slot,
    required this.reason,
  });
}

/// Hasil pemeringkatan SAW + pemetaan olahraga + penjelasan untuk satu slot layak
class ScheduleRecommendation {
  final WeatherData slot;
  final int rank;
  final double sawScore; // Vi (0.0 - 1.0)
  final int c1TempScore; // 2..5
  final int c2HumidityScore; // 2..5
  final double r1;
  final double r2;
  final double r3;
  final double r4;
  final double r5;
  final List<Activity> suitableActivities;
  final Activity primaryActivity;
  final String reasonText;

  const ScheduleRecommendation({
    required this.slot,
    required this.rank,
    required this.sawScore,
    required this.c1TempScore,
    required this.c2HumidityScore,
    required this.r1,
    required this.r2,
    required this.r3,
    required this.r4,
    required this.r5,
    required this.suitableActivities,
    required this.primaryActivity,
    required this.reasonText,
  });

  double get scorePercent => sawScore * 100.0;

  bool supportsCategory(String category) {
    if (category == 'Semua') return true;
    return suitableActivities.any((a) => a.category == category);
  }

  /// Mengambil aktivitas utama yang sesuai filter kategori (jika difilter)
  Activity activityForCategory(String category) {
    if (category != 'Semua') {
      final matched = suitableActivities.where((a) => a.category == category);
      if (matched.isNotEmpty) return matched.first;
    }
    return primaryActivity;
  }
}

/// Paket hasil akhir mesin rekomendasi dua tahap (Rule-Based + SAW)
class SawEvaluationResult {
  final List<ScheduleRecommendation> allEligible;
  final List<ScheduleRecommendation> topThree;
  final List<EliminatedSlot> eliminatedSlots;

  const SawEvaluationResult({
    required this.allEligible,
    required this.topThree,
    required this.eliminatedSlots,
  });
}

/// Mesin Rekomendasi Sportify (Metodologi: Tahap 1 Safety Threshold,
/// Tahap 2 MCDM SAW 5 kriteria C1-C5, Tahap 3 Pemetaan Olahraga & Explainability).
class SawRecommendationService {
  // Bobot kriteria sesuai Tabel 3 (Σ wj = 1,00)
  static const double w1Temperature = 0.25;
  static const double w2Humidity = 0.15;
  static const double w3Wind = 0.15;
  static const double w4Uv = 0.15;
  static const double w5Pop = 0.30;

  /// Tahap 1: Memeriksa apakah slot melanggar ambang keselamatan fisik (Tabel 3).
  /// Mengembalikan null jika LOLOS, atau alasan eliminasi jika TIDAK LAYAK.
  static String? checkSafetyThreshold(WeatherData slot) {
    final reasons = <String>[];
    final condLower = slot.condition.toLowerCase();
    final descLower = slot.description.toLowerCase();

    // (a) Suhu ekstrem: T < 15°C atau T > 35°C
    if (slot.temperature < 15.0) {
      reasons.add('T < 15°C (${slot.temperature.toStringAsFixed(1)}°C)');
    } else if (slot.temperature > 35.0) {
      reasons.add('T > 35°C (${slot.temperature.toStringAsFixed(1)}°C)');
    }

    // Kelembapan ekstrem saat panas: RH > 95% saat T > 32°C
    if (slot.humidity > 95 && slot.temperature > 32.0) {
      reasons.add('RH > 95% saat T > 32°C');
    }

    // (b) Peluang hujan > 60% atau hujan sedang-lebat / badai petir
    final isExtremeRain = condLower.contains('thunderstorm') ||
        descLower.contains('hujan deras') ||
        descLower.contains('hujan lebat') ||
        descLower.contains('heavy rain') ||
        descLower.contains('badai');
    if (slot.precipitationProbability > 60.0 || isExtremeRain) {
      reasons.add('PoP ${slot.precipitationProbability.toStringAsFixed(0)}% > 60%');
    }

    // (c) Kecepatan angin v > 30 km/jam (> 8,3 m/s)
    if (slot.windSpeedKmh > 30.0) {
      reasons.add('Angin ${slot.windSpeedKmh.toStringAsFixed(1)} km/j > 30 km/j');
    }

    // (d) Indeks UV >= 11 (Ekstrem WHO/BMKG)
    if (slot.uvIndex >= 11.0) {
      reasons.add('UV ≥ 11 (${slot.uvIndex.toStringAsFixed(1)})');
    }

    if (reasons.isEmpty) return null;
    return reasons.join(', ');
  }

  /// Konversi C1: Suhu Udara (°C) ke Skor Kenyamanan Termal 2..5 (Benefit, Tabel 3)
  static int scoreTemperature(double temp) {
    if (temp >= 22.0 && temp <= 27.0) return 5;
    if ((temp >= 19.0 && temp < 22.0) || (temp > 27.0 && temp <= 30.0)) return 4;
    if ((temp >= 17.0 && temp < 19.0) || (temp > 30.0 && temp <= 32.0)) return 3;
    return 2; // 15-16.9 atau 32.1-35
  }

  /// Konversi C2: Kelembapan Relatif (%) ke Skor Kenyamanan 2..5 (Benefit, Tabel 3)
  static int scoreHumidity(int rh) {
    if (rh >= 45 && rh <= 65) return 5;
    if ((rh >= 35 && rh <= 44) || (rh >= 66 && rh <= 75)) return 4;
    if ((rh >= 25 && rh <= 34) || (rh >= 76 && rh <= 85)) return 3;
    return 2; // < 25 atau > 85
  }

  /// Evaluasi lengkap Tahap 1 -> Tahap 2 (SAW) -> Tahap 3 (Pemetaan & Alasan)
  SawEvaluationResult evaluateSlots(List<WeatherData> slots) {
    final eligible = <WeatherData>[];
    final eliminated = <EliminatedSlot>[];

    // Tahap 1: Penyaringan Safety Threshold
    for (final slot in slots) {
      final elimReason = checkSafetyThreshold(slot);
      if (elimReason != null) {
        eliminated.add(EliminatedSlot(slot: slot, reason: elimReason));
      } else {
        eligible.add(slot);
      }
    }

    if (eligible.isEmpty) {
      return SawEvaluationResult(
        allEligible: const [],
        topThree: const [],
        eliminatedSlots: eliminated,
      );
    }

    // Tahap 2: Hitung nilai kriteria & batas ekstrem normalisasi (Persamaan 1 & 2)
    final c1List = eligible.map((s) => scoreTemperature(s.temperature)).toList();
    final c2List = eligible.map((s) => scoreHumidity(s.humidity)).toList();
    final c3List = eligible.map((s) => max(s.windSpeedKmh, 0.5)).toList();
    final c4List = eligible.map((s) => max(s.uvIndex, 0.1)).toList();
    final c5List =
        eligible.map((s) => max(s.precipitationProbability, 0.1)).toList();

    final maxC1 = c1List.reduce(max).toDouble();
    final maxC2 = c2List.reduce(max).toDouble();
    final minC3 = c3List.reduce(min);
    final minC4 = c4List.reduce(min);
    final minC5 = c5List.reduce(min);

    final catalog = Activity.getActivities();
    final rawRanked = <ScheduleRecommendation>[];

    for (var i = 0; i < eligible.length; i++) {
      final slot = eligible[i];
      // Persamaan (1) Benefit
      final r1 = c1List[i] / maxC1;
      final r2 = c2List[i] / maxC2;
      // Persamaan (2) Cost
      final r3 = minC3 / c3List[i];
      final r4 = minC4 / c4List[i];
      final r5 = minC5 / c5List[i];

      // Persamaan (3) Nilai Preferensi Vi
      final v = (w1Temperature * r1) +
          (w2Humidity * r2) +
          (w3Wind * r3) +
          (w4Uv * r4) +
          (w5Pop * r5);

      // Tahap 3: Pemetaan jenis olahraga outdoor
      var suitable = catalog.where((act) => act.isSuitable(slot)).toList();
      if (suitable.isEmpty) {
        // Fallback aman ke Senam Outdoor jika slot lolos safety threshold
        suitable = [catalog.last];
      }

      rawRanked.add(
        ScheduleRecommendation(
          slot: slot,
          rank: 0, // diisi setelah pengurutan
          sawScore: double.parse(v.toStringAsFixed(3)),
          c1TempScore: c1List[i],
          c2HumidityScore: c2List[i],
          r1: double.parse(r1.toStringAsFixed(3)),
          r2: double.parse(r2.toStringAsFixed(3)),
          r3: double.parse(r3.toStringAsFixed(3)),
          r4: double.parse(r4.toStringAsFixed(3)),
          r5: double.parse(r5.toStringAsFixed(3)),
          suitableActivities: suitable,
          primaryActivity: suitable.first,
          reasonText: _buildReasonText(
            slot: slot,
            suitable: suitable,
            contributions: {
              'suhu': w1Temperature * r1,
              'kelembapan': w2Humidity * r2,
              'angin': w3Wind * r3,
              'uv': w4Uv * r4,
              'hujan': w5Pop * r5,
            },
          ),
        ),
      );
    }

    // Urutkan menurun berdasarkan Vi tertinggi
    rawRanked.sort((a, b) => b.sawScore.compareTo(a.sawScore));

    // Tetapkan nomor peringkat & variasi kartu utama Top-3 agar informatif
    final ranked = <ScheduleRecommendation>[];
    for (var idx = 0; idx < rawRanked.length; idx++) {
      final item = rawRanked[idx];
      // Pilih aktivitas representatif untuk kartu Top-3 bila tersedia
      Activity primary = item.suitableActivities.first;
      if (idx == 1 &&
          item.suitableActivities.any((a) => a.category == 'Bersepeda')) {
        primary = item.suitableActivities
            .firstWhere((a) => a.category == 'Bersepeda');
      } else if (idx == 2 &&
          item.suitableActivities.any((a) => a.category == 'Senam')) {
        primary =
            item.suitableActivities.firstWhere((a) => a.category == 'Senam');
      }

      ranked.add(
        ScheduleRecommendation(
          slot: item.slot,
          rank: idx + 1,
          sawScore: item.sawScore,
          c1TempScore: item.c1TempScore,
          c2HumidityScore: item.c2HumidityScore,
          r1: item.r1,
          r2: item.r2,
          r3: item.r3,
          r4: item.r4,
          r5: item.r5,
          suitableActivities: item.suitableActivities,
          primaryActivity: primary,
          reasonText: item.reasonText,
        ),
      );
    }

    return SawEvaluationResult(
      allEligible: ranked,
      topThree: ranked.take(3).toList(),
      eliminatedSlots: eliminated,
    );
  }

  /// Generator narasi alasan rekomendasi (Explainability) berdasarkan
  /// dua kriteria bernilai kontribusi (wj × rij) tertinggi.
  String _buildReasonText({
    required WeatherData slot,
    required List<Activity> suitable,
    required Map<String, double> contributions,
  }) {
    final sorted = contributions.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    String describe(String key) {
      switch (key) {
        case 'hujan':
          return 'peluang hujan rendah (${slot.precipitationProbability.toStringAsFixed(0)}%)';
        case 'suhu':
          return 'suhu ${slot.temperature.toStringAsFixed(1)}°C';
        case 'kelembapan':
          return 'RH ${slot.humidity}%';
        case 'angin':
          return 'angin ${slot.windSpeedKmh.toStringAsFixed(1)} km/j';
        case 'uv':
          return 'UV ${slot.uvIndex.toStringAsFixed(1)}';
        default:
          return '';
      }
    }

    final top1 = describe(sorted[0].key);
    final top2 = describe(sorted[1].key);
    final noBikeNote = !suitable.any((a) => a.category == 'Bersepeda')
        ? ' (Non-Sepeda: PoP ${slot.precipitationProbability.toStringAsFixed(0)}%)'
        : '';

    final capitalizedTop1 = top1[0].toUpperCase() + top1.substring(1);
    return '$capitalizedTop1, $top2 & angin ${slot.windSpeedKmh.toStringAsFixed(1)} km/j.$noBikeNote';
  }
}
