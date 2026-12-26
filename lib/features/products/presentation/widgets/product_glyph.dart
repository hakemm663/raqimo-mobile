/// Product glyph: when a product has no photo (or its photo fails to load),
/// show a colour + icon chosen from its name and collection — the same system
/// used by the web app (raqimo-web/src/features/catalog/glyph.ts).
///
/// Same name → same colour, always. Same collection → same icon, usually.
library;

import 'package:flutter/material.dart';

// ─────────────────────────── glyph type ──────────────────────────────────────

enum ProductGlyph {
  shirt,
  shoe,
  bag,
  watch,
  glasses,
  jewel,
  baby,
  pill,
  syringe,
  drop,
  bandage,
  coffee,
  drink,
  cake,
  sandwich,
  croissant,
  icecream,
  cookie,
  pizza,
  salad,
  soup,
  milk,
  beauty,
  package,
}

// ─────────────────────────── icon mapping ────────────────────────────────────

IconData glyphIcon(ProductGlyph g) => switch (g) {
      ProductGlyph.shirt => Icons.checkroom_rounded,
      ProductGlyph.shoe => Icons.hiking_rounded,
      ProductGlyph.bag => Icons.shopping_bag_outlined,
      ProductGlyph.watch => Icons.watch_rounded,
      ProductGlyph.glasses => Icons.visibility_rounded,
      ProductGlyph.jewel => Icons.diamond_rounded,
      ProductGlyph.baby => Icons.child_care_rounded,
      ProductGlyph.pill => Icons.medication_rounded,
      ProductGlyph.syringe => Icons.vaccines_rounded,
      ProductGlyph.drop => Icons.water_drop_rounded,
      ProductGlyph.bandage => Icons.healing_rounded,
      ProductGlyph.coffee => Icons.coffee_rounded,
      ProductGlyph.drink => Icons.local_drink_rounded,
      ProductGlyph.cake => Icons.cake_rounded,
      ProductGlyph.sandwich => Icons.lunch_dining_rounded,
      ProductGlyph.croissant => Icons.bakery_dining_rounded,
      ProductGlyph.icecream => Icons.icecream_rounded,
      ProductGlyph.cookie => Icons.cookie_rounded,
      ProductGlyph.pizza => Icons.local_pizza_rounded,
      ProductGlyph.salad => Icons.eco_rounded,
      ProductGlyph.soup => Icons.soup_kitchen_rounded,
      ProductGlyph.milk => Icons.local_cafe_rounded,
      ProductGlyph.beauty => Icons.spa_rounded,
      ProductGlyph.package => Icons.inventory_2_outlined,
    };

// ─────────────────────────── regex rules ─────────────────────────────────────

final List<(ProductGlyph, RegExp)> _rules = <(ProductGlyph, RegExp)>[
  (ProductGlyph.syringe,
    RegExp(r'syringe|injection|vaccine|insulin|حقن|حقنة|سرنجة|انسولين|أنسولين', caseSensitive: false)),
  (ProductGlyph.pill,
    RegExp(r'medicine|medication|tablet|capsule|pill|\bmg\b|antibiotic|panadol|paracetamol|vitamin|supplement|drug|pharma|اقراص|أقراص|كبسول|برشام|دواء|ادوية|أدوية|فيتامين|مسكن|مضاد', caseSensitive: false)),
  (ProductGlyph.drop,
    RegExp(r'syrup|drops|spray|solution|serum|شراب|نقط|قطرة|بخاخ|محلول|سيروم', caseSensitive: false)),
  (ProductGlyph.bandage,
    RegExp(r'bandage|plaster|gauze|first aid|medical suppl|مستلزمات طبية|اسعافات|إسعافات|شاش|بلاستر|ضماد|لصقة', caseSensitive: false)),
  (ProductGlyph.icecream,
    RegExp(r'ice ?cream|gelato|sundae|ايس كريم|آيس كريم|جيلاتو', caseSensitive: false)),
  (ProductGlyph.beauty,
    RegExp(r'cream|perfume|makeup|lipstick|shampoo|conditioner|soap|skin ?care|body ?care|body ?wash|lotion|hair|deodorant|sunscreen|sunblock|toothpaste|tooth|dental|oral|mouthwash|cosmetic|كريم|عطر|برفان|مكياج|روج|شامبو|بلسم|صابون|بشرة|جسم|شعر|مزيل|واقي شمس|معجون|أسنان|اسنان|غسول|تجميل', caseSensitive: false)),
  (ProductGlyph.baby,
    RegExp(r'baby|diaper|infant|kids?\b|اطفال|أطفال|بيبي|حفاض|حفاضات|رضيع', caseSensitive: false)),
  (ProductGlyph.shoe,
    RegExp(r'shoe|sneaker|boot|sandal|slipper|heel|loafer|trainer|حذاء|احذية|أحذية|كوتشي|صندل|شبشب|بوت', caseSensitive: false)),
  (ProductGlyph.bag,
    RegExp(r'bag|backpack|wallet|purse|tote|clutch|شنطة|شنط|حقيبة|محفظة', caseSensitive: false)),
  (ProductGlyph.watch,
    RegExp(r'watch|ساعة|ساعات', caseSensitive: false)),
  (ProductGlyph.glasses,
    RegExp(r'glasses|sunglass|eyewear|نظارة|نظارات', caseSensitive: false)),
  (ProductGlyph.jewel,
    RegExp(r'\bring|necklace|bracelet|earring|jewel|gold|silver|خاتم|سلسلة|انسيال|أنسيال|حلق|مجوهرات|ذهب|فضة|اكسسوار|إكسسوار', caseSensitive: false)),
  (ProductGlyph.shirt,
    RegExp(r'shirt|\btees?\b|polo|blouse|\btops?\b|hoodie|sweat|jacket|coat|dress|skirt|pant|trouser|jean|\bshorts?\b|\bsuits?\b|abaya|hijab|scarf|sock|cloth|wear|apparel|قميص|تيشيرت|تي شيرت|بلوزة|هودي|جاكيت|جاكت|معطف|بالطو|فستان|جيبة|تنورة|بنطلون|بنطال|جينز|شورت|بدلة|عباية|حجاب|طرحة|ايشارب|إيشارب|شراب قطن|جوارب|ملابس|لبس', caseSensitive: false)),
  (ProductGlyph.coffee,
    RegExp(r'coffee|espresso|latte|cappuccino|americano|mocha|macchiato|flat white|\btea\b|قهوة|اسبريسو|إسبريسو|لاتيه|كابتشينو|موكا|شاي', caseSensitive: false)),
  (ProductGlyph.milk,
    RegExp(r'milk|milkshake|yogurt|حليب|لبن|ميلك شيك|زبادي', caseSensitive: false)),
  (ProductGlyph.drink,
    RegExp(r'juice|soda|cola|water|smoothie|lemonade|mojito|frappe|drink|beverage|عصير|صودا|كولا|مياه|مياة|سموذي|ليمون|موهيتو|فرابيه|مشروب|مشروبات', caseSensitive: false)),
  (ProductGlyph.cake,
    RegExp(r'cake|cheesecake|brownie|muffin|dessert|sweet|كيك|كيكة|تشيز|براوني|مافن|حلويات|حلو', caseSensitive: false)),
  (ProductGlyph.croissant,
    RegExp(r'croissant|pastry|danish|bakery|bread|كرواسون|معجنات|مخبوزات|عيش|خبز', caseSensitive: false)),
  (ProductGlyph.cookie,
    RegExp(r'cookie|biscuit|donut|doughnut|waffle|pancake|كوكيز|بسكويت|دونات|وافل|بان ?كيك', caseSensitive: false)),
  (ProductGlyph.pizza,
    RegExp(r'pizza|بيتزا', caseSensitive: false)),
  (ProductGlyph.sandwich,
    RegExp(r'sandwich|burger|\bwrap\b|panini|toast|ساندوتش|سندويتش|برجر|بيرجر|راب|توست', caseSensitive: false)),
  (ProductGlyph.salad,
    RegExp(r'salad|\bbowl|سلطة|بول', caseSensitive: false)),
  (ProductGlyph.soup,
    RegExp(r'soup|شوربة', caseSensitive: false)),
];

ProductGlyph productGlyph(String name, {String? collection}) {
  for (final String text in <String>[name, collection ?? '']) {
    if (text.isEmpty) continue;
    for (final (ProductGlyph g, RegExp re) in _rules) {
      if (re.hasMatch(text)) return g;
    }
  }
  return ProductGlyph.package;
}

// ─────────────────────────── hue ─────────────────────────────────────────────

/// Same name → same hue, from a calm palette that reads in light and dark.
const List<int> _hues = <int>[198, 168, 262, 24, 336, 142, 46, 222];

int glyphHue(String name) {
  int h = 0;
  for (final int code in name.toLowerCase().codeUnits) {
    h = ((h * 31 + code) & 0xFFFFFFFF);
  }
  return _hues[h % _hues.length];
}

// ─────────────────────────── widget ──────────────────────────────────────────

/// A product's photo, or — when it has none or the link is broken — a coloured
/// icon chosen from what the product is. Square; default 44 × 44.
class ProductGlyphTile extends StatefulWidget {
  const ProductGlyphTile({
    required this.name,
    this.imageUrl,
    this.collection,
    this.size = 44,
    this.borderRadius,
    super.key,
  });

  final String name;
  final String? imageUrl;
  final String? collection;
  final double size;
  final BorderRadius? borderRadius;

  @override
  State<ProductGlyphTile> createState() => _ProductGlyphTileState();
}

class _ProductGlyphTileState extends State<ProductGlyphTile> {
  bool _broken = false;

  @override
  void didUpdateWidget(ProductGlyphTile old) {
    super.didUpdateWidget(old);
    if (old.imageUrl != widget.imageUrl) _broken = false;
  }

  @override
  Widget build(BuildContext context) {
    final BorderRadius br = widget.borderRadius ??
        BorderRadius.circular(widget.size * 0.28);

    if (widget.imageUrl != null && !_broken) {
      return ClipRRect(
        borderRadius: br,
        child: Image.network(
          widget.imageUrl!,
          width: widget.size,
          height: widget.size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            WidgetsBinding.instance
                .addPostFrameCallback((_) => setState(() => _broken = true));
            return _GlyphBox(
                name: widget.name,
                collection: widget.collection,
                size: widget.size,
                br: br);
          },
        ),
      );
    }
    return _GlyphBox(
        name: widget.name,
        collection: widget.collection,
        size: widget.size,
        br: br);
  }
}

class _GlyphBox extends StatelessWidget {
  const _GlyphBox({
    required this.name,
    required this.collection,
    required this.size,
    required this.br,
  });

  final String name;
  final String? collection;
  final double size;
  final BorderRadius br;

  @override
  Widget build(BuildContext context) {
    final int hue = glyphHue(name);
    final ProductGlyph glyph = productGlyph(name, collection: collection);
    final IconData icon = glyphIcon(glyph);

    // Gradient that reads in both light and dark.
    final Color c1 = HSLColor.fromAHSL(1, hue.toDouble(), 0.70, 0.55)
        .toColor()
        .withValues(alpha: 0.22);
    final Color c2 = HSLColor.fromAHSL(1, ((hue + 40) % 360).toDouble(), 0.70, 0.45)
        .toColor()
        .withValues(alpha: 0.12);
    final Color iconColor =
        HSLColor.fromAHSL(1, hue.toDouble(), 0.65, 0.58).toColor();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[c1, c2],
        ),
        borderRadius: br,
      ),
      child: Center(
        child: Icon(icon,
            size: size * 0.5,
            color: iconColor),
      ),
    );
  }
}
