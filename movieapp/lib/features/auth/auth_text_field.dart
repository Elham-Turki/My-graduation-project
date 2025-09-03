import 'package:flutter/material.dart';

class TextFields extends StatelessWidget {
  const TextFields({
    super.key,
    required this.hint,
    required this.controller,
    this.isObsucre = false,
  });
  final String hint;
  final TextEditingController controller;
  final bool isObsucre;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextFormField(
        controller: controller,
        obscureText: isObsucre,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
            hintText: hint,
            fillColor: Colors.grey.shade800,
            filled: true,
            enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: Colors.grey)),
            focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: Colors.purple))),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $hint';
          }
          return null;
        },
      ),
    );
  }
}
