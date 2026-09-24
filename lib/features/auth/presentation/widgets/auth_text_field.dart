import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    required this.controller,
    required this.label,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.autofillHints,
    this.prefixIcon,
    this.suffix,
    this.hasError = false,
    this.onChanged,
    this.textInputAction,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final Iterable<String>? autofillHints;
  final IconData? prefixIcon;
  final Widget? suffix;

  /// Forces the error (red) border/icon without a validator message — used
  /// for server-side failures (e.g. "wrong email or password") where the
  /// error is surfaced above the form, not under each field.
  final bool hasError;

  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    const Color errorColor = AppColors.negative;
    const OutlineInputBorder errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)),
      borderSide: BorderSide(color: errorColor, width: 1.5),
    );

    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      autofillHints: autofillHints,
      validator: validator,
      onChanged: onChanged,
      textInputAction: textInputAction,
      // Borders / fill / focus ring come from the app InputDecorationTheme,
      // except when [hasError] forces the red state below.
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: prefixIcon == null
            ? null
            : Icon(prefixIcon, size: 20, color: hasError ? errorColor : null),
        suffixIcon: suffix,
        enabledBorder: hasError ? errorBorder : null,
        focusedBorder: hasError ? errorBorder : null,
        labelStyle: hasError ? const TextStyle(color: errorColor) : null,
      ),
    );
  }
}
