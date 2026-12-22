import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_game_no_ads/app.dart';
import 'package:ludo_game_no_ads/core/constants.dart';
import 'package:ludo_game_no_ads/core/game_palette.dart';
import 'package:ludo_game_no_ads/state/providers/dark_mode_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<SharedPreferences> launch(
    WidgetTester tester,
    Map<String, Object> saved,
  ) async {
    SharedPreferences.setMockInitialValues(saved);
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const LudoApp(),
      ),
    );
    await tester.pump(TimingConstants.splashHold);
    await tester.pumpAndSettle();
    return prefs;
  }

  GamePalette paletteAt(WidgetTester tester, Finder finder) =>
      GamePalette.of(tester.element(finder));

  testWidgets('settings switch turns dark mode on and off', (tester) async {
    final prefs = await launch(tester, {});
    await tester.tap(find.text('SETTINGS'));
    await tester.pumpAndSettle();
    final tile = find.text('Dark mode');
    expect(paletteAt(tester, tile).panel, GamePalette.classic.panel);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(paletteAt(tester, tile).panel, GamePalette.dark.panel);
    expect(prefs.getBool(DarkModeNotifier.key), isTrue);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(paletteAt(tester, tile).panel, GamePalette.classic.panel);
    expect(prefs.getBool(DarkModeNotifier.key), isFalse);
  });

  testWidgets('dark mode is remembered on the next launch', (tester) async {
    await launch(tester, {DarkModeNotifier.key: true});
    expect(
      paletteAt(tester, find.text('SETTINGS')).panel,
      GamePalette.dark.panel,
    );
  });

  testWidgets('settings fits a small phone with the keyboard open', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.reset);
    await launch(tester, {});
    await tester.tap(find.text('SETTINGS'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
