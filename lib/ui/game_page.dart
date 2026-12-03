import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/game_cubit.dart';
import '../cubit/game_state.dart';
import 'app_colors.dart';
import 'game_board.dart';
import 'swipe_detector.dart';

/// The single screen of the app: header, scores, board and game-over overlay.
class GamePage extends StatelessWidget {
  const GamePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<GameCubit>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        // Rebuilds whenever the cubit emits a new GameState.
        child: BlocBuilder<GameCubit, GameState>(
          builder: (context, state) {
            return SwipeDetector(
              onSwipe: cubit.swipe,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _Header(state: state, onRestart: cubit.restart),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final size = min(
                            min(constraints.maxWidth, constraints.maxHeight),
                            480.0,
                          );
                          return Center(
                            child: Stack(
                              children: [
                                GameBoard(state: state, size: size),
                                Positioned.fill(
                                  child: _GameOverOverlay(
                                    visible: state.isGameOver,
                                    score: state.score,
                                    onRestart: cubit.restart,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const Text(
                      'Swipe to merge matching tiles. Reach 2048!',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.state, required this.onRestart});

  final GameState state;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: FittedBox(
                alignment: Alignment.centerLeft,
                fit: BoxFit.scaleDown,
                child: Text(
                  'Merge2048',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            _ScoreBox(label: 'SCORE', value: state.score),
            const SizedBox(width: 8),
            _ScoreBox(label: 'BEST', value: state.bestScore),
          ],
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            onPressed: onRestart,
            icon: const Icon(Icons.refresh),
            label: const Text('New game'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.background,
            ),
          ),
        ),
      ],
    );
  }
}

class _ScoreBox extends StatelessWidget {
  const _ScoreBox({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 72),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
            ),
          ),
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Fades in over the board when no moves are left.
class _GameOverOverlay extends StatelessWidget {
  const _GameOverOverlay({
    required this.visible,
    required this.score,
    required this.onRestart,
  });

  final bool visible;
  final int score;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 400),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.background.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Game over',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Score: $score',
                style: const TextStyle(
                  fontSize: 18,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: onRestart,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.background,
                ),
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
