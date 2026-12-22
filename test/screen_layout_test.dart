import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_game_no_ads/core/constants.dart';
import 'package:ludo_game_no_ads/screens/game/game_screen.dart';
import 'package:ludo_game_no_ads/screens/home/home_screen.dart';
import 'package:ludo_game_no_ads/screens/hotseat/pass_and_play_setup_screen.dart';
import 'package:ludo_game_no_ads/screens/result/result_screen.dart';
import 'package:ludo_game_no_ads/screens/widgets/dice_widget.dart';
import 'package:ludo_game_no_ads/state/providers/session_provider.dart';

/// Every screen has to stay usable on small phones.
void main() {
  // Logical size, status bar, navigation bar.
  const phones = {
    'small phone, 3-button nav': (Size(360, 640), 24.0, 48.0),
    'budget phone': (Size(360, 740), 28.0, 48.0),
    'Pixel 9a': (Size(411, 923), 52.0, 24.0),
  };

  Future<ProviderContainer> pumpScreen(
    WidgetTester tester,
    (Size, double, double) phone,
    Widget screen, {
    int players = 0,
  }) async {
    final (size, top, bottom) = phone;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.view.padding = FakeViewPadding(top: top, bottom: bottom);
    tester.view.viewPadding = FakeViewPadding(top: top, bottom: bottom);
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    if (players > 0) {
      await container
          .read(sessionProvider.notifier)
          .startPassAndPlay(
            playerCount: players,
            names: [for (var i = 1; i <= players; i++) 'Player $i'],
          );
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: ThemeData(fontFamily: AppFonts.ui),
          home: screen,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    return container;
  }

  Future<void> tearDownGame(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
    await tester.pumpWidget(const SizedBox());
    await container.read(sessionProvider.notifier).leave();
    await tester.pump(const Duration(seconds: 3));
  }

  for (final MapEntry(key: name, value: phone) in phones.entries) {
    testWidgets('home keeps its artwork: $name', (tester) async {
      await pumpScreen(tester, phone, const HomeScreen());
      final hero = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/home/hero.png',
      );
      final slot = tester.getSize(
        find.ancestor(of: hero, matching: find.byType(Center)).first,
      );
      expect(slot.height, greaterThan(130));
    });

    testWidgets('player setup fits four players: $name', (tester) async {
      await pumpScreen(tester, phone, const PassAndPlaySetupScreen());
      expect(find.byType(TextField), findsNWidgets(2));
      await tester.tap(find.text('4'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNWidgets(4));

      final start = tester.getRect(find.text('START GAME'));
      expect(
        tester.getRect(find.byType(TextField).last).bottom,
        lessThanOrEqualTo(start.top),
      );
      expect(
        tester.getRect(find.text('Back')).bottom,
        lessThanOrEqualTo(phone.$1.height - phone.$3),
      );

      // The pencil selects the name, and the field stays above the keyboard.
      await tester.tap(find.byTooltip('Edit Red name'));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      tester.testTextInput.enterText('Asha');
      await tester.pumpAndSettle();
      expect(find.text('Asha'), findsOneWidget);
      expect(
        tester.getRect(find.byType(TextField).last).bottom,
        lessThanOrEqualTo(phone.$1.height - 300),
      );
    });

    testWidgets('game keeps a playable board: $name', (tester) async {
      final container = await pumpScreen(
        tester,
        phone,
        const GameScreen(),
        players: 4,
      );
      final board = tester.getSize(
        find.byWidgetPredicate((w) => w is GameWidget),
      );
      final dice = tester.getRect(find.byType(DiceWidget));
      final safeBottom = phone.$1.height - phone.$3;
      expect(board.width / phone.$1.width, greaterThan(0.7));
      expect(dice.bottom, lessThanOrEqualTo(safeBottom));
      await tearDownGame(tester, container);
    });

    testWidgets('results keep both buttons on screen: $name', (tester) async {
      final container = await pumpScreen(
        tester,
        phone,
        const ResultScreen(),
        players: 4,
      );
      final safeBottom = phone.$1.height - phone.$3;
      expect(
        tester.getRect(find.text('Play Again')).bottom,
        lessThanOrEqualTo(safeBottom),
      );
      expect(
        tester.getRect(find.text('Exit')).bottom,
        lessThanOrEqualTo(safeBottom),
      );
      await tearDownGame(tester, container);
    });
  }
}
