import 'package:flutter/material.dart';

class UserProvider extends ChangeNotifier {
  String? _uid;
  String? _email;
  String? _avatarUrl;

  String? get uid => _uid;
  String? get email => _email;
  String? get avatarUrl => _avatarUrl;

  bool get isLoggedIn => _uid != null;

  void setUser({
    required String uid,
    required String email,
    String? avatarUrl,
  }) {
    _uid = _uid;
    _email = email;
    _avatarUrl = avatarUrl;
    notifyListeners();
  }


  void updateProfile({
    String? avatarUrl,
  }) {
    if (avatarUrl != null) _avatarUrl = avatarUrl;
    notifyListeners();
  }


  void logout() {
    _uid = null;
    _email = null;
    _avatarUrl = null;
    notifyListeners();
  }
}
