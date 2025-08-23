import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:twitch_clone/models/user_model.dart';
import 'package:twitch_clone/provider/user_provider.dart';
import 'package:twitch_clone/utils/utils.dart';

class AuthRepository {
  final _supabaseClient = Supabase.instance.client;
  Future<UserModel?> getCurrentUser(BuildContext context) async {
    if (_supabaseClient.auth.currentSession != null) {
      final res = await _supabaseClient
          .from('profiles')
          .select()
          .eq('id', _supabaseClient.auth.currentUser!.id);
      final userModel = UserModel.fromMap(res.first);
      Provider.of<UserProvider>(context, listen: false).setUser(userModel);
      return userModel;
    }
    return null;
  }

  Future<bool> signUpUser({
    required BuildContext context,
    required String username,
    required String email,
    required String password,
  }) async {
    bool result = false;
    try {
      final res = await _supabaseClient.auth.signUp(
        password: password,
        email: email,
      );
      if (res.user != null) {
        UserModel user = UserModel(
          uid: res.user!.id,
          username: username.trim(),
          email: email.trim(),
        );
        await _supabaseClient.from('profiles').insert({
          'id': user.uid,
          'username': user.username,
          'email': user.email,
        });
        Provider.of<UserProvider>(context, listen: false).setUser(user);
        result = true;
      }
    } on AuthApiException catch (e) {
      print(e.message);
      showSnackBar(context, e.message);
    }
    return result;
  }

  Future<bool> signInUser({
    required BuildContext context,
    required String email,
    required String password,
  }) async {
    bool result = false;
    try {
      final res = await _supabaseClient.auth.signInWithPassword(
        password: password,
        email: email,
      );
      if (res.user != null) {
        final user = await _supabaseClient
            .from('profiles')
            .select()
            .eq('id', res.user!.id);
        UserModel userModel = UserModel.fromMap(user.first);
        Provider.of<UserProvider>(context, listen: false).setUser(userModel);
        result = true;
      }
    } on AuthApiException catch (e) {
      print(e.message);
      showSnackBar(context, e.message);
    }
    return result;
  }

  signOutUser() async {
    await _supabaseClient.auth.signOut();
  }
}
