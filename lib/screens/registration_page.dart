import 'package:flutter/material.dart';
import '../data/auth_service.dart';
import 'login_page.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _auth = AuthService();

  String name = '';
  String email = '';
  String password = '';
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(title: const Text('Create Account'), centerTitle: true),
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
                      const Icon(Icons.person, size: 60, color: Colors.green),
                      const SizedBox(height: 10),
                      _buildTextField(
                        label: 'Full Name',
                        icon: Icons.person,
                        onSaved: (val) => name = val!,
                      ),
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
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            _formKey.currentState!.save();
                            setState(() => _loading = true);
                            final user = await _auth.register(email, password, name);
                            setState(() => _loading = false);

                            if (user != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text("Registered successfully! Please login.")),
                              );
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const LoginPage()),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text("Registration failed. Try again.")),
                              );
                            }
                          }
                        },
                        child: const Text("Register"),
                      ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginPage()),
                      );
                    },
                    child: const Text(
                      "Already registered? Click here",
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
      validator: (value) {
        if (value == null || value.isEmpty) return 'Enter $label';
        if (label == "Email" && !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
          return 'Enter valid email';
        }
        if (label == "Password" && value.length < 6) {
          return 'Password must be at least 6 characters';
        }
        return null;
      },
      onSaved: onSaved,
    );
  }
}
