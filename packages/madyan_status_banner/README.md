# madyan_status_banner

A status strip that says something once, then folds into a small icon chip.

Most connectivity and status banners stay on screen until the problem goes
away, so they either nag or push the page around. This one opens when the
condition turns on, stays for a few seconds, folds into a corner chip, reopens
when the user taps the chip, folds again when the user taps the strip, and never
reopens by itself while the condition stays on.

It knows nothing about connectivity: pass a `bool`. No plugin, no polling, no
network dependency.

## Usage

```dart
Stack(
  children: [
    page,
    PositionedDirectional(
      top: 0, start: 0, end: 0,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: StatusBanner(
              active: isOffline,
              icon: Icons.wifi_off_rounded,
              foldedIcon: Icons.cloud_off_rounded,
              message: 'No internet - local features still work.',
              actionLabel: 'Retry',
              onAction: recheck,
            ),
          ),
        ),
      ),
    ),
  ],
)
```

Put it in an overlay, not in a `Column`: the strip and the chip have different
sizes, and folding must not move the page. The widget animates its own size.

## Behaviour

| Step | What happens |
| --- | --- |
| `active` turns on | strip opens, timer starts (`showFor`, default 5s) |
| timer ends | folds into the chip |
| tap the chip | strip opens and stays |
| tap the strip | folds immediately, `onFold` fires |
| `active` turns off | both forms disappear |

The action (`actionLabel` + `onAction`) fires without folding the strip.

## Style

`StatusBannerStyle` carries `background`, `border`, `foreground`,
`messageColor`, `radius`, `chipRadius`, `fontSize`, `lineHeight` and
`borderWidth`, with neutral defaults so the widget renders on any theme.

## License

MIT.
