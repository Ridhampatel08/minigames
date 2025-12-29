import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:project/Screens/Screen2/Screen2.dart';

void main() {
  runApp(MaterialApp(
    home: FlappyBirdGame(),
    debugShowCheckedModeBanner: false,
  ));
}

// Placeholder Screen2
class Screen2 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Screen 2")),
      body: Center(
        child: Text(
          "Welcome to Screen 2!",
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}

class FlappyBirdGame extends StatefulWidget {
  @override
  _FlappyBirdGameState createState() => _FlappyBirdGameState();
}

class _FlappyBirdGameState extends State<FlappyBirdGame> {
  static double birdY = 0;
  double initialPos = birdY;
  double height = 0;
  double time = 0;
  double gravity = -4.9;
  double velocity = 2.8; // jump power
  bool gameStarted = false;
  Timer? timer;
  double birdSize = 50;

  // Pipe
  double pipeX = 2;
  double pipeWidth = 80;
  double pipeHeight = 200;
  double pipeY = 0.6;

  double pipeSpeed = 0.02; // starting speed

  int score = 0;
  int bestScore = 0;

  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  void jump() {
    setState(() {
      time = 0;
      initialPos = birdY;
    });
  }

  void startGame() {
    gameStarted = true;
    time = 0;
    initialPos = birdY;
    timer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      time += 0.03;
      height = gravity * time * time + velocity * time;
      setState(() {
        birdY = initialPos - height;

        // Increase speed gradually with score
        pipeSpeed = 0.02 + (score * 0.002);
        if (pipeSpeed > 0.07) pipeSpeed = 0.07; // cap max speed

        // Move pipe
        pipeX -= pipeSpeed;
        if (pipeX < -1.5) {
          pipeX += 3;
          pipeHeight = 150 + Random().nextInt(150).toDouble();
          score++;
          if (score > bestScore) bestScore = score;
        }

        // Collision detection
        if (birdY > 1 || birdY < -1 || hitPipe()) {
          gameOver();
        }
      });
    });
  }

  bool hitPipe() {
    if (pipeX < 0.2 && pipeX > -0.2) {
      if (birdY > pipeY - (pipeHeight / MediaQuery.of(context).size.height)) {
        return true;
      }
    }
    return false;
  }

  void gameOver() {
    timer?.cancel();
    gameStarted = false;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.lightBlue[50],
        title: Text("Game Over", style: TextStyle(color: Colors.red)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Score: $score", style: TextStyle(fontSize: 18)),
            Text("Best: $bestScore", style: TextStyle(fontSize: 18)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              resetGame();
              startGame();
            },
            child: Text("Restart", style: TextStyle(color: Colors.blue)),
          )
        ],
      ),
    );
  }

  void resetGame() {
    setState(() {
      birdY = 0;
      score = 0;
      pipeX = 2;
      time = 0;
      pipeSpeed = 0.02; // reset speed
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return RawKeyboardListener(
      focusNode: _focusNode,
      onKey: (RawKeyEvent event) {
        if (event is RawKeyDownEvent) {
          if (event.logicalKey == LogicalKeyboardKey.space) {
            if (gameStarted) {
              jump();
            } else {
              startGame();
            }
          }
        }
      },
      child: GestureDetector(
        onTap: () {
          if (gameStarted) {
            jump();
          } else {
            startGame();
          }
        },
        child: Scaffold(
          body: Stack(
            children: [
              // Background
              Positioned.fill(
                child: Image.asset(
                  "assets/images/cloudbackground.png",
                  fit: BoxFit.cover,
                ),
              ),

              // Back Button
              Positioned(
                top: 40, // adjust as needed
                left: 10,
                child: IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.white, size: 30),
                  onPressed: () {
                    timer?.cancel();
                    gameStarted = false;

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => GamePage()),
                    );
                  },
                ),
              ),

              // Bird
              AnimatedContainer(
                alignment: Alignment(0, birdY),
                duration: const Duration(milliseconds: 0),
                child: Image.asset(
                  "assets/images/bird.png",
                  width: birdSize,
                  height: birdSize,
                ),
              ),

              // Bottom Pipe only
              AnimatedContainer(
                alignment: Alignment(pipeX, pipeY),
                duration: const Duration(milliseconds: 0),
                child: Image.asset(
                  "assets/images/bottompipe.png",
                  width: pipeWidth,
                  height: pipeHeight,
                  fit: BoxFit.fill,
                ),
              ),

              // Instructions and Tap to play
              if (!gameStarted)
                Center(
                  child: Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "HOW TO PLAY",
                          style: TextStyle(
                            fontSize: 24,
                            color: Colors.yellow,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          "• Tap the screen or press SPACE to make the bird jump.\n"
                              "• Avoid the pipes.\n"
                              "• Try to score as much as possible!",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 20),
                        Text(
                          "TAP OR PRESS SPACE TO PLAY",
                          style: TextStyle(
                            fontSize: 20,
                            color: Colors.greenAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Score bar
              Positioned(
                bottom: 0,
                child: Container(
                  height: 80,
                  width: screenWidth,
                  color: Colors.brown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text("Score: $score",
                          style: TextStyle(
                              fontSize: 20,
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                      Text("Best: $bestScore",
                          style: TextStyle(
                              fontSize: 20,
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                      Text("Speed: ${pipeSpeed.toStringAsFixed(2)}",
                          style: TextStyle(
                              fontSize: 16,
                              color: Colors.yellow,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
