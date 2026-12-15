import 'package:flutter/material.dart';

/// Curated accent themes. Storage keys are preserved; display names follow the
/// Mica palette (green key is shown as Mint).
enum AccentChoice {
  green(
    'Mint',
    lightAccent: Color(0xFF0D7356),
    lightInk: Color(0xFFFFFFFF),
    lightSoft: Color(0xFFD7EFE7),
    darkAccent: Color(0xFF64EBC0),
    darkInk: Color(0xFF032019),
    darkSoft: Color(0xFF0E3A2F),
  ),
  blue(
    'Sky',
    lightAccent: Color(0xFF2563D9),
    lightInk: Color(0xFFFFFFFF),
    lightSoft: Color(0xFFDCE8FF),
    darkAccent: Color(0xFF7CB8FF),
    darkInk: Color(0xFF04182E),
    darkSoft: Color(0xFF102B45),
  ),
  amber(
    'Amber',
    lightAccent: Color(0xFFA15F00),
    lightInk: Color(0xFFFFFFFF),
    lightSoft: Color(0xFFF8E6C6),
    darkAccent: Color(0xFFFFBF6B),
    darkInk: Color(0xFF291603),
    darkSoft: Color(0xFF3A290F),
  ),
  rose(
    'Rose',
    lightAccent: Color(0xFFB02A5B),
    lightInk: Color(0xFFFFFFFF),
    lightSoft: Color(0xFFF9DCE6),
    darkAccent: Color(0xFFFF8FB0),
    darkInk: Color(0xFF2E0815),
    darkSoft: Color(0xFF401A29),
  ),
  violet(
    'Violet',
    lightAccent: Color(0xFF613BC9),
    lightInk: Color(0xFFFFFFFF),
    lightSoft: Color(0xFFE8E1FF),
    darkAccent: Color(0xFFBCA8FF),
    darkInk: Color(0xFF150A36),
    darkSoft: Color(0xFF2A2050),
  ),
  teal(
    'Teal',
    lightAccent: Color(0xFF08706A),
    lightInk: Color(0xFFFFFFFF),
    lightSoft: Color(0xFFD4EEEB),
    darkAccent: Color(0xFF5EE6DB),
    darkInk: Color(0xFF031A18),
    darkSoft: Color(0xFF0E3834),
  );

  const AccentChoice(
    this.label, {
    required this.lightAccent,
    required this.lightInk,
    required this.lightSoft,
    required this.darkAccent,
    required this.darkInk,
    required this.darkSoft,
  });

  final String label;
  final Color lightAccent;
  final Color lightInk;
  final Color lightSoft;
  final Color darkAccent;
  final Color darkInk;
  final Color darkSoft;

  Color accentFor(Brightness brightness) {
    return brightness == Brightness.dark ? darkAccent : lightAccent;
  }

  Color inkFor(Brightness brightness) {
    return brightness == Brightness.dark ? darkInk : lightInk;
  }

  Color softFor(Brightness brightness) {
    return brightness == Brightness.dark ? darkSoft : lightSoft;
  }

  String get storageValue => name;

  static AccentChoice fromStorage(String? value) {
    for (final choice in values) {
      if (choice.name == value) return choice;
    }
    return AccentChoice.green;
  }
}
