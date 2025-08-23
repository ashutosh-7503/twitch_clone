import 'package:flutter/material.dart';
import 'package:twitch_clone/repositories/auth_repository.dart';
import 'package:twitch_clone/responsive/responsive.dart';
import 'package:twitch_clone/screens/home_screen.dart';
import 'package:twitch_clone/widgets/custom_button.dart';
import 'package:twitch_clone/widgets/custom_text_field.dart';
import 'package:twitch_clone/widgets/loader.dart';

class SigUpScreen extends StatefulWidget {
  static const routeName = '/signup';
  const SigUpScreen({super.key});

  @override
  State<SigUpScreen> createState() => _SigUpScreenState();
}

class _SigUpScreenState extends State<SigUpScreen> {
  bool _isLoading = false;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameController = TextEditingController();
  final AuthRepository authRepository = AuthRepository();
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  void signupUser() async {
    setState(() {
      _isLoading = true;
    });
    final res = await authRepository.signUpUser(
      context: context,
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );
    setState(() {
      _isLoading = false;
    });
    if (res) {
      // ignore: use_build_context_synchronously
      Navigator.pushNamedAndRemoveUntil(context, HomeScreen.routeName,(route)=>false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return _isLoading ? const Loader(): Scaffold(
      appBar: AppBar(title: Text('Sign up')),
      body: Responsive(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                SizedBox(height: size.height * 0.1),
                CustomTextField(
                  controller: _usernameController,
                  hintText: 'Username',
                ),
                const SizedBox(height: 16),
                CustomTextField(controller: _emailController, hintText: 'Email'),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _passwordController,
                  hintText: 'Password',
                  isObsured: true,
                ),
                const SizedBox(height: 16),
                CustomButton(text: 'Sign up', onTapped: signupUser),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
