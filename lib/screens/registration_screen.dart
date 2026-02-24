import 'dart:convert';
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:first_flutter_app/models/user_model.dart';
import 'package:first_flutter_app/services/firestore_service.dart';
import 'package:first_flutter_app/services/user_prefs.dart';
import 'package:first_flutter_app/widgets/rounded_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/primary_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final fnameController = TextEditingController();
  final lnameController = TextEditingController();
  final emailController = TextEditingController();
  final contactController = TextEditingController();
  final dobController = TextEditingController();
  final addressController = TextEditingController();
  final mpinController = TextEditingController();

  String gender = "Male";

  String? firstNameError;
  String? lastNameError;
  String? emailError;
  String? contactError;
  String? dobError;
  String? addressError;
  String? mpinError;

  bool mpinVisible = false;

  void registerUser() async {
    setState(() {
      firstNameError = fnameController.text.isEmpty ? "Required" : null;
      lastNameError = lnameController.text.isEmpty ? "Required" : null;
      emailError = emailController.text.isEmpty ? "Required" : null;
      contactError = contactController.text.length != 10
          ? "Invalid number"
          : null;
      dobError = dobController.text.isEmpty ? "Required" : null;
      addressError = addressController.text.isEmpty ? "Required" : null;
      mpinError = mpinController.text.length != 4 ? "Must be 4 digits" : null;
    });

    bool hasError = [
      firstNameError,
      lastNameError,
      emailError,
      contactError,
      dobError,
      addressError,
      mpinError,
    ].any((error) => error != null);
    if (hasError) return;

    try {
      final email = emailController.text.trim();

      UserModel? existingUser = await FirestoreService.getUser(email);
      log("Existing user check for email '$email': $existingUser");

      if (existingUser != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Email already registered. Please login."),
          ),
        );
        return;
      }
      final userId = FirebaseFirestore.instance.collection("users").doc().id;

      final newUser = UserModel(
        id: userId,
        firstName: fnameController.text.trim(),
        lastName: lnameController.text.trim(),
        email: email,
        gender: gender,
        mpin: mpinController.text.trim(),
        contactNo: contactController.text.trim(),
        dob: dobController.text.trim(),
        address: addressController.text.trim(),
      );

      await FirestoreService.addUser(newUser);
      await UserPrefs.saveUser(jsonEncode(newUser.toMap()));
      await UserPrefs.setLoggedIn(true);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Account created successfully!")),
      );
      Navigator.pushReplacementNamed(context, "/home");
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Registration failed: ${e.toString()}")),
      );
    }
  }

  Future<void> pickDob() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      initialDate: DateTime(2000),
    );

    if (picked != null) {
      dobController.text =
          "${picked.day.toString().padLeft(2, '0')}/"
          "${picked.month.toString().padLeft(2, '0')}/"
          "${picked.year}";
      setState(() => dobError = null);
    }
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
      child: Scaffold(
        backgroundColor: colors.surface,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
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
                const SizedBox(height: 20),

                Text(
                  "Create Your Account",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),

                Text(
                  "Please enter your details",
                  style: TextStyle(
                    fontSize: 15,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 30),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LabeledInputField(
                            label: "First Name",
                            controller: fnameController,
                            hint: "First Name",
                            errorText: firstNameError,
                            keyboard: TextInputType.text,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LabeledInputField(
                            label: "Last Name",
                            controller: lnameController,
                            hint: "Last Name",
                            keyboard: TextInputType.text,
                            errorText: lastNameError,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                LabeledInputField(
                  label: "Email Address",
                  controller: emailController,
                  hint: "Email Address",
                  keyboard: TextInputType.emailAddress,
                  errorText: emailError,
                ),
                const SizedBox(height: 16),

                LabeledInputField(
                  label: "Contact Number",
                  controller: contactController,
                  hint: "Contact Number",
                  keyboard: TextInputType.phone,
                  max: 10,
                  errorText: contactError,
                ),
                const SizedBox(height: 16),

                LabeledInputField(
                  label: "MPIN (4 digits)",
                  controller: mpinController,
                  hint: "MPIN",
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
                    onPressed: () => setState(() => mpinVisible = !mpinVisible),
                  ),
                  errorText: mpinError,
                ),
                const SizedBox(height: 16),

                LabeledInputField(
                  label: "Date of Birth",
                  controller: dobController,
                  hint: "DD/MM/YYYY",
                  onTap: () => pickDob(),
                  keyboard: TextInputType.none,
                  errorText: dobError,
                ),
                const SizedBox(height: 16),

                LabeledInputField(
                  label: "Address",
                  controller: addressController,
                  hint: "Address",
                  maxLines: 3,
                  errorText: addressError,
                ),
                const SizedBox(height: 16),

                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text("Gender", style: const TextStyle(fontSize: 14)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(width: 1, color: Colors.grey.shade400),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: gender,
                      borderRadius: BorderRadius.circular(20),
                      items: const [
                        DropdownMenuItem(value: "Male", child: Text("Male")),
                        DropdownMenuItem(
                          value: "Female",
                          child: Text("Female"),
                        ),
                      ],
                      onChanged: (val) => setState(() => gender = val!),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                PrimaryButton(text: "Sign Up", onPressed: registerUser),
                const SizedBox(height: 30),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Already have an account?",
                      style: TextStyle(color: colors.onSurface),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, "/login"),
                      child: Text(
                        "Sign In",
                        style: TextStyle(
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                          decorationColor: colors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
