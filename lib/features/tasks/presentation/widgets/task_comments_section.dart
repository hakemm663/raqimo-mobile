import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/task_comment.dart';
import '../cubit/task_comment_cubit.dart';

/// The comments on a task: the list, a box to add one, and edit/delete on the
/// viewer's own comments. Server answers are shown; nothing is faked.
class TaskCommentsSection extends StatefulWidget {
  const TaskCommentsSection({required this.currentUserId, super.key});
  final String? currentUserId;

  @override
  State<TaskCommentsSection> createState() => _TaskCommentsSectionState();
}

class _TaskCommentsSectionState extends State<TaskCommentsSection> {
  final TextEditingController _input = TextEditingController();
  bool _canSend = false;

  @override
  void initState() {
    super.initState();
    _input.addListener(() {
      final bool can = _input.text.trim().isNotEmpty;
      if (can != _canSend) setState(() => _canSend = can);
    });
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(l.taskComments, style: AppTextStyles.title),
        const SizedBox(height: AppSpacing.sm),
        BlocConsumer<TaskCommentCubit, TaskCommentState>(
          listener: (BuildContext ctx, TaskCommentState s) {
            if (s is TaskCommentLoaded && s.actionError != null) {
              AppSnackbar.error(ctx, failureText(l, s.actionError!));
            }
          },
          builder: (BuildContext ctx, TaskCommentState s) => switch (s) {
            TaskCommentLoading() => const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: RqSkeleton(height: 60, radius: AppRadius.card),
              ),
            TaskCommentFailed(:final Failure failure) => Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Text(failureText(l, failure),
                    style: AppTextStyles.caption.copyWith(color: AppColors.negative.ink(context))),
              ),
            TaskCommentEmpty() => Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Text(l.taskNoComments, style: AppTextStyles.caption.copyWith(color: _secondary(ctx))),
              ),
            TaskCommentLoaded(:final List<TaskComment> comments) => Column(
                children: <Widget>[
                  for (final TaskComment c in comments)
                    _CommentTile(
                      comment: c,
                      mine: widget.currentUserId != null && c.authorId == widget.currentUserId,
                    ),
                ],
              ),
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
          Expanded(
            child: RqField(
                controller: _input, hint: l.taskWriteComment, maxLines: 3, textInputAction: TextInputAction.newline),
          ),
          const SizedBox(width: AppSpacing.sm),
          IconButton.filled(
            onPressed: _canSend ? () => _send(context) : null,
            icon: const Icon(Icons.send_rounded, size: 20),
          ),
        ]),
      ],
    );
  }

  Future<void> _send(BuildContext context) async {
    final String body = _input.text;
    final bool ok = await context.read<TaskCommentCubit>().add(body);
    if (ok) _input.clear();
  }

  Color _secondary(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({required this.comment, required this.mine});
  final TaskComment comment;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Color secondary =
        Theme.of(context).brightness == Brightness.dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    // The server gives only the author's id.
    final String author = comment.authorName ?? (mine ? l.taskCommentYou : l.taskCommentTeammate);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        RqAvatar(name: author, size: 32),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Row(children: <Widget>[
              Expanded(
                child: Text(
                  isolateText(author),
                  style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(formatDateTime(comment.createdAt),
                  style: AppTextStyles.caption.copyWith(color: secondary, fontSize: 11)),
            ]),
            const SizedBox(height: 2),
            Text(comment.body, style: AppTextStyles.body),
            if (mine)
              Row(children: <Widget>[
                _LinkButton(label: l.taskEdit, onTap: () => _edit(context)),
                const SizedBox(width: AppSpacing.md),
                _LinkButton(label: l.taskDelete, danger: true, onTap: () => _delete(context)),
              ]),
          ]),
        ),
      ]),
    );
  }

  Future<void> _edit(BuildContext context) async {
    final TaskCommentCubit cubit = context.read<TaskCommentCubit>();
    final String? body = await RqSheet.show<String>(
      context: context,
      title: AppLocalizations.of(context)!.taskEdit,
      builder: (_) => _EditCommentForm(body: comment.body),
    );
    if (body != null) await cubit.edit(comment.id, body);
  }

  Future<void> _delete(BuildContext context) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TaskCommentCubit cubit = context.read<TaskCommentCubit>();
    final bool? go = await RqDialog.confirm(
      context: context,
      title: l.taskCommentDeleteConfirm,
      confirmLabel: l.taskDelete,
      destructive: true,
    );
    if (go == true) await cubit.delete(comment.id);
  }
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({required this.label, required this.onTap, this.danger = false});
  final String label;
  final VoidCallback onTap;
  final bool danger;
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Align(
            widthFactor: 1,
            alignment: AlignmentDirectional.centerStart,
            child: Text(label,
                style: AppTextStyles.caption.copyWith(
                    color: danger ? AppColors.negative.ink(context) : AppColors.info.ink(context),
                    fontWeight: FontWeight.w700)),
          ),
        ),
      );
}

class _EditCommentForm extends StatefulWidget {
  const _EditCommentForm({required this.body});
  final String body;

  @override
  State<_EditCommentForm> createState() => _EditCommentFormState();
}

class _EditCommentFormState extends State<_EditCommentForm> {
  late final TextEditingController _body = TextEditingController(text: widget.body);

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          RqField(controller: _body, maxLines: 4),
          const SizedBox(height: AppSpacing.lg),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _body,
            builder: (_, TextEditingValue v, __) => RqButton.primary(
              label: AppLocalizations.of(context)!.taskSave,
              onPressed:
                  v.text.trim().isEmpty ? null : () => Navigator.of(context, rootNavigator: true).pop(v.text.trim()),
            ),
          ),
        ],
      );
}
