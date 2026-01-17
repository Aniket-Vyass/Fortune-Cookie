import 'dart:math';

import 'package:flutter/material.dart';

class FortuneModels extends ChangeNotifier {
  String _currentFortune = "";
  final _fortuneList = [
    "You will have a great day!",
    "Success is on the horizon.",
    "Happiness is a choice.",
    "Adventure awaits you.",
    "Believe in yourself and all that you are.",
  ];

  String get currentFortune => _currentFortune;

  FortuneModel() {
    _generateRandomFortune();
  }

  void _generateRandomFortune() {
    var random = Random();
    int randNum = random.nextInt(_fortuneList.length);
    _currentFortune = _fortuneList[randNum];
    notifyListeners();
  }

  //method to get a new random Fortune
  void getNewFortune() {
    _generateRandomFortune();
  }
}
