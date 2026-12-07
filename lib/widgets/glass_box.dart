import 'dart:ui';
import 'package:flutter/material.dart';

/// Palet Warna Deep Velvet Obsidian & Glowing Rose-Pink / Lilac-Blue (Sesuai Gambar Referensi)
class GlassTheme {
  // Deep Velvet Black / Dark Obsidian Background
  static const Color obsidianBg = Color(0xFF07050A);
  static const Color deepSurface = Color(0xFF110D17);
  static const Color smokyPlum = Color(0xFF21172B);

  // Aksen Glowing Rose-Pink, Soft Magenta, & Iridescent Lilac-Cyan
  static const Color dustyLavender = Color(0xFFF096CA); // Glowing Rose-Pink Utama
  static const Color softMauve = Color(0xFFF4A8D4);     // Soft Luminous Pink
  static const Color roseMist = Color(0xFFFFCEE8);      // Bright Pink Rim Highlight
  static const Color cyanGlow = Color(0xFF8BE2F7);      // Iridescent Cyan-Blue Accent (seperti sayap kupu-kupu)
  static const Color pearlWhite = Color(0xFFFAF6FC);    // Crisp White
  static const Color mutedText = Color(0xFFA89BB5);     // Muted Mauve-Grey
}

/// Latar belakang Deep Velvet Obsidian dengan pendaran cahaya neon rose-pink & lilac-cyan di tepi layar
class GlassBackground extends StatelessWidget {
  final Widget child;

  const GlassBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF060409),
            Color(0xFF0B0811),
            Color(0xFF120C1A),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Top-Right Glowing Pink-Magenta Rim Glow (seperti cahaya di sudut kanan atas gambar)
          Positioned(
            top: -70,
            right: -60,
            child: _buildGlowOrb(
              size: 310,
              color: const Color(0xFFE873B9).withValues(alpha: 0.28),
            ),
          ),
          // Top-Left Soft Iridescent Lilac-Blue Glow
          Positioned(
            top: 90,
            left: -90,
            child: _buildGlowOrb(
              size: 260,
              color: const Color(0xFF82B7F4).withValues(alpha: 0.14),
            ),
          ),
          // Center-Right Warm Rose-Pink Ambient Glow
          Positioned(
            top: 280,
            right: -80,
            child: _buildGlowOrb(
              size: 260,
              color: const Color(0xFFD968A8).withValues(alpha: 0.18),
            ),
          ),
          // Bottom-Left Neon Rose-Lilac Light Trail Glow (seperti pendaran cahaya kiri bawah gambar)
          Positioned(
            bottom: -70,
            left: -40,
            child: _buildGlowOrb(
              size: 320,
              color: const Color(0xFFE57AC0).withValues(alpha: 0.24),
            ),
          ),
          child,
        ],
      ),
    );
  }

  Widget _buildGlowOrb({required double size, required Color color}) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color,
              color.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}

/// Container Dark Obsidian Glass dengan efek glowing pink-rose di tepi border (seperti kartu di gambar referensi)
class GlassBox extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blur;
  final Color? tintColor;
  final Color? borderColor;
  final double borderWidth;
  final VoidCallback? onTap;
  final Gradient? customGradient;

  const GlassBox({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 22,
    this.blur = 20,
    this.tintColor,
    this.borderColor,
    this.borderWidth = 1.0,
    this.onTap,
    this.customGradient,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBorderColor =
        borderColor ?? GlassTheme.softMauve.withValues(alpha: 0.22);
    final baseTint = tintColor ?? GlassTheme.softMauve;

    Widget content = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: customGradient ??
                LinearGradient(
                  colors: [
                    const Color(0xFF1A1423).withValues(alpha: 0.85),
                    baseTint.withValues(alpha: 0.09),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
            border: Border.all(
              color: effectiveBorderColor,
              width: borderWidth,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: GlassTheme.dustyLavender.withValues(alpha: 0.06),
                blurRadius: 16,
                spreadRadius: 0.5,
              ),
            ],
          ),
          child: child,
        ),
      ),
    );

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          onTap: onTap,
          splashColor: GlassTheme.dustyLavender.withValues(alpha: 0.16),
          highlightColor: GlassTheme.softMauve.withValues(alpha: 0.06),
          child: content,
        ),
      );
    }

    if (margin != null) {
      return Padding(padding: margin!, child: content);
    }
    return content;
  }
}
