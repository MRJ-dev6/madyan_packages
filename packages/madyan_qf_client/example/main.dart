import 'package:material_ui/material_ui.dart';
import 'package:madyan_qf_client/madyan_qf_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const ExampleApp());

/// Looks up one tafsir and prints what came back. Run with `flutter run`.
class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  Future<String> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final qf = QfClient(prefs, baseUrl: 'https://api.quran.com/api/v4');
    try {
      final t = await qf.tafsir(926, 1, 1);
      return '${t.name}\n\n${t.text}';
    } on QfException catch (e) {
      return 'failed: ${e.kind} ${e.detail}';
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      appBar: AppBar(title: const Text('madyan_qf_client')),
      body: FutureBuilder<String>(
        future: _load(),
        builder: (c, s) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Text(
            s.data ?? (s.hasError ? '${s.error}' : 'loading…'),
            textDirection: TextDirection.rtl,
          ),
        ),
      ),
    ),
  );
}
