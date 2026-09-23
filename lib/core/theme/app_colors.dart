import 'package:flutter/material.dart';

/// Raqimo brand & semantic colors.
///
/// Ported directly from the web app's actual Tailwind classes
/// (github.com/hakemm663/Raqimo), not eyeballed from screenshots —
/// verified by grepping every `bg-*`/`text-*`/`border-*`/hex literal
/// used across its components. The web app is dark-only; the light
/// theme below is a same-family (neutral black/white, not navy)
/// extrapolation since there's no light reference to copy.
abstract final class AppColors {
  // Brand primary — blue is the primary of the master spectrum (blue→teal→
  // emerald); emerald is reserved for positive / money-in semantics below.
  static const Color brand = brandBlue; // #2680EB
  // Primary CTA gradient (blue → teal), a 2-stop of the master spectrum.
  static const Color brandStart = Color(0xFF2680EB); // brand blue
  static const Color brandEnd = Color(0xFF1FA6C9); // blue-teal

  // Dark theme surfaces — true near-black scale (#050505 body, #0A0A0A
  // /#0F0F0F/#1A1A1A layered cards), not the navy this app used before.
  static const Color darkBackground = Color(0xFF050505);
  static const Color darkSurface = Color(0xFF0F0F0F); // cards — lifted off the ground
  static const Color darkSurfaceAlt = Color(0xFF161616);
  static const Color darkSurfaceElevated = Color(0xFF1A1A1A);
  // Web app uses border-white/5..10 (alpha-blended white), not a solid
  // border color — reproduced the same way here, not approximated.
  static Color get darkBorder => Colors.white.withValues(alpha: 0.10);
  static Color get darkBorderSubtle => Colors.white.withValues(alpha: 0.05);

  // Light theme surfaces — same neutral family as dark, inverted.
  static const Color lightBackground = Color(0xFFF4F6F8);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF4F4F5);
  static Color get lightBorder => Colors.black.withValues(alpha: 0.08);
  static Color get lightBorderSubtle => Colors.black.withValues(alpha: 0.04);

  // Text
  static const Color darkTextPrimary = Color(0xFFF0F0F0); // web app's body text
  static const Color darkTextSecondary = Color(0xFFA1A1AA); // zinc-400
  static const Color darkTextTertiary = Color(0xFF52525B); // zinc-600
  static const Color lightTextPrimary = Color(0xFF0F0F0F);
  static const Color lightTextSecondary = Color(0xFF71717A); // zinc-500

  // Semantic — financial states (always pair with a text label/icon).
  // rose-400/500 and amber-400/500/600, matching the web app exactly.
  static const Color positive = Color(0xFF34D399); // emerald-400
  static const Color negative = Color(0xFFF43F5E); // rose-500
  static const Color negativeLight = Color(0xFFFB7185); // rose-400
  static const Color warning = Color(0xFFF59E0B); // amber-500
  static const Color info = Color(0xFF6366F1); // indigo-500

  // Chart palette — emerald/indigo/amber/rose/zinc, matching the web
  // app's category accent colors.
  static const List<Color> chartPalette = <Color>[
    Color(0xFF10B981),
    Color(0xFF6366F1),
    Color(0xFFF59E0B),
    Color(0xFFF43F5E),
    Color(0xFFA1A1AA),
  ];

  // Brand blue — sampled from the app icon's arrow/left half.
  static const Color brandBlue = Color(0xFF2680EB); // vivid blue
  static const Color brandBlueDeep = Color(0xFF1B3A8F); // deep navy-blue
  static const Color brandTeal = Color(0xFF1FA6C9); // teal accent (spectrum midpoint)

  // Hero gradient — blue → emerald, the premium diagonal used on the
  // Net Profit card and brand wordmark. Runs top-left → bottom-right.
  static const List<Color> heroGradient = <Color>[
    Color(0xFF2680EB), // brand blue
    Color(0xFF1FA6C9), // blue-teal midpoint
    Color(0xFF10B981), // emerald
  ];

  // Brand wordmark gradient — tighter blue→emerald for the RAQIMO text.
  static const List<Color> wordmarkGradient = <Color>[
    Color(0xFF3B93F5),
    Color(0xFF10B981),
  ];

  // Dashboard header ambient glow tints — layered behind the greeting so
  // the top of the screen reads blue/green without a hard band. Alpha is
  // applied at use-site so the same tokens work in both themes.
  static const Color glowBlue = Color(0xFF2680EB);
  static const Color glowGreen = Color(0xFF10B981);
}
