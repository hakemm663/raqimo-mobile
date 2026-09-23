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
    final ThemeData theme = Theme.of(context);
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.g_mobiledata, size: 28),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          // Neutral secondary button — not a brand element (real Google mark
          // is a P1 follow-up; Material ships no official "G").
          foregroundColor: theme.colorScheme.onSurface,
          side: BorderSide(color: theme.dividerColor),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}
