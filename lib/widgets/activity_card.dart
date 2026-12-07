import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/activity_model.dart';
import '../providers/weather_provider.dart';
import '../services/saw_recommendation_service.dart';
import 'glass_box.dart';
import 'workout_timer_dialog.dart';

class ActivityCard extends StatelessWidget {
  final Activity activity;
  final ScheduleRecommendation? schedule;
  final bool showRankHeader;

  const ActivityCard({
    super.key,
    required this.activity,
    this.schedule,
    this.showRankHeader = false,
  });

  String _formatScore(double v) => v.toStringAsFixed(3).replaceAll('.', ',');
  String _formatPercent(double p) =>
      p == 100.0 ? '100%' : '${p.toStringAsFixed(1).replaceAll('.', ',')}%';

  @override
  Widget build(BuildContext context) {
    final String topHeader;
    if (showRankHeader && schedule != null) {
      topHeader =
          '${activity.category}  •  #${schedule!.rank} (${schedule!.slot.slotLabel} • SAW ${_formatPercent(schedule!.scorePercent)})  •  ${activity.intensity}';
    } else {
      topHeader = '${activity.category}  •  Intensitas ${activity.intensity}';
    }

    final String subtitleText = (showRankHeader && schedule != null)
        ? schedule!.reasonText
        : activity.description;

    final String tempMeta;
    if (schedule != null) {
      final vStr = _formatScore(schedule!.sawScore);
      tempMeta = showRankHeader
          ? '${activity.minTemperature.toInt()}°-${activity.maxTemperature.toInt()}°C  •  V = $vStr'
          : '${activity.minTemperature.toInt()}°-${activity.maxTemperature.toInt()}°C  •  ${schedule!.slot.slotLabel} (V=$vStr)';
    } else {
      tempMeta =
          '${activity.minTemperature.toInt()}°-${activity.maxTemperature.toInt()}°C';
    }

    return GlassBox(
      margin: const EdgeInsets.symmetric(vertical: 7),
      borderRadius: 22,
      blur: 22,
      tintColor: GlassTheme.softMauve,
      borderColor: GlassTheme.softMauve.withValues(alpha: 0.24),
      padding: const EdgeInsets.all(18),
      onTap: () => _showActivityDetail(context, activity),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris Kategori • Ranking SAW • Intensitas
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  topHeader,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: GlassTheme.mutedText,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: GlassTheme.softMauve.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: GlassTheme.softMauve.withValues(alpha: 0.30),
                  ),
                ),
                child: Text(
                  activity.icon,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Nama Olahraga
          Text(
            activity.name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: GlassTheme.pearlWhite,
            ),
          ),
          const SizedBox(height: 4),

          // Deskripsi atau Narasi Alasan SAW
          Text(
            subtitleText,
            style: const TextStyle(
              fontSize: 13,
              color: GlassTheme.mutedText,
              height: 1.35,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
          const SizedBox(height: 14),

          // Meta: Kalori + Rentang Suhu + Slot/Skor SAW
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              _buildMetaItem(
                Icons.local_fire_department_outlined,
                '~${activity.caloriesPerHour} kkal/jam',
              ),
              _buildMetaItem(
                Icons.thermostat_outlined,
                tempMeta,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Tombol Pill Glowing Rose-Pink
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF3B1F32).withValues(alpha: 0.85),
                  const Color(0xFF75385F).withValues(alpha: 0.78),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              border: Border.all(
                color: GlassTheme.roseMist.withValues(alpha: 0.45),
              ),
            ),
            alignment: Alignment.center,
            child: const Text(
              'Lihat Detail & Mulai',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: GlassTheme.pearlWhite,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: GlassTheme.softMauve,
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            fontSize: 12.5,
            color: GlassTheme.pearlWhite.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }

  void _showActivityDetail(BuildContext context, Activity activity) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: GlassBox(
            borderRadius: 26,
            blur: 28,
            tintColor: GlassTheme.softMauve,
            borderColor: GlassTheme.softMauve.withValues(alpha: 0.30),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(sheetCtx).size.height * 0.88,
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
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
                    Center(
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: GlassTheme.softMauve.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: GlassTheme.softMauve.withValues(alpha: 0.35),
                            width: 1.2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          activity.icon,
                          style: const TextStyle(fontSize: 36),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        activity.name,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: GlassTheme.pearlWhite,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: Text(
                        activity.description,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: GlassTheme.mutedText,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Info Singkat
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildChip('Kategori: ${activity.category}'),
                        _buildChip('Intensitas ${activity.intensity}'),
                        _buildChip('~${activity.caloriesPerHour} kkal/jam'),
                      ],
                    ),

                    // Ringkasan Alasan Skor SAW (BB6 / Explainable Recommendation)
                    if (schedule != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: GlassTheme.softMauve.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: GlassTheme.softMauve.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Peringkat #${schedule!.rank} • ${schedule!.slot.slotLabel} (Skor SAW ${_formatPercent(schedule!.scorePercent)} / V = ${_formatScore(schedule!.sawScore)})',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: GlassTheme.softMauve,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              schedule!.reasonText,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: GlassTheme.pearlWhite,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Olahraga cocok: ${schedule!.suitableActivities.map((e) => e.category).join(', ')}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: GlassTheme.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 18),
                    const Text(
                      'Syarat Cuaca Ideal:',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.5,
                        color: GlassTheme.softMauve,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildChip(
                          'Suhu ${activity.minTemperature.toInt()}°–${activity.maxTemperature.toInt()}°C',
                        ),
                        _buildChip(
                          'PoP ≤ ${activity.maxPop.toInt()}% • UV ≤ ${activity.maxUv.toInt()}',
                        ),
                        _buildChip(
                          'Angin ≤ ${activity.maxWindSpeedKmh.toInt()} km/j',
                        ),
                      ],
                    ),

                    if (activity.equipment.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      const Text(
                        'Perlengkapan yang Disarankan:',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14.5,
                          color: GlassTheme.pearlWhite,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: activity.equipment.map((item) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: GlassTheme.softMauve.withValues(alpha: 0.22),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.check_circle_outline_rounded,
                                  color: GlassTheme.softMauve,
                                  size: 15,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  item,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: GlassTheme.pearlWhite,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],

                    if (activity.safetyTips.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      const Text(
                        'Tips Keselamatan & Kenyamanan:',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14.5,
                          color: GlassTheme.pearlWhite,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Column(
                        children: activity.safetyTips.map((tip) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '• ',
                                  style: TextStyle(
                                    color: GlassTheme.softMauve,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    tip,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: GlassTheme.mutedText,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],

                    const SizedBox(height: 22),

                    // Tombol Simpan Jadwal ke SQLite (KF6 / T5 / BB8)
                    if (schedule != null) ...[
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: GlassTheme.pearlWhite,
                            side: BorderSide(
                              color: GlassTheme.softMauve.withValues(alpha: 0.45),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          icon: const Icon(
                            Icons.bookmark_add_outlined,
                            color: GlassTheme.softMauve,
                            size: 19,
                          ),
                          label: const Text(
                            'Simpan Jadwal ke SQLite',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          onPressed: () async {
                            final provider = Provider.of<WeatherProvider>(
                              context,
                              listen: false,
                            );
                            await provider.saveScheduleRecommendation(
                              recommendation: schedule!,
                              overrideActivity: activity,
                            );
                            if (sheetCtx.mounted) {
                              Navigator.pop(sheetCtx);
                            }
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Jadwal ${activity.name} (${schedule!.slot.slotLabel}) tersimpan di SQLite lokal!',
                                  ),
                                  backgroundColor: const Color(0xFF5D2E4C),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],

                    // Tombol Aksi: Mulai Latihan & Tutup
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: GlassBox(
                            borderRadius: 20,
                            blur: 14,
                            borderColor: GlassTheme.roseMist.withValues(alpha: 0.50),
                            customGradient: LinearGradient(
                              colors: [
                                const Color(0xFF432338).withValues(alpha: 0.90),
                                const Color(0xFF7A3B63).withValues(alpha: 0.82),
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            onTap: () {
                              Navigator.pop(sheetCtx);
                              showDialog(
                                context: context,
                                builder: (context) => WorkoutTimerDialog(
                                  activity: activity,
                                  slotLabel: schedule?.slot.slotLabel ?? '06.00 WIB',
                                  sawScore: schedule?.sawScore ?? 1.0,
                                ),
                              );
                            },
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.timer_outlined,
                                  color: GlassTheme.pearlWhite,
                                  size: 19,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Mulai Latihan',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    color: GlassTheme.pearlWhite,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: GlassTheme.pearlWhite,
                              side: BorderSide(
                                color: GlassTheme.softMauve.withValues(alpha: 0.30),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            onPressed: () => Navigator.pop(sheetCtx),
                            child: const Text('Tutup'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: GlassTheme.softMauve.withValues(alpha: 0.22),
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: GlassTheme.pearlWhite,
        ),
      ),
    );
  }
}
