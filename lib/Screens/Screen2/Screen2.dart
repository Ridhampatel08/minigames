import 'package:flutter/material.dart';
import 'package:animated_background/animated_background.dart';
import 'package:project/Screens/Screeen7/NeonSnakeGame.dart';
import 'package:project/Screens/Screen10/flappybird.dart';
import 'package:project/Screens/Screen3/tictactoe.dart';
import 'package:project/Screens/Screen4/MemoryGame.dart';
import 'package:project/Screens/Screen5/SlidingPuzzle.dart';
import 'package:project/Screens/Screen6/Minesweeper.dart';
import 'package:project/Screens/Screen8/CarAvoidGame.dart';
import 'package:project/Screens/Screen9/FallingObjectsGame.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeIn = CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut);
    _fadeController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: AnimatedBackground(
        behaviour: RandomParticleBehaviour(
          options: ParticleOptions(
            baseColor: Colors.cyan,
            particleCount: 100,
            spawnMinSpeed: 10,
            spawnMaxSpeed: 30,
            spawnMinRadius: 1,
            spawnMaxRadius: 4,
            minOpacity: 0.1,
            maxOpacity: 0.7,
          ),
        ),
        vsync: this,
        child: FadeTransition(
          opacity: _fadeIn,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                children: [
                  const Text(
                    'Welcome, PlayerOne 👾',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyan,
                      letterSpacing: 1.8,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 1,
                      childAspectRatio: 4,
                      mainAxisSpacing: 20,
                      children: [
                        _gameCard(
                          emoji: '❌⭕',
                          title: 'Tic Tac Toe',
                          onTap: () => _navigateTo(context, const tictactoe()),
                        ),
                        _gameCard(
                          emoji: '🧠',
                          title: 'Memory Match',
                          onTap: () => _navigateTo(context, const MemoryGame()),
                        ),
                        _gameCard(
                          emoji: '💣',
                          title: 'Minesweeper',
                          onTap: () => _navigateTo(context, const Minesweeper()),
                        ),
                        _gameCard(
                          emoji: '🧩',
                          title: 'Sliding Puzzle',
                          onTap: () => _navigateTo(context, const SlidingPuzzle()),
                        ),
                        _gameCard(
                          emoji: '🐍',
                          title: 'Snake Game',
                          onTap: () => _navigateTo(context, const NeonSnakeGame()),
                        ),
                        _gameCard(
                          emoji: '🚗',
                          title: 'CarAvoidGame',
                          onTap: () => _navigateTo(context, CarAvoidGame()),
                        ),
                        _gameCard(
                          emoji: '❤️💣',
                          title: 'FallingObject',
                          onTap: () => _navigateTo(context, FallingObjectsGame()),
                        ),
                        _gameCard(
                          emoji: '🐦',
                          title: 'FlappyBird',
                          onTap: () => _navigateTo(context, FlappyBirdGame()),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _gameCard({
    required String emoji,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.cyanAccent.withOpacity(0.4), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.cyanAccent.withOpacity(0.2),
              blurRadius: 12,
              spreadRadius: 1,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 36),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.cyan,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            _glowingButton(onTap),
          ],
        ),
      ),
    );
  }

  Widget _glowingButton(VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.cyan),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.cyanAccent.withOpacity(0.6),
              blurRadius: 10,
              spreadRadius: 1.5,
              offset: const Offset(0, 0),
            ),
          ],
        ),
        child: const Text(
          'PLAY',
          style: TextStyle(
            color: Colors.blue,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }
}
