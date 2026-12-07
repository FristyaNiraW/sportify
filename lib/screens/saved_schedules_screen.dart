import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/glass_box.dart';

/// Halaman Jadwal Saya & Riwayat Aktivitas Tersimpan di SQLite (KF6 / BB8 / Offline)
class SavedSchedulesScreen extends StatefulWidget {
  const SavedSchedulesScreen({super.key});

  @override
  State<SavedSchedulesScreen> createState() => _SavedSchedulesScreenState();
}

class _SavedSchedulesScreenState extends State<SavedSchedulesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WeatherProvider>(context, listen: false).loadSavedSchedules();
    });
  }

  String _formatDuration(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    if (m > 0) return '$m mnt $s dtk';
    return '$s dtk';
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WeatherProvider>(context);
    final schedules = provider.savedSchedules;

    return Scaffold(
      backgroundColor: GlassTheme.obsidianBg,
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: Row(
                  children: [
                    GlassBox(
                      borderRadius: 14,
                      blur: 14,
                      tintColor: Colors.white,
                      borderColor: Colors.white.withValues(alpha: 0.18),
                      padding: const EdgeInsets.all(9),
                      onTap: () => Navigator.pop(context),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: GlassTheme.pearlWhite,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Jadwal & Riwayat',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: GlassTheme.pearlWhite,
                            ),
                          ),
                          Text(
                            'Tersimpan lokal di SQLite (akses offline)',
                            style: TextStyle(
                              fontSize: 12,
                              color: GlassTheme.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: schedules.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: GlassBox(
                            borderRadius: 24,
                            blur: 22,
                            tintColor: GlassTheme.softMauve,
                            borderColor: GlassTheme.softMauve.withValues(alpha: 0.24),
                            padding: const EdgeInsets.all(24),
                            child: const Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.event_note_outlined,
                                  size: 46,
                                  color: GlassTheme.softMauve,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Belum Ada Jadwal Tersimpan',
                                  style: TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.bold,
                                    color: GlassTheme.pearlWhite,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Pilih salah satu kartu rekomendasi Top-3 lalu tekan "Simpan Jadwal ke SQLite" agar tetap bisa diakses secara offline.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: GlassTheme.mutedText,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                        itemCount: schedules.length,
                        itemBuilder: (context, index) {
                          final item = schedules[index];
                          final isDone = item.status == 'Selesai';
                          return GlassBox(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            borderRadius: 20,
                            blur: 20,
                            tintColor: GlassTheme.softMauve,
                            borderColor:
                                GlassTheme.softMauve.withValues(alpha: 0.24),
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: GlassTheme.softMauve
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(13),
                                    border: Border.all(
                                      color: GlassTheme.softMauve
                                          .withValues(alpha: 0.30),
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    item.icon,
                                    style: const TextStyle(fontSize: 22),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isDone
                                                  ? Colors.tealAccent
                                                      .withValues(alpha: 0.16)
                                                  : GlassTheme.softMauve
                                                      .withValues(alpha: 0.18),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              item.status,
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w600,
                                                color: isDone
                                                    ? Colors.tealAccent
                                                    : GlassTheme.softMauve,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              '${item.slotLabel} • V=${item.sawScore.toStringAsFixed(3).replaceAll('.', ',')}',
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                color: GlassTheme.mutedText,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        item.activityName,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: GlassTheme.pearlWhite,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${item.cityName} (${item.temperature.toStringAsFixed(1)}°C)',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: GlassTheme.softMauve,
                                        ),
                                      ),
                                      if (isDone && item.durationSeconds > 0)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4),
                                          child: Text(
                                            'Durasi ${_formatDuration(item.durationSeconds)} • ${item.caloriesBurned} kkal terbakar',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: GlassTheme.pearlWhite,
                                            ),
                                          ),
                                        )
                                      else if (item.reasonText.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4),
                                          child: Text(
                                            item.reasonText,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: GlassTheme.mutedText,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                if (item.id != null)
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: GlassTheme.mutedText,
                                      size: 20,
                                    ),
                                    tooltip: 'Hapus Jadwal',
                                    onPressed: () =>
                                        provider.deleteSavedSchedule(item.id!),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
