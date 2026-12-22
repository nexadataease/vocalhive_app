import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocalhive/shared/widgets/app_button.dart';
import 'package:vocalhive/shared/widgets/app_checkbox.dart';

void main() {
  testWidgets('AppButton shows its label and calls onPressed', (tester) async {
    var taps = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppButton(label: 'Log In', onPressed: () => taps++),
        ),
      ),
    );

    expect(find.text('Log In'), findsOneWidget);
    await tester.tap(find.text('Log In'));
    expect(taps, 1);
  });

  testWidgets('AppCheckbox toggles its value', (tester) async {
    var value = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => AppCheckbox(
              value: value,
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(AppCheckbox));
    await tester.pump();
    expect(value, isTrue);
  });
}
