import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(MaterialApp(
    home: FallingObjectsGame(),
    debugShowCheckedModeBanner: false,
  ));
}

class FallingObjectsGame extends StatefulWidget {
  @override
  _FallingObjectsGameState createState() => _FallingObjectsGameState();
}

class FallingObject {
  double x;
  double y;
  String type;

  FallingObject(this.x, this.y, this.type);
}

class _FallingObjectsGameState extends State<FallingObjectsGame> {
  double bucketX = 0;
  List<FallingObject> objects = [];
  int score = 0;
  int lives = 3;
  int level = 1;
  bool isGameOver = false;
  bool showInstructions = true;
  Timer? gameLoop;
  final focusNode = FocusNode();

  void startGame() {
    setState(() {
      showInstructions = false;
      focusNode.requestFocus();
      score = 0;
      lives = 3;
      level = 1;
      isGameOver = false;
      objects.clear();
    });

    gameLoop = Timer.periodic(const Duration(milliseconds: 40), (timer) {
      if (!isGameOver) {
        setState(() {
          // Move objects down
          objects.forEach((obj) => obj.y += 0.01 + level * 0.002);

          objects.removeWhere((obj) {
            // If object goes below screen - just remove, no life cut
            if (obj.y > 1.1) {
              return true;
            }

            // Catching object
            if ((obj.y - 0.9).abs() < 0.05 && (obj.x - bucketX).abs() < 0.25) {
              if (obj.type == 'bad') {
                // Lose life ONLY if we catch the moon
                lives--;
              } else if (obj.type == 'bonus') {
                score += 2;
              } else {
                score++;
              }
              if (lives <= 0) {
                isGameOver = true;
                gameLoop?.cancel();
              }
              return true;
            }
            return false;
          });

          // Randomly spawn objects
          if (Random().nextDouble() < 0.05) {
            String type;
            double chance = Random().nextDouble();
            if (chance < 0.1) {
              type = 'bonus';
            } else if (chance < 0.3) {
              type = 'bad';
            } else {
              type = 'good';
            }
            objects.add(FallingObject(Random().nextDouble() * 2 - 1, -1, type));
          }

          // Increase level every 5 points
          if (score != 0 && score % 5 == 0) {
            level = (score ~/ 5) + 1;
          }
        });
      }
    });
  }

  void moveBucket(double direction) {
    setState(() {
      bucketX += direction;
      bucketX = bucketX.clamp(-1.0, 1.0);
    });
  }

  Widget getObjectWidget(FallingObject obj) {
    IconData icon;
    Color color;
    switch (obj.type) {
      case 'bonus':
        icon = Icons.favorite;
        color = Colors.pinkAccent;
        break;
      case 'bad':
        icon = Icons.brightness_3; // Moon
        color = Colors.redAccent;
        break;
      default:
        icon = Icons.star;
        color = Colors.cyanAccent;
    }
    return Align(
      alignment: Alignment(obj.x, obj.y),
      child: Icon(
        icon,
        size: 40,
        color: color,
        shadows: [
          Shadow(
            blurRadius: 15,
            color: color,
            offset: Offset(0, 0),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    gameLoop?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RawKeyboardListener(
      focusNode: focusNode,
      autofocus: true,
      onKey: (event) {
        if (event is RawKeyDownEvent) {
          if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
            moveBucket(-0.1);
          } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
            moveBucket(0.1);
          }
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // Falling objects
            ...objects.map((obj) => getObjectWidget(obj)).toList(),

            // Bucket
            Align(
              alignment: Alignment(bucketX, 0.9),
              child: Icon(
                Icons.shopping_basket,
                size: 80,
                color: Colors.lightBlueAccent,
                shadows: [
                  Shadow(
                    blurRadius: 20,
                    color: Colors.cyanAccent,
                    offset: Offset(0, 0),
                  ),
                ],
              ),
            ),

            // Score, level, lives
            Positioned(
              top: 40,
              left: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Score: $score',
                      style: const TextStyle(
                          color: Colors.cyanAccent,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                  Text('Level: $level',
                      style: const TextStyle(
                          color: Colors.cyanAccent, fontSize: 18)),
                  Text('Lives: $lives',
                      style: const TextStyle(
                          color: Colors.pinkAccent, fontSize: 18)),
                ],
              ),
            ),

            // Controls
            // Positioned(
            //   bottom: 40,
            //   left: 20,
            //   child: FloatingActionButton(
            //     onPressed: () => moveBucket(-0.1),
            //     backgroundColor: Colors.blue,
            //     child: const Icon(Icons.arrow_left),
            //   ),
            // ),
            // Positioned(
            //   bottom: 40,
            //   right: 20,
            //   child: FloatingActionButton(
            //     onPressed: () => moveBucket(0.1),
            //     backgroundColor: Colors.blue,
            //     child: const Icon(Icons.arrow_right),
            //   ),
            // ),

            // Game over
            if (isGameOver)
              Center(
                child: Container(
                  color: Colors.black.withOpacity(0.8),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Game Over',
                          style: TextStyle(
                              color: Colors.redAccent,
                              fontSize: 30,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: startGame,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.cyanAccent),
                        child: const Text('Restart',
                            style: TextStyle(color: Colors.black)),
                      )
                    ],
                  ),
                ),
              ),

            // Instructions
            if (showInstructions)
              Container(
                color: Colors.black.withOpacity(0.95),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('🎮 How to Play',
                          style: TextStyle(
                              color: Colors.cyanAccent,
                              fontSize: 32,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      const Text('⭐ Star: +1 Score',
                          style: TextStyle(
                              color: Colors.cyanAccent, fontSize: 20)),
                      const Text('❤️ Heart: +2 Score',
                          style: TextStyle(
                              color: Colors.pinkAccent, fontSize: 20)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.brightness_3,
                              color: Colors.redAccent, size: 28),
                          SizedBox(width: 5),
                          Text(': -1 Life (if caught)',
                              style: TextStyle(
                                  color: Colors.redAccent, fontSize: 20)),
                        ],
                      ),
                      const SizedBox(height: 30),
                      const Text('Move using ⬅️ ➡️ keys or buttons',
                          style:
                          TextStyle(color: Colors.white70, fontSize: 16)),
                      const SizedBox(height: 30),
                      ElevatedButton(
                        onPressed: startGame,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.cyanAccent),
                        child: const Text('Start Game',
                            style: TextStyle(
                                color: Colors.black, fontSize: 18)),
                      )
                    ],
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }
}
