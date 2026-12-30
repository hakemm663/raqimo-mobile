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

  // Dark theme surfaces — neutral black scale (NOT navy). Values match the
  // live web tokens: page #050506, card #111214, inset/field white 3.5%.
  static const Color darkBackground = Color(0xFF050506); // page
  static const Color darkSurface = Color(0xFF111214); // card
  static const Color darkSurfaceAlt = Color(0xFF151618); // raised card
  static const Color darkSurfaceElevated = Color(0xFF1A1B1D); // inset / field (≈ white 3.5% over page)
  // Soft hairlines only — no hard white dividers. Card border = white 9%,
  // subtle = white 5% (alpha-blended, reproduced like the web `border-white/N`).
  static Color get darkBorder => Colors.white.withValues(alpha: 0.09);
  static Color get darkBorderSubtle => Colors.white.withValues(alpha: 0.05);

  // Light theme surfaces — same neutral family as dark, inverted.
  static const Color lightBackground = Color(0xFFF4F6F8); // page
  static const Color lightSurface = Color(0xFFFFFFFF); // card
  static const Color lightSurfaceAlt = Color(0xFFF1F5F9); // inset / field
  // Light card border = ink #0B1220 at 9%, subtle 5%.
  static Color get lightBorder => const Color(0xFF0B1220).withValues(alpha: 0.09);
  static Color get lightBorderSubtle => const Color(0xFF0B1220).withValues(alpha: 0.05);

  // Press state — a card lights its border softly in blue-teal on press.
  static Color get pressBorder => brandTeal.withValues(alpha: 0.55);

  // Text
  static const Color darkTextPrimary = Color(0xFFF2F4F6); // body text
  static const Color darkTextSecondary = Color(0xFFA1A1AA); // zinc-400
  static const Color darkTextTertiary = Color(0xFF52525B); // zinc-600
  static const Color lightTextPrimary = Color(0xFF0B1220); // ink
  static const Color lightTextSecondary = Color(0xFF62626B); // 4.5:1 also on the grey page and on fields

  // Semantic — financial states (always pair with a text label/icon).
  // rose-400/500 and amber-400/500/600, matching the web app exactly.
  static const Color positive = Color(0xFF34D399); // emerald-400
  static const Color negative = Color(0xFFF43F5E); // rose-500
  static const Color negativeLight = Color(0xFFFB7185); // rose-400
  static const Color warning = Color(0xFFD97706); // amber — cost or warning
  static const Color lateFill = Color(0xFFB45309); // amber-700: white text on it stays readable
  static const Color info = Color(0xFF1FA6C9); // brand teal (v2: no indigo)
  static const Color whatsApp = Color(0xFF25D366); // WhatsApp brand green

  // Financial chart semantics (colour-blind safe — no red/green pair):
  // money in = brand blue, money out = amber, balance = brand teal.
  static const Color moneyIn = Color(0xFF2680EB);
  static const Color moneyOut = Color(0xFFD97706);
  static const Color moneyBalance = Color(0xFF1FA6C9);

  // Chart palette — category accents.
  static const List<Color> chartPalette = <Color>[
    Color(0xFF2680EB), // money in
    Color(0xFFD97706), // money out
    Color(0xFF1FA6C9), // balance
    Color(0xFF10B981), // emerald accent
    Color(0xFFA1A1AA), // neutral
  ];

  // Brand blue — sampled from the app icon's arrow/left half.
  static const Color brandBlue = Color(0xFF2680EB); // vivid blue
  static const Color brandBlueDeep = Color(0xFF1B3A8F); // deep navy-blue
  static const Color brandTeal = Color(0xFF1FA6C9); // teal accent (spectrum midpoint)

  // The space of the intro, the onboarding and the stars behind dark pages.
  static const Color space = Color(0xFF04070C); // also the system splash
  static const Color spaceGlow = Color(0xFF0A1626);
  static const Color spaceClear = Color(0x0004070C);
  static const Color spaceVeil = Color(0xD904070C);
  static const Color starBlue = Color(0xFFB8D8FF);
  static const Color starTeal = Color(0xFF7DD3FC);

  // Hero gradient — blue → emerald, the premium diagonal used on the
  // Net Profit card and brand wordmark. Runs top-left → bottom-right.
  static const List<Color> heroGradient = <Color>[
    Color(0xFF2680EB), // brand blue
    Color(0xFF1FA6C9), // blue-teal midpoint
    Color(0xFF10B981), // emerald
  ];

  // Hero CARD gradient — the same blue→green diagonal, darkened so WHITE text
  // clears 4.5:1 over every stop (the vivid [heroGradient] does not: white on
  // its emerald is ~2.5:1). Use this behind the main number card, not for
  // small accents. Ratios vs white: blue 5.7, teal 4.65, green 5.0.
  static const List<Color> heroCardGradient = <Color>[
    Color(0xFF2563C7), // deep blue
    Color(0xFF157F97), // deep teal
    Color(0xFF0C7F5C), // deep emerald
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

  // Chats from other apps: the bubble colours people know from each one.
  static const Color waMineDark = Color(0xFF144D37);
  static const Color waMineLight = Color(0xFFD9FDD3);
  static const Color waTheirsDark = Color(0xFF242626);
  static const Color waPageDark = Color(0xFF0B0D0C);
  static const Color waPageLight = Color(0xFFF3EFE8);
  static const Color waSeen = Color(0xFF53BDEB);
  static const Color waSeenLight = Color(0xFF027EB5);
  static const List<Color> messengerMine = <Color>[Color(0xFF7A3CF0), Color(0xFF0B6CF5)];
  static const Color messengerTheirsDark = Color(0xFF303030);
  static const Color messengerTheirsLight = Color(0xFFF0F0F0);
  static const Color messengerAccent = Color(0xFF0866FF);
  static const List<Color> instagramMine = <Color>[Color(0xFF9333EA), Color(0xFF5B51F5)];
  static const Color instagramTheirsDark = Color(0xFF25282D);
  static const Color instagramTheirsLight = Color(0xFFEFEFEF);
  static const Color instagramAccent = Color(0xFF7638FA);
}

/// The accents are made for the dark app. As text on white they are too light to
/// read (the green has 1.9:1), so light pages write them in a darker tone.
extension TextInk on Color {
  Color ink(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? this : onLight;

  /// At least 4.5:1 on white and on the grey of light pages.
  Color get onLight => switch (this) {
        AppColors.positive => const Color(0xFF047857),
        AppColors.brandTeal => const Color(0xFF0E6F8A),
        AppColors.warning => const Color(0xFFA84B05),
        AppColors.brandBlue => const Color(0xFF1B5FC1),
        AppColors.negative => const Color(0xFFBE123C),
        _ => this,
      };
}
