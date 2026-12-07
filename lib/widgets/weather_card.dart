import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import 'glass_box.dart';

class WeatherCard extends StatelessWidget {
  final WeatherData weather;
  final double? sawScorePercent;
  final VoidCallback? onChangeLocation;

  const WeatherCard({
    super.key,
    required this.weather,
    this.sawScorePercent,
    this.onChangeLocation,
  });

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final windKmhFormatted =
        weather.windSpeedKmh.toStringAsFixed(1).replaceAll('.', ',');
    final sawSuffix = sawScorePercent != null
        ? ' (SAW ${sawScorePercent!.toStringAsFixed(sawScorePercent! == 100 ? 0 : 1)}%)'
        : '';

    return GlassBox(
      borderRadius: 24,
      blur: 24,
      tintColor: GlassTheme.softMauve,
      borderColor: GlassTheme.softMauve.withValues(alpha: 0.28),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Lokasi & Tombol Ganti Kota
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: GlassTheme.softMauve,
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            weather.cityName,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              color: GlassTheme.pearlWhite,
                              letterSpacing: 0.2,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: GlassTheme.softMauve.withValues(alpha: 0.20),
                            ),
                          ),
                          child: Text(
                            'Update ${_formatTime(weather.updatedAt)}',
                            style: const TextStyle(
                              color: GlassTheme.mutedText,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (onChangeLocation != null)
                          InkWell(
                            onTap: onChangeLocation,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    const Color(0xFF432338).withValues(alpha: 0.85),
                                    const Color(0xFF70365B).withValues(alpha: 0.75),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: GlassTheme.roseMist.withValues(alpha: 0.45),
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.swap_horiz_rounded,
                                    size: 14,
                                    color: GlassTheme.softMauve,
                                  ),
                                  SizedBox(width: 3),
                                  Text(
                                    'Ganti Kota',
                                    style: TextStyle(
                                      color: GlassTheme.pearlWhite,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${weather.temperature.toStringAsFixed(1)}°C',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: GlassTheme.pearlWhite,
                    ),
                  ),
                  Text(
                    'Terasa ${weather.feelsLike.toStringAsFixed(1)}°C',
                    style: const TextStyle(
                      fontSize: 12,
                      color: GlassTheme.mutedText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Kondisi Cuaca, UV & PoP (sesuai Gambar 4a)
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: GlassTheme.softMauve.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: GlassTheme.softMauve.withValues(alpha: 0.26),
                  ),
                ),
                padding: const EdgeInsets.all(4),
                child: Image.network(
                  'https://openweathermap.org/img/wn/${weather.icon}@2x.png',
                  width: 50,
                  height: 50,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.cloud_outlined,
                    color: GlassTheme.softMauve,
                    size: 38,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      weather.condition,
                      style: const TextStyle(
                        color: GlassTheme.pearlWhite,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${weather.description} • UV ${weather.uvIndex.toStringAsFixed(1)} (PoP ${weather.precipitationProbability.toStringAsFixed(0)}%)',
                      style: const TextStyle(
                        color: GlassTheme.mutedText,
                        fontSize: 12.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Banner Kelayakan Outdoor + Skor SAW
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: GlassTheme.softMauve.withValues(alpha: 0.20),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.fitness_center_rounded,
                  color: GlassTheme.softMauve,
                  size: 19,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            'Kelayakan Outdoor: ',
                            style: TextStyle(
                              color: GlassTheme.mutedText,
                              fontSize: 11.5,
                            ),
                          ),
                          Text(
                            '${weather.outdoorStatus}$sawSuffix',
                            style: const TextStyle(
                              color: GlassTheme.softMauve,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        weather.outdoorAdvice,
                        style: TextStyle(
                          color: GlassTheme.pearlWhite.withValues(alpha: 0.85),
                          fontSize: 11.5,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Kelembapan & Kecepatan Angin (km/jam sesuai Tabel 3, Tabel 5, dan Gambar 4a)
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  Icons.water_drop_outlined,
                  '${weather.humidity}%',
                  'Kelembapan',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildInfoItem(
                  Icons.air_rounded,
                  '$windKmhFormatted km/jam',
                  'Kecepatan Angin',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: GlassTheme.softMauve.withValues(alpha: 0.20),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: GlassTheme.softMauve.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: GlassTheme.softMauve, size: 17),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: GlassTheme.pearlWhite,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    color: GlassTheme.mutedText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
