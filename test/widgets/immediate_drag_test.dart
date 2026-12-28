import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ratpdf/core/widgets/immediate_drag.dart';

void main() {
  testWidgets('small vertical drags work inside a scrolling list',
      (tester) async {
    var moved = Offset.zero;
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ListView(
          controller: scroll,
          children: [
            ImmediateDrag(
              onMove: (_, delta) => moved += delta,
              child: const SizedBox(height: 300, key: Key('target')),
            ),
            const SizedBox(height: 2000),
          ],
        ),
      ),
    );

    await tester.drag(find.byKey(const Key('target')), const Offset(3, 6));
    await tester.drag(find.byKey(const Key('target')), const Offset(0, -80));
    await tester.pump();

    expect(moved, const Offset(3, -74));
    expect(scroll.offset, 0);
  });
}
