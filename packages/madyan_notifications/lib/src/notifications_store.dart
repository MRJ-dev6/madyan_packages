import 'package:flutter/foundation.dart';

import 'models/notification_item.dart';
import 'sources/notifications_source.dart';

/// Merges one server source and any number of local sources into a single
/// list, newest first, and keeps the unread count for the bell.
///
/// A failing local source never empties the list; a failing server source is
/// reported through [error] while whatever loaded still shows.
class NotificationsStore extends ChangeNotifier {
  NotificationsStore({this.server, this.deviceSources = const []});

  final NotificationsSource? server;
  final List<NotificationsSource> deviceSources;

  List<NotificationItem> _items = const [];
  bool _loading = false;
  Object? _error;
  bool _disposed = false;

  List<NotificationItem> get items => _items;
  bool get loading => _loading;
  Object? get error => _error;
  int get unread => _items.where((i) => !i.isRead).length;

  List<NotificationsSource> get _sources => [
        if (server != null) server!,
        ...deviceSources,
      ];

  Future<void> refresh({int limit = 50}) async {
    _loading = true;
    _error = null;
    _notify();
    final merged = <NotificationItem>[];
    Object? failure;
    for (final source in _sources) {
      try {
        await source.sync();
        merged.addAll(await source.fetch(limit: limit));
      } catch (e) {
        // Only the server failing is worth telling the user about; a device
        // source that breaks should not hide the rest of the list.
        if (identical(source, server)) failure = e;
      }
    }
    merged.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _items = List.unmodifiable(merged);
    _loading = false;
    _error = failure;
    _notify();
  }

  /// Flips the list to read first (so the badge clears at once) and then tells
  /// every source; a source that refuses keeps its rows unread on the server.
  Future<void> markAllRead() async {
    final now = DateTime.now();
    _items = List.unmodifiable([
      for (final item in _items) item.isRead ? item : item.asRead(now),
    ]);
    _notify();
    for (final source in _sources) {
      try {
        await source.markAllRead();
      } catch (_) {
        // Best effort: the next refresh shows the truth.
      }
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
