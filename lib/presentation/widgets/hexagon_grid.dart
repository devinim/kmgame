import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/entities/game_state.dart';
import 'hexagon_tile.dart';

/// Responsive row of pointed-top hexagon letter cells for 4..10 letter words.
/// Guarantees zero horizontal overflow via [LayoutBuilder] + [FittedBox].
class HexagonGrid extends StatelessWidget {
  const HexagonGrid({
    super.key,
    required this.letterCount,
    required this.displayLetters,
    required this.revealedIndices,
    required this.activeCursorIndex,
    required this.status,
    required this.onTap,
  });

  final int letterCount;
  final List<String> displayLetters;
  final Set<int> revealedIndices;
  final int? activeCursorIndex;
  final HexagonStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('hexagon_grid_tap_area'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final count = math.max(1, letterCount);
            final gap = count >= 9 ? 3.0 : 5.0;
            final availableWidth =
                constraints.maxWidth.isFinite ? constraints.maxWidth : 360.0;
            final maxTileWidth =
                (availableWidth - gap * (count - 1)) / count;
            final tileWidth = maxTileWidth.clamp(24.0, 62.0);
            final tileHeight = tileWidth * 1.15;

            return Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(count, (index) {
                    final isRevealed = revealedIndices.contains(index);
                    final displayChar =
                        index < displayLetters.length ? displayLetters[index] : '';
                    final isActiveCursor = activeCursorIndex == index;

                    return Padding(
                      padding: EdgeInsets.only(right: index == count - 1 ? 0 : gap),
                      child: HexagonTile(
                        width: tileWidth,
                        height: tileHeight,
                        letter: displayChar,
                        status: status,
                        isRevealed: isRevealed,
                        isActiveCursor: isActiveCursor,
                      ),
                    );
                  }),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
