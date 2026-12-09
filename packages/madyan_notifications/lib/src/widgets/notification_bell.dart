import 'package:material_ui/material_ui.dart';

/// A bell with an unread badge. The badge hides at zero and shows `9+` past
/// nine, so a wide count never stretches the header.
class NotificationBell extends StatelessWidget {
  const NotificationBell({
    super.key,
    required this.unread,
    this.onTap,
    this.icon = Icons.notifications_none_rounded,
    this.color,
    this.badgeColor = const Color(0xFFC5A66A),
    this.badgeTextColor = const Color(0xFF102B27),
    this.tooltip,
    this.size = 22,
  });

  final int unread;
  final VoidCallback? onTap;
  final IconData icon;
  final Color? color;
  final Color badgeColor;
  final Color badgeTextColor;
  final String? tooltip;
  final double size;

  @override
  Widget build(BuildContext context) {
    final label = tooltip ?? 'Notifications';
    final badge = unread > 0
        ? PositionedDirectional(
            top: 4,
            end: 2,
            child: Container(
              constraints: const BoxConstraints(minWidth: 16),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                unread > 9 ? '9+' : '$unread',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9.5,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  color: badgeTextColor,
                ),
              ),
            ),
          )
        : null;

    return Semantics(
      button: true,
      label: unread > 0 ? '$label ($unread)' : label,
      child: Tooltip(
        message: label,
        child: InkResponse(
          onTap: onTap,
          radius: size,
          child: SizedBox(
            width: size + 16,
            height: size + 16,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, size: size, color: color),
                if (badge != null) badge,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
