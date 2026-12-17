import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  String? errorText;

  Future<void> signIn() async {
    if (usernameController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      setState(() => errorText = 'Nama pengguna dan kata sandi wajib diisi.');
      return;
    }

    final preferences = await SharedPreferences.getInstance();
    final savedUsername = preferences.getString('username');
    final savedPassword = preferences.getString('password');
    if (usernameController.text.trim() != savedUsername ||
        passwordController.text != savedPassword) {
      if (!mounted) return;
      setState(() => errorText = 'Nama pengguna atau kata sandi salah.');
      return;
    }

    final saved = await preferences.setBool('isSignedIn', true);
    if (!mounted) return;
    if (!saved) {
      setState(() => errorText = 'Status masuk gagal disimpan.');
      return;
    }
    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign In')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              TextField(
                controller: usernameController,
                decoration: const InputDecoration(
                  labelText: 'Nama pengguna',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Kata sandi',
                  errorText: errorText,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: signIn,
                  child: const Text('Sign In'),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/signup'),
                child: const Text('Belum punya akun? Sign Up'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
