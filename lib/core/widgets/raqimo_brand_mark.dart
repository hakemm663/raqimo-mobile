import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// The RAQIMO brand lockup: the app-icon chip next to the gradient wordmark.
/// Used in the dashboard header in place of a plain title.
class RaqimoBrandMark extends StatelessWidget {
  const RaqimoBrandMark({this.iconSize = 30, this.fontSize = 20, super.key});

  final double iconSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(iconSize * 0.28),
          child: Image.asset(
            'assets/brand/raqimo_icon.png',
            width: iconSize,
            height: iconSize,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 10),
        ShaderMask(
          shaderCallback: (Rect bounds) => const LinearGradient(
            colors: AppColors.wordmarkGradient,
          ).createShader(bounds),
          child: Text(
            'RAQIMO',
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
              color: Colors.white, // masked by the gradient shader
            ),
          ),
        ),
      ],
    );
  }
}
