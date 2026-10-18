import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

enum AchiEmotion { idle, happy, sad }

class AchiAvatar extends StatelessWidget {
  final AchiEmotion emotion;

  const AchiAvatar({super.key, this.emotion = AchiEmotion.idle});

  String get _animationPath {
    switch (emotion) {
      case AchiEmotion.happy:
        return 'assets/animations/achi_happy.json';
      case AchiEmotion.sad:
        return 'assets/animations/achi_sad.json';
      case AchiEmotion.idle:
      default:
        return 'assets/animations/achi_idle.json';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Lottie.asset(
          _animationPath,
          height: 150,
          repeat: true,
        ),
        const SizedBox(height: 10),
        Text(
          _getEmotionText(),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
          ),
        ),
      ],
    );
  }

  String _getEmotionText() {
    switch (emotion) {
      case AchiEmotion.happy:
        return "Yay! You added a task!";
      case AchiEmotion.sad:
        return "No tasks yet... I'm lonely 🥺";
      case AchiEmotion.idle:
      default:
        return "Hi, I'm Achi 🤖";
    }
  }
}
