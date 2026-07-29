import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.textInputAction,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,

      obscureText: obscureText,

      keyboardType: keyboardType,

      validator: validator,

      textInputAction: textInputAction,

      cursorColor: const Color(0xff1D9BF0),

      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w400),

      decoration: InputDecoration(
        labelText: hintText,

        floatingLabelBehavior: FloatingLabelBehavior.auto,

        floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) {
          if (states.contains(WidgetState.error)) {
            return const TextStyle(color: Colors.red);
          }

          if (states.contains(WidgetState.focused)) {
            return const TextStyle(color: Color(0xff1D9BF0));
          }

          return const TextStyle(color: Color(0xff71767B));
        }),

        labelStyle: const TextStyle(color: Color(0xff71767B), fontSize: 16),

        filled: true,
        fillColor: const Color(0xff16181C),

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 22,
        ),

        suffixIcon: suffixIcon,

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xff2F3336), width: 1),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xff1D9BF0), width: 2),
        ),
        errorStyle: const TextStyle(
          fontSize: 13,
          color: Colors.redAccent,
          height: 1.2,
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
      ),
    );
  }
}
