import 'dart:math' as math;
import 'dart:ui' as ui;
import 'dart:ui';

import 'package:flame/components.dart';

import '../../knight_game.dart';

/// Screen-space polish drawn over the world: drifting light motes, a vignette
/// that darkens the edges, and a colour flash used by skills.
class ScreenFx extends PositionComponent with HasGameReference<KnightGame> {
  final Paint _vignette = Paint();
  final Paint _flash = Paint();
  final Paint _mote = Paint();
  Color _flashColor = const Color(0xFFFFFFFF);
  double _flashA = 0;
  double _t = 0;

  void flash(Color color, double strength) {
    _flashColor = color;
    _flashA = math.max(_flashA, strength);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size = size;
    _vignette.shader = ui.Gradient.radial(
      Offset(size.x / 2, size.y / 2),
      math.max(size.x, size.y) * 0.72,
      const [Color(0x00000000), Color(0x00000000), Color(0xB0050810)],
      const [0.0, 0.5, 1.0],
    );
  }

  @override
  void update(double dt) {
    _t += dt;
    if (_flashA > 0) _flashA = math.max(0, _flashA - dt * 2.4);
  }

  static double _n(int i) {
    final v = math.sin(i * 91.17) * 43758.5453;
    return v - v.floorToDouble();
  }

  @override
  void render(Canvas canvas) {
    final w = size.x, h = size.y;
    if (w <= 0) return;
    final cam = game.camera.viewfinder.position;
    for (var i = 0; i < 26; i++) {
      final depth = 0.25 + _n(i + 3) * 0.5;
      final x = (_n(i) * w + math.sin(_t * 0.4 + i) * 24 - cam.x * depth) % w;
      final y = (_n(i + 50) * h - _t * (6 + 10 * depth) - cam.y * depth) % h;
      final tw = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(_t * 2 + i * 1.7));
      _mote.color = Color.fromRGBO(255, 236, 170, 0.5 * tw * depth * 1.6);
      canvas.drawCircle(Offset(x, y), 1.2 + depth * 1.8, _mote);
    }
    final r = Rect.fromLTWH(0, 0, w, h);
    canvas.drawRect(r, _vignette);
    if (_flashA > 0) {
      _flash.color = _flashColor.withValues(alpha: _flashA.clamp(0, 1));
      canvas.drawRect(r, _flash);
    }
  }
}
