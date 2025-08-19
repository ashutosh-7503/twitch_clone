import 'package:flutter/material.dart';
import 'package:twitch_clone/utils/colors.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final bool isObsured;
  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.isObsured = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      obscureText: isObsured,
      controller: controller,
      decoration: InputDecoration(
        border: OutlineInputBorder(borderSide: BorderSide.none),
        filled: true,
        hintText: hintText,
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: buttonColor, width: 2),
        ),
      ),
    );
  }
}
