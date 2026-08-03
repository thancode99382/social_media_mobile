import 'package:flutter/material.dart';
import 'package:social_media_mobile/presentation/views/auth/login_view.dart';
import 'package:social_media_mobile/presentation/views/auth/signup_view.dart';

class AuthView extends StatefulWidget {
  const AuthView({super.key});

  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> {
  bool showLogin = true;

  void toggle() {
    setState(() {
      showLogin = !showLogin;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (showLogin) {
      // return LoginView(toggle);
      return LoginScreen(toggle);
    } else {
      return SignupView(toggle);
    }
  }
}
