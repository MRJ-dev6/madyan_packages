import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:madyan_notifications/madyan_notifications.dart';
import 'package:material_ui/material_ui.dart';

NotificationItem _item(String id, {DateTime? created, bool read = false}) =>
    NotificationItem(
      id: id,
      kind: 'announcement',
      title: 'title $id',
      body: 'body $id',
      createdAt: created ?? DateTime(2026, 12, 5, 10),
      readAt: read ? DateTime(2026, 12, 5, 11) : null,
    );

/// A source that records calls and returns fixed rows.
class _FakeSource implements NotificationsSource {
  _FakeSource(this.id, this.rows, {this.fail = false});

  @override
  final String id;
  final List<NotificationItem> rows;
  final bool fail;

  int syncs = 0;
  int fetches = 0;
  int marked = 0;

  @override
  Future<void> sync() async {
    syncs++;
    if (fail) throw const NotificationsException(500);
  }

  @override
  Future<List<NotificationItem>> fetch({int limit = 50}) async {
    fetches++;
    if (fail) throw const NotificationsException(500);
    return rows;
  }

  @override
  Future<void> markAllRead() async => marked++;
}

/// Marks read by refusing, to prove the local flip still happens.
class _RefusingSource implements NotificationsSource {
  _RefusingSource(this.rows);

  final List<NotificationItem> rows;

  @override
  String get id => 'server';

  @override
  Future<void> sync() async {}

  @override
  Future<List<NotificationItem>> fetch({int limit = 50}) async => rows;

  @override
  Future<void> markAllRead() async => throw const NotificationsException(403);
}

void main() {
  group('NotificationItem', () {
    test('parses a full row', () {
      final item = NotificationItem.fromJson({
        'id': 'n1',
        'kind': 'report_reply',
        'title': 'ردّ جديد',
        'body': 'شكرًا',
        'created_at': '2026-12-05T10:00:00Z',
        'read_at': null,
        'ref_id': 'r1',
      });
      expect(item.id, 'n1');
      expect(item.kind, 'report_reply');
      expect(item.refId, 'r1');
      expect(item.isRead, isFalse);
      expect(item.createdAt.toUtc(), DateTime.utc(2026, 12, 5, 10));
    });

    test('survives null columns and a missing timestamp', () {
      final item = NotificationItem.fromJson({'id': 'n2'});
      expect(item.title, '');
      expect(item.createdAt.millisecondsSinceEpoch, 0);
      expect(item.isRead, isFalse);
    });

    test('asRead keeps the first read time', () {
      final once = _item('n3').asRead(DateTime(2026, 12, 5, 12));
      final twice = once.asRead(DateTime(2026, 12, 5, 13));
      expect(twice.readAt, DateTime(2026, 12, 5, 12));
    });
  });

  group('SupabaseRestNotificationsSource', () {
    test('claim posts to the rpc, list parses rows, read marks all', () async {
      final calls = <String>[];
      final client = MockClient((request) async {
        calls.add(
          '${request.method} ${request.url.path}'
          '${request.url.query.isEmpty ? '' : '?${request.url.query}'}',
        );
        if (request.url.path.endsWith('/rpc/claim_notifications')) {
          expect(request.headers['Authorization'], 'Bearer token');
          return http.Response('', 204);
        }
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode([
              {
                'id': 'n1',
                'kind': 'announcement',
                'title': 't',
                'body': 'b',
                'created_at': '2026-12-05T10:00:00Z',
                'read_at': null,
                'ref_id': null,
              },
            ]),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        expect(request.method, 'PATCH');
        expect(request.headers['Prefer'], 'return=minimal');
        expect(jsonDecode(request.body), contains('read_at'));
        return http.Response('', 204);
      });

      final source = SupabaseRestNotificationsSource(
        client: client,
        baseUrl: 'https://x.supabase.co/',
        apiKey: 'anon',
        accessToken: () async => 'token',
      );

      await source.sync();
      final rows = await source.fetch(limit: 5);
      await source.markAllRead();

      expect(rows.single.id, 'n1');
      expect(rows.single.source, 'server');
      expect(calls.first, startsWith('POST /rest/v1/rpc/claim_notifications'));
      expect(calls[1], contains('limit=5'));
      expect(calls.last, startsWith('PATCH /rest/v1/notifications'));
    });

    test('throws a typed error on a bad status', () async {
      final source = SupabaseRestNotificationsSource(
        client: MockClient((_) async => http.Response('nope', 500)),
        baseUrl: 'https://x.supabase.co',
        apiKey: 'anon',
        accessToken: () async => 'token',
      );
      expect(() => source.fetch(), throwsA(isA<NotificationsException>()));
    });

    test('throws when signed out', () async {
      final source = SupabaseRestNotificationsSource(
        client: MockClient((_) async => http.Response('[]', 200)),
        baseUrl: 'https://x.supabase.co',
        apiKey: 'anon',
        accessToken: () async => null,
      );
      expect(() => source.fetch(), throwsA(isA<NotificationsAuthRequired>()));
    });
  });

  group('NotificationsStore', () {
    test('merges sources newest first and counts unread', () async {
      final server = _FakeSource('server', [
        _item('a', created: DateTime(2026, 12, 5, 9)),
        _item('b', created: DateTime(2026, 12, 5, 11), read: true),
      ]);
      final device = _FakeSource('device', [
        _item('c', created: DateTime(2026, 12, 5, 10)),
      ]);
      final store = NotificationsStore(server: server, deviceSources: [device]);

      await store.refresh();

      expect(store.items.map((i) => i.id).toList(), ['b', 'c', 'a']);
      expect(store.unread, 2);
      expect(server.syncs, 1);
      expect(device.syncs, 1);
    });

    test('a server failure is reported but device rows still show', () async {
      final store = NotificationsStore(
        server: _FakeSource('server', const [], fail: true),
        deviceSources: [
          _FakeSource('device', [_item('c')]),
        ],
      );

      await store.refresh();

      expect(store.error, isA<NotificationsException>());
      expect(store.items.single.id, 'c');
      expect(store.unread, 1);
    });

    test('markAllRead clears the badge and tells every source', () async {
      final server = _FakeSource('server', [_item('a')]);
      final device = _FakeSource('device', [_item('c')]);
      final store = NotificationsStore(server: server, deviceSources: [device]);
      await store.refresh();
      expect(store.unread, 2);

      await store.markAllRead();

      expect(store.unread, 0);
      expect(store.items.every((i) => i.isRead), isTrue);
      expect(server.marked, 1);
      expect(device.marked, 1);
    });

    test('a source that refuses keeps the list read locally', () async {
      final store = NotificationsStore(
        server: _RefusingSource([_item('a')]),
      );
      await store.refresh();
      await store.markAllRead();
      expect(store.unread, 0);
    });
  });

  group('widgets', () {
    testWidgets('the badge hides at zero and caps at 9+', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: NotificationBell(unread: 0))),
      );
      expect(find.text('0'), findsNothing);

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: NotificationBell(unread: 3))),
      );
      expect(find.text('3'), findsOneWidget);

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: NotificationBell(unread: 12))),
      );
      expect(find.text('9+'), findsOneWidget);
    });

    testWidgets('the list shows rows and reports a tap', (tester) async {
      NotificationItem? opened;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationsList(
              items: [_item('a')],
              onOpen: (i) => opened = i,
              iconFor: (_) => Icons.campaign_outlined,
            ),
          ),
        ),
      );

      expect(find.text('title a'), findsOneWidget);
      await tester.tap(find.text('title a'));
      expect(opened?.id, 'a');
    });

    testWidgets('the list shows the error state and retries', (tester) async {
      var retried = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationsList(
              items: const [],
              error: 'boom',
              onRetry: () => retried++,
            ),
          ),
        ),
      );

      expect(find.text('Could not load notifications'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      expect(retried, 1);
    });

    testWidgets('the list shows the empty state', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: NotificationsList(items: [], emptyTitle: 'Nothing here'),
          ),
        ),
      );
      expect(find.text('Nothing here'), findsOneWidget);
    });
  });
}
