# madyan_connectivity

Online or offline, decided by a real request, not by "the wifi is up".

`connectivity_plus` says the route changed; it does not say the network works.
This package pairs it with `internet_connection_checker_plus`, pointed at a host
you choose, and exposes one boolean plus a stream. It also contains the
`connectivity_plus` failure that Linux throws at startup (no NetworkManager on
the machine), so a headless box starts quietly and the probe decides.

## Usage

```dart
final service = ConnectivityService(
  probeUri: Uri.parse('https://your-backend.example/health'),
);
final cubit = ConnectivityCubit(service); // bool: true when online
```

`recheck()` on the cubit runs one probe now, for a banner's "try again".

## What it does not do

No banner, no retry policy, no caching. `madyan_status_banner` draws the strip;
this only answers the question.
