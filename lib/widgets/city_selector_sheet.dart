import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import 'glass_box.dart';

class CitySelectorSheet extends StatefulWidget {
  const CitySelectorSheet({super.key});

  @override
  State<CitySelectorSheet> createState() => _CitySelectorSheetState();
}

class _CitySelectorSheetState extends State<CitySelectorSheet> {
  final TextEditingController _cityController = TextEditingController();
  final List<String> _popularCities = [
    'Jakarta',
    'Bandung',
    'Surabaya',
    'Yogyakarta',
    'Denpasar',
    'Medan',
    'Semarang',
    'Makassar',
    'Malang',
    'Bogor',
  ];

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  void _searchAndSelect(String city) {
    if (city.trim().isEmpty) return;
    final provider = Provider.of<WeatherProvider>(context, listen: false);
    provider.fetchWeatherByCity(city.trim());
    Navigator.pop(context);
  }

  void _useGps() {
    final provider = Provider.of<WeatherProvider>(context, listen: false);
    provider.fetchWeatherAndRecommendations();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WeatherProvider>(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 12,
          right: 12,
          bottom: MediaQuery.of(context).viewInsets.bottom + 12,
        ),
        child: GlassBox(
          borderRadius: 26,
          blur: 28,
          tintColor: GlassTheme.softMauve,
          borderColor: Colors.white.withValues(alpha: 0.24),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.place_outlined, color: GlassTheme.softMauve),
                  const SizedBox(width: 8),
                  const Text(
                    'Pilih Lokasi Cuaca',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: GlassTheme.pearlWhite,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: GlassTheme.mutedText),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Tombol GPS Terkini
              GlassBox(
                borderRadius: 18,
                blur: 14,
                tintColor: provider.activeLocationMode == 'GPS'
                    ? GlassTheme.softMauve
                    : Colors.white,
                borderColor: provider.activeLocationMode == 'GPS'
                    ? Colors.white.withValues(alpha: 0.38)
                    : Colors.white.withValues(alpha: 0.16),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                onTap: _useGps,
                child: Row(
                  children: [
                    Icon(
                      Icons.my_location_rounded,
                      color: provider.activeLocationMode == 'GPS'
                          ? GlassTheme.softMauve
                          : GlassTheme.mutedText,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gunakan Lokasi GPS Terkini',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: GlassTheme.pearlWhite,
                            ),
                          ),
                          Text(
                            'Mendeteksi koordinat otomatis lewat GPS perangkat',
                            style: TextStyle(
                              fontSize: 11,
                              color: GlassTheme.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (provider.activeLocationMode == 'GPS')
                      const Icon(
                        Icons.check_circle_rounded,
                        color: GlassTheme.softMauve,
                        size: 20,
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Input manual kota
              TextField(
                controller: _cityController,
                style: const TextStyle(color: GlassTheme.pearlWhite),
                decoration: InputDecoration(
                  hintText: 'Cari nama kota (misal: Bandung, Malang)...',
                  hintStyle: const TextStyle(
                    fontSize: 13,
                    color: GlassTheme.mutedText,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: GlassTheme.softMauve,
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(
                      Icons.arrow_forward_rounded,
                      color: GlassTheme.softMauve,
                    ),
                    onPressed: () => _searchAndSelect(_cityController.text),
                  ),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.06),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(
                      color: GlassTheme.softMauve.withValues(alpha: 0.65),
                      width: 1.3,
                    ),
                  ),
                ),
                onSubmitted: _searchAndSelect,
              ),

              const SizedBox(height: 16),
              const Text(
                'Kota Populer:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: GlassTheme.pearlWhite,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _popularCities.map((city) {
                  final isSelected = provider.activeLocationMode == city;
                  return GestureDetector(
                    onTap: () => _searchAndSelect(city),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? GlassTheme.softMauve.withValues(alpha: 0.25)
                            : Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.38)
                              : Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: Text(
                        city,
                        style: TextStyle(
                          color: GlassTheme.pearlWhite,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
