import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../data/configs/stage_config.dart';
import '../../services/save_service.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/fantasy_widgets.dart';

/// Campaign map: six realms, five stages each, the fifth is the boss.
class StageSelectScreen extends StatefulWidget {
  const StageSelectScreen({super.key});

  @override
  State<StageSelectScreen> createState() => _StageSelectScreenState();
}

class _StageSelectScreenState extends State<StageSelectScreen>
    with SingleTickerProviderStateMixin {
  final _save = SaveService.instance;
  late final AnimationController _clock = AnimationController(
      vsync: this, duration: const Duration(seconds: 3600))
    ..forward();

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(child: CustomPaint(painter: EmberBackdrop(_clock))),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 14, 4),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: AppTheme.gold),
                      ),
                      const Expanded(child: GoldText('CAMPAIGN', size: 28)),
                      GoldBalance(gold: _save.gold),
                    ],
                  ),
                ),
                Expanded(
                  child: ValueListenableBuilder<int>(
                    valueListenable: _save.cleared,
                    builder: (_, cleared, _) => ListView.separated(
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 20),
                      itemCount: Stages.chapters.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => _ChapterCard(
                          chapter: Stages.chapters[i], cleared: cleared),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChapterCard extends StatelessWidget {
  const _ChapterCard({required this.chapter, required this.cleared});
  final ChapterDef chapter;
  final int cleared;

  @override
  Widget build(BuildContext context) {
    final first = chapter.index * StageDef.perChapter;
    final locked = first > cleared;
    final done = cleared >= first + StageDef.perChapter;
    final accent = chapter.theme.accent;
    return Opacity(
      opacity: locked ? 0.55 : 1,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(chapter.theme.shades[0], Colors.black, 0.45)!,
              const Color(0xF017112A),
            ],
          ),
          border: Border.all(color: accent.withValues(alpha: 0.8), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.withValues(alpha: 0.25),
                      border: Border.all(color: accent, width: 1.5)),
                  child: Text('${chapter.index + 1}',
                      style: TextStyle(
                          color: accent, fontWeight: FontWeight.w900)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(chapter.name.toUpperCase(),
                          style: TextStyle(
                              color: accent,
                              fontSize: 17,
                              letterSpacing: 1,
                              fontWeight: FontWeight.w900)),
                      Text(chapter.tagline,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
                if (locked)
                  const Icon(Icons.lock_rounded, color: Colors.white54)
                else if (done)
                  const Icon(Icons.verified_rounded, color: AppTheme.gold),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < StageDef.perChapter; i++)
                  _StageNode(
                      stage: Stages.all[first + i],
                      cleared: cleared,
                      accent: accent),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text('Boss: ${chapter.boss.name}',
                      style: const TextStyle(
                          color: Color(0xFFFF8A80),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700)),
                ),
                Text('Weak to ${chapter.weakTo.label}',
                    style: TextStyle(
                        color: chapter.weakTo.color,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StageNode extends StatelessWidget {
  const _StageNode(
      {required this.stage, required this.cleared, required this.accent});
  final StageDef stage;
  final int cleared;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final isDone = stage.global < cleared;
    final isCurrent = stage.global == cleared;
    final locked = stage.global > cleared;
    final size = stage.isBoss ? 56.0 : 48.0;
    return GestureDetector(
      onTap: locked
          ? null
          : () => Navigator.of(context)
              .pushNamed(Routes.gameplay, arguments: stage),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: locked
                    ? const [Color(0xFF3A3548), Color(0xFF1F1B2B)]
                    : isDone
                        ? [accent, Color.lerp(accent, Colors.black, 0.55)!]
                        : const [Color(0xFFFFE58A), Color(0xFFD9931A)],
              ),
              border: Border.all(
                  color: locked
                      ? Colors.white24
                      : isCurrent
                          ? Colors.white
                          : AppTheme.gold,
                  width: isCurrent ? 2.5 : 1.5),
              boxShadow: isCurrent
                  ? [
                      BoxShadow(
                          color: AppTheme.gold.withValues(alpha: 0.7),
                          blurRadius: 14)
                    ]
                  : null,
            ),
            child: Icon(
              locked
                  ? Icons.lock_rounded
                  : stage.isBoss
                      ? Icons.whatshot_rounded
                      : isDone
                          ? Icons.check_rounded
                          : Icons.play_arrow_rounded,
              size: stage.isBoss && !locked ? 30 : 24,
              color: locked ? Colors.white38 : const Color(0xFF1A1005),
            ),
          ),
          const SizedBox(height: 4),
          Text(stage.isBoss ? 'BOSS' : stage.label,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: locked
                      ? Colors.white38
                      : stage.isBoss
                          ? const Color(0xFFFF8A80)
                          : Colors.white)),
        ],
      ),
    );
  }
}
