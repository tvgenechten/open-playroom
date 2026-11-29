import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_playroom/games/blocks/blocks_game.dart';

void main() {
  testWidgets('a full board offers "Verder" and a fresh board', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: BlocksGame())),
    );
    expect(find.text('Niveau 1'), findsOneWidget);

    // Pieces dropped where they spawn pile up in the middle until the board is full.
    for (var i = 0; i < 100 && find.text('Verder').evaluate().isEmpty; i++) {
      await tester.tap(find.byIcon(Icons.arrow_downward));
      await tester.pump();
    }
    expect(find.text('Het bord is vol'), findsOneWidget);

    await tester.tap(find.text('Verder'));
    await tester.pump();
    expect(find.text('Niveau 1'), findsOneWidget);

    // The pieces keep falling by themselves.
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits a landscape phone', (tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: BlocksGame())),
    );
    expect(tester.takeException(), isNull);
  });
}
