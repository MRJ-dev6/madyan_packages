import 'package:material_ui/material_ui.dart';

/// Colours and shape of a [StatusBanner]. Every field has a neutral
/// default, so a plain `VibeStatusBanner(...)` renders on any theme.
@immutable
class StatusBannerStyle {
  const StatusBannerStyle({
    this.background = const Color(0xE6202020),
    this.border = const Color(0x80FFFFFF),
    this.foreground = const Color(0xFFFFFFFF),
    this.messageColor,
    this.radius = 14,
    this.chipRadius = 20,
    this.fontSize = 12,
    this.lineHeight = 1.5,
    this.borderWidth = 1,
  });

  /// Fill of both the open strip and the folded chip.
  final Color background;

  /// Border of both forms; the chip uses it at the same alpha.
  final Color border;

  /// Icon, text and action colour.
  final Color foreground;

  /// Text colour of the open strip; defaults to [foreground].
  final Color? messageColor;

  final double radius;
  final double chipRadius;
  final double fontSize;
  final double lineHeight;
  final double borderWidth;

  StatusBannerStyle copyWith({
    Color? background,
    Color? border,
    Color? foreground,
    Color? messageColor,
    double? radius,
    double? chipRadius,
    double? fontSize,
    double? lineHeight,
    double? borderWidth,
  }) =>
      StatusBannerStyle(
        background: background ?? this.background,
        border: border ?? this.border,
        foreground: foreground ?? this.foreground,
        messageColor: messageColor ?? this.messageColor,
        radius: radius ?? this.radius,
        chipRadius: chipRadius ?? this.chipRadius,
        fontSize: fontSize ?? this.fontSize,
        lineHeight: lineHeight ?? this.lineHeight,
        borderWidth: borderWidth ?? this.borderWidth,
      );
}
