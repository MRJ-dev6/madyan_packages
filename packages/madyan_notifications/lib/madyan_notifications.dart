/// An in-app notification centre: a model, pluggable sources, a store that
/// merges them, a bell with an unread badge, and a list screen.
///
/// The package knows nothing about the host app: kinds, copy, colours and the
/// clock formatter all come from outside, and the Supabase source talks to a
/// documented table shape (see the README).
library;

export 'src/models/notification_item.dart';
export 'src/notifications_store.dart';
export 'src/sources/notifications_source.dart';
export 'src/sources/supabase_rest_notifications_source.dart';
export 'src/widgets/notification_bell.dart';
export 'src/widgets/notifications_list.dart';
