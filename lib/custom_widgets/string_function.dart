import 'package:flutter/material.dart';

class StringFunction extends StatefulWidget {
  const StringFunction({super.key});

  @override
  State<StringFunction> createState() => _StringFunctionState();
}

class _StringFunctionState extends State<StringFunction> {
  String formatText(String text) {
    String data = text.replaceAll('_', ' ');
    final splittedText = data.split(' ');
    final formattedText = splittedText.map((word) {
      return word[0].toUpperCase() + word.substring(1);
    }).toList();
    return formattedText.join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text(formatText('Hello_how are_you'))));
  }
}
