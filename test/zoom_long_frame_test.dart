import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zoom_page_route/zoom_page_route.dart';

void main() {
  Widget app() => MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: ZoomSource(
            tag: 'tile',
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                ZoomPageRoute<void>(
                  tag: 'tile',
                  builder: (_) => const Scaffold(body: Text('page')),
                ),
              ),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('a long frame as the page pops costs one frame of the zoom '
      'back, not the whole of it', (tester) async {
    await tester.pumpWidget(app());
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    Navigator.of(tester.element(find.text('page'))).pop();
    await tester.pump();
    // The page under it paints again: one frame takes 600 ms, longer than
    // the whole close.
    await tester.pump(const Duration(milliseconds: 600));
    final route = ModalRoute.of(tester.element(find.text('page')))!;
    expect(route.animation!.status, AnimationStatus.reverse);
    expect(route.animation!.value, greaterThan(0.5));

    // The rest of it plays frame by frame.
    var frames = 0;
    while (find.text('page').evaluate().isNotEmpty && frames < 200) {
      await tester.pump(const Duration(milliseconds: 16));
      frames++;
    }
    expect(frames, greaterThan(10));
    expect(find.text('page'), findsNothing);
  });

  testWidgets('a long frame as the page opens costs one frame of the zoom '
      'in', (tester) async {
    await tester.pumpWidget(app());
    await tester.tap(find.text('go'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final route = ModalRoute.of(tester.element(find.text('page')))!;
    expect(route.animation!.status, AnimationStatus.forward);
    expect(route.animation!.value, lessThan(0.5));
    await tester.pumpAndSettle();
    expect(route.animation!.status, AnimationStatus.completed);
  });
}
