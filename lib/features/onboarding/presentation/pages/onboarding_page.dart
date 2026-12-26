import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/settings/local_settings_store.dart';
import '../../../../core/widgets/raqimo_brand_mark.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/onboarding_backdrop.dart';
import '../widgets/onboarding_scenes.dart';

/// The story of Raqimo in three pages, once after install: all chats in one
/// place, the customer's way to paid, and the AI that does the work. Always in
/// space, whatever theme is chosen later.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> with SingleTickerProviderStateMixin {
  final PageController _controller = PageController();
  final ValueNotifier<double> _at = ValueNotifier<double>(0);
  late final AnimationController _time = AnimationController(vsync: this, duration: RqMotion.scene);
  int _index = 0;

  static const int _pages = 3;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => _at.value = _controller.page ?? 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!RqMotion.enabled(context)) {
      // A still picture that tells the story: lines lit, deal paid.
      _time
        ..stop()
        ..value = 0.78;
    } else if (!_time.isAnimating) {
      _time.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _time.dispose();
    _at.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await getIt<LocalSettingsStore>().setOnboardingSeen(true);
    if (mounted) context.go('/sign-in');
  }

  void _next() {
    if (RqMotion.enabled(context)) {
      _controller.nextPage(duration: RqMotion.pageIn, curve: RqMotion.standard);
    } else {
      _controller.jumpToPage(_index + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final List<(Widget, String, String)> pages = <(Widget, String, String)>[
      (SocialScene(time: _time), l.onboardingSlide1Title, l.onboardingSlide1Body),
      (CrmScene(time: _time), l.onboardingSlide2Title, l.onboardingSlide2Body),
      (AiScene(time: _time), l.onboardingSlide3Title, l.onboardingSlide3Body),
    ];
    final bool last = _index == _pages - 1;
    return Theme(
      data: AppTheme.darkOnSky,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
        child: Scaffold(
          body: Stack(fit: StackFit.expand, children: <Widget>[
            OnboardingBackdrop(page: _at, time: _time),
            SafeArea(
              child: Column(children: <Widget>[
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 8, 0),
                  child: SizedBox(
                    height: 48,
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.2,
                      child: Row(children: <Widget>[
                        const RaqimoBrandMark(iconSize: 30, fontSize: 19),
                        const Spacer(),
                        TextButton(
                          onPressed: _finish,
                          style: TextButton.styleFrom(
                              foregroundColor: AppColors.darkTextSecondary, minimumSize: const Size(64, 48)),
                          child: Text(l.onboardingSkip),
                        ),
                      ]),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _controller,
                    onPageChanged: (int i) => setState(() => _index = i),
                    children: <Widget>[
                      for (final (Widget scene, String title, String body) in pages)
                        _Slide(scene: scene, title: title, body: body),
                    ],
                  ),
                ),
                _Dots(at: _at, count: _pages),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  child: RqButton.primary(
                    onPressed: last ? _finish : _next,
                    label: last ? l.onboardingGetStarted : l.onboardingNext,
                  ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.scene, required this.title, required this.body});

  final Widget scene;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(children: <Widget>[
            // The words come first: with large text the scene gives up its room.
            Expanded(
              child: ExcludeSemantics(
                child: MediaQuery.withNoTextScaling(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: FittedBox(child: SizedBox.square(dimension: sceneSide, child: scene)),
                  ),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: box.maxHeight * 0.72),
              child: SingleChildScrollView(
                child: Column(children: <Widget>[
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.headline.copyWith(fontSize: 27, height: 1.2, color: AppColors.darkTextPrimary),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    body,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(height: 1.5, color: AppColors.darkTextSecondary),
                  ),
                  const SizedBox(height: 22),
                ]),
              ),
            ),
          ]),
        ),
      );
}

/// The dots follow the finger, not the finished swipe.
class _Dots extends StatelessWidget {
  const _Dots({required this.at, required this.count});

  final ValueNotifier<double> at;
  final int count;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: ValueListenableBuilder<double>(
          valueListenable: at,
          builder: (BuildContext context, double p, _) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              for (int i = 0; i < count; i++)
                Builder(builder: (BuildContext context) {
                  final double near = (1 - (p - i).abs()).clamp(0, 1);
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 7 + 21 * near,
                    height: 7,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      gradient: near > 0
                          ? LinearGradient(colors: <Color>[
                              Color.lerp(Colors.white24, AppColors.brandBlue, near)!,
                              Color.lerp(Colors.white24, AppColors.positive, near)!,
                            ])
                          : null,
                      color: near > 0 ? null : Colors.white24,
                    ),
                  );
                }),
            ],
          ),
        ),
      );
}
