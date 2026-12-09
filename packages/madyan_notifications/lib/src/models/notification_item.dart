import 'package:flutter/foundation.dart';

/// One row in the notification centre, whatever produced it.
@immutable
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.createdAt,
    this.readAt,
    this.refId,
    this.source = 'server',
  });

  /// Stable id. Two sources must not share ids, so prefix them.
  final String id;

  /// Free-form kind ('report_reply', 'announcement', 'reminder', ...). The app
  /// maps it to an icon and a label; the package never interprets it.
  final String kind;

  final String title;
  final String body;
  final DateTime createdAt;

  /// When the user read it; null while unread.
  final DateTime? readAt;

  /// What the notification is about (a report id, an announcement id), so the
  /// host can open the right screen.
  final String? refId;

  /// Which source produced it ('server', 'device', ...).
  final String source;

  bool get isRead => readAt != null;

  NotificationItem asRead(DateTime at) => NotificationItem(
        id: id,
        kind: kind,
        title: title,
        body: body,
        createdAt: createdAt,
        readAt: readAt ?? at,
        refId: refId,
        source: source,
      );

  /// Parses a row shaped like the SQL in the README. Every column but `id` may
  /// be null, because a server row can be older than the schema.
  static NotificationItem fromJson(
    Map<String, dynamic> json, {
    String source = 'server',
  }) =>
      NotificationItem(
        id: '${json['id']}',
        kind: json['kind'] as String? ?? '',
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        createdAt: DateTime.tryParse('${json['created_at'] ?? ''}') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        readAt: DateTime.tryParse('${json['read_at'] ?? ''}'),
        refId: json['ref_id'] as String?,
        source: source,
      );

  @override
  bool operator ==(Object other) =>
      other is NotificationItem &&
      other.id == id &&
      other.source == source &&
      other.readAt == readAt;

  @override
  int get hashCode => Object.hash(id, source, readAt);
}
