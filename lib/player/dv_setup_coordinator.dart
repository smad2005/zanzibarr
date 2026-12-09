import 'dart:async';

/// Coalesces Dolby Vision setup per opened media and invalidates stale work
/// when a queue transition opens another entry.
class DvSetupCoordinator {
  int _generation = 0;
  Future<void>? _activeTask;

  int get generation => _generation;

  void beginMedia() {
    _generation++;
    _activeTask = null;
  }

  bool isCurrent(int generation) => generation == _generation;

  Future<void> runOnce(Future<void> Function(int generation) action) {
    final active = _activeTask;
    if (active != null) return active;
    final generation = _generation;
    late final Future<void> task;
    task = Future(() async {
      if (!isCurrent(generation)) return;
      await action(generation);
    });
    // Keep the completed task too: later track events in the same media must
    // not reinitialize the surface/filter. beginMedia() is the only reset.
    _activeTask = task;
    return task;
  }
}
