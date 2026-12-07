import 'weather_model.dart';

class Activity {
  final String name;
  final String icon;
  final String description;
  final List<String> suitableWeather;
  final double minTemperature;
  final double maxTemperature;
  final int minHumidity;
  final int maxHumidity;
  final double maxWindSpeedKmh; // km/jam sesuai Metodologi Tahap 3
  final double maxPop; // batas peluang hujan (%) sesuai Metodologi Tahap 3
  final double maxUv; // batas Indeks UV sesuai Metodologi Tahap 3

  final String category; // 'Jogging', 'Bersepeda', 'Senam'
  final String intensity; // 'Ringan', 'Sedang', 'Tinggi'
  final int caloriesPerHour; // estimasi kalori terbakar per jam
  final List<String> equipment;
  final List<String> safetyTips;

  Activity({
    required this.name,
    required this.icon,
    required this.description,
    required this.category,
    required this.intensity,
    required this.caloriesPerHour,
    required this.equipment,
    required this.safetyTips,
    required this.suitableWeather,
    required this.minTemperature,
    required this.maxTemperature,
    required this.minHumidity,
    required this.maxHumidity,
    required this.maxWindSpeedKmh,
    required this.maxPop,
    required this.maxUv,
  });

  /// Kecepatan angin maksimum dalam m/s (kompatibilitas)
  double get maxWindSpeed => maxWindSpeedKmh / 3.6;

  /// Evaluasi kecocokan cabang olahraga pada satu slot prakiraan cuaca
  /// sesuai aturan pemetaan Tahap 3 (Metodologi).
  bool isSuitable(WeatherData weather) {
    final temp = weather.temperature;
    final windKmh = weather.windSpeedKmh;
    final pop = weather.precipitationProbability;
    final uv = weather.uvIndex;

    return temp >= minTemperature &&
        temp <= maxTemperature &&
        pop <= maxPop &&
        windKmh <= maxWindSpeedKmh &&
        uv <= maxUv;
  }

  /// Tiga cabang olahraga outdoor utama Sportify MVP sesuai paper & Gambar 4
  static List<Activity> getActivities() {
    return [
      Activity(
        name: 'Lari Pagi / Jogging',
        icon: '🏃',
        description:
            'Kardio pembakar lemak efektif dan penguat stamina paru-paru.',
        category: 'Jogging',
        intensity: 'Sedang',
        caloriesPerHour: 550,
        equipment: ['Sepatu Running', 'Pakaian Drifit', 'Botol Air Minum'],
        safetyTips: [
          'Lakukan pemanasan dinamis 5–10 menit sebelum mulai.',
          'Pilih rute trotoar atau taman yang aman dari kendaraan.',
          'Jaga ritme napas teratur dan hidrasi setelah 20 menit berlari.',
        ],
        suitableWeather: ['Clear', 'Clouds'],
        minTemperature: 18,
        maxTemperature: 31,
        minHumidity: 25,
        maxHumidity: 85,
        maxWindSpeedKmh: 25.0,
        maxPop: 30.0,
        maxUv: 7.0,
      ),
      Activity(
        name: 'Bersepeda',
        icon: '🚴',
        description:
            'Meningkatkan kekuatan otot kaki dan eksplorasi alam sekitar.',
        category: 'Bersepeda',
        intensity: 'Sedang',
        caloriesPerHour: 480,
        equipment: ['Sepeda', 'Helm Pelindung', 'Kacamata UV', 'Lampu Sepeda'],
        safetyTips: [
          'Selalu gunakan helm berstandar keselamatan.',
          'Hindari jalan licin saat peluang hujan melebihi 20%.',
          'Periksa rem dan tekanan ban sebelum berangkat.',
        ],
        suitableWeather: ['Clear', 'Clouds', 'Haze'],
        minTemperature: 20,
        maxTemperature: 32,
        minHumidity: 25,
        maxHumidity: 85,
        maxWindSpeedKmh: 20.0,
        maxPop: 20.0,
        maxUv: 7.0,
      ),
      Activity(
        name: 'Senam Outdoor',
        icon: '🤸',
        description:
            'Latihan kebugaran dan peregangan fleksibel di ruang terbuka.',
        category: 'Senam',
        intensity: 'Ringan',
        caloriesPerHour: 320,
        equipment: ['Matras Olahraga', 'Pakaian Lentur', 'Botol Air Minum'],
        safetyTips: [
          'Pilih area taman atau lapangan yang rata dan teduh.',
          'Gunakan tabir surya jika indeks UV berada pada kategori sedang–tinggi.',
          'Lakukan pendinginan selama 5 menit setelah sesi berakhir.',
        ],
        suitableWeather: ['Clear', 'Clouds', 'Haze'],
        minTemperature: 20,
        maxTemperature: 33,
        minHumidity: 20,
        maxHumidity: 90,
        maxWindSpeedKmh: 25.0,
        maxPop: 40.0,
        maxUv: 8.0,
      ),
    ];
  }
}
