import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/ai_brief.dart';
import '../cubit/knowledge_cubit.dart';
import '../widgets/knowledge_parts.dart';

/// What Raqimo AI knows about the business, and how far it may go alone.
class KnowledgePage extends StatelessWidget {
  const KnowledgePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<KnowledgeCubit>(
        create: (_) => getIt<KnowledgeCubit>()..load(),
        child: const _KnowledgeView(),
      );
}

class _KnowledgeView extends StatelessWidget {
  const _KnowledgeView();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocBuilder<KnowledgeCubit, LoadState<KnowledgeView>>(
      builder: (BuildContext context, LoadState<KnowledgeView> state) => switch (state) {
        LoadBusy<KnowledgeView>() =>
          Scaffold(appBar: RqAppBar(title: l.settingsKnowledge), body: const RqSkeletonPage(hero: true)),
        LoadFailed<KnowledgeView>(:final Failure failure) => Scaffold(
            appBar: RqAppBar(title: l.settingsKnowledge),
            body: RqErrorState(
              title: l.kbLoadError,
              message: failureText(l, failure),
              retryLabel: l.retry,
              onRetry: context.read<KnowledgeCubit>().load,
            ),
          ),
        LoadDone<KnowledgeView>(:final KnowledgeView data) when !data.brief.available => Scaffold(
            appBar: RqAppBar(title: l.settingsKnowledge),
            body: RqEmptyState(title: l.kbOff, message: l.kbOffHint, icon: Icons.auto_awesome_outlined),
          ),
        LoadDone<KnowledgeView>(:final KnowledgeView data) => _Form(view: data),
      },
    );
  }
}

class _Form extends StatefulWidget {
  const _Form({required this.view});
  final KnowledgeView view;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late final TextEditingController _website = TextEditingController(text: _saved.website);
  late final TextEditingController _about = TextEditingController(text: _saved.about);
  late final TextEditingController _ideal = TextEditingController(text: _saved.idealCustomer);
  late List<LeadQuestion> _questions = _saved.questions;
  late AiAutonomy _autonomy = _saved.autonomy;
  bool _saving = false;
  bool _starting = false;
  String? _websiteError;

  AiBrief get _saved => widget.view.brief;

  @override
  void didUpdateWidget(_Form old) {
    super.didUpdateWidget(old);
    // A reload brings news from the website; what is being typed stays.
    final AiBrief was = old.view.brief;
    void follow(TextEditingController c, String before, String now) {
      if (before != now && c.text.trim() == before.trim()) c.text = now;
    }

    follow(_website, was.website, _saved.website);
    follow(_about, was.about, _saved.about);
    follow(_ideal, was.idealCustomer, _saved.idealCustomer);
    if (_questions == was.questions) _questions = _saved.questions;
    if (_autonomy == was.autonomy) _autonomy = _saved.autonomy;
  }

  @override
  void dispose() {
    _website.dispose();
    _about.dispose();
    _ideal.dispose();
    super.dispose();
  }

  AiBrief _draft(String website) => _saved.copyWith(
        website: website,
        about: _about.text.trim(),
        idealCustomer: _ideal.text.trim(),
        questions: _questions,
        autonomy: _autonomy,
      );

  bool get _changed => _draft(_website.text.trim()) != _saved;

  void _say(String text, {bool bad = false}) =>
      RqToast.show(context, text, variant: bad ? RqToastVariant.error : RqToastVariant.success);

  /// The typed address as the server wants it; '' when empty, null when wrong.
  String? _checkWebsite() {
    if (_website.text.trim().isEmpty) return '';
    final String? url = websiteFrom(_website.text);
    if (url == null) {
      setState(() => _websiteError = AppLocalizations.of(context)!.kbBadUrl);
    } else {
      _website.text = url;
    }
    return url;
  }

  Future<bool> _save({bool quiet = false}) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String? url = _checkWebsite();
    if (url == null) return false;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final Failure? f = await context.read<KnowledgeCubit>().save(_draft(url));
    if (!mounted) return false;
    setState(() => _saving = false);
    if (f != null) {
      _say(failureText(l, f), bad: true);
    } else if (!quiet) {
      _say(l.kbSaved);
    }
    return f == null;
  }

  Future<void> _learn() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final KnowledgeCubit cubit = context.read<KnowledgeCubit>();
    if (_website.text.trim().isEmpty) return setState(() => _websiteError = l.kbBadUrl);
    if (_checkWebsite() == null) return;
    if (_changed && !await _save(quiet: true)) return;
    if (!mounted) return;
    setState(() => _starting = true);
    final Failure? f = await cubit.learn(_website.text);
    if (!mounted) return;
    setState(() => _starting = false);
    if (f != null) _say(failureText(l, f), bad: true);
  }

  Future<void> _addNote() async {
    final KnowledgeCubit cubit = context.read<KnowledgeCubit>();
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool? added = await RqSheet.show<bool>(
        context: context, title: l.kbAddNote, builder: (_) => NoteSheet(onSave: cubit.addNote));
    if (added == true && mounted) _say(l.settingsSaved);
  }

  Future<void> _openItem(KnowledgeItem item) async {
    final KnowledgeCubit cubit = context.read<KnowledgeCubit>();
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool? forget = await RqSheet.show<bool>(
      context: context,
      title: item.title,
      builder: (_) => ItemSheet(item: item, canForget: widget.view.canEdit),
    );
    if (forget != true || !mounted) return;
    final bool? yes = await RqDialog.confirm(
      context: context,
      title: l.kbForgetTitle,
      message: l.kbForgetBody,
      confirmLabel: l.kbForget,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (yes != true) return;
    final Failure? f = await cubit.remove(item.id);
    if (f != null && mounted) _say(failureText(l, f), bad: true);
  }

  Future<void> _question([LeadQuestion? q]) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String? text = await RqSheet.show<String>(
      context: context,
      title: q == null ? l.kbAddQuestion : l.kbEditQuestion,
      builder: (_) => QuestionSheet(text: q?.question ?? '', canRemove: q != null),
    );
    if (text == null || !mounted) return;
    setState(() => _questions = <LeadQuestion>[
          for (final LeadQuestion x in _questions)
            if (x != q) x else if (text.isNotEmpty) x.withText(text),
          if (q == null && text.isNotEmpty) LeadQuestion.create(text, _questions),
        ]);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final KnowledgeView v = widget.view;
    final bool edit = v.canEdit;
    const SizedBox gap = SizedBox(height: AppSpacing.xl);
    final Color? quiet = Theme.of(context).textTheme.bodySmall?.color;
    return Scaffold(
      appBar: RqAppBar(title: l.settingsKnowledge),
      body: RqRefresh(
        onRefresh: () => context.read<KnowledgeCubit>().load(quiet: true),
        child: ListView(
          padding: AppSpacing.page.copyWith(bottom: edit ? AppSpacing.xxl : pageBottomPadding(context)),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const AlwaysScrollableScrollPhysics(),
          children: <Widget>[
            KnowledgeHero(brief: _saved, known: v.items.length),
            if (!edit) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              Text(l.settingsReadOnly, style: Theme.of(context).textTheme.bodySmall),
            ],
            gap,
            RqGroup.form(title: l.kbWebsite, hint: l.kbWebsiteHint, children: <Widget>[
              RqField(
                controller: _website,
                label: l.kbWebsiteField,
                hint: 'https://your-business.com',
                prefixIcon: Icons.language_rounded,
                enabled: edit && !_saved.isLearning,
                keyboardType: TextInputType.url,
                textDirection: TextDirection.ltr,
                errorText: _websiteError,
                onChanged: (_) => setState(() => _websiteError = null),
              ),
              LearnStatus(brief: _saved, slow: v.slow),
              if (edit)
                RqButton.secondary(
                  label: _saved.status == KnowledgeStatus.ready ? l.kbAgain : l.kbLearn,
                  icon: Icons.menu_book_rounded,
                  loading: _starting,
                  onPressed: _saved.isLearning || _saving ? null : _learn,
                ),
            ]),
            gap,
            KnownItems(items: v.items, onOpen: _openItem, onAdd: edit ? _addNote : null),
            gap,
            RqGroup.form(title: l.kbWords, children: <Widget>[
              RqField(
                controller: _about,
                label: l.kbAbout,
                hint: l.kbAboutHint,
                maxLines: 4,
                enabled: edit,
                onChanged: (_) => setState(() {}),
              ),
              RqField(
                controller: _ideal,
                label: l.kbIdeal,
                hint: l.kbIdealHint,
                maxLines: 3,
                enabled: edit,
                onChanged: (_) => setState(() {}),
              ),
            ]),
            gap,
            RqGroup(title: l.kbQuestions, hint: l.kbQuestionsHint, children: <Widget>[
              if (_questions.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(l.kbNoQuestions, style: AppTextStyles.body.copyWith(color: quiet)),
                ),
              if (_questions.isNotEmpty)
                ReorderableListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  buildDefaultDragHandles: false,
                  itemCount: _questions.length,
                  onReorderItem: (int from, int to) => setState(() {
                    final List<LeadQuestion> all = List<LeadQuestion>.of(_questions);
                    all.insert(to, all.removeAt(from));
                    _questions = all;
                  }),
                  itemBuilder: (BuildContext context, int i) => Material(
                    key: ValueKey<String>(_questions[i].key),
                    type: MaterialType.transparency,
                    child: RqListRow(
                      leading: RqIconTile(initials: '${i + 1}', color: AppColors.brandTeal),
                      title: isolateText(_questions[i].question),
                      showChevron: false,
                      trailing: edit
                          ? ReorderableDragStartListener(
                              index: i,
                              child:
                                  SizedBox.square(dimension: 48, child: Icon(Icons.drag_handle_rounded, color: quiet)),
                            )
                          : null,
                      onTap: edit ? () => _question(_questions[i]) : null,
                    ),
                  ),
                ),
              if (edit && _questions.length < 12)
                RqListRow(
                  leading: const RqIconTile(icon: Icons.add_rounded, color: AppColors.brandBlue),
                  title: l.kbAddQuestion,
                  showChevron: false,
                  onTap: _question,
                ),
            ]),
            gap,
            AutonomyPicker(
                value: _autonomy, onChanged: v.isOwner ? (AiAutonomy a) => setState(() => _autonomy = a) : null),
          ],
        ),
      ),
      bottomNavigationBar: edit
          ? RqActionBar(
              primary: RqButton.primary(
                  label: l.saveChanges, loading: _saving, onPressed: _changed && !_starting ? _save : null),
            )
          : null,
    );
  }
}
