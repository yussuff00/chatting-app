import 'package:flutter/material.dart';

class CustomizedField extends StatelessWidget {
  final String hint;
  final TextEditingController controller;
  final TextInputType textInputType;
  final bool obscureText;
  final int? maxLength;
  final FocusNode? focusNode;
  const CustomizedField({
    super.key,
    required this.hint,
    required this.controller,
    required this.textInputType,
    this.obscureText = false,
    this.focusNode,
    this.maxLength,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      validator: (value) {
        if (value!.isEmpty) {
          return "This field cannot be empty";
        }
        return null;
      },
      cursorColor: Theme.of(context).colorScheme.tertiary,
      keyboardType: textInputType,
      obscureText: obscureText,
      controller: controller,
      maxLength: maxLength,
      style: TextStyle(color: Theme.of(context).colorScheme.tertiary),
      decoration: InputDecoration(
        hint: Text(hint, style: TextStyle(color: Colors.grey.shade400)),
        border: OutlineInputBorder(borderSide: BorderSide.none),

        fillColor: Theme.of(context).colorScheme.primary,
        filled: true,
      ),
    );
  }
}
