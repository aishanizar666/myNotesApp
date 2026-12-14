import 'package:flutter/material.dart';

// لسا ما عملنا authentication
class UserProvider extends ChangeNotifier {
  String name = '';
  String email = '';

  void login(String userEmail) {
    email = userEmail;
    name = userEmail.split('@')[0];
    notifyListeners();
  }

  void register(String userName, String userEmail) {
    name = userName;
    email = userEmail;
    notifyListeners();
  }

  void logout() {
    name = '';
    email = '';
    notifyListeners();
  }
}
