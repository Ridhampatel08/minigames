import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: SlidingPuzzle(),
  ));
}

class SlidingPuzzle extends StatefulWidget {
  const SlidingPuzzle({super.key});

  @override
  State<SlidingPuzzle> createState() => _SlidingPuzzleState();
}

class _SlidingPuzzleState extends State<SlidingPuzzle> {
  late List<int> _tiles;
  Timer? _timer;
  int _secondsRemaining = 180;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    _initializePuzzle();
  }

  void _initializePuzzle() {
    _tiles = List.generate(15, (i) => i + 1)..add(0);
    _tiles.shuffle();
    while (!_isSolvable(_tiles) || _isSolved()) {
      _tiles.shuffle();
    }
    _secondsRemaining = 180;
    _startTimer();
    _showInstructions(); // Show instructions at the start
    setState(() {});
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPaused) {
        if (_secondsRemaining <= 0) {
          timer.cancel();
          _showLoseDialog();
        } else {
          setState(() {
            _secondsRemaining--;
          });
        }
      }
    });
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
    });
  }

  bool _isSolvable(List<int> tiles) {
    int invCount = 0;
    for (int i = 0; i < 16; i++) {
      for (int j = i + 1; j < 16; j++) {
        if (tiles[i] != 0 && tiles[j] != 0 && tiles[i] > tiles[j]) {
          invCount++;
        }
      }
    }
    int blankRow = tiles.indexOf(0) ~/ 4;
    return (invCount + blankRow) % 2 == 0;
  }

  bool _isSolved() {
    for (int i = 0; i < 15; i++) {
      if (_tiles[i] != i + 1) return false;
    }
    return true;
  }

  void _moveTile(int index) {
    int emptyIndex = _tiles.indexOf(0);
    int row = index ~/ 4, col = index % 4;
    int emptyRow = emptyIndex ~/ 4, emptyCol = emptyIndex % 4;

    if ((row == emptyRow && (col - emptyCol).abs() == 1) ||
        (col == emptyCol && (row - emptyRow).abs() == 1)) {
      setState(() {
        _tiles[emptyIndex] = _tiles[index];
        _tiles[index] = 0;
      });

      if (_isSolved()) {
        _timer?.cancel();
        _showWinDialog();
      }
    }
  }

  void _showInstructions() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("🧩 How to Play", style: TextStyle(color: Colors.cyanAccent)),
          content: const Text(
            "Slide the tiles to arrange numbers from 1 to 15 in order.\n\n"
                "🟪 One space is always empty.\n"
                "🕒 You have 3 minutes to solve the puzzle.\n\n"
                "Good luck!",
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Start Game", style: TextStyle(color: Colors.purpleAccent)),
            )
          ],
        ),
      );
    });
  }

  void _showWinDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("🎉 You Win!", style: TextStyle(color: Colors.greenAccent)),
        content: const Text("Congratulations! You solved the puzzle.", style: TextStyle(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _initializePuzzle();
            },
            child: const Text("Play Again", style: TextStyle(color: Colors.purpleAccent)),
          )
        ],
      ),
    );
  }

  void _showLoseDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("⏰ Time's Up!", style: TextStyle(color: Colors.redAccent)),
        content: const Text("You ran out of time. Try again!", style: TextStyle(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _initializePuzzle();
            },
            child: const Text("Restart", style: TextStyle(color: Colors.purpleAccent)),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tileSize = MediaQuery.of(context).size.width / 4 - 24;
    final minutes = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    final progress = _secondsRemaining / 180;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("🧩 15 Puzzle", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.deepPurple.shade900,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause, color: Colors.white),
            onPressed: _togglePause,
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _initializePuzzle,
          )
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade800,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                "⏱ Time Left: $minutes:$seconds",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.white12,
                color: Colors.purpleAccent,
                minHeight: 8,
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade700,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(color: Colors.purpleAccent, blurRadius: 8, offset: Offset(0, 4)),
                ],
              ),
              child: const Text(
                "Rearrange the tiles to solve the puzzle",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ),
            SizedBox(
              width: tileSize * 4 + 24,
              height: tileSize * 4 + 24,
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                padding: const EdgeInsets.all(12),
                itemCount: 16,
                itemBuilder: (context, index) {
                  final tile = _tiles[index];
                  return GestureDetector(
                    onTap: () => _moveTile(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: tile == 0 ? Colors.transparent : Colors.deepPurpleAccent,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: tile == 0
                            ? []
                            : [
                          const BoxShadow(
                            color: Colors.purpleAccent,
                            blurRadius: 6,
                            offset: Offset(2, 2),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        tile == 0 ? '' : '$tile',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
