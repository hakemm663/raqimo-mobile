import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// A framed container for a map. It takes any [child] — a Google/Mapbox widget,
/// a static image, a placeholder — so no map package is pulled in here; the
/// feature supplies the map. Rounded, clipped, soft-bordered, with an optional
/// [footer] (address, action) under the map, never over it: the map's own
/// credit button has to stay visible and tappable.
class RqMapCard extends StatelessWidget {
  const RqMapCard({
    required this.child,
    this.height = 180,
    this.footer,
    this.onTap,
    super.key,
  });

  final Widget child;
  final double height;
  final Widget? footer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final Color surface =
        isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceAlt;
    final BorderRadius radius = BorderRadius.circular(AppRadius.card);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: surface,
          borderRadius: radius,
          border: Border.all(color: border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(height: height, child: child),
            if (footer != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: border)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: footer,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
