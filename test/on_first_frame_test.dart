import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_grid/golden_grid.dart';

void main() {
  testWidgets('the action runs once, after the first frame, with the child drawn', (tester) async {
    var runs = 0;
    Widget frame() => Directionality(
      textDirection: TextDirection.ltr,
      child: OnFirstFrame(action: (_) => runs++, child: const Text('Child')),
    );

    await tester.pumpWidget(frame());
    expect(find.text('Child'), findsOneWidget);
    expect(runs, 1);

    await tester.pumpWidget(frame());
    expect(runs, 1);
  });
}
