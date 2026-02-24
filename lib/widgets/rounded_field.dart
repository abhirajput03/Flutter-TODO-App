import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LabeledInputField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final String? errorText;
  final bool obscure;
  final int? max;
  final int maxLines;
  final bool expands;
  final TextInputType keyboard;
  final Widget? suffixIcon;
  final VoidCallback? onTap;
  final String? Function(String?)? validator;

  const LabeledInputField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    this.errorText,
    this.obscure = false,
    this.max,
    this.maxLines = 1,
    this.expands = false,
    this.keyboard = TextInputType.text,
    this.suffixIcon,
    this.validator,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(label, style: const TextStyle(fontSize: 14)),
        ),

        expands
            ? Expanded(
                child: _FormField(
                  controller: controller,
                  obscure: obscure,
                  max: max,
                  expands: true,
                  keyboard: keyboard,
                  validator: validator,
                  hint: hint,
                  errorText: errorText,
                  suffixIcon: suffixIcon,
                  onTap: onTap,
                ),
              )
            : _FormField(
                controller: controller,
                obscure: obscure,
                max: max,
                expands: false,
                maxLines: maxLines,
                keyboard: keyboard,
                validator: validator,
                hint: hint,
                errorText: errorText,
                suffixIcon: suffixIcon,
                onTap: onTap,
              ),
      ],
    );
  }
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.controller,
    required this.obscure,
    required this.max,
    required this.expands,
    this.maxLines,
    required this.keyboard,
    required this.validator,
    required this.hint,
    required this.errorText,
    required this.suffixIcon,
    this.onTap,
  });

  final TextEditingController controller;
  final bool obscure;
  final int? max;
  final bool expands;
  final int? maxLines;
  final TextInputType keyboard;
  final String? Function(String?)? validator;
  final String hint;
  final String? errorText;
  final Widget? suffixIcon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      onTapOutside: (event) => FocusManager.instance.primaryFocus?.unfocus(),
      readOnly: onTap != null,
      onTap: onTap,
      textCapitalization: keyboard == TextInputType.emailAddress
          ? TextCapitalization.none
          : TextCapitalization.words,
      maxLength: max,
      expands: expands,
      maxLines: expands ? null : maxLines,
      minLines: expands ? null : maxLines,
      inputFormatters:
          keyboard == TextInputType.number || keyboard == TextInputType.phone
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      keyboardType: keyboard,
      validator: validator,
      textAlignVertical: expands
          ? TextAlignVertical.top
          : TextAlignVertical.center,
      decoration: InputDecoration(
        counterText: "",
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(expands ? 16 : 50),
          borderSide: const BorderSide(color: Colors.grey, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(expands ? 16 : 50),
          borderSide: const BorderSide(color: Color(0xFF8049E4), width: 1.5),
        ),
        errorText: errorText,
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(expands ? 16 : 50),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(expands ? 16 : 50),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
        contentPadding: const EdgeInsets.all(16),
        suffixIcon: Padding(
          padding: const EdgeInsets.only(right: 4.0),
          child: suffixIcon,
        ),
        suffixIconConstraints: BoxConstraints(minWidth: 40, minHeight: 40),
      ),
    );
  }
}
