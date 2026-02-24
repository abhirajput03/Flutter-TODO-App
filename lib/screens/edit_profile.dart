import 'dart:convert';

import 'package:first_flutter_app/services/user_prefs.dart';
import 'package:first_flutter_app/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:first_flutter_app/models/user_model.dart';
import 'package:first_flutter_app/services/firestore_service.dart';
import '../widgets/primary_button.dart';
import '../widgets/rounded_field.dart';

class EditProfileScreen extends StatefulWidget {
  final UserModel user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController fnameController;
  late TextEditingController lnameController;
  late TextEditingController contactController;
  late TextEditingController addressController;

  @override
  void initState() {
    super.initState();
    fnameController = TextEditingController(text: widget.user.firstName);
    lnameController = TextEditingController(text: widget.user.lastName);
    contactController = TextEditingController(text: widget.user.contactNo);
    addressController = TextEditingController(text: widget.user.address);
  }

  @override
  void dispose() {
    fnameController.dispose();
    lnameController.dispose();
    contactController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Future<void> saveChanges() async {
    try {
      UserModel updatedUser = widget.user.copyWith(
        firstName: fnameController.text.trim(),
        lastName: lnameController.text.trim(),
        contactNo: contactController.text.trim(),
        address: addressController.text.trim(),
      );

      await FirestoreService.updateUser(widget.user.id, updatedUser);
      await UserPrefs.saveUser(jsonEncode(updatedUser.toMap()));

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully")),
      );
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to update profile")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildMyAppBar(title: "Edit Profile"),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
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
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            LabeledInputField(
              label: "Contact Number",
              controller: contactController,
              hint: "Contact Number",
              keyboard: TextInputType.phone,
              max: 10,
            ),
            const SizedBox(height: 16),

            LabeledInputField(
              label: "Address",
              controller: addressController,
              hint: "Address",
              maxLines: 3,
            ),
            const SizedBox(height: 30),

            PrimaryButton(text: "Save Changes", onPressed: saveChanges),
          ],
        ),
      ),
    );
  }
}
