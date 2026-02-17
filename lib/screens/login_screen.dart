import 'dart:convert';
import 'package:first_flutter_app/models/user_model.dart';
import 'package:first_flutter_app/services/user_prefs.dart';
import 'package:first_flutter_app/widgets/rounded_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/primary_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final mpinController = TextEditingController();

  bool rememberMe = false;
  bool mpinVisible = false;
  String? loginError;

  void loginUser() async {
    setState(() => loginError = null);

    if (!_formKey.currentState!.validate()) return;

    if (!UserPrefs.isRegistered()) {
      setState(() => loginError = "No user found. Please register first.");
      return;
    }

    final storedData = UserPrefs.getUserJson();
    if (storedData == null) {
      setState(() => loginError = "User data not found.");
      return;
    }

    final userMap = jsonDecode(storedData);
    final user = UserModel.fromMap(userMap);

    if (emailController.text.trim() != user.email ||
        mpinController.text.trim() != user.mpin) {
      setState(() => loginError = "Invalid email or MPIN");
      return;
    }

    await UserPrefs.setLoggedIn(true);

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, "/home");
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: colors.surface,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.dark,
      ),
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          backgroundColor: colors.surface,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/logo.png',
                              height: 24,
                              width: 24,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "TodoMate",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 20,
                                color: colors.onSurface,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 30),

                        Text(
                          "Welcome Back!",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Enter your login information",
                          style: TextStyle(
                            fontSize: 15,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 30),

                        // Social buttons
                        Row(
                          children: [
                            Expanded(
                              child: _socialButton(
                                "Google",
                                Icons.g_mobiledata,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _socialButton("Apple", Icons.apple),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        Row(
                          children: [
                            const Expanded(child: Divider()),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: Text(
                                "Or",
                                style: TextStyle(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 20),

                        LabeledInputField(
                          label: "Email Address",
                          controller: emailController,
                          hint: "Email Address",
                          keyboard: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return "Email is required";
                            }
                            if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v)) {
                              return "Enter a valid email";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        LabeledInputField(
                          label: "MPIN",
                          controller: mpinController,
                          hint: "Enter MPIN",
                          obscure: !mpinVisible,
                          keyboard: TextInputType.number,
                          max: 4,
                          suffixIcon: IconButton(
                            icon: Icon(
                              mpinVisible
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: Colors.grey,
                            ),
                            onPressed: () =>
                                setState(() => mpinVisible = !mpinVisible),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return "MPIN is required";
                            }
                            if (v.length != 4) return "MPIN must be 4 digits";
                            if (!RegExp(r'^[0-9]{4}$').hasMatch(v)) {
                              return "Digits only";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 8),

                        if (loginError != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Text(
                              loginError!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Checkbox(
                                  value: rememberMe,
                                  onChanged: (v) =>
                                      setState(() => rememberMe = v!),
                                  activeColor: colors.primary,
                                  side: BorderSide(
                                    color: Colors.grey,
                                    width: 1,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                                Text(
                                  "Remember me",
                                  style: TextStyle(color: colors.onSurface),
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () {},
                              child: Text(
                                "Forgot Password?",
                                style: TextStyle(
                                  color: colors.primary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),

                        PrimaryButton(text: "Sign In", onPressed: loginUser),
                      ],
                    ),
                  ),

                  SizedBox(height: 30),

                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account?",
                          style: TextStyle(color: colors.onSurface),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () =>
                              Navigator.pushNamed(context, "/register"),
                          child: Text(
                            "Sign Up",
                            style: TextStyle(
                              color: colors.primary,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Social button
  Widget _socialButton(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 24),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}
