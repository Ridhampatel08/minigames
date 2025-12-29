import 'dart:math';
import 'package:flutter/material.dart';
import 'package:animated_background/animated_background.dart';
import 'package:project/Screens/Screen2/Screen2.dart'; // 🔁 Update the path as needed

class tictactoe extends StatefulWidget {
  const tictactoe({super.key});

  @override
  State<tictactoe> createState() => _TicTacToeState();
}

class _TicTacToeState extends State<tictactoe> with TickerProviderStateMixin {
  List<String> board = List.filled(9, '');
  bool xTurn = true;
  String winner = '';
  bool playWithAI = true;

  @override
  void initState() {
    super.initState();
    _showInstructions();
  }

  void _showInstructions() async {
    await Future.delayed(Duration.zero);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.black87,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "How to Play?",
          style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          "• The game is played on a 3×3 grid.\n\n"
              "• Player X always goes first.\n\n"
              "• Players take turns putting their marks in empty squares.\n\n"
              "• The first to get 3 of their marks in a row (vertically, horizontally, or diagonally) wins.\n\n"
              "• If all 9 squares are full and no player has 3 in a row, the game is a draw.",
          style: TextStyle(color: Colors.white70, fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _chooseMode();
            },
            child: const Text("Got it!", style: TextStyle(color: Colors.cyanAccent)),
          ),
        ],
      ),
    );
  }

  void _chooseMode() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black87,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Choose Mode',
                style: TextStyle(
                  fontSize: 22,
                  color: Colors.cyanAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() => playWithAI = true);
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.computer, color: Colors.white),
                label: const Text("Play with AI 🤖"),
                style: _buttonStyle(),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() => playWithAI = false);
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.person, color: Colors.white),
                label: const Text("Play with Friend 👤"),
                style: _buttonStyle(),
              ),
            ],
          ),
        );
      },
    );
  }

  ButtonStyle _buttonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: Colors.transparent,
      side: const BorderSide(color: Colors.cyanAccent),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      foregroundColor: Colors.cyanAccent,
    );
  }

  void _handleTap(int index) {
    if (board[index] != '' || winner != '') return;

    setState(() {
      board[index] = xTurn ? 'X' : 'O';
      xTurn = !xTurn;
      winner = _checkWinner();
    });

    if (playWithAI && !xTurn && winner == '') {
      Future.delayed(const Duration(milliseconds: 300), _aiMove);
    }
  }

  void _aiMove() {
    if (winner != '') return;

    int move = _getBestMove();
    if (move != -1) {
      setState(() {
        board[move] = 'O';
        xTurn = true;
        winner = _checkWinner();
      });
    }
  }

  int _getBestMove() {
    for (int i = 0; i < 9; i++) {
      if (board[i] == '') {
        board[i] = 'O';
        if (_checkWinner() == 'O') {
          board[i] = '';
          return i;
        }
        board[i] = '';
      }
    }

    for (int i = 0; i < 9; i++) {
      if (board[i] == '') {
        board[i] = 'X';
        if (_checkWinner() == 'X') {
          board[i] = '';
          return i;
        }
        board[i] = '';
      }
    }

    List<int> empty = [];
    for (int i = 0; i < 9; i++) {
      if (board[i] == '') empty.add(i);
    }
    return empty.isEmpty ? -1 : empty[Random().nextInt(empty.length)];
  }

  String _checkWinner() {
    const winPatterns = [
      [0, 1, 2],
      [3, 4, 5],
      [6, 7, 8],
      [0, 3, 6],
      [1, 4, 7],
      [2, 5, 8],
      [0, 4, 8],
      [2, 4, 6],
    ];

    for (var pattern in winPatterns) {
      String a = board[pattern[0]];
      String b = board[pattern[1]];
      String c = board[pattern[2]];
      if (a != '' && a == b && b == c) return a;
    }

    if (!board.contains('')) return 'Draw';
    return '';
  }

  void _resetGame() {
    setState(() {
      board = List.filled(9, '');
      xTurn = true;
      winner = '';
    });
    _chooseMode();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: AnimatedBackground(
        vsync: this,
        behaviour: RandomParticleBehaviour(
          options: ParticleOptions(
            baseColor: Colors.cyanAccent,
            particleCount: 80,
            spawnMinRadius: 1,
            spawnMaxRadius: 4,
            spawnMinSpeed: 10,
            spawnMaxSpeed: 30,
            minOpacity: 0.1,
            maxOpacity: 0.5,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              children: [
                const Text(
                  "Tic Tac Toe Neon",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.cyanAccent,
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.cyanAccent.withOpacity(0.4)),
                    color: Colors.white.withOpacity(0.05),
                  ),
                  child: Text(
                    winner != ''
                        ? (winner == 'Draw' ? "It's a Draw!" : "$winner Wins!")
                        : (playWithAI
                        ? (xTurn ? "Your Turn (X)" : "AI's Turn (O)")
                        : (xTurn ? "Player X's Turn" : "Player O's Turn")),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyanAccent,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                    ),
                    itemCount: 9,
                    itemBuilder: (context, index) => GestureDetector(
                      onTap: () => _handleTap(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.white.withOpacity(0.05),
                          border: Border.all(
                            color: board[index] == 'X'
                                ? Colors.blueAccent
                                : board[index] == 'O'
                                ? Colors.redAccent
                                : Colors.cyanAccent.withOpacity(0.3),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: board[index] == 'X'
                                  ? Colors.blueAccent.withOpacity(0.6)
                                  : board[index] == 'O'
                                  ? Colors.redAccent.withOpacity(0.6)
                                  : Colors.cyanAccent.withOpacity(0.3),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            board[index],
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: board[index] == 'X'
                                  ? Colors.blueAccent
                                  : Colors.redAccent,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => GamePage()),
                    );
                  },
                  icon: const Icon(Icons.arrow_back, color: Colors.cyanAccent),
                  label: const Text(
                    "Back to Menu",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyanAccent,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    side: const BorderSide(color: Colors.cyanAccent),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _resetGame,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    side: const BorderSide(color: Colors.cyanAccent),
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Restart & Choose Mode",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyanAccent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
