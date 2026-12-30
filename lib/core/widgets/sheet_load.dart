import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../l10n/app_localizations.dart';
import '../error/failure_text.dart';
import '../error/failures.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../ui/ui.dart';

/// Plain words in a sheet of rows.
class SheetNote extends StatelessWidget {
  const SheetNote(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.md),
        child: Text(text, style: AppTextStyles.body),
      );
}

/// A sheet that reads something first.
class SheetLoad<T> extends StatefulWidget {
  const SheetLoad({required this.load, required this.builder, super.key});
  final Future<Either<Failure, T>> Function() load;
  final Widget Function(T data) builder;

  @override
  State<SheetLoad<T>> createState() => _SheetLoadState<T>();
}

class _SheetLoadState<T> extends State<SheetLoad<T>> {
  late Future<Either<Failure, T>> _data = widget.load();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return FutureBuilder<Either<Failure, T>>(
      future: _data,
      builder: (_, AsyncSnapshot<Either<Failure, T>> s) => s.connectionState != ConnectionState.done || s.data == null
          ? const Padding(padding: AppSpacing.page, child: RqSkeleton(height: 120, radius: 20))
          : s.data!.fold(
              (Failure f) => Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
                RqInlineError(failureText(l, f)),
                RqButton.ghost(label: l.retry, onPressed: () => setState(() => _data = widget.load())),
              ]),
              widget.builder,
            ),
    );
  }
}
