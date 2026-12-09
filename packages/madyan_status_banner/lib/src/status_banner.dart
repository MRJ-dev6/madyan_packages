import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'status_banner_style.dart';

/// A status strip that speaks once, then folds into a small icon chip.
///
/// Place it in an overlay (a `Stack` with a `PositionedDirectional`) so that
/// folding it moves nothing else on the page.
///
/// * When [active] turns on the strip opens for [showFor], then folds.
/// * Tapping the folded chip opens it again and it stays until dismissed.
/// * Tapping the open strip folds it.
/// * It never re-opens by itself while [active] stays on; only a new turn-on
///   (off, then on again) opens it.
class StatusBanner extends StatefulWidget {
  const StatusBanner({
    super.key,
    required this.active,
    required this.message,
    required this.icon,
    this.foldedIcon,
    this.actionLabel,
    this.onAction,
    this.trailing,
    this.onFold,
    this.semanticsLabel,
    this.showFor = const Duration(seconds: 5),
    this.style = const StatusBannerStyle(),
    this.chipAlignment = AlignmentDirectional.topEnd,
    this.margin = const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 0),
    this.collapseDuration = const Duration(milliseconds: 220),
  });

  /// Whether the condition the banner talks about is on.
  final bool active;

  /// The sentence shown while the strip is open.
  final String message;

  /// Leading icon of the open strip.
  final IconData icon;

  /// Icon of the folded chip; defaults to [icon].
  final IconData? foldedIcon;

  /// Optional trailing action (a retry link, for example).
  final String? actionLabel;
  final VoidCallback? onAction;

  /// A host-built trailing widget (a themed button), used instead of the
  /// built-in [actionLabel] action when set.
  final Widget? trailing;

  /// Called when the user folds the strip, open or folded.
  final VoidCallback? onFold;

  final String? semanticsLabel;

  /// How long the open strip stays before folding itself.
  final Duration showFor;

  final StatusBannerStyle style;

  /// Where the folded chip sits inside its own box.
  final AlignmentGeometry chipAlignment;

  final EdgeInsetsGeometry margin;

  final Duration collapseDuration;

  @override
  State<StatusBanner> createState() => _StatusBannerState();
}

class _StatusBannerState extends State<StatusBanner> {
  bool _expanded = false;
  Timer? _fold;

  @override
  void initState() {
    super.initState();
    // A page that opens with the condition already on says why, once.
    if (widget.active) _open(briefly: true);
  }

  @override
  void didUpdateWidget(StatusBanner old) {
    super.didUpdateWidget(old);
    if (widget.active == old.active) return;
    if (!widget.active) {
      _fold?.cancel();
      if (_expanded) setState(() => _expanded = false);
      return;
    }
    setState(() => _open(briefly: true));
  }

  @override
  void dispose() {
    _fold?.cancel();
    super.dispose();
  }

  void _open({bool briefly = false}) {
    _expanded = true;
    _fold?.cancel();
    if (!briefly) return;
    _fold = Timer(widget.showFor, () {
      if (mounted) setState(() => _expanded = false);
    });
  }

  void _foldNow() {
    _fold?.cancel();
    if (!_expanded) return;
    setState(() => _expanded = false);
    widget.onFold?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return const SizedBox.shrink();
    final style = widget.style;
    return AnimatedSize(
      duration: widget.collapseDuration,
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: _expanded
          ? _Strip(
              message: widget.message,
              icon: widget.icon,
              actionLabel: widget.actionLabel,
              onAction: widget.onAction,
              trailing: widget.trailing,
              onFold: _foldNow,
              semanticsLabel: widget.semanticsLabel,
              style: style,
              margin: widget.margin,
            )
          : _Chip(
              icon: widget.foldedIcon ?? widget.icon,
              label: widget.semanticsLabel ?? widget.message,
              alignment: widget.chipAlignment,
              margin: widget.margin,
              style: style,
              onTap: () => setState(() => _open()),
            ),
    );
  }
}

/// The open form: icon, sentence, optional action. A tap anywhere folds it.
class _Strip extends StatelessWidget {
  const _Strip({
    required this.message,
    required this.icon,
    required this.onFold,
    required this.style,
    required this.margin,
    this.actionLabel,
    this.onAction,
    this.trailing,
    this.semanticsLabel,
  });

  final String message;
  final IconData icon;
  final VoidCallback onFold;
  final StatusBannerStyle style;
  final EdgeInsetsGeometry margin;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? trailing;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      message,
      style: TextStyle(
        color: style.messageColor ?? style.foreground,
        fontSize: style.fontSize,
        height: style.lineHeight,
      ),
    );
    return Semantics(
      liveRegion: true,
      label: semanticsLabel,
      child: GestureDetector(
        onTap: onFold,
        child: Material(
          type: MaterialType.transparency,
          child: Container(
            width: double.infinity,
            margin: margin,
            padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 8),
            decoration: BoxDecoration(
              color: style.background,
              borderRadius: BorderRadius.circular(style.radius),
              border: Border.all(
                color: style.border,
                width: style.borderWidth,
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: style.foreground),
                const SizedBox(width: 10),
                Expanded(child: text),
                if (trailing != null) ...[
                  const SizedBox(width: 6),
                  trailing!,
                ] else if (actionLabel != null && onAction != null) ...[
                  const SizedBox(width: 6),
                  _StripAction(
                    label: actionLabel!,
                    color: style.foreground,
                    onPressed: onAction!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A bare text button: the package does not assume a Material theme, so it
/// builds its own ink response instead of pulling in `TextButton`.
class _StripAction extends StatelessWidget {
  const _StripAction({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          onTap: onPressed,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
                decorationColor: color,
              ),
            ),
          ),
        ),
      );
}

/// The folded form: one small icon chip, tappable to reopen.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.icon,
    required this.label,
    required this.alignment,
    required this.margin,
    required this.style,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final AlignmentGeometry alignment;
  final EdgeInsetsGeometry margin;
  final StatusBannerStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
        alignment: alignment,
        child: Padding(
          padding: margin,
          child: Semantics(
            button: true,
            label: label,
            child: GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: style.background,
                  borderRadius: BorderRadius.circular(style.chipRadius),
                  border: Border.all(
                    color: style.border,
                    width: style.borderWidth,
                  ),
                ),
                child: Icon(icon, size: 16, color: style.foreground),
              ),
            ),
          ),
        ),
      );
}
