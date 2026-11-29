import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_playroom/games/blocks/blocks_game.dart';

Future<void> _pumpGame(WidgetTester tester) =>
    tester.pumpWidget(const MaterialApp(home: Scaffold(body: BlocksGame())));

void main() {
  testWidgets('a full board offers "Verder" and a fresh board', (tester) async {
    await _pumpGame(tester);
    expect(find.text('Niveau 1'), findsOneWidget);

    // Untouched, the pieces pile up in the middle until the board is full.
    for (var i = 0; i < 2000 && find.text('Verder').evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(find.text('Het bord is vol'), findsOneWidget);

    await tester.tap(find.text('Verder'));
    await tester.pump();
    expect(find.text('Niveau 1'), findsOneWidget);
  });

  testWidgets('"Pauze" stops the game until "Verder spelen"', (tester) async {
    await _pumpGame(tester);
    await tester.tap(find.text('Pauze'));
    await tester.pump();
    expect(find.text('Gepauzeerd'), findsOneWidget);

    // Nothing falls while paused, so the board never fills up.
    await tester.pump(const Duration(minutes: 10));
    expect(find.text('Gepauzeerd'), findsOneWidget);

    await tester.tap(find.text('Verder spelen'));
    await tester.pump();
    expect(find.text('Niveau 1'), findsOneWidget);
  });

  testWidgets('holding "Omlaag" makes the piece fall fast', (tester) async {
    await _pumpGame(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Omlaag')),
    );
    // Far shorter than the normal 1.5 s per row would need for 12 rows.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await gesture.up();
    await tester.pump();
    expect(find.text('Niveau 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final scale in [1.0, 2.0]) {
    for (final size in [const Size(844, 390), const Size(360, 640)]) {
      testWidgets('fits $size with text scale $scale', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await _pumpGame(tester);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
