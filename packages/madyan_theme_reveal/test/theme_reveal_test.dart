import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:madyan_theme_reveal/madyan_theme_reveal.dart';

ThemeData _theme(Brightness brightness) => ThemeData(
  useMaterial3: true,
  brightness: brightness,
  colorSchemeSeed: Colors.amber,
);

void main() {
  testWidgets('the new theme is applied and the switch settles', (
    tester,
  ) async {
    final dark = _theme(Brightness.dark);
    final light = _theme(Brightness.light);
    ThemeData? shown = dark;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return ThemeReveal(
              target: shown!,
              builder: (context, child) => Theme(
                data: shown!,
                child: Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed: () => setState(() {
                        shown = shown == dark ? light : dark;
                      }),
                      child: const Text('switch'),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );

    expect(tester.widget<Theme>(find.byType(Theme).last).data.brightness,
        Brightness.dark);
    await tester.tap(find.text('switch'));
    await tester.pumpAndSettle();
    expect(tester.widget<Theme>(find.byType(Theme).last).data.brightness,
        Brightness.light);
  });
}
