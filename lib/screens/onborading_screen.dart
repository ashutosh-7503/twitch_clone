import 'package:flutter/material.dart';
import 'package:twitch_clone/responsive/responsive.dart';
import 'package:twitch_clone/screens/login_screen.dart';
import 'package:twitch_clone/screens/sig_up_screen.dart';
import 'package:twitch_clone/widgets/custom_button.dart';
import 'package:twitch_clone/widgets/logo.dart';

class OnboradingScreen extends StatelessWidget {
  static const routeName = '/onboarding';
  const OnboradingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Responsive(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Logo(),
              const SizedBox(height: 20),
              CustomButton(
                text: 'Login',
                onTapped: () {
                  Navigator.pushNamed(context, LoginScreen.routeName);
                },
              ),
              const SizedBox(height: 16),
              CustomButton(text: 'Sign Up', onTapped: () {
                Navigator.pushNamed(context, SigUpScreen.routeName);
              }),
            ],
          ),
        ),
      ),
    );
  }
}
