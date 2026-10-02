import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/core/widgets/nav_bar_top.dart';
import 'package:sellune/core/widgets/swipe_back_region.dart';

void main() {
  testWidgets('edge swipe uses current step back action once', (tester) async {
    var step = 3;
    await tester.pumpWidget(MaterialApp(home: StatefulBuilder(builder: (context, setState) =>
      SwipeBackRegion(child: Scaffold(body: Column(children: [
        NavBarTop(title: '단계 $step', onBack: () => setState(() => step--)),
        const Expanded(child: SizedBox.expand()),
      ]))),
    )));
    await tester.dragFrom(const Offset(5, 200), const Offset(160, 0));
    await tester.pumpAndSettle();
    expect(step, 2);
    expect(find.text('단계 2'), findsOneWidget);
    await tester.dragFrom(const Offset(100, 200), const Offset(160, 0));
    await tester.pumpAndSettle();
    expect(step, 2);
    await tester.dragFrom(const Offset(5, 200), const Offset(30, 0));
    await tester.pumpAndSettle();
    expect(step, 2);
    await tester.dragFrom(const Offset(5, 200), const Offset(160, 0));
    await tester.pumpAndSettle();
    expect(step, 1);
  });
  testWidgets('edge swipe pops a pushed page once', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) =>
      Scaffold(body: TextButton(onPressed: () => Navigator.of(context).push(
        PageRouteBuilder(pageBuilder: (context, _, _) => SwipeBackRegion(child: Scaffold(body:
          NavBarTop(title: '상세', onBack: () => Navigator.of(context).pop()),
        ))),
      ), child: const Text('열기'))),
    )));
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    await tester.dragFrom(const Offset(5, 200), const Offset(160, 0));
    await tester.pumpAndSettle();
    expect(find.text('열기'), findsOneWidget);
    expect(find.text('상세'), findsNothing);
  });
}
