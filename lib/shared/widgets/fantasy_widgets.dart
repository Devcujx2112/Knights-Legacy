import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

const _goldLight = Color(0xFFFFF0B0);
const _goldDark = Color(0xFF9C6B12);

/// Title text with a metallic gold gradient.
class GoldText extends StatelessWidget {
  const GoldText(this.text,
      {super.key, this.size = 40, this.spacing = 2, this.align});
  final String text;
  final double size;
  final double spacing;
  final TextAlign? align;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (r) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_goldLight, AppTheme.gold, _goldDark],
        stops: [0.1, 0.5, 1],
      ).createShader(r),
      child: Text(
        text,
        textAlign: align,
        style: TextStyle(
          fontSize: size,
          height: 1.0,
          fontWeight: FontWeight.w900,
          letterSpacing: spacing,
        ),
      ),
    );
  }
}

/// Bevelled button with a gold rim that sinks when pressed.
class FantasyButton extends StatefulWidget {
  const FantasyButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.primary = true,
    this.width = 240,
  });
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool primary;
  final double width;

  @override
  State<FantasyButton> createState() => _FantasyButtonState();
}

class _FantasyButtonState extends State<FantasyButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.primary;
    final fg = p ? const Color(0xFF2A1705) : _goldLight;
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) {
        setState(() => _down = false);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _down ? 0.95 : 1,
        duration: const Duration(milliseconds: 90),
        child: Container(
          width: widget.width,
          padding: EdgeInsets.symmetric(vertical: p ? 16 : 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: p
                  ? const [Color(0xFFFFE58A), Color(0xFFF5B62E), Color(0xFFB9760F)]
                  : const [Color(0xFF3A2D57), Color(0xFF241B38), Color(0xFF17112A)],
            ),
            border: Border.all(
                color: p ? _goldLight : AppTheme.gold.withValues(alpha: 0.7),
                width: 2),
            boxShadow: [
              BoxShadow(
                  color: (p ? AppTheme.gold : Colors.black)
                      .withValues(alpha: p ? 0.45 : 0.5),
                  blurRadius: p ? 22 : 10,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: fg, size: p ? 26 : 20),
                const SizedBox(width: 8),
              ],
              Text(widget.label,
                  style: TextStyle(
                      color: fg,
                      fontSize: p ? 22 : 15,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dark framed panel used by pause / game-over dialogs.
class FantasyPanel extends StatelessWidget {
  const FantasyPanel({super.key, required this.child, this.accent = AppTheme.gold});
  final Widget child;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 310,
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2F2348), Color(0xFF17112A)],
        ),
        border: Border.all(color: accent, width: 2),
        boxShadow: [
          BoxShadow(color: accent.withValues(alpha: 0.35), blurRadius: 30),
          const BoxShadow(color: Colors.black87, blurRadius: 16, offset: Offset(0, 8)),
        ],
      ),
      child: child,
    );
  }
}

/// Pill showing the banked gold.
class GoldBalance extends StatelessWidget {
  const GoldBalance({super.key, required this.gold});
  final ValueListenable<int> gold;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 5, 14, 5),
      decoration: BoxDecoration(
        color: const Color(0xCC0E0A16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.gold, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.monetization_on, color: AppTheme.gold, size: 22),
          const SizedBox(width: 6),
          ValueListenableBuilder<int>(
            valueListenable: gold,
            builder: (_, g, _) => Text('$g',
                style: const TextStyle(
                    color: _goldLight,
                    fontSize: 16,
                    fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }
}

/// Animated backdrop: dark gradient, god-rays and rising embers.
class EmberBackdrop extends CustomPainter {
  EmberBackdrop(this.clock) : super(repaint: clock);
  final Animation<double> clock;
  final Paint _p = Paint();

  static double _n(int i) {
    final v = math.sin(i * 127.1) * 43758.5453;
    return v - v.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value * 3600;
    final r = Offset.zero & size;
    _p.shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF1B1233), Color(0xFF2B1840), Color(0xFF120B1C)],
    ).createShader(r);
    canvas.drawRect(r, _p);
    // Warm glow behind the hero.
    _p.shader = RadialGradient(
      colors: [
        const Color(0xFFFF9A3D).withValues(alpha: 0.32),
        const Color(0x00FF9A3D)
      ],
    ).createShader(Rect.fromCircle(
        center: Offset(size.width / 2, size.height * 0.5),
        radius: size.width * 0.8));
    canvas.drawRect(r, _p);
    _p.shader = null;
    // Slow god-rays from the top.
    for (var i = 0; i < 5; i++) {
      final x = size.width * (0.1 + 0.2 * i) + math.sin(t * 0.15 + i) * 30;
      final path = Path()
        ..moveTo(x - 20, 0)
        ..lineTo(x + 30, 0)
        ..lineTo(x + 150, size.height)
        ..lineTo(x - 10, size.height)
        ..close();
      _p.color = Color.fromRGBO(
          255, 230, 170, 0.035 + 0.02 * math.sin(t * 0.5 + i * 2));
      canvas.drawPath(path, _p);
    }
    // Rising embers.
    for (var i = 0; i < 46; i++) {
      final sp = 18 + _n(i + 7) * 40;
      final y = size.height - ((t * sp + _n(i) * size.height * 3) %
          (size.height + 40));
      final x = _n(i + 90) * size.width +
          math.sin(t * 0.7 + i * 1.3) * (10 + _n(i + 3) * 18);
      final life = (y / size.height).clamp(0.0, 1.0);
      _p.color = Color.fromRGBO(
          255, (150 + 90 * _n(i + 5)).round(), 60, 0.75 * life);
      canvas.drawCircle(Offset(x, y), 1 + _n(i + 11) * 2.2, _p);
    }
  }

  @override
  bool shouldRepaint(EmberBackdrop old) => false;
}
