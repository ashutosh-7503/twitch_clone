import 'package:flutter/material.dart';
import 'package:twitch_clone/models/user_model.dart';

class UserProvider extends ChangeNotifier {
  UserModel _userModel = UserModel(
    uid: '',
    username: '',
    email: '',
  );
  UserModel get user => _userModel;
  setUser(UserModel user) {
    _userModel = user;
    notifyListeners();
  }
}
