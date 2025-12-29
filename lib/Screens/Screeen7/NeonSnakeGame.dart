import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MaterialApp(
    home: NeonSnakeGame(),
    debugShowCheckedModeBanner: false,
  ));
}

class NeonSnakeGame extends StatefulWidget {
  const NeonSnakeGame({super.key});

  @override
  State<NeonSnakeGame> createState() => _NeonSnakeGameState();
}

enum Direction { up, down, left, right }

class _NeonSnakeGameState extends State<NeonSnakeGame> {
  static const int rowCount = 20;
  static const int colCount = 20;

  List<Point<int>> snake = [const Point(10, 10)];
  Point<int> food = const Point(5, 5);
  Direction direction = Direction.right;
  Timer? gameLoop;
  bool gameOver = false;
  final FocusNode _focusNode = FocusNode();
  final Duration tickRate = const Duration(milliseconds: 180);

  @override
  void initState() {
    super.initState();
    startGame();
    _focusNode.requestFocus();
    showInstructions(); // Show the instruction popup
  }

  void showInstructions() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (_) => AlertDialog(
          backgroundColor: Colors.black87,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text(
            '🕹️ How to Play',
            style: TextStyle(
              color: Colors.cyanAccent,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('🔷 Snake Head: Cyan (Glowing)', style: TextStyle(color: Colors.cyanAccent)),
              Text('🟩 Snake Body: Green', style: TextStyle(color: Colors.greenAccent)),
              Text('🔴 Food: Red Circle', style: TextStyle(color: Colors.redAccent)),
              SizedBox(height: 10),
              Text('🎮 Controls:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              Text('➡️ Use W A S D or Arrow Keys to move', style: TextStyle(color: Colors.white70)),
              Text('📱 Swipe on screen (for touch)', style: TextStyle(color: Colors.white70)),
              SizedBox(height: 10),
              Text('🚫 Don’t hit walls or yourself!', style: TextStyle(color: Colors.redAccent)),
            ],
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Colors.cyanAccent,
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Start'),
            ),
          ],
        ),
      );
    });
  }

  void startGame() {
    snake = [const Point(10, 10)];
    food = getRandomPoint();
    direction = Direction.right;
    gameOver = false;

    gameLoop?.cancel();
    gameLoop = Timer.periodic(tickRate, (_) {
      setState(() {
        moveSnake();
        checkCollision();
      });
    });
  }

  Point<int> getRandomPoint() {
    final random = Random();
    Point<int> newPoint;
    do {
      newPoint = Point(random.nextInt(colCount), random.nextInt(rowCount));
    } while (snake.contains(newPoint));
    return newPoint;
  }

  void moveSnake() {
    final head = snake.first;
    Point<int> newHead;

    switch (direction) {
      case Direction.up:
        newHead = Point(head.x, head.y - 1);
        break;
      case Direction.down:
        newHead = Point(head.x, head.y + 1);
        break;
      case Direction.left:
        newHead = Point(head.x - 1, head.y);
        break;
      case Direction.right:
        newHead = Point(head.x + 1, head.y);
        break;
    }

    snake.insert(0, newHead);
    if (newHead == food) {
      food = getRandomPoint();
    } else {
      snake.removeLast();
    }
  }

  void checkCollision() {
    final head = snake.first;
    if (head.x < 0 ||
        head.y < 0 ||
        head.x >= colCount ||
        head.y >= rowCount ||
        snake.skip(1).contains(head)) {
      gameOver = true;
      gameLoop?.cancel();
    }
  }

  void changeDirection(Direction newDirection) {
    if ((direction == Direction.up && newDirection == Direction.down) ||
        (direction == Direction.down && newDirection == Direction.up) ||
        (direction == Direction.left && newDirection == Direction.right) ||
        (direction == Direction.right && newDirection == Direction.left)) return;
    direction = newDirection;
  }

  Widget buildTile(Point<int> point) {
    if (snake.contains(point)) {
      bool isHead = snake.first == point;
      return Container(
        decoration: BoxDecoration(
          color: isHead ? Colors.cyanAccent : Colors.greenAccent,
          boxShadow: isHead
              ? [
            BoxShadow(
              color: Colors.cyanAccent.withOpacity(0.8),
              blurRadius: 8,
              spreadRadius: 2,
            ),
          ]
              : [],
          borderRadius: BorderRadius.circular(4),
        ),
      );
    } else if (point == food) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.redAccent,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.redAccent.withOpacity(0.8),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
      );
    } else {
      return Container(color: Colors.black);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.cyanAccent.shade400,
        title: const Text('🐍 Neon Snake'),
        centerTitle: true,
      ),
      body: RawKeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKey: (RawKeyEvent event) {
          if (event is RawKeyDownEvent) {
            final key = event.logicalKey.keyLabel.toLowerCase();

            if (key == 'w' || event.logicalKey == LogicalKeyboardKey.arrowUp) {
              changeDirection(Direction.up);
            } else if (key == 's' || event.logicalKey == LogicalKeyboardKey.arrowDown) {
              changeDirection(Direction.down);
            } else if (key == 'a' || event.logicalKey == LogicalKeyboardKey.arrowLeft) {
              changeDirection(Direction.left);
            } else if (key == 'd' || event.logicalKey == LogicalKeyboardKey.arrowRight) {
              changeDirection(Direction.right);
            }
          }
        },
        child: GestureDetector(
          onVerticalDragUpdate: (details) {
            if (details.delta.dy < 0) changeDirection(Direction.up);
            if (details.delta.dy > 0) changeDirection(Direction.down);
          },
          onHorizontalDragUpdate: (details) {
            if (details.delta.dx < 0) changeDirection(Direction.left);
            if (details.delta.dx > 0) changeDirection(Direction.right);
          },
          child: Column(
            children: [
              const SizedBox(height: 10),
              if (gameOver)
                const Text(
                  'GAME OVER',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              const SizedBox(height: 10),
              Expanded(
                child: Center(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.cyanAccent,
                        width: 4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.cyanAccent.withOpacity(0.6),
                          blurRadius: 12,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                    child: AspectRatio(
                      aspectRatio: colCount / rowCount,
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: rowCount * colCount,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: colCount,
                        ),
                        itemBuilder: (context, index) {
                          final x = index % colCount;
                          final y = index ~/ colCount;
                          return buildTile(Point(x, y));
                        },
                      ),
                    ),
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => setState(() => startGame()),
                icon: const Icon(Icons.replay),
                label: const Text("Restart"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyanAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                  textStyle: const TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    gameLoop?.cancel();
    _focusNode.dispose();
    super.dispose();
  }
}
