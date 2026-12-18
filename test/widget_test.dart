import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdp_racing_next/core/widgets/tdp_card.dart';

void main() {
  testWidgets('TdpCard renders its content', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: TdpCard(child: Text('TDP Racing test'))),
      ),
    );

    expect(find.text('TDP Racing test'), findsOneWidget);
  });
}
