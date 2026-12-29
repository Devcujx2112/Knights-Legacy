import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/painting.dart';

/// One-finger dynamic joystick. The touch-down point becomes the origin; the
/// drag vector gives direction, its length (up to [maxRadius]) gives speed.
/// Lives in the camera viewport, so it is unaffected by world movement and
/// keeps tracking its own pointer while other pointers/overlays are used.
class DynamicJoystick extends PositionComponent with DragCallbacks {
  DynamicJoystick({this.maxRadius = 70, this.deadZone = 6});

  final double maxRadius;
  final double deadZone;

  /// Normalised stick vector (length 0..1). Read every frame by the player.
  final Vector2 value = Vector2.zero();

  int? _pointer;
  final Vector2 _origin = Vector2.zero();
  final Vector2 _current = Vector2.zero();
  bool _active = false;

  final Paint _base = Paint()..color = const Color(0x33FFFFFF);
  final Paint _baseLine = Paint()
    ..color = const Color(0x66FFFFFF)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;
  final Paint _knob = Paint()..color = const Color(0xAAFFC94D);

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size = size;
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    if (_pointer != null) return; // already tracking a finger
    _pointer = event.pointerId;
    _origin.setFrom(event.localPosition);
    _current.setFrom(_origin);
    _active = true;
    value.setZero();
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);
    if (event.pointerId != _pointer) return;
    _current.setFrom(event.localEndPosition);
    final dx = _current.x - _origin.x;
    final dy = _current.y - _origin.y;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len < deadZone) {
      value.setZero();
      return;
    }
    final clamped = math.min(len, maxRadius);
    final k = (clamped / maxRadius) / len;
    value.setValues(dx * k, dy * k);
    // Keep the knob visually inside the base ring.
    if (len > maxRadius) {
      _current.setValues(
        _origin.x + dx / len * maxRadius,
        _origin.y + dy / len * maxRadius,
      );
    }
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    if (event.pointerId != _pointer) return;
    _release();
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    if (event.pointerId != _pointer) return;
    _release();
  }

  void _release() {
    _pointer = null;
    _active = false;
    value.setZero();
  }

  @override
  void render(Canvas canvas) {
    if (!_active) return;
    canvas.drawCircle(Offset(_origin.x, _origin.y), maxRadius, _base);
    canvas.drawCircle(Offset(_origin.x, _origin.y), maxRadius, _baseLine);
    canvas.drawCircle(Offset(_current.x, _current.y), 26, _knob);
  }
}
