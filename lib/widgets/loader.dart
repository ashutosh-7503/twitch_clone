import 'package:flutter/material.dart';
import 'package:load_it/load_it.dart';
import 'package:twitch_clone/utils/colors.dart';

class Loader extends StatelessWidget {
  const Loader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: BouncingDotsIndicator(color: buttonColor));
  }
}
