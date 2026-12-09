import 'package:material_ui/material_ui.dart';

import '../models/notification_item.dart';

/// Colours and type sizes of the list. Every field has a neutral default, so
/// the widget renders on any theme; the host overrides what it cares about.
@immutable
class NotificationsStyle {
  const NotificationsStyle({
    this.tileBackground = const Color(0x14FFFFFF),
    this.tileBorder = const Color(0x33FFFFFF),
    this.unreadDot = const Color(0xFF4CAF7A),
    this.iconColor = const Color(0xFFC5A66A),
    this.titleColor = const Color(0xFFFFFFFF),
    this.bodyColor = const Color(0xCCFFFFFF),
    this.timeColor = const Color(0x99FFFFFF),
    this.mutedColor = const Color(0x99FFFFFF),
    this.radius = 14,
    this.titleSize = 13,
    this.bodySize = 12,
    this.timeSize = 10.5,
  });

  final Color tileBackground;
  final Color tileBorder;
  final Color unreadDot;
  final Color iconColor;
  final Color titleColor;
  final Color bodyColor;
  final Color timeColor;
  final Color mutedColor;
  final double radius;
  final double titleSize;
  final double bodySize;
  final double timeSize;
}

/// One row: kind icon, title, body, time, and a dot while unread.
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.item,
    this.onTap,
    this.icon,
    this.timeLabel,
    this.style = const NotificationsStyle(),
  });

  final NotificationItem item;
  final VoidCallback? onTap;
  final IconData? icon;
  final String? timeLabel;
  final NotificationsStyle style;

  @override
  Widget build(BuildContext context) {
    final unread = !item.isRead;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(style.radius),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: style.tileBackground,
              borderRadius: BorderRadius.circular(style.radius),
              border: Border.all(color: style.tileBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (icon != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(icon, size: 18, color: style.iconColor),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: TextStyle(
                                fontSize: style.titleSize,
                                fontWeight: FontWeight.w700,
                                color: style.titleColor,
                              ),
                            ),
                          ),
                          if (unread)
                            Container(
                              width: 7,
                              height: 7,
                              margin: const EdgeInsetsDirectional.only(
                                start: 6,
                              ),
                              decoration: BoxDecoration(
                                color: style.unreadDot,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      if (item.body.trim().isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          item.body,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: style.bodySize,
                            height: 1.45,
                            color: style.bodyColor,
                          ),
                        ),
                      ],
                      if (timeLabel != null) ...[
                        const SizedBox(height: 5),
                        Text(
                          timeLabel!,
                          style: TextStyle(
                            fontSize: style.timeSize,
                            color: style.timeColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The list with its four states: loading, error, empty, and rows.
class NotificationsList extends StatelessWidget {
  const NotificationsList({
    super.key,
    required this.items,
    this.loading = false,
    this.error,
    this.onRetry,
    this.onOpen,
    this.iconFor,
    this.timeLabel,
    this.emptyTitle = 'Nothing yet',
    this.emptyBody = '',
    this.errorTitle = 'Could not load notifications',
    this.errorBody = '',
    this.retryLabel = 'Retry',
    this.style = const NotificationsStyle(),
  });

  final List<NotificationItem> items;
  final bool loading;
  final Object? error;
  final VoidCallback? onRetry;
  final void Function(NotificationItem item)? onOpen;

  /// Maps an item's kind to an icon; null renders no icon.
  final IconData? Function(String kind)? iconFor;
  final String Function(NotificationItem item)? timeLabel;

  final String emptyTitle;
  final String emptyBody;
  final String errorTitle;
  final String errorBody;
  final String retryLabel;
  final NotificationsStyle style;

  @override
  Widget build(BuildContext context) {
    if (loading && items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (error != null && items.isEmpty) {
      return _Message(
        icon: Icons.cloud_off_rounded,
        title: errorTitle,
        body: errorBody,
        actionLabel: onRetry == null ? null : retryLabel,
        onAction: onRetry,
        style: style,
      );
    }
    if (items.isEmpty) {
      return _Message(
        icon: Icons.notifications_none_rounded,
        title: emptyTitle,
        body: emptyBody,
        style: style,
      );
    }
    return Column(
      children: [
        for (final item in items)
          NotificationTile(
            key: ValueKey('${item.source}:${item.id}'),
            item: item,
            icon: iconFor?.call(item.kind),
            timeLabel: timeLabel?.call(item),
            onTap: onOpen == null ? null : () => onOpen!(item),
            style: style,
          ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.body,
    required this.style,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final NotificationsStyle style;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        child: Column(
          children: [
            Icon(icon, size: 30, color: style.mutedColor),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: style.titleSize,
                fontWeight: FontWeight.w700,
                color: style.titleColor,
              ),
            ),
            if (body.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                body,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: style.bodySize,
                  height: 1.5,
                  color: style.mutedColor,
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 12),
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      );
}
