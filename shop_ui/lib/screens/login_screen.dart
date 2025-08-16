import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../db/db_helper.dart'; // make sure this import is correct
import 'package:shop_ui/db/session_manager.dart'; // update if needed

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  LoginScreenState createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _obscurePassword = true;


  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

 void _login() async {
  final username = usernameController.text.trim();
  final password = passwordController.text.trim();

  if (username.isEmpty || password.isEmpty) {
    _showSnackBar('fill_all_fields'.tr());
    return;
  }

  if (username.length < 6 || password.length < 8) {
    _showSnackBar('invalid_username_or_password'.tr());
    return;
  }

  final user = await DBHelper.instance.getUserByUsername(username);
  if (user == null || user.password != password) {
    _showSnackBar('invalid_username_or_password'.tr());
    return;
  }

  _showSnackBar('login_success'.tr(), color: Colors.green);

  // ✅ Mark user as logged in in DB
await DBHelper.instance.setCurrentUser(user.id!);


  // Set session data
 await SessionManager().saveSession(user.id!, user.username, user.isAdmin);


  Future.delayed(const Duration(milliseconds: 300), () {
    if (!mounted) return;
    Navigator.pushReplacementNamed(
      context,
      user.isAdmin ? '/admin' : '/dashboard',
      arguments: user,
    );
  });
}

  void _goToSignUp() {
    if (!mounted) return;
    Navigator.pushNamed(context, '/signup');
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
                currentLocale.languageCode == 'en'
                    ? const Locale('ar')
                    : const Locale('en'),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          SizedBox.expand(
            child: Image.asset(
              'assets/images/background2.jpg',
              fit: BoxFit.cover,
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 32),
                Text(
                  'login'.tr(),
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
                  onPressed: _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pinkAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('login'.tr()),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _goToSignUp,
                  child: Text(
                    'no_account_sign_up'.tr(),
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
