import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:stream_transform/stream_transform.dart';

/// Throttles fetches and drops one that arrives while another runs, unless [isFresh] is true for it: a fresh fetch
/// cancels the running one and runs at once, so a filter, sort or server change is never lost.
EventTransformer<E> fetchTransformer<E>(bool Function(E event) isFresh) {
  return (events, mapper) {
    var running = false;
    final allowed = events.throttle(const Duration(milliseconds: 100)).where((event) => !running || isFresh(event));
    return allowed.switchMap((event) {
      running = true;
      return mapper(event).transform(
        StreamTransformer.fromHandlers(
          handleDone: (sink) {
            running = false;
            sink.close();
          },
        ),
      );
    });
  };
}
