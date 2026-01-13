import 'package:flutter/material.dart';
import 'package:motivationapp/features/authentication/pages/login.dart';
import 'package:motivationapp/features/authentication/provider/auth_provide.dart';
import 'package:motivationapp/features/home/presentation/pages/home_page.dart';
import 'package:provider/provider.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;

    return isLoggedIn ? const HomePage() : const LoginPage();
  }
}
