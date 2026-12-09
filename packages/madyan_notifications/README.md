# madyan_notifications

An in-app notification centre for Flutter: a bell with an unread badge, a list
with read state, and a Supabase REST source that keeps per-user rows small.

## What it gives you

- `NotificationItem` — one row, whatever produced it (server, device, a fake).
- `NotificationsSource` — `sync()`, `fetch()`, `markAllRead()`. Implement it for
  any backend, or use the bundled Supabase one.
- `NotificationsStore` — merges one server source with any number of local
  sources, newest first, and keeps the unread count. A failing local source
  never empties the list; a failing server source is reported while whatever
  loaded still shows.
- `NotificationBell` — unread badge, hidden at zero, `9+` past nine.
- `NotificationsList` — loading, error, empty and rows, with a pluggable icon
  per kind and a pluggable time label.

No app-specific copy, colours or kinds are baked in: the host passes them.

## Server shape

The bundled `SupabaseRestNotificationsSource` expects this table (row-level
security scoped to the signed-in user, so no `user_id` filter is sent):

```sql
create table public.notifications (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references auth.users(id) on delete cascade,
  kind       text not null,
  title      text not null,
  body       text not null default '',
  ref_id     uuid,
  read_at    timestamptz,
  created_at timestamptz not null default now()
);
create index on public.notifications (user_id) where read_at is null;

alter table public.notifications enable row level security;
create policy notif_select on public.notifications
  for select using (user_id = auth.uid());
create policy notif_update_own on public.notifications
  for update using (user_id = auth.uid()) with check (user_id = auth.uid());
grant select on public.notifications to authenticated;
grant update (read_at) on public.notifications to authenticated;
```

`sync()` calls `POST /rest/v1/rpc/claim_notifications`, a function the host
writes. The point of the claim step: broadcasting to N users does not write N
rows at publish time. The publish writes one row, and each user materialises
their own rows the first time they open the app. A minimal version:

```sql
create or replace function public.claim_notifications(p_limit int default 30)
returns void language plpgsql security definer
set search_path = public as $$
declare uid uuid := auth.uid();
begin
  if uid is null then raise exception 'auth_required'; end if;
  insert into public.notifications (user_id, kind, title, body, ref_id)
  select uid, 'announcement', a.title, a.body, a.id
  from public.announcements a
  where a.archived_at is null
    and a.published_at >= now() - interval '60 days'
    and not exists (
      select 1 from public.notifications n
      where n.user_id = uid and n.kind = 'announcement' and n.ref_id = a.id
    )
  order by a.published_at desc
  limit p_limit;
end $$;
grant execute on function public.claim_notifications(int) to authenticated;
```

## Usage

```dart
final store = NotificationsStore(
  server: SupabaseRestNotificationsSource(
    client: http.Client(),
    baseUrl: 'https://YOUR.supabase.co',
    apiKey: anonKey,
    accessToken: () async => currentSession?.accessToken,
  ),
  deviceSources: [MyLocalRemindersSource()],
);

await store.refresh();          // claim + list + count
await store.markAllRead();      // clears the badge

NotificationBell(unread: store.unread, onTap: openCentre);
```

Wrap the widgets in a `ListenableBuilder` on the store (or your own state
management wrapper) so they rebuild.

## Local sources

A device source implements the same interface and keeps its own read state.
`sync()` can be a no-op. Prefix ids per source so two sources never collide.

## Errors

`NotificationsException(statusCode)` for a server error,
`NotificationsAuthRequired` when there is no access token (signed out). The
store treats both as "the server failed" and still renders local rows.

## License

MIT.
