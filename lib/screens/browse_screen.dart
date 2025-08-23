import 'package:flutter/material.dart';
import 'package:twitch_clone/repositories/auth_repository.dart';
import 'package:twitch_clone/screens/onborading_screen.dart';
import 'package:twitch_clone/widgets/loader.dart';

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  bool isLoading = false;
  final AuthRepository authRepository = AuthRepository();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: isLoading == true
          ? Loader()
          : ElevatedButton(
              onPressed: () async {
                setState(() {
                  isLoading = true;
                });
                await authRepository.signOutUser();
                setState(() {
                  isLoading = false;
                });
                Navigator.pushNamedAndRemoveUntil(
                  // ignore: use_build_context_synchronously
                  context,
                  OnboradingScreen.routeName,
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              child: Text('Sign Out', style: TextStyle(color: Colors.white)),
            ),
    );
  }
}
