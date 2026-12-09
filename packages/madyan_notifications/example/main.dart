import 'package:material_ui/material_ui.dart';
import 'package:madyan_notifications/madyan_notifications.dart';

/// Runs against an in-memory source, so the example needs no backend.
class MemorySource implements NotificationsSource {
  MemorySource(this._rows);

  final List<NotificationItem> _rows;

  @override
  String get id => 'memory';

  @override
  Future<void> sync() async {}

  @override
  Future<List<NotificationItem>> fetch({int limit = 50}) async => _rows;

  @override
  Future<void> markAllRead() async {
    for (var i = 0; i < _rows.length; i++) {
      _rows[i] = _rows[i].asRead(DateTime.now());
    }
  }
}

Future<void> main() async {
  final source = MemorySource([
    NotificationItem(
      id: 'a1',
      kind: 'announcement',
      title: 'إعلان',
      body: 'نسخة جديدة متاحة النهاردة.',
      createdAt: DateTime.now(),
    ),
  ]);
  final store = NotificationsStore(server: source);
  await store.refresh();
  runApp(ExampleApp(store: store));
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key, required this.store});

  final NotificationsStore store;

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      appBar: AppBar(
        title: const Text('madyan_notifications'),
        actions: [
          ListenableBuilder(
            listenable: store,
            builder: (context, _) => NotificationBell(unread: store.unread),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            NotificationsList(
              items: store.items,
              loading: store.loading,
              error: store.error,
              onRetry: store.refresh,
              iconFor: (_) => Icons.campaign_outlined,
              timeLabel: (item) => item.createdAt.toIso8601String(),
            ),
          ],
        ),
      ),
    ),
  );
}
