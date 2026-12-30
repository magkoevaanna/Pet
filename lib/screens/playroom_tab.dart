import 'dart:math';
import 'package:flutter/material.dart';

class PlayroomTab extends StatefulWidget {
  final bool isDisabled;
  final VoidCallback onWin;

  const PlayroomTab({
    super.key,
    required this.isDisabled,
    required this.onWin,
  });

  @override
  State<PlayroomTab> createState() => _PlayroomTabState();
}

class _PlayroomTabState extends State<PlayroomTab> {
  int winningIndex = 0;
  int? selectedIndex;
  bool roundFinished = false;
  String statusText = 'Угадай, где спрятано угощение!';

  @override
  void initState() {
    super.initState();
    _startNewRound();
  }

  void _startNewRound() {
    setState(() {
      winningIndex = Random().nextInt(3);
      selectedIndex = null;
      roundFinished = false;
      statusText = 'Угадай, где спрятано угощение!';
    });
  }

  void _pickCard(int index) {
    if (roundFinished || widget.isDisabled) return;

    setState(() {
      selectedIndex = index;
      roundFinished = true;
      if (index == winningIndex) {
        statusText = 'Победа! +20% радости и +2% близости';
        widget.onWin();
      } else {
        statusText = 'Мимо! Попробуй ещё разок';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isDisabled) {
      return const Center(
        child: Text(
          'Питомец сейчас спит 💤\nРазбуди его в спальне, чтобы поиграть',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          statusText,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(3, (index) {
            final isRevealed = roundFinished;
            final isWinner = index == winningIndex;
            final isSelected = index == selectedIndex;

            Color borderColor = const Color(0xFFFFD166);
            if (isRevealed && isWinner) {
              borderColor = const Color(0xFF06D6A0);
            } else if (isRevealed && isSelected && !isWinner) {
              borderColor = const Color(0xFFFF758F);
            }

            return GestureDetector(
              onTap: () => _pickCard(index),
              child: Container(
                width: 85,
                height: 110,
                decoration: BoxDecoration(
                  color: const Color(0xFF282138),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor, width: 3),
                ),
                child: Center(
                  child: Icon(
                    !isRevealed
                        ? Icons.help_outline
                        : isWinner
                            ? Icons.cake
                            : Icons.close,
                    size: 40,
                    color: borderColor,
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 24),
        if (roundFinished)
          ElevatedButton.icon(
            onPressed: _startNewRound,
            icon: const Icon(Icons.refresh),
            label: const Text(
              'Ещё раунд',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD166),
              foregroundColor: const Color(0xFF1A1625),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
          ),
      ],
    );
  }
}
