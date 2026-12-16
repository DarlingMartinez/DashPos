import 'package:flutter/material.dart';

/// Tokens de color corporativos de DashPos (Capa 0 - SCREEN_FLOW.md & Capa 1 - 05-ui-patterns.md).
abstract final class AppColors {
  static const Color primary = Color(0xFF1E3A5F);
  static const Color secondary = Color(0xFF2E86AB);
  static const Color accent = Color(0xFF17A589);
  static const Color warning = Color(0xFFF39C12);
  static const Color danger = Color(0xFFC0392B);
  static const Color neutral = Color(0xFFF4F6F8);
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6C7A89);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFDDE3EA);

  /// Paleta curada de colores de marca disponibles en Onboarding (R-22).
  static const List<String> brandPrimarySwatches = <String>[
    '#1E3A5F',
    '#1B4332',
    '#4A154B',
    '#7F1D1D',
    '#1E293B',
    '#0F4C81',
  ];

  static const List<String> brandSecondarySwatches = <String>[
    '#2E86AB',
    '#17A589',
    '#2D6A4F',
    '#9B2C2C',
    '#0284C7',
    '#6D28D9',
  ];

  /// Convierte un código hex (#RRGGBB o RRGGBB) opcional en [Color].
  /// Retorna [fallback] si el valor es nulo o inválido.
  static Color resolveBrandColor(String? hex, Color fallback) {
    if (hex == null || hex.trim().isEmpty) {
      return fallback;
    }
    final sanitized = hex.trim().replaceFirst('#', '');
    if (sanitized.length != 6) {
      return fallback;
    }
    final parsed = int.tryParse('FF$sanitized', radix: 16);
    if (parsed == null) {
      return fallback;
    }
    return Color(parsed);
  }
}
