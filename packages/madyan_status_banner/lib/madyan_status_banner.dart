/// A banner that says something once, then gets out of the way.
///
/// It opens when its [StatusBanner.active] flag turns on, stays for a few
/// seconds, then folds into a small icon chip in the corner. Tapping the chip
/// opens it again; tapping the open banner folds it. It never re-opens on its
/// own while the flag stays on, and it moves nothing else on the page because
/// it is meant to be placed in an overlay.
library;

export 'src/status_banner.dart';
export 'src/status_banner_style.dart';
