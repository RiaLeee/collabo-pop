import 'package:flutter/material.dart';

enum CollabTheme {
  limeLight,
  limeDark,
  pinkLight,
  pinkDark,
  cyanLight,
  cyanDark,
  purpleLight,
  purpleDark;

  String get label => switch (this) {
    limeLight => '라임 + 화이트',
    limeDark => '라임 + 블랙',
    pinkLight => '핑크 + 화이트',
    pinkDark => '핑크 + 블랙',
    cyanLight => '시안 + 화이트',
    cyanDark => '시안 + 블랙',
    purpleLight => '퍼플 + 화이트',
    purpleDark => '퍼플 + 블랙',
  };

  bool get isDark => name.endsWith('Dark');

  /// Neon accent color for this theme (used in theme picker preview)
  Color get accentColor => switch (this) {
    limeLight || limeDark => AppColors.neonLime,
    pinkLight || pinkDark => AppColors.neonPink,
    cyanLight || cyanDark => AppColors.neonCyan,
    purpleLight || purpleDark => AppColors.neonPurple,
  };
}

class AppColors extends ThemeExtension<AppColors> {
  final Color background;
  final Color card;
  final Color cardLight;
  final Color accent;
  final Color white; // primary text color
  final Color grey;
  final Color greyLight;
  final Color red;
  final Color divider;

  const AppColors({
    required this.background,
    required this.card,
    required this.cardLight,
    required this.accent,
    required this.white,
    required this.grey,
    required this.greyLight,
    required this.red,
    required this.divider,
  });

  // Brand colors — neon (dark backgrounds)
  static const neonLime = Color(0xFFC8FF00);
  static const neonPink = Color(0xFFFF6B9D);
  static const neonCyan = Color(0xFF00D4FF);
  static const neonPurple = Color(0xFFA855F7);

  // Brand colors — muted (light backgrounds, slightly toned down from neon)
  static const mutedLime = Color(0xFFA3D900);
  static const mutedPink = Color(0xFFF55A8D);
  static const mutedCyan = Color(0xFF00BBE0);
  static const mutedPurple = Color(0xFF9645E0);

  // Get logo colors based on brightness
  static List<Color> logoColors(bool isDark) => isDark
      ? const [neonLime, neonPink, neonCyan, neonPurple]
      : const [mutedLime, mutedPink, mutedCyan, mutedPurple];

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>()!;

  // --- Shared base colors ---
  static const _lBg = Color(0xFFFFFFFF);
  static const _lCard = Color(0xFFF5F5F5);
  static const _lCardL = Color(0xFFEEEEEE);
  static const _lText = Color(0xFF111111);
  static const _lGrey = Color(0xFF888888);
  static const _lGreyL = Color(0xFF666666);
  static const _lDiv = Color(0xFFE0E0E0);

  static const _dBg = Color(0xFF0D0D0D);
  static const _dCard = Color(0xFF1A1A1A);
  static const _dCardL = Color(0xFF242424);
  static const _dText = Color(0xFFFFFFFF);
  static const _dGrey = Color(0xFF888888);
  static const _dGreyL = Color(0xFFAAAAAA);
  static const _dDiv = Color(0xFF2A2A2A);

  static const _commonRed = Color(0xFFFF4444);

  // --- Theme presets ---

  static const limeLight = AppColors(
    background: _lBg, card: _lCard, cardLight: _lCardL, accent: mutedLime,
    white: _lText, grey: _lGrey, greyLight: _lGreyL, red: _commonRed, divider: _lDiv,
  );
  static const limeDark = AppColors(
    background: _dBg, card: _dCard, cardLight: _dCardL, accent: neonLime,
    white: _dText, grey: _dGrey, greyLight: _dGreyL, red: _commonRed, divider: _dDiv,
  );
  static const pinkLight = AppColors(
    background: _lBg, card: _lCard, cardLight: _lCardL, accent: mutedPink,
    white: _lText, grey: _lGrey, greyLight: _lGreyL, red: _commonRed, divider: _lDiv,
  );
  static const pinkDark = AppColors(
    background: _dBg, card: _dCard, cardLight: _dCardL, accent: neonPink,
    white: _dText, grey: _dGrey, greyLight: _dGreyL, red: _commonRed, divider: _dDiv,
  );
  static const cyanLight = AppColors(
    background: _lBg, card: _lCard, cardLight: _lCardL, accent: mutedCyan,
    white: _lText, grey: _lGrey, greyLight: _lGreyL, red: _commonRed, divider: _lDiv,
  );
  static const cyanDark = AppColors(
    background: _dBg, card: _dCard, cardLight: _dCardL, accent: neonCyan,
    white: _dText, grey: _dGrey, greyLight: _dGreyL, red: _commonRed, divider: _dDiv,
  );
  static const purpleLight = AppColors(
    background: _lBg, card: _lCard, cardLight: _lCardL, accent: mutedPurple,
    white: _lText, grey: _lGrey, greyLight: _lGreyL, red: _commonRed, divider: _lDiv,
  );
  static const purpleDark = AppColors(
    background: _dBg, card: _dCard, cardLight: _dCardL, accent: neonPurple,
    white: _dText, grey: _dGrey, greyLight: _dGreyL, red: _commonRed, divider: _dDiv,
  );

  static AppColors fromTheme(CollabTheme theme) => switch (theme) {
    CollabTheme.limeLight => limeLight,
    CollabTheme.limeDark => limeDark,
    CollabTheme.pinkLight => pinkLight,
    CollabTheme.pinkDark => pinkDark,
    CollabTheme.cyanLight => cyanLight,
    CollabTheme.cyanDark => cyanDark,
    CollabTheme.purpleLight => purpleLight,
    CollabTheme.purpleDark => purpleDark,
  };

  @override
  AppColors copyWith({
    Color? background, Color? card, Color? cardLight, Color? accent,
    Color? white, Color? grey, Color? greyLight, Color? red, Color? divider,
  }) {
    return AppColors(
      background: background ?? this.background,
      card: card ?? this.card,
      cardLight: cardLight ?? this.cardLight,
      accent: accent ?? this.accent,
      white: white ?? this.white,
      grey: grey ?? this.grey,
      greyLight: greyLight ?? this.greyLight,
      red: red ?? this.red,
      divider: divider ?? this.divider,
    );
  }

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardLight: Color.lerp(cardLight, other.cardLight, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      white: Color.lerp(white, other.white, t)!,
      grey: Color.lerp(grey, other.grey, t)!,
      greyLight: Color.lerp(greyLight, other.greyLight, t)!,
      red: Color.lerp(red, other.red, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
    );
  }
}
