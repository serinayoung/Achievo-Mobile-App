import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../screens/home_screen.dart';
import '../providers/user_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  String? passwordError;

  @override
  void initState() {
    super.initState();
    autofillUsername();
  }

  Future<void> autofillUsername() async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList('login_history') ?? [];

    if (history.isNotEmpty) {
      final lastLogin = history.last.split('|');
      setState(() {
        usernameController.text = lastLogin[0]; // autofill username directly
      });
    }
  }

  Future<void> saveLoginHistory(String username) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().toIso8601String();
    final entry = "$username|$now";

    final history = prefs.getStringList('login_history') ?? [];
    history.add(entry);
    await prefs.setStringList('login_history', history);
  }

  bool isPasswordStrong(String password) {
    final hasCapital = RegExp(r'[A-Z]');
    final hasSpecial = RegExp(r'[!@#\$%^&*(),.?":{}|<>]');

    return hasCapital.hasMatch(password) && hasSpecial.hasMatch(password);
  }

  void showSignUpSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: SignUpForm(onSignUpSuccess: (username) {
          Navigator.pop(context); // Close the bottom sheet
          usernameController.text = username;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Sign up successful! You can now log in.")),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.purple,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.purple.withOpacity(0.6),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Text(
                'ACHIEVO',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      offset: Offset(2, 2),
                      blurRadius: 3,
                      color: Colors.black45,
                    )
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Username Field (autofilled)
                    TextField(
                      controller: usernameController,
                      decoration: const InputDecoration(
                        labelText: "Username",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Password Field
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: "Password",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    if (passwordError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          passwordError!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    const SizedBox(height: 30),
                    // Login Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          final password = passwordController.text;

                          if (!isPasswordStrong(password)) {
                            setState(() {
                              passwordError =
                              "Password must contain at least one uppercase letter and one special character.";
                            });
                            return;
                          }

                          setState(() {
                            passwordError = null;
                          });

                          if (usernameController.text.isNotEmpty) {
                            saveLoginHistory(usernameController.text);

                            Provider.of<UserProvider>(context, listen: false)
                                .login(usernameController.text, '');

                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const HomeScreen(),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          "Login",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // Sign Up Button
                    TextButton(
                      onPressed: showSignUpSheet,
                      child: const Text(
                        "Sign Up",
                        style: TextStyle(color: Colors.purple),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SignUpForm extends StatefulWidget {
  final void Function(String username) onSignUpSuccess;
  const SignUpForm({required this.onSignUpSuccess, super.key});

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final emailController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  String? emailError;
  String? usernameError;
  String? passwordError;

  bool isPasswordStrong(String password) {
    final hasCapital = RegExp(r'[A-Z]');
    final hasSpecial = RegExp(r'[!@#\$%^&*(),.?":{}|<>]');
    return hasCapital.hasMatch(password) && hasSpecial.hasMatch(password);
  }

  bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  void trySignUp() {
    final email = emailController.text.trim();
    final username = usernameController.text.trim();
    final password = passwordController.text;

    setState(() {
      emailError = null;
      usernameError = null;
      passwordError = null;
    });

    if (email.isEmpty || !isValidEmail(email)) {
      setState(() {
        emailError = "Please enter a valid email address.";
      });
      return;
    }

    if (username.isEmpty) {
      setState(() {
        usernameError = "Username cannot be empty.";
      });
      return;
    }

    if (!isPasswordStrong(password)) {
      setState(() {
        passwordError =
        "Password must contain at least one uppercase letter and one special character.";
      });
      return;
    }

    // For demo, we just assume signup success. You should integrate real auth here.
    widget.onSignUpSuccess(username);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Sign Up",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: "Email",
              border: const OutlineInputBorder(),
              errorText: emailError,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: usernameController,
            decoration: InputDecoration(
              labelText: "Username",
              border: const OutlineInputBorder(),
              errorText: usernameError,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: passwordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: "Password",
              border: const OutlineInputBorder(),
              errorText: passwordError,
              helperText:
              "Must contain at least 1 uppercase letter & 1 special character.",
            ),
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: trySignUp,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                "Create Account",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}