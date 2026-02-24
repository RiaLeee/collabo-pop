import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../ui/theme/app_colors.dart';

final themeProvider = NotifierProvider<ThemeNotifier, CollabTheme>(
  ThemeNotifier.new,
);

class ThemeNotifier extends Notifier<CollabTheme> {
  /// Last persisted theme (to revert preview).
  CollabTheme _saved = CollabTheme.limeLight;

  @override
  CollabTheme build() {
    _load();
    return CollabTheme.limeLight;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('theme') ?? 'limeLight';
    final theme = CollabTheme.values.firstWhere(
      (t) => t.name == name,
      orElse: () => CollabTheme.limeLight,
    );
    _saved = theme;
    state = theme;
  }

  /// Immediately apply theme + persist.
  Future<void> setTheme(CollabTheme theme) async {
    _saved = theme;
    state = theme;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', theme.name);
  }

  /// Preview without saving — UI updates instantly.
  void preview(CollabTheme theme) {
    state = theme;
  }

  /// Persist the currently previewed theme.
  Future<void> apply() async {
    _saved = state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', state.name);
  }

  /// Revert to the last saved theme (cancel preview).
  void revert() {
    state = _saved;
  }
}
