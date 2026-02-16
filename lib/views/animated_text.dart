// we use it where we change color and size of text with animation
import 'package:flutter/material.dart';

class AnimatedText extends StatefulWidget {
  const AnimatedText({super.key});

  @override
  State<AnimatedText> createState() => _AnimatedTextState();
}

class _AnimatedTextState extends State<AnimatedText> {
  bool _big = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedDefaultTextStyle(
                duration: Duration(seconds: 1),
                style: TextStyle(
                  fontSize: _big ? 36 : 24,
                  color: _big ? Colors.cyan : Colors.red,
                  fontWeight: _big ? FontWeight.bold : FontWeight.normal,
                ),
                child: Text('This is animated text'),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _big = !_big; 
                  });
                },
                child: Text("Animate"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
