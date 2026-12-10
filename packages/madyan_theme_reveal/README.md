# madyan_theme_reveal

The theme switch opens as a circle from the control the user touched.

A plain `AnimatedTheme` fades the whole screen. This captures the current
screen once, rebuilds the app with the new theme, then paints the old capture
on top with a growing circle cut out of it. Because no widget is built twice,
scroll offsets, reader position and open dialogs survive the switch.

## Usage

```dart
ThemeReveal(
  target: themeFor(context),           // the theme the app should show now
  builder: (context, theme) => Theme(
    data: theme,
    child: app,
  ),
)
```

Any change to `target` animates, including the system switching light/dark.

To start the circle from the control the user touched, run the theme change
through `revealFrom`:

```dart
revealKey.currentState?.revealFrom(context, () => context.read<ThemeCubit>().toggle());
```

Without it the reveal still runs, from the middle of the screen. Light to dark
collapses the old layer into the control instead of growing out of it.
