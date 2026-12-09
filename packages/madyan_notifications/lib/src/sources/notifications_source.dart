import '../models/notification_item.dart';

/// Anything that can hand the centre a list of notifications: a server table,
/// a device-local store, a fake in tests.
abstract class NotificationsSource {
  /// Short, stable name, used as [NotificationItem.source] and as the id
  /// prefix so two sources never collide.
  String get id;

  /// Optional server-side step before fetching: materialise rows the user is
  /// owed (a claim), or nothing at all for local sources.
  Future<void> sync();

  /// Newest first.
  Future<List<NotificationItem>> fetch({int limit = 50});

  /// Mark every unread item read.
  Future<void> markAllRead();
}
