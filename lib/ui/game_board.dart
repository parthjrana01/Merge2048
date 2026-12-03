import 'package:material_ui/material_ui.dart';

import '../cubit/game_state.dart';
import '../engine/game_engine.dart';
import '../engine/tile.dart';
import 'app_colors.dart';
import 'tile_widget.dart';

/// The 4x4 board: a static grid of empty cells with animated tiles on top.
class GameBoard extends StatelessWidget {
  const GameBoard({super.key, required this.state, required this.size});

  static const _slideDuration = Duration(milliseconds: 120);

  final GameState state;
  final double size;

  @override
  Widget build(BuildContext context) {
    const n = GameEngine.size;
    final gap = size * 0.025;
    final cell = (size - gap * (n + 1)) / n;
    double offset(int index) => gap + index * (cell + gap);

    // Each tile is keyed by its id, so when its row/col changes Flutter keeps
    // the same widget and AnimatedPositioned slides it to the new spot.
    Widget positioned(Tile tile) => AnimatedPositioned(
      key: ValueKey(tile.id),
      duration: _slideDuration,
      curve: Curves.easeOut,
      left: offset(tile.col),
      top: offset(tile.row),
      width: cell,
      height: cell,
      child: TileWidget(tile: tile, size: cell),
    );

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.board,
        borderRadius: BorderRadius.circular(gap * 1.6),
      ),
      child: Stack(
        children: [
          for (var r = 0; r < n; r++)
            for (var c = 0; c < n; c++)
              Positioned(
                left: offset(c),
                top: offset(r),
                width: cell,
                height: cell,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.emptyCell,
                    borderRadius: BorderRadius.circular(cell * 0.12),
                  ),
                ),
              ),
          // Absorbed tiles go first (underneath) so they slide in and
          // disappear behind the tile they merged into.
          ...state.mergedAway.map(positioned),
          ...state.tiles.map(positioned),
        ],
      ),
    );
  }
}
