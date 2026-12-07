import 'package:flutter_test/flutter_test.dart';
import 'package:lbs_olahraga/models/weather_model.dart';
import 'package:lbs_olahraga/services/saw_recommendation_service.dart';

void main() {
  group('SawRecommendationService (Verifikasi Tabel 5 & Tabel 6 Paper)', () {
    final service = SawRecommendationService();

    // Sampel 5 slot waktu Kecamatan Lowokwaru, Kota Malang (Tabel 5)
    final slots = [
      // S1 (06.00): 25.0°C, RH 62%, Angin 8.0 km/j, UV 2.0, PoP 5%
      WeatherData(
        cityName: 'Lowokwaru, Malang',
        temperature: 25.0,
        condition: 'Clear',
        icon: '01d',
        humidity: 62,
        windSpeed: 8.0 / 3.6,
        description: 'cerah berawan',
        feelsLike: 26.1,
        uvIndex: 2.0,
        precipitationProbability: 5.0,
        slotTime: DateTime(2026, 11, 30, 6, 0),
      ),
      // S2 (09.00): 29.5°C, RH 55%, Angin 12.0 km/j, UV 6.0, PoP 25%
      WeatherData(
        cityName: 'Lowokwaru, Malang',
        temperature: 29.5,
        condition: 'Clouds',
        icon: '02d',
        humidity: 55,
        windSpeed: 12.0 / 3.6,
        description: 'berawan',
        feelsLike: 30.8,
        uvIndex: 6.0,
        precipitationProbability: 25.0,
        slotTime: DateTime(2026, 11, 30, 9, 0),
      ),
      // S3 (12.00): 35.8°C, RH 48%, Angin 19.0 km/j, UV 11.0, PoP 15% -> ELIMINASI
      WeatherData(
        cityName: 'Lowokwaru, Malang',
        temperature: 35.8,
        condition: 'Clear',
        icon: '01d',
        humidity: 48,
        windSpeed: 19.0 / 3.6,
        description: 'panas ekstrem',
        feelsLike: 37.5,
        uvIndex: 11.0,
        precipitationProbability: 15.0,
        slotTime: DateTime(2026, 11, 30, 12, 0),
      ),
      // S4 (15.00): 26.5°C, RH 68%, Angin 10.0 km/j, UV 3.0, PoP 18%
      WeatherData(
        cityName: 'Lowokwaru, Malang',
        temperature: 26.5,
        condition: 'Clouds',
        icon: '03d',
        humidity: 68,
        windSpeed: 10.0 / 3.6,
        description: 'berawan ringan',
        feelsLike: 27.4,
        uvIndex: 3.0,
        precipitationProbability: 18.0,
        slotTime: DateTime(2026, 11, 30, 15, 0),
      ),
      // S5 (18.00): 23.4°C, RH 89%, Angin 22.0 km/j, UV 0.1, PoP 75% -> ELIMINASI
      WeatherData(
        cityName: 'Lowokwaru, Malang',
        temperature: 23.4,
        condition: 'Rain',
        icon: '10n',
        humidity: 89,
        windSpeed: 22.0 / 3.6,
        description: 'hujan deras',
        feelsLike: 24.0,
        uvIndex: 0.1,
        precipitationProbability: 75.0,
        slotTime: DateTime(2026, 11, 30, 18, 0),
      ),
    ];

    test('Tahap 1 mengeliminasi S3 (12.00) dan S5 (18.00)', () {
      final res = service.evaluateSlots(slots);
      expect(res.eliminatedSlots.length, 2);
      expect(
        res.eliminatedSlots.map((e) => e.slot.slotLabel).toList(),
        ['12.00 WIB', '18.00 WIB'],
      );
      expect(res.topThree.length, 3);
    });

    test('Tahap 2 menghasilkan skor SAW identik Tabel 6 (V1=1.000, V4=0.673, V2=0.560)', () {
      final res = service.evaluateSlots(slots);
      final top = res.topThree;

      // #1: A1 (06.00 WIB) -> V1 = 1.000
      expect(top[0].rank, 1);
      expect(top[0].slot.slotLabel, '06.00 WIB');
      expect(top[0].sawScore, 1.000);

      // #2: A4 (15.00 WIB) -> V4 = 0.673
      expect(top[1].rank, 2);
      expect(top[1].slot.slotLabel, '15.00 WIB');
      expect(top[1].sawScore, 0.673);

      // #3: A2 (09.00 WIB) -> V2 = 0.560
      expect(top[2].rank, 3);
      expect(top[2].slot.slotLabel, '09.00 WIB');
      expect(top[2].sawScore, 0.560);
    });

    test('Tahap 3 memetakan olahraga & mengecualikan Bersepeda pada slot 09.00 (PoP 25%)', () {
      final res = service.evaluateSlots(slots);
      final top = res.topThree;

      // A1 (06.00) & A4 (15.00): Jogging, Bersepeda, Senam
      expect(top[0].supportsCategory('Jogging'), isTrue);
      expect(top[0].supportsCategory('Bersepeda'), isTrue);
      expect(top[0].supportsCategory('Senam'), isTrue);

      expect(top[1].supportsCategory('Jogging'), isTrue);
      expect(top[1].supportsCategory('Bersepeda'), isTrue);
      expect(top[1].supportsCategory('Senam'), isTrue);

      // A2 (09.00, PoP 25% > 20%): Jogging & Senam saja, Bersepeda dikecualikan (BB7)
      expect(top[2].supportsCategory('Jogging'), isTrue);
      expect(top[2].supportsCategory('Bersepeda'), isFalse);
      expect(top[2].supportsCategory('Senam'), isTrue);
    });
  });
}
