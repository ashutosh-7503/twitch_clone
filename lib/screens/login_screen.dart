import 'package:flutter/material.dart';
import 'package:twitch_clone/repositories/auth_repository.dart';
import 'package:twitch_clone/screens/home_screen.dart';
import 'package:twitch_clone/widgets/custom_button.dart';
import 'package:twitch_clone/widgets/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  static const routeName = '/signin';
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthRepository authRepository = AuthRepository();
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void signin() async {
    final res = await authRepository.signInUser(
      context: context,
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );
    if (res) {
      Navigator.pushNamed(context, HomeScreen.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(title: Text('Sign up')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: [
              SizedBox(height: size.height * 0.1),
              CustomTextField(controller: _emailController, hintText: 'Email'),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _passwordController,
                hintText: 'Password',
                isObsured: true,
              ),
              const SizedBox(height: 16),
              CustomButton(text: 'Log in', onTapped: signin),
            ],
          ),
        ),
      ),
    );
  }
}
