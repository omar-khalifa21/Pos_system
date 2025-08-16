import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../db/db_helper.dart'; // make sure this path is correct
import '../models/user_model.dart'; // your User model
import 'package:uuid/uuid.dart';
import 'dart:math';
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  SignupScreenState createState() => SignupScreenState();
}

class SignupScreenState extends State<SignupScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final generatedId = DateTime.now().millisecondsSinceEpoch;
   bool _obscurePassword = true;

  
  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _signup() async {
    final username = usernameController.text.trim();
    final password = passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      _showSnackBar('fill_all_fields'.tr());
      return;
    }

    if (username.length < 6) {
      _showSnackBar('username_too_short'.tr());
      return;
    }

    if (password.length <= 7) {
      _showSnackBar('password_too_short'.tr());
      return;
    }

    // 🔍 Check if user exists
    final existingUser = await DBHelper.instance.getUserByUsername(username);
    if (existingUser != null) {
      _showSnackBar('username_already_exists'.tr());
      return;
    }

    // 🧍‍♂️ Create User Object
    final newUser = User(
      username: username,
      password: password,
  
      isAdmin: false, // default: not admin
      salary: 0,
      
      deduction: 0,
    );

    // 📥 Insert into DB
    await DBHelper.instance.insertUser(newUser);

    _showSnackBar('account_created'.tr(), color: Colors.green);

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _goToLogin() {
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _showSnackBar(String message, {Color color = Colors.red}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.pinkAccent,
        elevation: 4,
        title: const Text(
          'Sugar',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: Colors.white),
            tooltip: 'Change Language',
            onPressed: () {
              final currentLocale = context.locale;
              context.setLocale(
                currentLocale.languageCode == 'en' ? const Locale('ar') : const Locale('en'),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // 🖼️ Background Image
          SizedBox.expand(
            child: Image.asset(
              'assets/images/background2.jpg',
              fit: BoxFit.cover,
            ),
          ),

          // 📝 Sign Up Form
          SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 32),
                Text(
                  'sign_up'.tr(),
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: Colors.pink[700],
                    letterSpacing: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                TextField(
                  controller: usernameController,
                  decoration: InputDecoration(
                    labelText: 'username'.tr(),
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    filled: true,
                    fillColor: Colors.pink.shade50.withAlpha(229),
                  ),
                ),
                const SizedBox(height: 20),

                TextField(
  controller: passwordController,
  obscureText: _obscurePassword,
  decoration: InputDecoration(
    labelText: 'password'.tr(),
    prefixIcon: const Icon(Icons.lock_outline),
    suffixIcon: IconButton(
      icon: Icon(
        _obscurePassword ? Icons.visibility_off : Icons.visibility,
      ),
      onPressed: () {
        setState(() {
          _obscurePassword = !_obscurePassword;
        });
      },
    ),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
    filled: true,
    fillColor: Colors.pink.shade50.withAlpha(229),
  ),
),

                const SizedBox(height: 40),

                ElevatedButton(
                  onPressed: _signup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pinkAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('sign_up'.tr()),
                ),
                const SizedBox(height: 16),

                TextButton(
                  onPressed: _goToLogin,
                  child: Text(
                    'have_account_login'.tr(),
                    style: TextStyle(
                      color: Colors.pink[700],
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
