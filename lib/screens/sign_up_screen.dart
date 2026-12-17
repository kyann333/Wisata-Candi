import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';
import 'package:wisata_candi/services/crypto_service.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final nameController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final Logger _logger = Logger();
  String? errorText;

  Future<void> signUp() async {
    final name = nameController.text.trim();
    final username = usernameController.text.trim();
    final password = passwordController.text.trim();
    final validPassword =
        password.length >= 8 &&
        password.contains(RegExp(r'[A-Z]')) &&
        password.contains(RegExp(r'[a-z]')) &&
        password.contains(RegExp(r'[0-9]')) &&
        password.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'));
    if (name.isEmpty || username.isEmpty || !validPassword) {
      setState(
        () => errorText = 'Kata sandi minimal 8 karakter dan harus memuat [A-Z], [a-z], [0-9], serta simbol.',
      );
      return;
    }

    try {
      final preferences = await SharedPreferences.getInstance();
      final crypto = await CryptoService.create();
      final encryptedName = await crypto.encryptText(name);
      final encryptedUsername = await crypto.encryptText(username);
      final encryptedPassword = await crypto.encryptText(password);
      final savedName = await preferences.setString('fullname', encryptedName);
      final savedUsername = await preferences.setString(
        'username',
        encryptedUsername,
      );
      final savedPassword = await preferences.setString(
        'password',
        encryptedPassword,
      );
      await preferences.setBool('isSignedIn', false);
      if (!mounted) return;
      if (!savedName || !savedUsername || !savedPassword) {
        setState(() => errorText = 'Data pendaftaran gagal disimpan.');
        return;
      }
      _logger.i('Pendaftaran Wisata Candi berhasil disimpan.');
      Navigator.popUntil(context, ModalRoute.withName('/signin'));
    } catch (error) {
      _logger.e('Pendaftaran gagal.', error: error);
      if (!mounted) return;
      setState(() => errorText = 'Data pendaftaran gagal disimpan.');
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nama lengkap',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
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
                onPressed: signUp,
                child: const Text('Sign Up'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
