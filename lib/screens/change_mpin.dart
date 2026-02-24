import 'dart:convert';
import 'package:first_flutter_app/widgets/custom_app_bar.dart';
import 'package:first_flutter_app/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:first_flutter_app/models/user_model.dart';
import 'package:first_flutter_app/services/firestore_service.dart';
import 'package:first_flutter_app/services/user_prefs.dart';
import '../widgets/rounded_field.dart';

class ChangeMpin extends StatefulWidget {
  final UserModel user;

  const ChangeMpin({super.key, required this.user});

  @override
  State<ChangeMpin> createState() => _ChangeMpinState();
}

class _ChangeMpinState extends State<ChangeMpin> {
  late TextEditingController currentMpinController;
  late TextEditingController newMpinController;
  late TextEditingController confirmMpinController;

  bool currentVisible = false;
  bool newVisible = false;
  bool confirmVisible = false;

  String? currentError;
  String? newError;
  String? confirmError;

  @override
  void initState() {
    super.initState();
    currentMpinController = TextEditingController();
    newMpinController = TextEditingController();
    confirmMpinController = TextEditingController();
  }

  @override
  void dispose() {
    currentMpinController.dispose();
    newMpinController.dispose();
    confirmMpinController.dispose();
    super.dispose();
  }

  Future<void> saveChanges() async {
    setState(() {
      currentError = currentMpinController.text != widget.user.mpin
          ? "Incorrect current MPIN"
          : null;

      newError = newMpinController.text.length != 4
          ? "MPIN must be 4 digits"
          : null;

      confirmError = newMpinController.text != confirmMpinController.text
          ? "MPIN does not match"
          : null;
    });

    if (currentError != null || newError != null || confirmError != null) {
      return;
    }

    try {
      await FirestoreService.updateMpin(
        widget.user.id,
        newMpinController.text.trim(),
      );

      await UserPrefs.saveUser(
        jsonEncode(
          widget.user.copyWith(mpin: newMpinController.text.trim()).toMap(),
        ),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("MPIN updated successfully")),
      );

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to update MPIN")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildMyAppBar(title: "Change MPIN"),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            LabeledInputField(
              label: "Current MPIN",
              controller: currentMpinController,
              hint: "Enter current MPIN",
              obscure: !currentVisible,
              keyboard: TextInputType.number,
              max: 4,
              suffixIcon: IconButton(
                icon: Icon(
                  currentVisible
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey,
                ),
                onPressed: () =>
                    setState(() => currentVisible = !currentVisible),
              ),
              errorText: currentError,
            ),

            const SizedBox(height: 20),

            LabeledInputField(
              label: "New MPIN",
              controller: newMpinController,
              hint: "Enter new MPIN",
              obscure: !newVisible,
              keyboard: TextInputType.number,
              max: 4,
              suffixIcon: IconButton(
                icon: Icon(
                  newVisible
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey,
                ),
                onPressed: () => setState(() => newVisible = !newVisible),
              ),
              errorText: newError,
            ),

            const SizedBox(height: 20),

            LabeledInputField(
              label: "Confirm MPIN",
              controller: confirmMpinController,
              hint: "Confirm new MPIN",
              obscure: !confirmVisible,
              keyboard: TextInputType.number,
              max: 4,
              suffixIcon: IconButton(
                icon: Icon(
                  confirmVisible
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey,
                ),
                onPressed: () =>
                    setState(() => confirmVisible = !confirmVisible),
              ),
              errorText: confirmError,
            ),
            const SizedBox(height: 30),

            PrimaryButton(text: "Change MPIN", onPressed: saveChanges),
          ],
        ),
      ),
    );
  }
}
