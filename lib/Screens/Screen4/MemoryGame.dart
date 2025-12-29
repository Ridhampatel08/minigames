import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: MemoryGame(),
  ));
}

class MemoryGame extends StatefulWidget {
  const MemoryGame({super.key});

  @override
  State<MemoryGame> createState() => _MemoryGameState();
}

class _MemoryGameState extends State<MemoryGame> {
  List<String> _emojis = ['🍎', '🍌', '🍇', '🍒', '🍍', '🥝', '🥥', '🍊'];
  List<_CardModel> _cards = [];
  _CardModel? _firstCard;
  _CardModel? _secondCard;
  bool _wait = false;
  int _score = 0;
  int _attempts = 0;
  int _timeLeft = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startGame();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showInstructionDialog();
    });
  }

  void _showInstructionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.deepPurple.shade700,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('🧠 How to Play',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text(
              '🃏 Match all the pairs before time runs out!\n',
              style: TextStyle(color: Colors.white),
            ),
            Text(
              '🍎 🍌 🍇 🍒 🍍 🥝 🥥 🍊 - These are the emojis you need to match.\n\n'
                  '❓ - Hidden card.\n\n'
                  'Tap two cards. If they match, they stay flipped. If not, they flip back.\n\n'
                  'Try to match all pairs within 60 seconds!',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Start Game', style: TextStyle(color: Colors.tealAccent)),
          ),
        ],
      ),
    );
  }

  void _startGame() {
    _generateCards();
    _score = 0;
    _attempts = 0;
    _timeLeft = 60;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft == 0) {
        timer.cancel();
        _showGameOverDialog("Time's Up!");
      } else {
        setState(() {
          _timeLeft--;
        });
      }
    });
  }

  void _generateCards() {
    List<String> items = [..._emojis.take(6), ..._emojis.take(6)];
    items.shuffle(Random());
    _cards = items
        .map((e) => _CardModel(symbol: e, isFlipped: false, isMatched: false))
        .toList();
  }

  void _onCardTap(int index) {
    if (_wait || _cards[index].isFlipped || _cards[index].isMatched) return;

    setState(() {
      _cards[index].isFlipped = true;
    });

    if (_firstCard == null) {
      _firstCard = _cards[index];
    } else {
      _secondCard = _cards[index];
      _wait = true;
      _attempts++;

      Future.delayed(const Duration(seconds: 1), () {
        setState(() {
          if (_firstCard!.symbol == _secondCard!.symbol) {
            _firstCard!.isMatched = true;
            _secondCard!.isMatched = true;
            _score++;

            if (_cards.every((card) => card.isMatched)) {
              _timer?.cancel();
              _showGameOverDialog("You Win!");
            }
          } else {
            _firstCard!.isFlipped = false;
            _secondCard!.isFlipped = false;
          }
          _firstCard = null;
          _secondCard = null;
          _wait = false;
        });
      });
    }
  }

  void _showGameOverDialog(String title) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.black.withOpacity(0.85),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
        content: Text(
          'Score: $_score\nAttempts: $_attempts\nTime Left: $_timeLeft',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetGame();
            },
            child: const Text('Restart', style: TextStyle(fontSize: 16, color: Colors.tealAccent)),
          ),
        ],
      ),
    );
  }

  void _resetGame() {
    setState(() {
      _firstCard = null;
      _secondCard = null;
      _wait = false;
      _startGame();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = 4;
    final spacing = 10.0;
    final totalSpacing = spacing * (crossAxisCount - 1);
    final cardSize = (screenWidth - 40 - totalSpacing) / crossAxisCount;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1F),
      appBar: AppBar(
        title: const Text('Memory Match Game', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.deepPurple.shade800,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade800,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 2)),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Score: $_score', style: const TextStyle(fontSize: 18, color: Colors.white)),
                  Text('Attempts: $_attempts', style: const TextStyle(fontSize: 18, color: Colors.white)),
                  Text('Time: $_timeLeft', style: const TextStyle(fontSize: 18, color: Colors.white)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: 1,
              ),
              itemCount: _cards.length,
              itemBuilder: (context, index) {
                final card = _cards[index];
                return GestureDetector(
                  onTap: () => _onCardTap(index),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) {
                      final rotate = Tween(begin: pi, end: 0.0).animate(animation);
                      return AnimatedBuilder(
                        animation: rotate,
                        child: child,
                        builder: (context, child) {
                          final isUnder = (rotate.value < pi / 2);
                          return Transform(
                            transform: Matrix4.rotationY(rotate.value),
                            alignment: Alignment.center,
                            child: isUnder
                                ? child
                                : Transform(
                              transform: Matrix4.rotationY(pi),
                              alignment: Alignment.center,
                              child: child,
                            ),
                          );
                        },
                      );
                    },
                    child: Container(
                      key: ValueKey(card.isFlipped || card.isMatched),
                      width: cardSize,
                      height: cardSize,
                      decoration: BoxDecoration(
                        color: card.isMatched ? Colors.deepPurpleAccent : const Color(0xFF1E1E3F),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepPurpleAccent.withOpacity(0.6),
                            blurRadius: 6,
                            spreadRadius: 1,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        card.isFlipped || card.isMatched ? card.symbol : '❓',
                        style: GoogleFonts.notoColorEmoji(fontSize: 32),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: ElevatedButton.icon(
              onPressed: _resetGame,
              icon: const Icon(Icons.restart_alt, color: Colors.white),
              label: const Text('Restart Game', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                backgroundColor: Colors.deepPurpleAccent,
                textStyle: const TextStyle(fontSize: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardModel {
  final String symbol;
  bool isFlipped;
  bool isMatched;

  _CardModel({required this.symbol, this.isFlipped = false, this.isMatched = false});
}
