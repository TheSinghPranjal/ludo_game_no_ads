import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in `main`. Null (as in tests) means settings last only for the
/// current run.
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

final darkModeProvider = NotifierProvider<DarkModeNotifier, bool>(
  DarkModeNotifier.new,
);

/// Whether dark mode is on. Off by default, and remembered between launches.
class DarkModeNotifier extends Notifier<bool> {
  static const key = 'dark_mode';

  @override
  bool build() => ref.watch(sharedPreferencesProvider)?.getBool(key) ?? false;

  void set(bool enabled) {
    state = enabled;
    final prefs = ref.read(sharedPreferencesProvider);
    if (prefs != null) {
      unawaited(prefs.setBool(key, enabled));
    }
  }
}
