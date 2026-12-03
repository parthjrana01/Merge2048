import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../engine/tile.dart';
import 'app_colors.dart';

/// Draws one tile and plays its "appear" or "merge pop" animation.
class TileWidget extends StatelessWidget {
  const TileWidget({super.key, required this.tile, required this.size});

  final Tile tile;
  final double size;

  @override
  Widget build(BuildContext context) {
    final digits = tile.value.toString().length;
    final fontSize = size * (digits <= 2 ? 0.42 : (digits == 3 ? 0.34 : 0.26));

    // Keyed by id + value: the animation restarts only when the tile is new
    // or its value changes (a merge), not when it merely slides.
    return TweenAnimationBuilder<double>(
      key: ValueKey('${tile.id}-${tile.value}'),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 300),
      builder: (context, t, child) {
        // Wait for the slide (~first 40%) to finish before animating.
        final p = const Interval(0.4, 1, curve: Curves.easeOut).transform(t);
        var scale = 1.0;
        if (tile.isNew) {
          scale = p; // grow from 0 to full size
        } else if (tile.isMerged) {
          scale = 1 + 0.15 * sin(pi * p); // bump up to 115% and back
        }
        return Transform.scale(scale: scale, child: child);
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.tile(tile.value),
          borderRadius: BorderRadius.circular(size * 0.12),
        ),
        child: Center(
          child: Text(
            '${tile.value}',
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              color: AppColors.tileText(tile.value),
            ),
          ),
        ),
      ),
    );
  }
}
