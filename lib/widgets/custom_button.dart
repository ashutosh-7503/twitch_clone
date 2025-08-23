import 'package:flutter/material.dart';
import 'package:twitch_clone/utils/colors.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onTapped;
  final Color color;
  const CustomButton({
    required this.text,
    super.key,
    required this.onTapped,
    this.color = backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        minimumSize: const Size(double.infinity, 60),
      ),
      onPressed: onTapped,
      child: Text(text, style: TextStyle(fontSize: 16)),
    );
  }
}
