import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData from(CollabTheme theme) {
    final colors = AppColors.fromTheme(theme);
    final isDark = theme.isDark;

    return ThemeData(
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: colors.background,
      fontFamily: 'Pretendard',
      extensions: [colors],
      colorScheme: isDark
          ? ColorScheme.dark(
              primary: colors.accent,
              surface: colors.card,
              onPrimary: colors.background,
              onSurface: colors.white,
            )
          : ColorScheme.light(
              primary: colors.accent,
              surface: colors.card,
              onPrimary: colors.background,
              onSurface: colors.white,
            ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        elevation: 0,
        centerTitle: false,
        foregroundColor: colors.white,
        iconTheme: IconThemeData(color: colors.white),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colors.background,
        selectedItemColor: colors.accent,
        unselectedItemColor: colors.grey,
      ),
      cardTheme: CardThemeData(
        color: colors.card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.card,
        selectedColor: colors.accent,
        labelStyle: TextStyle(color: colors.white, fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide.none,
      ),
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: colors.white),
        bodyMedium: TextStyle(color: colors.white),
        bodySmall: TextStyle(color: colors.grey),
      ),
      iconTheme: IconThemeData(color: colors.white),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.card,
        contentTextStyle: TextStyle(color: colors.white),
      ),
    );
  }
}
