import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/activity_model.dart';
import '../providers/weather_provider.dart';
import 'glass_box.dart';

class WorkoutTimerDialog extends StatefulWidget {
  final Activity activity;
  final String slotLabel;
  final double sawScore;

  const WorkoutTimerDialog({
    super.key,
    required this.activity,
    this.slotLabel = '06.00 WIB',
    this.sawScore = 1.0,
  });

  @override
  State<WorkoutTimerDialog> createState() => _WorkoutTimerDialogState();
}

class _WorkoutTimerDialogState extends State<WorkoutTimerDialog> {
  Timer? _timer;
  int _secondsElapsed = 0;
  bool _isRunning = false;
  bool _isFinished = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    setState(() {
      _isRunning = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _secondsElapsed++;
        });
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });
  }

  Future<void> _finishWorkout() async {
    _timer?.cancel();
    final calories = _calculateCalories();
    try {
      final provider = Provider.of<WeatherProvider>(context, listen: false);
      await provider.saveCompletedWorkout(
        activity: widget.activity,
        slotLabel: widget.slotLabel,
        sawScore: widget.sawScore,
        durationSeconds: _secondsElapsed,
        caloriesBurned: calories,
      );
    } catch (_) {}

    if (mounted) {
      setState(() {
        _isRunning = false;
        _isFinished = true;
      });
    }
  }

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${remainingMinutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  int _calculateCalories() {
    final calories =
        (widget.activity.caloriesPerHour * (_secondsElapsed / 3600)).round();
    return calories;
  }

  @override
  Widget build(BuildContext context) {
    if (_isFinished) {
      return _buildSummaryView();
    }

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: GlassBox(
        borderRadius: 26,
        blur: 28,
        tintColor: GlassTheme.softMauve,
        borderColor: GlassTheme.softMauve.withValues(alpha: 0.30),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: GlassTheme.softMauve.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: GlassTheme.softMauve.withValues(alpha: 0.30),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    widget.activity.icon,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.activity.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: GlassTheme.pearlWhite,
                        ),
                      ),
                      Text(
                        'Sesi Latihan Aktif • Jadwal ${widget.slotLabel}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: GlassTheme.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: GlassTheme.mutedText),
                  onPressed: () {
                    _timer?.cancel();
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Timer Display
            GlassBox(
              borderRadius: 20,
              blur: 16,
              tintColor: GlassTheme.softMauve,
              borderColor: GlassTheme.softMauve.withValues(alpha: 0.32),
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 28),
              child: Column(
                children: [
                  Text(
                    _formatTime(_secondsElapsed),
                    style: const TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      color: GlassTheme.pearlWhite,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.local_fire_department_outlined,
                        color: GlassTheme.softMauve,
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${_calculateCalories()} kkal terbakar',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: GlassTheme.softMauve,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Live status & tips
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: GlassTheme.softMauve.withValues(alpha: 0.20),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isRunning
                        ? Icons.play_circle_outline_rounded
                        : Icons.pause_circle_outline_rounded,
                    color: GlassTheme.softMauve,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _isRunning
                          ? 'Fokus pada ritme napas dan jaga postur tubuh tetap rileks. Tersimpan di SQLite.'
                          : _secondsElapsed == 0
                              ? 'Tekan Mulai untuk mengawali latihanmu!'
                              : 'Latihan dijeda. Istirahat sejenak dan minum air.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: GlassTheme.mutedText,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Controls
            Row(
              children: [
                if (!_isRunning && _secondsElapsed == 0)
                  Expanded(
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
                      onTap: _startTimer,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.play_arrow_rounded,
                            color: GlassTheme.pearlWhite,
                            size: 22,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Mulai Latihan',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: GlassTheme.pearlWhite,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: GlassTheme.pearlWhite,
                        side: BorderSide(
                          color: GlassTheme.softMauve.withValues(alpha: 0.35),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      icon: Icon(
                        _isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      ),
                      label: Text(
                        _isRunning ? 'Jeda' : 'Lanjut',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      onPressed: _isRunning ? _pauseTimer : _startTimer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5D2E4C),
                        foregroundColor: GlassTheme.pearlWhite,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      icon: const Icon(Icons.stop_rounded),
                      label: const Text(
                        'Selesai',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      onPressed: _secondsElapsed > 0 ? _finishWorkout : null,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryView() {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: GlassBox(
        borderRadius: 26,
        blur: 28,
        tintColor: GlassTheme.softMauve,
        borderColor: GlassTheme.softMauve.withValues(alpha: 0.30),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: GlassTheme.softMauve.withValues(alpha: 0.14),
                shape: BoxShape.circle,
                border: Border.all(
                  color: GlassTheme.softMauve.withValues(alpha: 0.35),
                ),
              ),
              child: const Icon(
                Icons.emoji_events_outlined,
                color: GlassTheme.softMauve,
                size: 48,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Luar Biasa!',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: GlassTheme.pearlWhite,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Sesi ${widget.activity.name} (${widget.slotLabel}) telah tersimpan ke riwayat SQLite.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: GlassTheme.mutedText,
              ),
            ),
            const SizedBox(height: 20),

            // Summary stats
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: GlassTheme.softMauve.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.timer_outlined, color: GlassTheme.softMauve),
                        const SizedBox(height: 6),
                        Text(
                          _formatTime(_secondsElapsed),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: GlassTheme.pearlWhite,
                          ),
                        ),
                        const Text(
                          'Durasi',
                          style: TextStyle(
                            fontSize: 11,
                            color: GlassTheme.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: GlassTheme.softMauve.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.local_fire_department_outlined,
                          color: GlassTheme.softMauve,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${_calculateCalories()} kkal',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: GlassTheme.pearlWhite,
                          ),
                        ),
                        const Text(
                          'Kalori',
                          style: TextStyle(
                            fontSize: 11,
                            color: GlassTheme.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),
            GlassBox(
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
              onTap: () => Navigator.pop(context),
              child: const Center(
                child: Text(
                  'Selesai & Tutup',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: GlassTheme.pearlWhite,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
