import 'package:flutter/material.dart';
import 'package:project/Screens/Screeen7/NeonSnakeGame.dart';
import 'package:project/Screens/Screen1/Screen1.dart';
import 'package:project/Screens/Screen10/flappybird.dart';
import 'package:project/Screens/Screen2/Screen2.dart';
import 'package:project/Screens/Screen3/tictactoe.dart';
import 'package:project/Screens/Screen4/MemoryGame.dart';
import 'package:project/Screens/Screen5/SlidingPuzzle.dart';
import 'package:project/Screens/Screen8/CarAvoidGame.dart';
import 'package:project/Screens/Screen9/FallingObjectsGame.dart';
import 'package:project/Screens/loading%20page/loadingpage.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      home: Screen1(),// This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}
