import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'connectivity_service.dart';

/// Online / offline, as one small piece of state the UI can watch.
class ConnectivityCubit extends Cubit<bool> {
  ConnectivityCubit(this._service) : super(_service.online) {
    _sub = _service.changes.listen(emit);
    _service.start();
  }

  final ConnectivityService _service;
  StreamSubscription<bool>? _sub;

  /// The banner's "try again": a real request, not a guess.
  Future<void> recheck() => _service.checkNow();

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
