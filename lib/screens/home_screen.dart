import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import '../services/auth_service.dart';
import '../widgets/glass_box.dart';
import '../widgets/weather_card.dart';
import '../widgets/activity_card.dart';
import '../widgets/city_selector_sheet.dart';
import 'login_screen.dart';
import 'recommendation_screen.dart';
import 'saved_schedules_screen.dart';

class HomeScreen extends StatefulWidget {
  final String userName;

  const HomeScreen({
    super.key,
    this.userName = 'Pengguna',
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<WeatherProvider>(context, listen: false);
      provider.loadSavedSchedules();
      if (provider.weatherData == null && !provider.isLoading) {
        provider.fetchWeatherAndRecommendations();
      }
    });
  }

  void _openCitySelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CitySelectorSheet(),
    );
  }

  void _openSavedSchedules(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SavedSchedulesScreen()),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassBox(
          borderRadius: 24,
          blur: 24,
          tintColor: GlassTheme.softMauve,
          borderColor: GlassTheme.softMauve.withValues(alpha: 0.28),
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Keluar dari Akun?',
                style: TextStyle(
                  color: GlassTheme.pearlWhite,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Apakah Anda yakin ingin keluar dari aplikasi?',
                style: TextStyle(
                  color: GlassTheme.mutedText,
                  fontSize: 13.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text(
                      'Batal',
                      style: TextStyle(
                        color: GlassTheme.mutedText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5D2E4C),
                      foregroundColor: GlassTheme.pearlWhite,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () async {
                      Navigator.pop(ctx);
                      await AuthService.signOut();
                      if (!context.mounted) return;
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    child: const Text('Keluar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WeatherProvider>(context);

    return Scaffold(
      backgroundColor: GlassTheme.obsidianBg,
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Header Glowing Dark Glass Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: GlassBox(
                  borderRadius: 22,
                  blur: 20,
                  tintColor: GlassTheme.softMauve,
                  borderColor: GlassTheme.softMauve.withValues(alpha: 0.25),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              GlassTheme.dustyLavender.withValues(alpha: 0.25),
                              GlassTheme.cyanGlow.withValues(alpha: 0.18),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: Border.all(
                            color: GlassTheme.softMauve.withValues(alpha: 0.35),
                          ),
                        ),
                        child: const Icon(
                          Icons.directions_run_rounded,
                          color: GlassTheme.softMauve,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Sportify',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: GlassTheme.pearlWhite,
                                letterSpacing: 0.3,
                              ),
                            ),
                            Text(
                              'Welcome back ${widget.userName}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: GlassTheme.mutedText,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      _buildHeaderAction(
                        icon: Icons.bookmarks_outlined,
                        tooltip: 'Jadwal Saya (SQLite Offline)',
                        onTap: () => _openSavedSchedules(context),
                      ),
                      const SizedBox(width: 6),
                      _buildHeaderAction(
                        icon: Icons.location_city_rounded,
                        tooltip: 'Ganti Lokasi',
                        onTap: () => _openCitySelector(context),
                      ),
                      const SizedBox(width: 6),
                      _buildHeaderAction(
                        icon: Icons.refresh_rounded,
                        tooltip: 'Perbarui Data',
                        onTap: () {
                          if (provider.activeLocationMode == 'GPS') {
                            provider.fetchWeatherAndRecommendations();
                          } else {
                            provider.fetchWeatherByCity(
                              provider.activeLocationMode,
                            );
                          }
                        },
                      ),
                      const SizedBox(width: 6),
                      _buildHeaderAction(
                        icon: Icons.logout_rounded,
                        tooltip: 'Keluar',
                        onTap: () => _confirmLogout(context),
                      ),
                    ],
                  ),
                ),
              ),

              Expanded(
                child: _buildBody(provider, context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderAction({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: GlassBox(
        borderRadius: 12,
        blur: 12,
        tintColor: GlassTheme.softMauve,
        borderColor: GlassTheme.softMauve.withValues(alpha: 0.22),
        padding: const EdgeInsets.all(8),
        onTap: onTap,
        child: Icon(icon, color: GlassTheme.softMauve, size: 18),
      ),
    );
  }

  Widget _buildBody(
    WeatherProvider provider,
    BuildContext context,
  ) {
    if (provider.isLoading) {
      return Center(
        child: GlassBox(
          borderRadius: 24,
          blur: 22,
          tintColor: GlassTheme.softMauve,
          borderColor: GlassTheme.softMauve.withValues(alpha: 0.25),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                color: GlassTheme.softMauve,
                strokeWidth: 3,
              ),
              SizedBox(height: 18),
              Text(
                'Menyesuaikan Cuaca & Lokasimu...',
                style: TextStyle(
                  color: GlassTheme.pearlWhite,
                  fontWeight: FontWeight.bold,
                  fontSize: 15.5,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Menghitung skor kelayakan jadwal SAW',
                style: TextStyle(
                  color: GlassTheme.mutedText,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Jika terjadi error (mis. offline penuh) -> tetap sediakan akses ke Jadwal SQLite Offline (BB8)
    if (provider.errorMessage != null) {
      final isLocationRelated =
          provider.errorMessage!.toLowerCase().contains('gps') ||
              provider.errorMessage!.toLowerCase().contains('izin') ||
              provider.errorMessage!.toLowerCase().contains('lokasi') ||
              provider.errorMessage!.toLowerCase().contains('pengaturan');

      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: GlassBox(
            borderRadius: 24,
            blur: 24,
            tintColor: GlassTheme.softMauve,
            borderColor: GlassTheme.softMauve.withValues(alpha: 0.25),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: GlassTheme.softMauve.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.error_outline_rounded,
                    size: 48,
                    color: GlassTheme.softMauve,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  provider.errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14.5,
                    color: GlassTheme.pearlWhite,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      onPressed: () =>
                          provider.fetchWeatherAndRecommendations(),
                      label: const Text('Coba Lagi'),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: GlassTheme.pearlWhite,
                        side: BorderSide(
                          color: GlassTheme.softMauve.withValues(alpha: 0.35),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      icon: const Icon(Icons.bookmarks_outlined, size: 18),
                      label: const Text('Buka Jadwal Offline'),
                      onPressed: () => _openSavedSchedules(context),
                    ),
                  ],
                ),
                if (isLocationRelated) ...[
                  const SizedBox(height: 12),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: GlassTheme.softMauve,
                    ),
                    icon: const Icon(Icons.settings_rounded, size: 18),
                    label: const Text('Buka Pengaturan Lokasi'),
                    onPressed: () => Geolocator.openLocationSettings(),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    if (provider.weatherData == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: GlassBox(
            borderRadius: 24,
            blur: 24,
            tintColor: GlassTheme.softMauve,
            borderColor: GlassTheme.softMauve.withValues(alpha: 0.25),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: GlassTheme.softMauve.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.wb_sunny_rounded,
                    size: 50,
                    color: GlassTheme.softMauve,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Selamat Datang di Sportify!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: GlassTheme.pearlWhite,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Dapatkan rekomendasi jadwal olahraga outdoor terbaik berdasarkan lokasi GPS dan prakiraan cuaca SAW.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: GlassTheme.mutedText,
                  ),
                ),
                const SizedBox(height: 22),
                ElevatedButton.icon(
                  icon: const Icon(Icons.my_location_rounded, size: 18),
                  onPressed: () => provider.fetchWeatherAndRecommendations(),
                  label: const Text('Mulai Deteksi Cuaca'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final weather = provider.weatherData!;
    final schedules = provider.filteredScheduleRecommendations;

    return RefreshIndicator(
      color: GlassTheme.pearlWhite,
      backgroundColor: GlassTheme.smokyPlum,
      onRefresh: () async {
        if (provider.activeLocationMode == 'GPS') {
          await provider.fetchWeatherAndRecommendations();
        } else {
          await provider.fetchWeatherByCity(provider.activeLocationMode);
        }
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pesan peringatan ramah saat fallback Kota Malang (BB2)
            if (provider.locationNotice != null) ...[
              GlassBox(
                borderRadius: 16,
                blur: 14,
                tintColor: GlassTheme.softMauve,
                borderColor: GlassTheme.softMauve.withValues(alpha: 0.35),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: GlassTheme.softMauve,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        provider.locationNotice!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: GlassTheme.pearlWhite,
                        ),
                      ),
                    ),
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: GlassTheme.mutedText,
                        size: 16,
                      ),
                      onPressed: provider.clearLocationNotice,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],

            // Weather Card
            WeatherCard(
              weather: weather,
              sawScorePercent: provider.bestSawScorePercent,
              onChangeLocation: () => _openCitySelector(context),
            ),

            const SizedBox(height: 22),

            // Kategori Chips: Semua, Jogging, Bersepeda, Senam (Gambar 4a & KF5)
            const Text(
              'Kategori',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: GlassTheme.pearlWhite,
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: provider.availableCategories.map((category) {
                  final isSelected = provider.selectedCategory == category;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: GlassBox(
                      borderRadius: 20,
                      blur: 16,
                      tintColor:
                          isSelected ? GlassTheme.softMauve : Colors.white,
                      borderColor: isSelected
                          ? GlassTheme.roseMist.withValues(alpha: 0.65)
                          : GlassTheme.softMauve.withValues(alpha: 0.18),
                      customGradient: isSelected
                          ? LinearGradient(
                              colors: [
                                const Color(0xFF432338).withValues(alpha: 0.90),
                                const Color(0xFF7A3B63).withValues(alpha: 0.78),
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            )
                          : null,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      onTap: () => provider.setCategory(category),
                      child: Text(
                        category,
                        style: TextStyle(
                          color: isSelected
                              ? GlassTheme.pearlWhite
                              : GlassTheme.pearlWhite.withValues(alpha: 0.78),
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 22),

            // Judul Rekomendasi & Tombol Semua (3)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    provider.selectedCategory == 'Semua'
                        ? 'Rekomendasi Utama'
                        : 'Kategori: ${provider.selectedCategory}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: GlassTheme.pearlWhite,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RecommendationScreen(),
                      ),
                    );
                  },
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Semua (${provider.topScheduleRecommendations.length})',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: GlassTheme.softMauve,
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: GlassTheme.softMauve,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Daftar Top-3 Rekomendasi Jadwal SAW
            if (schedules.isEmpty)
              GlassBox(
                borderRadius: 22,
                blur: 20,
                tintColor: GlassTheme.softMauve,
                borderColor: GlassTheme.softMauve.withValues(alpha: 0.22),
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: GlassTheme.softMauve,
                      size: 42,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      provider.selectedCategory == 'Semua'
                          ? 'Seluruh slot cuaca saat ini melampaui batas keselamatan outdoor.\nSebaiknya pilih olahraga indoor atau tunggu cuaca membaik.'
                          : 'Tidak ada slot aman untuk "${provider.selectedCategory}" pada prakiraan cuaca saat ini.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: GlassTheme.mutedText,
                        height: 1.4,
                        fontSize: 13,
                      ),
                    ),
                    if (provider.selectedCategory != 'Semua') ...[
                      const SizedBox(height: 12),
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: GlassTheme.softMauve,
                        ),
                        onPressed: () => provider.setCategory('Semua'),
                        child: const Text('Reset Kategori ke Semua'),
                      ),
                    ],
                  ],
                ),
              )
            else
              ...schedules.map(
                (rec) => ActivityCard(
                  activity: rec.activityForCategory(provider.selectedCategory),
                  schedule: rec,
                  showRankHeader: false,
                ),
              ),

            const SizedBox(height: 18),

            // Banner Tips Olahraga Cerdas
            GlassBox(
              borderRadius: 22,
              blur: 20,
              tintColor: GlassTheme.softMauve,
              borderColor: GlassTheme.softMauve.withValues(alpha: 0.22),
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: GlassTheme.softMauve.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: GlassTheme.softMauve.withValues(alpha: 0.28),
                      ),
                    ),
                    child: const Icon(
                      Icons.tips_and_updates_outlined,
                      color: GlassTheme.softMauve,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tips Olahraga Cerdas',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                            color: GlassTheme.pearlWhite,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Ketuk kartu jadwal untuk melihat rincian skor SAW, menyimpan jadwal secara offline ke SQLite, atau memulai Timer Latihan!',
                          style: TextStyle(
                            color: GlassTheme.mutedText,
                            fontSize: 12,
                            height: 1.38,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
