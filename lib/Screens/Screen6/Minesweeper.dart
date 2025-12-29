import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    home: Minesweeper(),
    debugShowCheckedModeBanner: false,
  ));
}

class Minesweeper extends StatefulWidget {
  const Minesweeper({super.key});

  @override
  State<Minesweeper> createState() => _MinesweeperState();
}

class _MinesweeperState extends State<Minesweeper> {
  final int rows = 8;
  final int cols = 8;
  final int bombCount = 10;
  late List<List<Cell>> grid;
  bool gameOver = false;
  bool gameWon = false;
  Timer? _timer;
  int _secondsElapsed = 0;

  @override
  void initState() {
    super.initState();
    _initializeGame();
    showInstructions(); // 👈 Show popup instructions
  }

  void showInstructions() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (_) => AlertDialog(
          backgroundColor: Colors.black87,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text(
            '🧨 How to Play Minesweeper',
            style: TextStyle(
              color: Colors.cyanAccent,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('💣 Bomb: Game Over if tapped', style: TextStyle(color: Colors.redAccent)),
              Text('🚩 Flag: Long press to toggle flag', style: TextStyle(color: Colors.orange)),
              Text('🕹️ Tap to reveal a tile', style: TextStyle(color: Colors.greenAccent)),
              Text('• Empty cell: Safe area', style: TextStyle(color: Colors.white70)),
              Text('🎯 Goal: Reveal all non-bomb tiles!', style: TextStyle(color: Colors.lightBlueAccent)),
              SizedBox(height: 12),
              Text('⚠️ Avoid tapping bombs!', style: TextStyle(color: Colors.pinkAccent)),
            ],
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.cyanAccent),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Start Game"),
            )
          ],
        ),
      );
    });
  }

  void _initializeGame() {
    grid = List.generate(rows, (r) => List.generate(cols, (c) => Cell()));
    gameOver = false;
    gameWon = false;
    _secondsElapsed = 0;
    _placeBombs();
    _calculateNumbers();
    _startTimer();
    setState(() {});
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!gameOver && !gameWon) {
        setState(() {
          _secondsElapsed++;
        });
      }
    });
  }

  void _placeBombs() {
    int bombsPlaced = 0;
    final random = Random();
    while (bombsPlaced < bombCount) {
      int r = random.nextInt(rows);
      int c = random.nextInt(cols);
      if (!grid[r][c].isBomb) {
        grid[r][c].isBomb = true;
        bombsPlaced++;
      }
    }
  }

  void _calculateNumbers() {
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (grid[r][c].isBomb) continue;
        int count = 0;
        for (int i = -1; i <= 1; i++) {
          for (int j = -1; j <= 1; j++) {
            int nr = r + i, nc = c + j;
            if (nr >= 0 && nr < rows && nc >= 0 && nc < cols && grid[nr][nc].isBomb) {
              count++;
            }
          }
        }
        grid[r][c].adjacentBombs = count;
      }
    }
  }

  void _reveal(int r, int c) {
    if (r < 0 || c < 0 || r >= rows || c >= cols || grid[r][c].isRevealed || grid[r][c].isFlagged) return;

    setState(() {
      grid[r][c].isRevealed = true;

      if (grid[r][c].isBomb) {
        gameOver = true;
        _revealAll();
        _timer?.cancel();
        return;
      }

      if (grid[r][c].adjacentBombs == 0) {
        for (int i = -1; i <= 1; i++) {
          for (int j = -1; j <= 1; j++) {
            _reveal(r + i, c + j);
          }
        }
      }

      _checkWin();
    });
  }

  void _revealAll() {
    for (var row in grid) {
      for (var cell in row) {
        cell.isRevealed = true;
      }
    }
  }

  void _checkWin() {
    int unrevealedCount = 0;
    for (var row in grid) {
      for (var cell in row) {
        if (!cell.isRevealed && !cell.isBomb) unrevealedCount++;
      }
    }
    if (unrevealedCount == 0) {
      gameWon = true;
      _revealAll();
      _timer?.cancel();
    }
  }

  int _remainingFlags() {
    int flagged = 0;
    for (var row in grid) {
      for (var cell in row) {
        if (cell.isFlagged) flagged++;
      }
    }
    return bombCount - flagged;
  }

  void _toggleFlag(int r, int c) {
    if (grid[r][c].isRevealed) return;
    setState(() {
      grid[r][c].isFlagged = !grid[r][c].isFlagged;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final tileSize = size.width / cols - 8;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('💣 Minesweeper', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.deepPurple.shade900,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _initializeGame,
          )
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.deepPurple.shade800,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text("⏱ Time: $_secondsElapsed s",
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                Text("🚩 Flags Left: ${_remainingFlags()}",
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          if (gameOver)
            const Text("Game Over!",
                style: TextStyle(color: Colors.redAccent, fontSize: 24, fontWeight: FontWeight.bold)),
          if (gameWon)
            const Text("You Win!",
                style: TextStyle(color: Colors.greenAccent, fontSize: 24, fontWeight: FontWeight.bold)),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: GridView.builder(
                  padding: const EdgeInsets.all(10),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 4,
                  ),
                  itemCount: rows * cols,
                  itemBuilder: (context, index) {
                    final r = index ~/ cols;
                    final c = index % cols;
                    final cell = grid[r][c];
                    return GestureDetector(
                      onTap: () => _reveal(r, c),
                      onLongPress: () => _toggleFlag(r, c),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: cell.isRevealed
                              ? Colors.deepPurple.shade700
                              : Colors.deepPurple.shade900,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.purpleAccent.withOpacity(0.6),
                              blurRadius: 6,
                              offset: const Offset(2, 2),
                            )
                          ],
                        ),
                        child: Center(
                          child: Text(
                            cell.isRevealed
                                ? (cell.isBomb
                                ? '💣'
                                : (cell.adjacentBombs > 0 ? '${cell.adjacentBombs}' : '•'))
                                : (cell.isFlagged ? '🚩' : ''),
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: cell.isBomb
                                  ? Colors.redAccent
                                  : cell.isFlagged
                                  ? Colors.orange
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}

class Cell {
  bool isBomb = false;
  bool isRevealed = false;
  bool isFlagged = false;
  int adjacentBombs = 0;
}
