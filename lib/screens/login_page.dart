import 'package:flutter/material.dart';
import '../data/auth_service.dart';
import 'main_screen.dart';
import 'registration_page.dart';


class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _auth = AuthService();

  String email = '';
  String password = '';
  bool _loading = false;

  Future<void> _login() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() => _loading = true);
      final user = await _auth.login(email, password);
      setState(() => _loading = false);

      if (user != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => MainScreen(username: user.displayName ?? "User"),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Invalid credentials! Please try again.")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(title: const Text('Login'), centerTitle: true),
      body: Center(
        child: SingleChildScrollView(
          child: SizedBox(
            width: 400,
            child: Card(
              margin: const EdgeInsets.all(20),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lock_open, size: 60, color: Colors.green),
                      const SizedBox(height: 10),
                      _buildTextField(
                        label: 'Email',
                        icon: Icons.email,
                        onSaved: (val) => email = val!,
                      ),
                      const SizedBox(height: 10),
                      _buildTextField(
                        label: 'Password',
                        icon: Icons.lock,
                        isPassword: true,
                        onSaved: (val) => password = val!,
                      ),
                      const SizedBox(height: 20),
                      _loading
                          ? const CircularProgressIndicator()
                          : ElevatedButton(
                        onPressed: _login,
                        child: const Text("Login"),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const RegistrationPage()),
                          );
                        },
                        child: const Text(
                          "Haven’t registered? Click here",
                          style: TextStyle(color: Colors.green),
                        ),
                      ),

                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  TextFormField _buildTextField({
    required String label,
    required IconData icon,
    required Function(String?) onSaved,
    bool isPassword = false,
  }) {
    return TextFormField(
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      obscureText: isPassword,
      validator: (value) => value == null || value.isEmpty ? 'Enter $label' : null,
      onSaved: onSaved,
    );
  }
}
