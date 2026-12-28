import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserProvider extends ChangeNotifier {
  String? userId;
  String name = '';
  String email = '';
  StreamSubscription<AuthState>? _subscription;

  GoTrueClient get _auth => Supabase.instance.client.auth;

  void watchSession() {
    _setUser(_auth.currentUser);
    _subscription = _auth.onAuthStateChange.listen(
      (state) {
        _setUser(state.session?.user);
        notifyListeners();
      },
      onError: (Object error) {
        debugPrint('Session refresh failed: ${error.runtimeType}');
      },
    );
  }

  void _setUser(User? user) {
    userId = user?.id;
    email = user?.email ?? '';
    name =
        user?.userMetadata?['full_name']?.toString() ?? email.split('@').first;
  }

  Future<void> login(String email, String password) async {
    await _auth.signInWithPassword(email: email, password: password);
  }

  Future<bool> register(String name, String email, String password) async {
    final response = await _auth.signUp(
      email: email,
      password: password,
      data: {'full_name': name},
    );
    return response.session != null;
  }

  Future<void> logout() => _auth.signOut(scope: SignOutScope.local);

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
