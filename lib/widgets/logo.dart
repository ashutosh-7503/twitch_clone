import 'package:flutter/material.dart';
import 'package:twitch_clone/utils/colors.dart';

class Logo extends StatelessWidget {
  const Logo({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      'Glitchy',
      style: TextStyle(
        fontSize: 60,
        fontWeight: FontWeight.w900,
        color: buttonColor,
        shadows: [Shadow(color: buttonColor.withAlpha(200), blurRadius: 30)],
      ),
    );
  }
}
