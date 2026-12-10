import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Circular theme reveal: the new theme opens as a circle growing from the
/// control the user touched, instead of the whole screen fading.
///
/// How it works: the screen is captured as a bitmap of the old theme, the app
/// is rebuilt once with the new theme, and the old bitmap is painted on top
/// with a growing circle cut out of it. No widget is built twice, so reader
/// position, scroll offsets and open dialogs survive the switch.
///
/// Any change to [target] animates: the sun/moon button, the المظهر row, the
/// accent picker, or the system switching light/dark.
class ThemeReveal extends StatefulWidget {
  const ThemeReveal({super.key, required this.target, required this.builder});

  final ThemeData target;
  final Widget Function(BuildContext context, ThemeData theme) builder;

  @override
  State<ThemeReveal> createState() => ThemeRevealState();
}

class ThemeRevealState extends State<ThemeReveal>
    with SingleTickerProviderStateMixin {
  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _boundaryKey = GlobalKey();
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
  );

  late ThemeData _shown = widget.target;
  ui.Image? _oldImage;
  Offset? _origin;
  Offset? _pendingOrigin;
  bool _capturing = false;

  /// Light -> dark collapses the old (light) layer into the tapped control;
  /// every other change grows the new theme out of it. Dark is the base theme.
  bool _shrink = false;

  @override
  void didUpdateWidget(covariant ThemeReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.target == _shown) return;
    if (_capturing) {
      // A second change landed mid-reveal: take the latest theme directly.
      _shown = widget.target;
      return;
    }
    _capturing = true;
    final origin = _pendingOrigin;
    _pendingOrigin = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startReveal(widget.target, origin);
    });
  }

  Future<void> _startReveal(ThemeData theme, Offset? globalOrigin) async {
    ui.Image? shot;
    final boundary = _boundaryKey.currentContext?.findRenderObject();
    if (boundary is RenderRepaintBoundary) {
      try {
        shot = boundary.toImageSync(
          // ThemeReveal sits ABOVE the MaterialApp, so there is no MediaQuery
          // here (MediaQuery.of threw and was swallowed: no animation at all
          // in the real app). The View is always an ancestor.
          pixelRatio: View.maybeOf(context)?.devicePixelRatio ?? 1.0,
        );
      } catch (_) {
        shot = null; // nothing painted yet, or a platform that cannot capture
      }
    }
    if (!mounted) {
      shot?.dispose();
      return;
    }
    final box = _stackKey.currentContext?.findRenderObject();
    final local = (globalOrigin != null && box is RenderBox)
        ? box.globalToLocal(globalOrigin)
        : null;
    final shrink =
        theme.brightness == Brightness.dark &&
        _shown.brightness == Brightness.light;
    setState(() {
      _shrink = shrink;
      _shown = theme;
      _oldImage = shot;
      _origin = local;
    });
    if (shot == null) {
      _capturing = false;
      return;
    }
    await _controller.forward(from: 0);
    if (!mounted) return;
    setState(() {
      _oldImage?.dispose();
      _oldImage = null;
      _capturing = false;
    });
  }

  /// Runs [apply] (usually a theme cubit flip) and makes the reveal start from
  /// the centre of [origin] — the button or row the user tapped.
  void revealFrom(BuildContext origin, VoidCallback apply) {
    final box = origin.findRenderObject();
    _pendingOrigin = box is RenderBox
        ? box.localToGlobal(box.size.center(Offset.zero))
        : null;
    apply();
    // If nothing actually changed, the origin is dropped on the next frame so a
    // later, unrelated theme change does not reuse a stale tap position.
    WidgetsBinding.instance.addPostFrameCallback((_) => _pendingOrigin = null);
  }

  @override
  void dispose() {
    _oldImage?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      key: _stackKey,
      // Not directional: nothing above ThemeReveal supplies a Directionality.
      alignment: Alignment.topLeft,
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          key: _boundaryKey,
          child: ThemeRevealScope(
            revealFrom: revealFrom,
            child: widget.builder(context, _shown),
          ),
        ),
        if (_oldImage != null)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => LayoutBuilder(
                  builder: (context, constraints) {
                    final size = constraints.biggest;
                    final origin = _origin ?? size.center(Offset.zero);
                    final far = <Offset>[
                      Offset.zero,
                      Offset(size.width, 0),
                      Offset(0, size.height),
                      Offset(size.width, size.height),
                    ].map((c) => (c - origin).distance).reduce(math.max);
                    final t = Curves.easeInOutCubic.transform(
                      _controller.value,
                    );
                    return ClipPath(
                      clipper: _HoleClipper(
                        center: origin,
                        radius: far * (_shrink ? 1 - t : t),
                        keepInside: _shrink,
                      ),
                      child: SizedBox.expand(
                        child: RawImage(image: _oldImage, fit: BoxFit.fill),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Everything except a circle: the old theme is painted where the new one has
/// not reached yet.
class _HoleClipper extends CustomClipper<Path> {
  const _HoleClipper({
    required this.center,
    required this.radius,
    this.keepInside = false,
  });

  final Offset center;
  final double radius;

  /// true: keep only the circle (the old layer shrinking into the control).
  final bool keepInside;

  @override
  Path getClip(Size size) {
    final rect = Offset.zero & size;
    final circle = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    if (keepInside) return circle;
    return Path.combine(
      PathOperation.difference,
      Path()..addRect(rect),
      circle,
    );
  }

  @override
  bool shouldReclip(_HoleClipper oldClipper) =>
      oldClipper.center != center ||
      oldClipper.radius != radius ||
      oldClipper.keepInside != keepInside;
}

/// Lets any control start the reveal from where it is.
class ThemeRevealScope extends InheritedWidget {
  const ThemeRevealScope({
    super.key,
    required this.revealFrom,
    required super.child,
  });

  final void Function(BuildContext origin, VoidCallback apply) revealFrom;

  static ThemeRevealScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ThemeRevealScope>();

  @override
  bool updateShouldNotify(ThemeRevealScope oldWidget) => false;
}

/// Applies a theme change with the circular reveal when the reveal is mounted,
/// and falls back to a plain call otherwise (tests, isolated widgets).
void revealThemeChange(
  BuildContext context, {
  required VoidCallback apply,
  BuildContext? origin,
}) {
  final scope = ThemeRevealScope.maybeOf(context);
  if (scope == null) {
    apply();
    return;
  }
  scope.revealFrom(origin ?? context, apply);
}
