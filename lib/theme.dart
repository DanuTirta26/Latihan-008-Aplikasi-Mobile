import 'package:flutter/material.dart';

const purple = Color(0xFF1DAA61); // warna utama (hijau)
const navy = Color(0xFF0B5E3C);

final appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: purple).copyWith(
    primary: purple,
    onPrimary: Colors.white,
    secondaryContainer: const Color(0xFFD9FDD3),
    onSecondaryContainer: const Color(0xFF15603E),
    surface: Colors.white,
    onSurface: const Color(0xFF111B21),
  ),
  navigationRailTheme: const NavigationRailThemeData(
    backgroundColor: Color(0xFFF7F5F3),
    indicatorColor: Color(0xFFD9FDD3),
  ),
  navigationBarTheme: const NavigationBarThemeData(
    backgroundColor: Color(0xFFF7F5F3),
    indicatorColor: Color(0xFFD9FDD3),
  ),
  scaffoldBackgroundColor: Colors.white,
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.white,
    foregroundColor: Color(0xFF111B21),
    centerTitle: false,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    contentPadding: const EdgeInsets.all(16),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(minimumSize: const Size(160, 52)),
  ),
);

/// HP: penuh. Laptop: konten di tengah, lebar maksimal 720.
Widget responsiveFrame(BuildContext context, Widget? child) {
  final media = MediaQuery.of(context);
  final width = media.size.width > 720 ? 720.0 : media.size.width;
  return ColoredBox(
    color: const Color(0xFFEDEAE6),
    child: Center(
      child: SizedBox(
        width: width,
        child: MediaQuery(
          data: media.copyWith(size: Size(width, media.size.height)),
          child: child!,
        ),
      ),
    ),
  );
}
