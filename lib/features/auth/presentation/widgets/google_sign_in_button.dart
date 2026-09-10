import 'package:flutter/material.dart';

/// TODO(Maya): swap the placeholder icon below for Google's official "G"
/// logo asset before shipping — Material doesn't ship one, and Google's
/// brand guidelines require the real mark, not a generic substitute.
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({required this.onPressed, this.label = 'Continue with Google', super.key});

  final VoidCallback? onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.g_mobiledata, size: 28),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
