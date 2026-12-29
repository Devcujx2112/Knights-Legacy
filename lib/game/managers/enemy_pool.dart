import '../components/enemies/enemy.dart';

/// Reuses [Enemy] instances to avoid allocations/GC spikes during waves.
class EnemyPool {
  final List<Enemy> _free = [];
  final List<Enemy> active = [];

  Enemy obtain() {
    final e = _free.isNotEmpty ? _free.removeLast() : Enemy();
    active.add(e);
    return e;
  }

  void release(Enemy e) {
    active.remove(e);
    // Boss instances are never recycled as regular enemies.
    if (!e.config.boss) _free.add(e);
  }
}
