import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../data/configs/stage_config.dart';
import 'map_prop.dart';

/// The playable arena: themed ground with deterministic decorations, drawn
/// only for the visible area. (Procedural; Tiled maps can replace it later.)
class ArenaWorld extends World with HasGameReference {
  ArenaWorld(this.theme);

  final MapTheme theme;
  static const double size = 2400;
  static const double tile = 64;
  static final Rect bounds = Rect.fromLTWH(0, 0, size, size);

  static const _flowers = [
    Color(0xFFF2D95C),
    Color(0xFFE98BB0),
    Color(0xFFF4F1E6),
    Color(0xFF8FB8F2),
  ];
  final Paint _p = Paint();
  final Paint _blade = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 2;
  final Paint _wall = Paint()
    ..color = const Color(0xFF2A2018)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 16;

  static int _hash(int x, int y) {
    var h = (x * 73856093) ^ (y * 19349663);
    h = (h ^ (h >> 13)) * 1274126177;
    return (h ^ (h >> 16)) & 0x7fffffff;
  }

  @override
  Future<void> onLoad() async {
    final rng = math.Random(7 + theme.prop.index);
    final c = size / 2;
    var placed = 0;
    while (placed < 34) {
      final x = 80 + rng.nextDouble() * (size - 160);
      final y = 140 + rng.nextDouble() * (size - 220);
      // Keep the spawn clearing open.
      if ((x - c).abs() < 260 && (y - c).abs() < 260) continue;
      add(MapProp(
          at: Vector2(x, y),
          scale2: 0.85 + rng.nextDouble() * 0.5,
          theme: theme));
      placed++;
    }
  }

  @override
  void render(Canvas canvas) {
    final view = game.camera.visibleWorldRect;
    final n = (size / tile).ceil();
    final x0 = math.max(0, (view.left / tile).floor());
    final y0 = math.max(0, (view.top / tile).floor());
    final x1 = math.min(n, (view.right / tile).ceil());
    final y1 = math.min(n, (view.bottom / tile).ceil());
    for (var y = y0; y < y1; y++) {
      for (var x = x0; x < x1; x++) {
        final h = _hash(x, y);
        _p.color = theme.shades[h % 4];
        // +0.5 overlap hides seams between tiles.
        canvas.drawRect(
            Rect.fromLTWH(x * tile, y * tile, tile + 0.5, tile + 0.5), _p);
        final ox = x * tile + 8 + (h >> 3) % 44;
        final oy = y * tile + 12 + (h >> 9) % 40;
        switch (h % 9) {
          case 0 || 1 || 2: // tuft / pebble cluster
            _blade.color = theme.tuft;
            canvas.drawLine(Offset(ox, oy), Offset(ox - 3, oy - 8), _blade);
            canvas.drawLine(Offset(ox + 3, oy), Offset(ox + 3, oy - 10), _blade);
            canvas.drawLine(Offset(ox + 6, oy), Offset(ox + 10, oy - 7), _blade);
          case 3:
            if (theme.flowers) {
              _blade.color = theme.tuft;
              canvas.drawLine(Offset(ox, oy), Offset(ox, oy - 7), _blade);
              _p.color = _flowers[(h >> 5) % 4];
              canvas.drawCircle(Offset(ox, oy - 9), 3.2, _p);
              _p.color = const Color(0xFFE0A030);
              canvas.drawCircle(Offset(ox, oy - 9), 1.2, _p);
            } else {
              // Crack in the ground.
              _blade.color = const Color(0x44000000);
              canvas.drawLine(Offset(ox, oy), Offset(ox + 9, oy - 6), _blade);
              canvas.drawLine(
                  Offset(ox + 9, oy - 6), Offset(ox + 14, oy + 3), _blade);
            }
          case 4: // stone
            _p.color = const Color(0x44000000);
            canvas.drawOval(
                Rect.fromCenter(center: Offset(ox, oy + 2), width: 18, height: 8),
                _p);
            _p.color = theme.stone;
            canvas.drawOval(
                Rect.fromCenter(center: Offset(ox, oy - 2), width: 16, height: 11),
                _p);
            _p.color = const Color(0x33FFFFFF);
            canvas.drawOval(
                Rect.fromCenter(
                    center: Offset(ox - 2, oy - 4), width: 8, height: 4),
                _p);
          case 5: // dark patch
            _p.color = const Color(0x22000000);
            canvas.drawOval(
                Rect.fromCenter(center: Offset(ox, oy), width: 34, height: 16),
                _p);
        }
      }
    }
    // Soft light patches, drawn after all tiles so they are never cut.
    _p.color = theme.patch;
    for (var y = y0 - 2; y < y1 + 2; y++) {
      for (var x = x0 - 2; x < x1 + 2; x++) {
        if (_hash(x, y) % 5 != 0) continue;
        canvas.drawOval(
            Rect.fromCenter(
                center: Offset(x * tile + 32, y * tile + 32),
                width: 220,
                height: 130),
            _p);
      }
    }
    canvas.drawRect(bounds, _wall);
  }
}
