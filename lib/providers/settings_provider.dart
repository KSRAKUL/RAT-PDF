import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_colors.dart';

/// Overridden in `main` once the preferences are loaded.
final preferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('preferencesProvider is not overridden'),
);

/// Light by default. The choice is remembered between launches.
final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() =>
      ThemeMode.values
          .asNameMap()[ref.watch(preferencesProvider).getString(_key)] ??
      ThemeMode.light;

  void select(ThemeMode mode) {
    state = mode;
    ref.read(preferencesProvider).setString(_key, mode.name);
  }
}

/// Accent colour, remembered between launches.
final accentProvider =
    NotifierProvider<AccentNotifier, AppAccent>(AccentNotifier.new);

class AccentNotifier extends Notifier<AppAccent> {
  static const _key = 'accent';

  @override
  AppAccent build() =>
      AppAccent.values
          .asNameMap()[ref.watch(preferencesProvider).getString(_key)] ??
      AppAccent.ratRed;

  void select(AppAccent accent) {
    state = accent;
    ref.read(preferencesProvider).setString(_key, accent.name);
  }
}

/// Whether the one-time storage location question still has to be asked.
final storagePromptProvider =
    NotifierProvider<StoragePromptNotifier, bool>(StoragePromptNotifier.new);

class StoragePromptNotifier extends Notifier<bool> {
  static const _key = 'storage_prompt_done';

  @override
  bool build() => !(ref.watch(preferencesProvider).getBool(_key) ?? false);

  void markDone() {
    state = false;
    ref.read(preferencesProvider).setBool(_key, true);
  }
}
