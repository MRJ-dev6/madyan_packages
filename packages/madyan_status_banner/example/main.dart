import 'package:material_ui/material_ui.dart';
import 'package:madyan_status_banner/madyan_status_banner.dart';

void main() => runApp(const ExampleApp());

/// Flip the switch: the banner behaves exactly as it would on a real
/// connection loss, without any connectivity plugin.
class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  bool _offline = false;

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      appBar: AppBar(
        title: const Text('madyan_status_banner'),
        actions: [
          Switch(
            value: _offline,
            onChanged: (v) => setState(() => _offline = v),
          ),
        ],
      ),
      body: Stack(
        children: [
          const Center(child: Text('The page stays exactly here.')),
          PositionedDirectional(
            top: 0,
            start: 0,
            end: 0,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: StatusBanner(
                  active: _offline,
                  icon: Icons.wifi_off_rounded,
                  message: 'No internet — local features still work.',
                  actionLabel: 'Retry',
                  onAction: () {},
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
