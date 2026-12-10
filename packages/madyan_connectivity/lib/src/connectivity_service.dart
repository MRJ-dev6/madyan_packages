import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

/// "Connected" is not "has internet": the wifi can be up and the network dead.
///
/// Two packages, each doing one job: connectivity_plus reports the radio/route
/// changing, and internet_connection_checker_plus makes a real request. Pass a
/// [probeUri] on your own host, not a third-party server, so the answer also
/// says whether your backend is reachable.
///
/// The checker instance is one we created (`createInstance`), so it is ours to
/// dispose. The library singleton is never touched.
class ConnectivityService {
  ConnectivityService({
    required this.probeUri,
    Future<bool> Function()? probe,
    Stream<Object?>? connectivityChanges,
    Duration checkInterval = const Duration(seconds: 20),
  }) : _probeOverride = probe,
       _connectivityOverride = connectivityChanges,
       _interval = checkInterval;

  final Future<bool> Function()? _probeOverride;
  final Stream<Object?>? _connectivityOverride;
  final Duration _interval;

  InternetConnection? _checker;
  StreamSubscription<InternetStatus>? _statusSub;
  StreamSubscription<Object?>? _triggerSub;
  StreamSubscription<List<ConnectivityResult>>? _platformSub;
  StreamController<Object?>? _platformTriggers;
  final _changes = StreamController<bool>.broadcast();

  bool _online = true;
  bool _started = false;

  /// Last known state. Optimistic before the first check: the app must not
  /// greet a connected user with an offline banner.
  bool get online => _online;
  Stream<bool> get changes => _changes.stream;

  /// Probe URL, on the caller's own host. Any answer below 500 means the host
  /// is reachable, whatever the status code.
  final Uri probeUri;

  Future<bool> _probe() async {
    final override = _probeOverride;
    if (override != null) return override();
    try {
      final checker = _checker;
      if (checker == null) return true;
      return await checker.hasInternetAccess;
    } catch (_) {
      return true; // a probe failure is not proof of being offline
    }
  }

  /// Route changes as a plain trigger stream, guarded.
  ///
  /// ! connectivity_plus listens to NetworkManager over D-Bus on Linux. On a
  /// ! machine without it (a container, a minimal desktop) that listen throws
  /// ! inside the plugin, and the plugin reports it as an unhandled zone error
  /// ! at startup. It is caught here instead: «unknown» is a valid state, and
  /// ! the probe below is what decides connected or offline.
  Stream<Object?> _triggers() {
    final override = _connectivityOverride;
    if (override != null) return override;
    final controller = StreamController<Object?>.broadcast();
    _platformTriggers = controller;
    runZonedGuarded(() {
      try {
        _platformSub = Connectivity().onConnectivityChanged.listen(
          (_) {
            if (!controller.isClosed) controller.add(null);
          },
          // The plugin may also deliver the failure as a stream error.
          onError: (Object _) {},
        );
      } catch (_) {
        // No platform connectivity source: the probe is the only signal.
      }
    }, (_, __) {});
    return controller.stream;
  }

  void _emit(bool value) {
    if (value == _online) return;
    _online = value;
    if (!_changes.isClosed) _changes.add(value);
  }

  /// Starts watching. Safe to call twice.
  void start() {
    if (_started) return;
    _started = true;

    if (_probeOverride == null) {
      _checker = InternetConnection.createInstance(
        checkInterval: _interval,
        useDefaultOptions: false,
        customCheckOptions: [
          InternetCheckOption(
            uri: probeUri,
            timeout: const Duration(seconds: 5),
            // 401/404 still prove the host answered.
            responseStatusFn: (r) => r.statusCode < 500,
          ),
        ],
        triggerStream: _triggers(),
      );
      final checker = _checker!;
      _statusSub = checker.onStatusChange.listen((s) {
        _emit(s == InternetStatus.connected);
      });
    } else {
      _triggerSub = (_connectivityOverride ?? const Stream.empty()).listen(
        (_) => checkNow(),
      );
    }
  }

  /// One check, now. Used by the banner's "try again" and after a reconnect.
  Future<bool> checkNow() async {
    final value = await _probe();
    _emit(value);
    return value;
  }

  Future<void> stop() async {
    await _statusSub?.cancel();
    await _triggerSub?.cancel();
    await _platformSub?.cancel();
    await _platformTriggers?.close();
    _statusSub = null;
    _triggerSub = null;
    _platformSub = null;
    _platformTriggers = null;
    // Only an instance we created may be disposed.
    _checker?.dispose();
    _checker = null;
    _started = false;
  }

  Future<void> dispose() async {
    await stop();
    await _changes.close();
  }
}
