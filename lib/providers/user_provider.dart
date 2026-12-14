import 'package:flutter/material.dart';

// Keeps the email and name of the user who logged in.
// There is no real authentication in phase 1.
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
