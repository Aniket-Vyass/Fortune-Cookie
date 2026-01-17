import 'dart:math';

import 'package:flutter/material.dart';
import 'package:fortune_cookie/FortuneModels.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => FortuneModels(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  MyHomePage({super.key, required this.title});

  String _currentFotune = "";
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage>
    with SingleTickerProviderStateMixin {
  // Animation controllers
  late AnimationController _controller;
  late Animation<double> _cookieRotation;
  late Animation<double> _cardRotation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    // Initialize animation controller
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    // Cookie spins clockwise (0 to 2π)
    _cookieRotation = Tween<double>(
      begin: 0,
      end: 2 * pi,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // Card spins counter-clockwise (0 to -2π) and faster (3 rotations)
    _cardRotation = Tween<double>(
      begin: 0,
      end: -3 * pi,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // Bounce effect: scale from 1.0 to 1.2 and back to 1.0
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.0,
          end: 1.2,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.2,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.bounceOut)),
        weight: 50,
      ),
    ]).animate(_controller);

    // Glow effect: opacity pulses during animation
    _glowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // void _randomFortune() {
  //   // Start the animation
  //   _controller.forward(from: 0);

  //   var random = Random();
  //   int fortune = random.nextInt(_fortuneList.length);
  //   setState(() {
  //     _currentFortune = _fortuneList[fortune];
  //     print("State change : $_currentFortune");
  //   });

  //   print(_currentFortune);
  // }

  @override
  Widget build(BuildContext context) {
    print("Building the widget tree");
    final fortune = Provider.of<FortuneModels>(context);
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.purple.shade50, Colors.white],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Image.asset(
                'assets/images/image.png',
                width: 300,
                alignment: AlignmentGeometry.topCenter,
                fit: BoxFit.cover,
              ),
              SizedBox(height: 50),
              // Animated cookie with rotation, scale, and glow
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Transform.rotate(
                      angle: _cookieRotation.value,
                      child: Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: Colors.amber.withOpacity(
                                _glowAnimation.value * 0.6,
                              ),
                              blurRadius: 30 * _glowAnimation.value,
                              spreadRadius: 10 * _glowAnimation.value,
                            ),
                          ],
                        ),
                        child: child,
                      ),
                    ),
                  );
                },
                child: Image.asset(
                  'assets/images/fortune-cookie.png',
                  width: 250,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(height: 10),
              Text(
                "Your Fortune Cookie Says:",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 25,
                  color: Colors.deepPurple.shade700,
                ),
              ),
              SizedBox(height: 20),
              // Animated card with opposite rotation, scale, and glow
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Transform.rotate(
                      angle: _cardRotation.value,
                      child: Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: Colors.deepPurple.withOpacity(
                                _glowAnimation.value * 0.5,
                              ),
                              blurRadius: 25 * _glowAnimation.value,
                              spreadRadius: 8 * _glowAnimation.value,
                            ),
                          ],
                        ),
                        child: Transform.rotate(
                          angle: -_cardRotation
                              .value, // Counter-rotate the content
                          child: child,
                        ),
                      ),
                    ),
                  );
                },
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Container(
                    constraints: BoxConstraints(minWidth: 300),
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      fortune.currentFortune.isEmpty
                          ? 'Press the button!'
                          : fortune.currentFortune,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 18,
                        color: Colors.deepPurple.shade800,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 30),
              // Elevated button with hover effect
              ElevatedButton(
                onPressed: () => fortune.getNewFortune(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 5,
                ),
                child: Text(
                  "Get Fortune",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    fontStyle: FontStyle.italic,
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
