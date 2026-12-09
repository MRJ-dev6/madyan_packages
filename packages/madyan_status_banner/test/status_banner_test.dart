import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madyan_status_banner/madyan_status_banner.dart';

/// A host that mirrors real use: the banner floats in an overlay above the
/// page, so folding it must not move anything underneath.
class _Host extends StatelessWidget {
  const _Host({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) => MaterialApp(
        home: Stack(
          children: [
            const Positioned.fill(child: Center(child: Text('page'))),
            PositionedDirectional(
              top: 0,
              start: 0,
              end: 0,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: StatusBanner(
                    active: active,
                    icon: Icons.wifi_off_rounded,
                    message: 'no connection yet',
                    actionLabel: 'retry',
                    onAction: () {},
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}

/// Flip `active` without rebuilding the host, the way a real state source does.
class _Driver extends StatefulWidget {
  const _Driver();

  @override
  State<_Driver> createState() => _DriverState();
}

class _DriverState extends State<_Driver> {
  bool _active = false;

  @override
  Widget build(BuildContext context) => MaterialApp(
        home: Column(
          children: [
            TextButton(
              onPressed: () => setState(() => _active = !_active),
              child: const Text('toggle'),
            ),
            Expanded(child: _Host(active: _active)),
          ],
        ),
      );
}

final _strip = find.text('no connection yet');
final _chip = find.byIcon(Icons.wifi_off_rounded);

void main() {
  testWidgets('stays hidden while inactive', (tester) async {
    await tester.pumpWidget(const _Host(active: false));
    expect(_strip, findsNothing);
    expect(_chip, findsNothing);
  });

  testWidgets('opens already-on and folds after showFor', (tester) async {
    await tester.pumpWidget(const _Host(active: true));
    await tester.pump();
    expect(_strip, findsOneWidget);

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(_strip, findsNothing);
    expect(_chip, findsOneWidget);
  });

  testWidgets('the chip reopens it and it stays until dismissed', (
    tester,
  ) async {
    await tester.pumpWidget(const _Host(active: true));
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(_chip, findsOneWidget);

    await tester.tap(_chip);
    await tester.pumpAndSettle();
    expect(_strip, findsOneWidget);

    await tester.pump(const Duration(minutes: 5));
    await tester.pumpAndSettle();
    expect(_strip, findsOneWidget);
  });

  testWidgets('tapping the strip folds it and reports the fold', (
    tester,
  ) async {
    var folded = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: StatusBanner(
          active: true,
          icon: Icons.wifi_off_rounded,
          message: 'no connection yet',
          onFold: () => folded++,
        ),
      ),
    );
    await tester.pump();

    await tester.tap(_strip);
    await tester.pumpAndSettle();

    expect(_strip, findsNothing);
    expect(_chip, findsOneWidget);
    expect(folded, 1);
  });

  testWidgets('never reopens on a timer while the condition stays on', (
    tester,
  ) async {
    await tester.pumpWidget(const _Host(active: true));
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(hours: 1));
    await tester.pumpAndSettle();

    expect(_strip, findsNothing);
    expect(_chip, findsOneWidget);
  });

  testWidgets('a new turn-on opens it again', (tester) async {
    await tester.pumpWidget(const _Driver());
    await tester.tap(find.text('toggle'));
    await tester.pumpAndSettle();
    expect(_strip, findsOneWidget);

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(_chip, findsOneWidget);

    // off, then on again: that is a real change, so it speaks up.
    await tester.tap(find.text('toggle'));
    await tester.pumpAndSettle();
    expect(_strip, findsNothing);

    await tester.tap(find.text('toggle'));
    await tester.pumpAndSettle();
    expect(_strip, findsOneWidget);
  });

  testWidgets('turning the condition off hides both forms', (tester) async {
    await tester.pumpWidget(const _Driver());
    await tester.tap(find.text('toggle'));
    await tester.pumpAndSettle();
    expect(_strip, findsOneWidget);

    await tester.tap(find.text('toggle'));
    await tester.pumpAndSettle();
    expect(_strip, findsNothing);
    expect(_chip, findsNothing);
  });

  testWidgets('the retry action fires without folding the strip', (
    tester,
  ) async {
    var retried = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: StatusBanner(
          active: true,
          icon: Icons.wifi_off_rounded,
          message: 'no connection yet',
          actionLabel: 'retry',
          onAction: () => retried++,
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('retry'));
    await tester.pumpAndSettle();

    expect(retried, 1);
    expect(_strip, findsOneWidget);
  });

  testWidgets('folding it moves nothing else on the page', (tester) async {
    await tester.pumpWidget(const _Host(active: true));
    await tester.pump();
    final before = tester.getRect(find.text('page'));

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    final after = tester.getRect(find.text('page'));

    expect(_chip, findsOneWidget);
    expect(after, before);
  });
}
