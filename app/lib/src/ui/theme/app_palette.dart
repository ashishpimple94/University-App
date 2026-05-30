import 'package:flutter/material.dart';

/// Bold accent colors for a lively, colorful UI (still readable on light surfaces).
abstract final class AppPalette {
  static const vividIndigo = Color(0xFF6366F1);
  static const vividViolet = Color(0xFF8B5CF6);
  static const vividFuchsia = Color(0xFFD946EF);
  static const vividPink = Color(0xFFEC4899);
  static const vividOrange = Color(0xFFF97316);
  static const vividCoral = Color(0xFFFF6B6B);
  static const vividCyan = Color(0xFF06B6D4);
  static const vividEmerald = Color(0xFF10B981);
  static const vividAmber = Color(0xFFFBBF24);

  /// Home hero — saturated multi-stop gradient.
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF4F46E5),
      Color(0xFF7C3AED),
      Color(0xFFC026D3),
      Color(0xFFEA580C),
      Color(0xFFF59E0B),
    ],
    stops: [0.0, 0.28, 0.52, 0.78, 1.0],
  );

  /// Soft fills behind subject chips (pastel).
  static const chipPastels = <Color>[
    Color(0xFFEEF2FF),
    Color(0xFFFDF4FF),
    Color(0xFFFFFBEB),
    Color(0xFFECFDF5),
    Color(0xFFE0F2FE),
    Color(0xFFFFF7ED),
    Color(0xFFFCE7F3),
  ];

  /// Icon tile / quick-action inner gradients (pair per module).
  static const actionPairs = <List<Color>>[
    [Color(0xFF6366F1), Color(0xFFA78BFA)],
    [Color(0xFF06B6D4), Color(0xFF34D399)],
    [Color(0xFFF59E0B), Color(0xFFFB923C)],
    [Color(0xFFEC4899), Color(0xFFF472B6)],
    [Color(0xFF8B5CF6), Color(0xFFC084FC)],
    [Color(0xFF10B981), Color(0xFF14B8A6)],
  ];

  /// Shadow tint under hero (matches gradient vibe).
  static Color heroShadowTint(ColorScheme scheme) =>
      Color.lerp(scheme.primary, const Color(0xFFDB2777), 0.45)!;
}
