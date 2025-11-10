import 'package:flutter/material.dart';
import 'login_page.dart';
import 'registration_page.dart';
import '../widgets/custom_button.dart';


class ChoicePage extends StatelessWidget {
  const ChoicePage({super.key});


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(title: const Text("Welcome to Carbo"), centerTitle: true),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomButton(
              icon: Icons.login,
              text: "Login",
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              ),
            ),
            const SizedBox(height: 20),
            CustomButton(
              icon: Icons.app_registration,
              text: "Register",
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RegistrationPage()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}