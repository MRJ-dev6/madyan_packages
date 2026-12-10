import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:madyan_connectivity/madyan_connectivity.dart';

void main() {
  final uri = Uri.parse('https://example.test/health');

  test('optimistic before the first check', () {
    final service = ConnectivityService(probeUri: uri, probe: () async => false);
    expect(service.online, isTrue);
  });

  test('a failed probe flips to offline once, not on every check', () async {
    var reachable = false;
    final service = ConnectivityService(
      probeUri: uri,
      probe: () async => reachable,
    );
    final seen = <bool>[];
    final sub = service.changes.listen(seen.add);
    service.start();

    expect(await service.checkNow(), isFalse);
    expect(await service.checkNow(), isFalse);
    reachable = true;
    expect(await service.checkNow(), isTrue);
    await Future<void>.delayed(Duration.zero);

    expect(seen, [false, true]);
    await sub.cancel();
    await service.dispose();
  });

  test('a route change wakes the probe up', () async {
    var calls = 0;
    final triggers = StreamController<Object?>.broadcast();
    final service = ConnectivityService(
      probeUri: uri,
      probe: () async {
        calls++;
        return false;
      },
      connectivityChanges: triggers.stream,
    );
    service.start();
    triggers.add(null);
    await Future<void>.delayed(Duration.zero);
    expect(calls, 1);
    await triggers.close();
    await service.dispose();
  });

  test('start twice starts once, and stop allows a fresh start', () async {
    var calls = 0;
    final service = ConnectivityService(
      probeUri: uri,
      probe: () async {
        calls++;
        return true;
      },
      connectivityChanges: const Stream.empty(),
    );
    service.start();
    service.start();
    await service.stop();
    service.start();
    await service.dispose();
    expect(calls, 0);
  });
}
