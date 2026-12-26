import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'rq_glass.dart';
import 'rq_motion.dart';

/// One destination in an [RqNavBar].
class RqNavItem {
  const RqNavItem({required this.icon, required this.label, this.selectedIcon});

  final IconData icon;
  final IconData? selectedIcon;
  final String label;
}

/// The bottom navigation bar: a floating frosted-glass pill of icons with a
/// capsule that slides and stretches between them, and an optional round
/// gradient Create button beside the pill.
///
/// The title of a tab pops up above its icon when it opens, then fades. A
/// finger can also slide along the bar: the capsule and the title follow it,
/// [onHover] says which tab is under it, and letting go opens that tab.
/// Tapping the open tab calls [onReselect]; two quick taps ask for a refresh.
///
/// It floats over page content (place it in the Scaffold's
/// `bottomNavigationBar` slot with `extendBody: true`). Reserve space for it
/// under scrolling content with [RqNavBar.heightOf].
///
/// Screen readers get every tab by name. Reduced motion keeps the capsule from
/// sliding, high contrast turns the glass solid, and [blur] can be set false on
/// slow devices. RTL mirrors everything.
class RqNavBar extends StatefulWidget {
  const RqNavBar({
    required this.items,
    required this.currentIndex,
    required this.onChanged,
    this.onReselect,
    this.onHover,
    this.onCreate,
    this.createIcon = Icons.add_rounded,
    this.createLabel,
    this.compact = false,
    this.blur = true,
    super.key,
  }) : assert(items.length >= 3 && items.length <= 5, 'RqNavBar takes 3 to 5 items');

  final List<RqNavItem> items;
  final int currentIndex;

  /// Another tab was chosen.
  final ValueChanged<int> onChanged;

  /// The open tab was tapped again.
  final void Function(bool refresh)? onReselect;

  /// The tab under a sliding finger, null when it is lifted.
  final ValueChanged<int?>? onHover;

  /// When non-null a round gradient Create button is shown beside the pill;
  /// null hides it.
  final VoidCallback? onCreate;
  final IconData createIcon;
  final String? createLabel;

  /// Shrinks the pill (animated). Ignored while the platform requests reduced
  /// motion or an accessible UI.
  final bool compact;

  /// Frosted-glass backdrop blur. Set false to render a solid pill on slow
  /// devices. Blur is also dropped automatically in high-contrast mode.
  final bool blur;

  static const double pillHeight = 58;
  static const double _compactHeight = 48;
  static const double _compactCell = 48;
  static const double _bottomGap = 8;

  /// The full height this bar reserves at the bottom of the screen — pill
  /// height plus its bottom margin plus the device safe-area inset. Always the
  /// full (non-compact) height, so page padding never jumps when [compact]
  /// toggles. Feed this to a page's bottom padding.
  static double heightOf(BuildContext context) {
    final double safe = MediaQueryData.fromView(View.of(context)).padding.bottom;
    return pillHeight + _bottomGap + safe;
  }

  @override
  State<RqNavBar> createState() => _RqNavBarState();
}

class _RqNavBarState extends State<RqNavBar> with TickerProviderStateMixin {
  /// Where the capsule is, in tabs: 0 is the first, 1.5 is between two.
  late final AnimationController _at =
      AnimationController.unbounded(vsync: this, value: widget.currentIndex.toDouble());

  /// The title: comes, stays a moment, fades.
  late final AnimationController _title = AnimationController(vsync: this, duration: RqMotion.tabTitle)..forward();
  static final Animatable<double> _titleOpacity = TweenSequence<double>(<TweenSequenceItem<double>>[
    TweenSequenceItem<double>(tween: Tween<double>(begin: 0, end: 1), weight: 12),
    TweenSequenceItem<double>(tween: ConstantTween<double>(1), weight: 68),
    TweenSequenceItem<double>(tween: Tween<double>(begin: 1, end: 0), weight: 20),
  ]);

  static const double _inset = 5;
  static const SpringDescription _spring = SpringDescription(mass: 1, stiffness: 380, damping: 30);

  /// The tab under a sliding finger.
  int? _hover;

  @override
  void didUpdateWidget(RqNavBar old) {
    super.didUpdateWidget(old);
    if (old.currentIndex != widget.currentIndex || old.items.length != widget.items.length) {
      _slideTo(widget.currentIndex);
      _title.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _at.dispose();
    _title.dispose();
    super.dispose();
  }

  void _slideTo(int index) {
    if (!RqMotion.enabled(context)) {
      _at.value = index.toDouble();
      return;
    }
    _at.animateWith(SpringSimulation(_spring, _at.value, index.toDouble(), _at.velocity, snapToEnd: true));
  }

  void _tap(int i) {
    HapticFeedback.selectionClick();
    // Every tap starts the title again, so its age is the time since then.
    final bool twice = _title.isAnimating && (_title.lastElapsedDuration ?? Duration.zero) < kDoubleTapTimeout;
    if (i != widget.currentIndex) return widget.onChanged(i);
    _title.forward(from: 0);
    widget.onReselect?.call(twice);
  }

  void _follow(Offset finger, double width) {
    final int n = widget.items.length;
    double x = finger.dx;
    if (Directionality.of(context) == TextDirection.rtl) x = width - x;
    final double at = ((x - _inset) / (width - 2 * _inset) * n - 0.5).clamp(0, n - 1).toDouble();
    _at.value = at;
    final int over = at.round();
    if (over == _hover) return;
    HapticFeedback.selectionClick();
    setState(() => _hover = over);
    widget.onHover?.call(over);
  }

  void _letGo({required bool open}) {
    final int? over = _hover;
    if (over == null) return;
    setState(() => _hover = null);
    if (open && over != widget.currentIndex) {
      widget.onChanged(over);
    } else {
      _slideTo(widget.currentIndex);
      _title.forward(from: 0);
    }
    widget.onHover?.call(null);
  }

  @override
  Widget build(BuildContext context) {
    final MediaQueryData mq = MediaQuery.of(context);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool highContrast = mq.highContrast;
    final bool compact = widget.compact && !mq.disableAnimations && !mq.accessibleNavigation;
    final double sideMargin = mq.size.width <= 320 ? 10 : 16;
    final double height = compact ? RqNavBar._compactHeight : RqNavBar.pillHeight;
    final int n = widget.items.length;
    final int shown = _hover ?? widget.currentIndex;

    Color base(bool blurred) => (isDark ? Colors.black : Colors.white).withValues(
        alpha: highContrast
            ? 1
            : blurred
                ? (isDark ? 0.50 : 0.72)
                : (isDark ? 0.88 : 0.94));
    final Color border = isDark
        ? Colors.white.withValues(alpha: highContrast ? 0.40 : 0.14)
        : (highContrast ? Colors.black.withValues(alpha: 0.40) : AppColors.lightBorder);

    Widget capsule(double cell) => AnimatedBuilder(
          animation: _at,
          builder: (_, Widget? child) {
            // Like a drop: longer the faster it moves.
            final double stretch = _at.isAnimating ? (_at.velocity.abs() * 1.6).clamp(0, 18).toDouble() : 0;
            return PositionedDirectional(
              start: _inset + _at.value * cell - stretch / 2,
              width: cell + stretch,
              top: _inset + stretch / 8,
              bottom: _inset + stretch / 8,
              child: child!,
            );
          },
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: highContrast ? 0.30 : 0.18)
                  : AppColors.brand.withValues(alpha: highContrast ? 0.22 : 0.12),
              borderRadius: const BorderRadius.all(Radius.circular(28)),
            ),
          ),
        );

    Widget inside(bool blurred) => AnimatedContainer(
          duration: RqMotion.of(context, RqMotion.capsule),
          curve: Curves.easeOut,
          width: compact ? n * RqNavBar._compactCell + 2 * _inset : double.infinity,
          height: height,
          decoration: BoxDecoration(
            color: base(blurred),
            borderRadius: const BorderRadius.all(Radius.circular(40)),
            border: Border.all(color: border),
          ),
          child: LayoutBuilder(
            builder: (_, BoxConstraints box) => GestureDetector(
              excludeFromSemantics: true,
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (DragStartDetails d) => _follow(d.localPosition, box.maxWidth),
              onHorizontalDragUpdate: (DragUpdateDetails d) => _follow(d.localPosition, box.maxWidth),
              onHorizontalDragEnd: (_) => _letGo(open: true),
              onHorizontalDragCancel: () => _letGo(open: false),
              onLongPressStart: (LongPressStartDetails d) => _follow(d.localPosition, box.maxWidth),
              onLongPressMoveUpdate: (LongPressMoveUpdateDetails d) => _follow(d.localPosition, box.maxWidth),
              onLongPressEnd: (_) => _letGo(open: true),
              child: Stack(children: <Widget>[
                capsule((box.maxWidth - 2 * _inset) / n),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _inset),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
                    for (int i = 0; i < n; i++)
                      Expanded(
                        child: _NavCell(
                          item: widget.items[i],
                          selected: i == widget.currentIndex,
                          lit: i == shown,
                          isDark: isDark,
                          highContrast: highContrast,
                          onTap: () => _tap(i),
                        ),
                      ),
                  ]),
                ),
              ]),
            ),
          ),
        );

    // The shadow is a SEPARATE outer layer using BlurStyle.outer so it never
    // shows as a band under the translucent fill.
    final Widget pill = Stack(clipBehavior: Clip.none, children: <Widget>[
      DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(40)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.14),
              blurRadius: 24,
              blurStyle: BlurStyle.outer,
            ),
          ],
        ),
        child: RqGlass(
          radius: const BorderRadius.all(Radius.circular(40)),
          enabled: widget.blur,
          builder: (_, bool blurred) => inside(blurred),
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        top: -46,
        height: 38,
        child: IgnorePointer(
          child: ExcludeSemantics(
            child: AnimatedBuilder(
              animation: Listenable.merge(<Listenable>[_at, _title]),
              builder: (BuildContext context, _) {
                final double seen = _hover != null ? 1 : _titleOpacity.evaluate(_title);
                if (seen <= 0) return const SizedBox.shrink();
                return Opacity(
                  opacity: seen,
                  child: CustomSingleChildLayout(
                    delegate: _OverTab(
                      at: (_at.value + 0.5) / n,
                      rtl: Directionality.of(context) == TextDirection.rtl,
                    ),
                    child: Transform.scale(
                      scale: 0.9 + 0.1 * seen,
                      alignment: Alignment.bottomCenter,
                      child: _Title(widget.items[shown].label, isDark: isDark),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ]);

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(sideMargin, 0, sideMargin, RqNavBar._bottomGap),
        // Compact: pill shrinks to its content and the whole group centres,
        // Create button beside it. Full: pill fills the width.
        child: Row(
          mainAxisAlignment: compact ? MainAxisAlignment.center : MainAxisAlignment.start,
          children: <Widget>[
            compact ? Flexible(child: pill) : Expanded(child: pill),
            if (widget.onCreate case final VoidCallback create) ...<Widget>[
              const SizedBox(width: 12),
              _CreateButton(icon: widget.createIcon, label: widget.createLabel, size: height, onTap: create),
            ],
          ],
        ),
      ),
    );
  }
}

/// Puts the title over its icon, kept inside the bar at both ends.
class _OverTab extends SingleChildLayoutDelegate {
  const _OverTab({required this.at, required this.rtl});

  /// 0 to 1 along the bar, from its start.
  final double at;
  final bool rtl;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints box) => box.loosen();

  @override
  Offset getPositionForChild(Size bar, Size child) {
    final double middle = bar.width * (rtl ? 1 - at : at);
    final double room = bar.width - child.width;
    return Offset((middle - child.width / 2).clamp(0, room < 0 ? 0 : room).toDouble(), bar.height - child.height);
  }

  @override
  bool shouldRelayout(_OverTab old) => old.at != at || old.rtl != rtl;
}

class _Title extends StatelessWidget {
  const _Title(this.text, {required this.isDark});
  final String text;
  final bool isDark;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: isDark ? Colors.white : AppColors.lightTextPrimary,
          borderRadius: const BorderRadius.all(Radius.circular(20)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
            style: AppTextStyles.bodyStrong
                .copyWith(color: isDark ? AppColors.lightTextPrimary : Colors.white, fontSize: 14),
          ),
        ),
      );
}

class _NavCell extends StatelessWidget {
  const _NavCell({
    required this.item,
    required this.selected,
    required this.lit,
    required this.isDark,
    required this.highContrast,
    required this.onTap,
  });

  final RqNavItem item;
  final bool selected;

  /// The capsule is on it: the open tab, or the one under the finger.
  final bool lit;
  final bool isDark;
  final bool highContrast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color idle = isDark
        ? Colors.white.withValues(alpha: highContrast ? 0.90 : 0.70)
        : (highContrast ? AppColors.lightTextPrimary : AppColors.lightTextSecondary);
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedScale(
            scale: lit ? 1.08 : 1,
            duration: RqMotion.of(context, RqMotion.capsule),
            curve: RqMotion.spring,
            child: Icon(
              lit ? (item.selectedIcon ?? item.icon) : item.icon,
              size: 25,
              color: lit ? (isDark ? Colors.white : AppColors.lightTextPrimary) : idle,
            ),
          ),
        ),
      ),
    );
  }
}

class _CreateButton extends StatelessWidget {
  const _CreateButton({
    required this.icon,
    required this.size,
    required this.onTap,
    this.label,
  });

  final IconData icon;
  final String? label;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          customBorder: const CircleBorder(),
          child: Ink(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: AppColors.heroGradient,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.brand.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            // The fill keeps the vivid hero gradient; a subtle dark shadow gives
            // the white glyph a >=3:1 boundary everywhere on the gradient
            // (white on the vivid teal/green alone is only ~2.5-2.9:1).
            child: Center(
              child: Icon(
                icon,
                color: Colors.white,
                size: 26,
                shadows: const <Shadow>[
                  Shadow(color: Color(0xCC0B1220), blurRadius: 2),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
