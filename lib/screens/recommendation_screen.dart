import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/activity_card.dart';
import '../widgets/glass_box.dart';

class RecommendationScreen extends StatefulWidget {
  const RecommendationScreen({super.key});

  @override
  State<RecommendationScreen> createState() => _RecommendationScreenState();
}

class _RecommendationScreenState extends State<RecommendationScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<WeatherProvider>(context, listen: false);
    _searchController.text = provider.searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSortOptions(BuildContext context) {
    final provider = Provider.of<WeatherProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: GlassBox(
              borderRadius: 26,
              blur: 26,
              tintColor: GlassTheme.softMauve,
              borderColor: Colors.white.withValues(alpha: 0.22),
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
                  const Text(
                    'Urutkan Rekomendasi Berdasarkan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: GlassTheme.pearlWhite,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSortTile(
                    icon: Icons.star_outline_rounded,
                    title: 'Cocok (Skor SAW Tertinggi)',
                    isSelected: provider.sortMode == 'Cocok (Skor SAW)',
                    onTap: () {
                      provider.setSortMode('Cocok (Skor SAW)');
                      Navigator.pop(context);
                    },
                  ),
                  _buildSortTile(
                    icon: Icons.local_fire_department_outlined,
                    title: 'Kalori Terbakar Terbanyak',
                    isSelected: provider.sortMode == 'Kalori',
                    onTap: () {
                      provider.setSortMode('Kalori');
                      Navigator.pop(context);
                    },
                  ),
                  _buildSortTile(
                    icon: Icons.sort_by_alpha_rounded,
                    title: 'Nama Olahraga (A - Z)',
                    isSelected: provider.sortMode == 'Nama',
                    onTap: () {
                      provider.setSortMode('Nama');
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSortTile({
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? GlassTheme.softMauve.withValues(alpha: 0.16)
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected
              ? Colors.white.withValues(alpha: 0.35)
              : Colors.white.withValues(alpha: 0.14),
        ),
      ),
      child: ListTile(
        leading: Icon(icon, color: GlassTheme.softMauve),
        title: Text(
          title,
          style: TextStyle(
            color: GlassTheme.pearlWhite,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            fontSize: 13.5,
          ),
        ),
        trailing: isSelected
            ? const Icon(Icons.check_rounded, color: GlassTheme.softMauve)
            : null,
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WeatherProvider>(context);
    final filtered = provider.filteredScheduleRecommendations;
    final eliminated = provider.eliminatedSlots;

    return Scaffold(
      backgroundColor: GlassTheme.obsidianBg,
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
                      child: Text(
                        'Semua Rekomendasi',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: GlassTheme.pearlWhite,
                        ),
                      ),
                    ),
                    GlassBox(
                      borderRadius: 14,
                      blur: 14,
                      tintColor: GlassTheme.softMauve,
                      borderColor: Colors.white.withValues(alpha: 0.2),
                      padding: const EdgeInsets.all(9),
                      onTap: () => _showSortOptions(context),
                      child: const Icon(
                        Icons.filter_alt_outlined,
                        color: GlassTheme.pearlWhite,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),

              // Search Pill Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: GlassBox(
                  borderRadius: 28,
                  blur: 20,
                  tintColor: GlassTheme.softMauve,
                  borderColor: Colors.white.withValues(alpha: 0.22),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(
                      color: GlassTheme.pearlWhite,
                      fontSize: 14,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Cari nama atau jenis olahraga...',
                      hintStyle: const TextStyle(
                        fontSize: 13.5,
                        color: GlassTheme.mutedText,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: GlassTheme.pearlWhite,
                        size: 20,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.clear_rounded,
                                color: GlassTheme.mutedText,
                                size: 18,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                provider.setSearchQuery('');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    onChanged: (val) => provider.setSearchQuery(val),
                  ),
                ),
              ),

              // Kategori Chips: Semua, Jogging, Bersepeda, Senam (Gambar 4b)
              const Padding(
                padding: EdgeInsets.fromLTRB(18, 8, 18, 8),
                child: Text(
                  'Kategori',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: GlassTheme.pearlWhite,
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: provider.availableCategories.map((category) {
                    final isSelected = provider.selectedCategory == category;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: GlassBox(
                        borderRadius: 24,
                        blur: 16,
                        tintColor:
                            isSelected ? GlassTheme.softMauve : Colors.white,
                        borderColor: isSelected
                            ? Colors.white.withValues(alpha: 0.38)
                            : Colors.white.withValues(alpha: 0.16),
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
                          vertical: 9,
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
                            fontSize: 13,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Info Jumlah Slot Layak & Urutan SAW (Gambar 4b)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Menampilkan ${filtered.length} slot jadwal layak',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: GlassTheme.mutedText,
                      ),
                    ),
                    Text(
                      'Urutan: ${provider.sortMode}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: GlassTheme.softMauve,
                      ),
                    ),
                  ],
                ),
              ),

              // Daftar Rekomendasi Top-3 + Info Slot Ekstrem Dieliminasi
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: GlassBox(
                            borderRadius: 24,
                            blur: 22,
                            tintColor: GlassTheme.softMauve,
                            borderColor: Colors.white.withValues(alpha: 0.18),
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.08),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.search_off_rounded,
                                    size: 44,
                                    color: GlassTheme.softMauve,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Tidak Ditemukan',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: GlassTheme.pearlWhite,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Tidak ada slot jadwal aman yang cocok dengan filter atau kata kunci pencarian.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: GlassTheme.mutedText,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                ElevatedButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    provider.setSearchQuery('');
                                    provider.setCategory('Semua');
                                  },
                                  child: const Text('Reset Filter'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                        itemCount:
                            filtered.length + (eliminated.isNotEmpty ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index < filtered.length) {
                            final rec = filtered[index];
                            return ActivityCard(
                              activity: rec.activityForCategory(
                                provider.selectedCategory,
                              ),
                              schedule: rec,
                              showRankHeader: true,
                            );
                          }

                          // Kartu ringkasan slot ekstrem yang dieliminasi Safety Threshold (BB4)
                          return GlassBox(
                            margin: const EdgeInsets.only(top: 10),
                            borderRadius: 18,
                            blur: 16,
                            tintColor: Colors.redAccent,
                            borderColor:
                                Colors.redAccent.withValues(alpha: 0.30),
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.shield_outlined,
                                      color: Colors.amberAccent,
                                      size: 18,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Slot Dieliminasi (Safety Threshold)',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: GlassTheme.pearlWhite,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ...eliminated.map(
                                  (e) => Padding(
                                    padding: const EdgeInsets.only(top: 3),
                                    child: Text(
                                      '• ${e.slot.slotLabel}: ${e.reason}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: GlassTheme.mutedText,
                                      ),
                                    ),
                                  ),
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
