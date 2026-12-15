import 'package:flutter/material.dart';

/// Curated accent themes. Storage keys are preserved; display names follow the
/// Horizon palette (the green key is shown as Mint).
enum AccentChoice {
  green(
    'Mint',
    lightAccent: Color(0xFF11795B),
    lightInk: Color(0xFFFFFFFF),
    lightSoft: Color(0xFFD6ECE5),
    darkAccent: Color(0xFF6BE8BE),
    darkInk: Color(0xFF042119),
    darkSoft: Color(0xFF103329),
  ),
  blue(
    'Sky',
    lightAccent: Color(0xFF1F5FD1),
    lightInk: Color(0xFFFFFFFF),
    lightSoft: Color(0xFFD9E7FF),
    darkAccent: Color(0xFF74B9FF),
    darkInk: Color(0xFF041528),
    darkSoft: Color(0xFF11263D),
  ),
  amber(
    'Amber',
    lightAccent: Color(0xFF9A5C00),
    lightInk: Color(0xFFFFFFFF),
    lightSoft: Color(0xFFF6E5C5),
    darkAccent: Color(0xFFFFB55C),
    darkInk: Color(0xFF241302),
    darkSoft: Color(0xFF3B2810),
  ),
  rose(
    'Rose',
    lightAccent: Color(0xFFA82B55),
    lightInk: Color(0xFFFFFFFF),
    lightSoft: Color(0xFFF7DCE4),
    darkAccent: Color(0xFFFF8CA8),
    darkInk: Color(0xFF2B0612),
    darkSoft: Color(0xFF3E1A26),
  ),
  violet(
    'Violet',
    lightAccent: Color(0xFF5C38C0),
    lightInk: Color(0xFFFFFFFF),
    lightSoft: Color(0xFFE5DEFC),
    darkAccent: Color(0xFFB7A4FF),
    darkInk: Color(0xFF12082F),
    darkSoft: Color(0xFF291E4C),
  ),
  teal(
    'Teal',
    lightAccent: Color(0xFF086861),
    lightInk: Color(0xFFFFFFFF),
    lightSoft: Color(0xFFD2ECE9),
    darkAccent: Color(0xFF5CE0D6),
    darkInk: Color(0xFF031816),
    darkSoft: Color(0xFF0F3632),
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
