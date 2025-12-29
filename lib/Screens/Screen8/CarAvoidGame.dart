import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:project/Screens/Screen2/Screen2.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(MaterialApp(
    home: CarAvoidGame(),
    debugShowCheckedModeBanner: false,
  ));
}

class CarAvoidGame extends StatefulWidget {
  @override
  _CarAvoidGameState createState() => _CarAvoidGameState();
}

class _CarAvoidGameState extends State<CarAvoidGame> {
  int lane = 1;
  List<int> obstacleLanes = [1];
  List<double> obstacleY = [-1];
  List<String> obstacleTypes = ['obstacle.png'];
  Timer? gameLoop;
  bool gameStarted = false;
  int score = 0;
  int highScore = 0;
  double speed = 0.02;
  FocusNode focusNode = FocusNode();

  double getLaneX(int lane) {
    switch (lane) {
      case 0:
        return -0.6;
      case 1:
        return 0.0;
      case 2:
        return 0.6;
      default:
        return 0.0;
    }
  }

  @override
  void initState() {
    super.initState();
    loadHighScore();
    Future.delayed(Duration.zero, showInstructionsDialog);
  }

  void showInstructionsDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('How to Play'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('🚗 Move your car using:'),
              Text('   • Left Arrow (←) or Swipe Left'),
              Text('   • Right Arrow (→) or Swipe Right'),
              SizedBox(height: 12),
              Text('🟡 Avoid:'),
              Text('   • 🚕 Yellow taxi (taxi2.png)'),
              Text('   • 🚧 Barricade (obstacle.png)'),
              SizedBox(height: 12),
              Text('🏁 Objective:'),
              Text('   • Stay alive and increase your score!'),
              SizedBox(height: 12),
              Text('💡 Tip:'),
              Text('   • Tap anywhere to start the game.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  void loadHighScore() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      highScore = prefs.getInt('highScore') ?? 0;
    });
  }

  void updateHighScore() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (score > highScore) {
      await prefs.setInt('highScore', score);
      setState(() {
        highScore = score;
      });
    }
  }

  void startGame() {
    gameStarted = true;
    score = 0;
    speed = 0.02;
    _spawnObstacles();
    focusNode.requestFocus();

    gameLoop = Timer.periodic(Duration(milliseconds: 30), (timer) {
      setState(() {
        for (int i = 0; i < obstacleY.length; i++) {
          obstacleY[i] += speed;

          if (obstacleY[i] > 1) {
            score++;
            speed += 0.001;
            _spawnObstacles();
          }

          if ((obstacleY[i] > 0.85 && obstacleY[i] < 1) &&
              (obstacleLanes[i] == lane)) {
            gameLoop?.cancel();
            showGameOverDialog();
          }
        }
      });
    });
  }

  void _spawnObstacles() {
    obstacleLanes = [];
    obstacleY = [];
    obstacleTypes = [];

    List<int> lanes = [0, 1, 2];
    lanes.shuffle();
    obstacleLanes.add(lanes[0]);
    obstacleY.add(-1);
    obstacleTypes.add(_randomObstacle());

    if (Random().nextBool()) {
      obstacleLanes.add(lanes[1]);
      obstacleY.add(-1);
      obstacleTypes.add(_randomObstacle());
    }
  }

  String _randomObstacle() {
    return Random().nextBool() ? 'obstacle.png' : 'taxi2.png';
  }

  void showGameOverDialog() {
    updateHighScore();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Game Over'),
        content: Text('Score: $score\nHigh Score: $highScore'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              resetGame();
            },
            child: Text('Restart'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => GamePage()), // ⬅ Add your main game hub here
              );
            },
            child: Text('Back to Game Hub'),
          ),
        ],
      ),
    );
  }

  void resetGame() {
    setState(() {
      lane = 1;
      _spawnObstacles();
      gameStarted = false;
    });
    startGame();
  }

  void moveLeft() {
    setState(() {
      if (lane > 0) lane--;
    });
  }

  void moveRight() {
    setState(() {
      if (lane < 2) lane++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RawKeyboardListener(
        focusNode: focusNode,
        onKey: (event) {
          if (event is RawKeyDownEvent) {
            if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
              moveLeft();
            } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
              moveRight();
            }
          }
        },
        child: GestureDetector(
          onTap: gameStarted ? null : startGame,
          onHorizontalDragUpdate: (details) {
            if (details.delta.dx > 0) {
              moveRight();
            } else if (details.delta.dx < 0) {
              moveLeft();
            }
          },
          child: Stack(
            children: [
              const ScrollingRoad(),

              Align(
                alignment: Alignment(0, -0.95),
                child: Text(
                  gameStarted ? "" : "Tap to Start",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    shadows: [Shadow(blurRadius: 8, color: Colors.black)],
                  ),
                ),
              ),

              ...List.generate(obstacleLanes.length, (i) {
                return Obstacle(
                  x: getLaneX(obstacleLanes[i]),
                  y: obstacleY[i],
                  image: obstacleTypes[i],
                );
              }),

              PlayerCar(x: getLaneX(lane)),

              Positioned(
                bottom: 16,
                left: 10,
                right: 10,
                child: Container(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.cyanAccent.withOpacity(0.5),
                        blurRadius: 12,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      'Score: $score | High Score: $highScore',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class PlayerCar extends StatelessWidget {
  final double x;
  const PlayerCar({required this.x});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment(x, 0.8),
      child: Image.asset(
        'assets/images/carrrr.png',
        width: 60,
        height: 100,
      ),
    );
  }
}

class Obstacle extends StatelessWidget {
  final double x;
  final double y;
  final String image;
  const Obstacle({required this.x, required this.y, required this.image});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment(x, y),
      child: Image.asset(
        'assets/images/$image',
        width: 60,
        height: 100,
      ),
    );
  }
}

class ScrollingRoad extends StatefulWidget {
  const ScrollingRoad({super.key});

  @override
  State<ScrollingRoad> createState() => _ScrollingRoadState();
}

class _ScrollingRoadState extends State<ScrollingRoad>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _position1 = 0;
  double _position2 = -1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 16),
    )
      ..addListener(() {
        setState(() {
          _position1 += 0.01;
          _position2 += 0.01;

          if (_position1 >= 1) _position1 = -1;
          if (_position2 >= 1) _position2 = -1;
        });
      })
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Align(
          alignment: Alignment(0, _position1),
          child: Image.asset(
            'assets/images/gifroad2.gif',
            fit: BoxFit.cover,
            width: double.infinity,
            height: MediaQuery.of(context).size.height,
          ),
        ),
        Align(
          alignment: Alignment(0, _position2),
          child: Image.asset(
            'assets/images/gifroad2.gif',
            fit: BoxFit.cover,
            width: double.infinity,
            height: MediaQuery.of(context).size.height,
          ),
        ),
      ],
    );
  }
}

