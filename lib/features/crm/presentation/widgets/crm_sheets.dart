import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit;

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/crm.dart';
import '../../domain/usecases/company_usecases.dart';
import '../../domain/usecases/crm_usecases.dart';
import 'crm_labels.dart';

/// The saved deal, or null when the sheet was closed. A new deal can start with
/// its [company] and [person].
Future<Deal?> showDealForm(BuildContext context, {Deal? deal, Company? company, Contact? person}) => RqSheet.show<Deal>(
      context: context,
      title: deal == null ? AppLocalizations.of(context)!.crmDealNew : AppLocalizations.of(context)!.crmDealEdit,
      builder: (_) => _DealForm(deal, company: company, person: person),
    );

/// The saved company, or null when the sheet was closed.
Future<Company?> showCompanyForm(BuildContext context, {Company? company}) => RqSheet.show<Company>(
      context: context,
      title: company == null ? AppLocalizations.of(context)!.coNew : AppLocalizations.of(context)!.coEdit,
      builder: (_) => _CompanyForm(company),
    );

/// [company] is filled in for a new lead.
Future<Contact?> showLeadForm(BuildContext context, {Contact? lead, String? company}) => RqSheet.show<Contact>(
      context: context,
      title: lead == null ? AppLocalizations.of(context)!.crmLeadNew : AppLocalizations.of(context)!.crmLeadEdit,
      builder: (_) => _LeadForm(lead, company: company),
    );

/// Null when closed; otherwise the id of the deal it opened, if any.
Future<({String? dealId})?> showQualify(BuildContext context, Contact lead) => RqSheet.show<({String? dealId})>(
      context: context,
      title: '${AppLocalizations.of(context)!.crmQualify} · ${isolateText(lead.name)}',
      builder: (_) => _QualifyForm(lead),
    );

/// Writes down a call or message that happened, and plans the next one.
Future<bool> showLogContact(BuildContext context, ActivityLink link, {String? about}) =>
    _activitySheet(context, AppLocalizations.of(context)!.crmLog, _ActivityForm(link: link, about: about, log: true));

/// Plans a follow-up. Without a [link] the sheet asks for the person first.
Future<bool> showScheduleFollowUp(BuildContext context, {ActivityLink? link, String? about}) => _activitySheet(
    context, AppLocalizations.of(context)!.crmSchedule, _ActivityForm(link: link, about: about, log: false));

Future<bool> _activitySheet(BuildContext context, String title, _ActivityForm form) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final bool ok = await RqSheet.show<bool>(context: context, title: title, builder: (_) => form) ?? false;
  if (ok && context.mounted) AppSnackbar.success(context, form.log ? l.crmLogged : l.crmScheduled);
  return ok;
}

Future<bool> showReschedule(BuildContext context, CrmActivity a) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final bool ok =
      await RqSheet.show<bool>(context: context, title: l.crmReschedule, builder: (_) => _RescheduleForm(a)) ?? false;
  if (ok && context.mounted) AppSnackbar.success(context, l.crmScheduled);
  return ok;
}

/// Moves a deal and says what came of it. A lost deal asks for the reason
/// first. True when the server has it.
Future<bool> moveDealTo(BuildContext context, Deal deal, DealStage stage) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  if (stage == DealStage.lost) {
    return await RqSheet.show<bool>(context: context, title: l.crmLostWhy, builder: (_) => _LostForm(deal)) ?? false;
  }
  final Either<Failure, DealMove> r = await getIt<MoveDeal>()(deal.id, stage);
  if (!context.mounted) return r.isRight();
  r.fold(
    (Failure f) => AppSnackbar.error(context, failureText(l, f)),
    (DealMove m) {
      if (stage != DealStage.won) return;
      AppSnackbar.success(context,
          m.projectCreated || m.tasksCreated > 0 ? localDigits(l.crmWonProject(m.tasksCreated)) : l.crmWonToast);
    },
  );
  return r.isRight();
}

const SizedBox _gap = SizedBox(height: AppSpacing.md);
String? _text(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

/// Saving, and the error of the last try. What was typed stays.
mixin _Saves<W extends StatefulWidget> on State<W> {
  bool saving = false;
  String? error;

  void clearError([Object? _]) => setState(() => error = null);

  Future<bool> save<R>(Future<Either<Failure, R>> request, [void Function(R)? done]) async {
    setState(() {
      saving = true;
      error = null;
    });
    final Either<Failure, R> r = await request;
    if (!mounted) return false;
    setState(() {
      saving = false;
      error = r.fold((Failure f) => failureText(AppLocalizations.of(context)!, f), (_) => null);
    });
    r.fold((_) {}, (R v) => done?.call(v));
    return r.isRight();
  }

  Widget button(String label, VoidCallback? onPressed) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        const SizedBox(height: AppSpacing.lg),
        if (error case final String e) RqInlineError(e),
        RqButton.primary(label: label, loading: saving, onPressed: onPressed),
      ]);
}

class _Toggle extends StatelessWidget {
  const _Toggle(this.label, {required this.value, required this.onChanged});
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(label, style: AppTextStyles.bodyStrong),
          value: value,
          onChanged: onChanged,
        ),
      );
}

Widget _form(List<Widget> children) =>
    Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: children);

// ── Who ────────────────────────────────────────────────────────────────────

/// Everyone the business sells to, with a search.
Future<Contact?> pickContact(BuildContext context) => RqSheet.show<Contact>(
      context: context,
      title: AppLocalizations.of(context)!.crmChooseContact,
      contentPadding: RqSheet.listPadding,
      builder: (_) => const _ContactPicker(),
    );

class _ContactPicker extends StatefulWidget {
  const _ContactPicker();

  @override
  State<_ContactPicker> createState() => _ContactPickerState();
}

class _ContactPickerState extends State<_ContactPicker> {
  static const int _most = 50;
  final TextEditingController _search = TextEditingController();
  List<Contact>? _all;
  Failure? _failure;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final Either<Failure, List<Contact>> r = await getIt<GetContacts>()();
    if (mounted) setState(() => r.fold((Failure f) => _failure = f, (List<Contact> c) => _all = c));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String q = _search.text.trim().toLowerCase();
    final List<Contact>? all = _all;
    final List<Contact> shown = <Contact>[...?all?.where((Contact c) => q.isEmpty || c.matches(q)).take(_most)];
    return _form(<Widget>[
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: RqSearchField(
          controller: _search,
          hint: l.crmSearchContacts,
          onChanged: (_) => setState(() {}),
          onClear: () => setState(_search.clear),
        ),
      ),
      _gap,
      if (_failure case final Failure f)
        Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg), child: RqInlineError(failureText(l, f)))
      else if (all == null)
        const Padding(padding: EdgeInsets.all(AppSpacing.lg), child: RqSkeletonList())
      else if (shown.isEmpty)
        Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: Text(l.crmNoContacts, style: AppTextStyles.body))
      else
        for (final Contact c in shown)
          RqListRow(
            leading: RqAvatar(name: c.name),
            title: isolateText(c.name),
            subtitle: c.company ?? c.phone ?? c.email,
            showChevron: false,
            onTap: () => Navigator.of(context).pop(c),
          ),
    ]);
  }
}

/// Who it is for; asks when nobody is chosen.
class WhoRow extends StatelessWidget {
  const WhoRow({required this.name, required this.onTap, super.key});
  final String? name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => RqCard(
        padding: EdgeInsets.zero,
        child: RqListRow(
          leading: name == null
              ? const RqIconTile(icon: Icons.person_add_alt_outlined, color: AppColors.brandTeal)
              : RqAvatar(name: name),
          title: name == null ? AppLocalizations.of(context)!.crmChooseContact : isolateText(name!),
          onTap: onTap,
        ),
      );
}

// ── Deal ───────────────────────────────────────────────────────────────────

class _DealForm extends StatefulWidget {
  const _DealForm(this.deal, {this.company, this.person});
  final Deal? deal;
  final Company? company;
  final Contact? person;

  @override
  State<_DealForm> createState() => _DealFormState();
}

class _DealFormState extends State<_DealForm> with _Saves<_DealForm> {
  late final Deal? _old = widget.deal;
  late final TextEditingController _title = TextEditingController(text: _old?.title);
  late final TextEditingController _value = TextEditingController(text: _old == null ? null : _plain(_old.value));
  late final TextEditingController _chance = TextEditingController(text: _old?.probability.toString());
  late String? _customerId = _old?.customerId ?? widget.person?.id;
  late String? _customerName = _old?.customerName ?? widget.person?.name;
  late String? _companyId = _old?.companyId ?? widget.company?.id;
  late DateTime? _close = _old?.expectedClose;

  @override
  void dispose() {
    _title.dispose();
    _value.dispose();
    _chance.dispose();
    super.dispose();
  }

  Future<void> _choose() async {
    final Contact? c = await pickContact(context);
    if (c == null || !mounted) return;
    setState(() {
      _customerId = c.id;
      _customerName = c.name;
      // Opened from a company, the deal is that company's.
      _companyId = widget.company?.id ?? c.companyId;
    });
  }

  void _save() => save(
        getIt<SaveDeal>()(
          DealDraft(
            title: _title.text.trim(),
            customerId: _customerId!,
            companyId: _companyId,
            value: numberOf(_value) ?? 0,
            expectedClose: _close,
            probability: numberOf(_chance)?.round().clamp(0, 100),
          ),
          id: _old?.id,
        ),
        (Deal d) => Navigator.of(context).pop(d),
      );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool ready = _title.text.trim().isNotEmpty && _customerId != null;
    return _form(<Widget>[
      WhoRow(name: _customerName, onTap: saving ? null : _choose),
      _gap,
      RqField(controller: _title, label: l.crmDealName, hint: l.crmDealNameHint, onChanged: clearError),
      _gap,
      RqMoneyField(
        controller: _value,
        label: l.crmDealValue,
        currency: _old?.currency ?? getIt<BusinessContextCubit>().currencyCode,
        onChanged: clearError,
      ),
      _gap,
      _CloseDate(value: _close, onChanged: (DateTime d) => setState(() => _close = d)),
      _gap,
      RqField(
        controller: _chance,
        label: l.crmDealChance,
        hint: l.crmDealChanceHint,
        keyboardType: TextInputType.number,
        inputFormatters: numberInput(decimals: 0),
        onChanged: clearError,
      ),
      button(l.save, ready ? _save : null),
    ]);
  }
}

String _plain(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

class _CloseDate extends StatelessWidget {
  const _CloseDate({required this.value, required this.onChanged});
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    return RqDatePicker(
      label: l.crmExpectedClose,
      valueLabel: value == null ? null : formatDate(value!),
      initialDate: value,
      // An old deal may keep a day that has passed.
      firstDate: value != null && value!.isBefore(today) ? value : today,
      doneLabel: l.done,
      onChanged: onChanged,
    );
  }
}

class _LostForm extends StatefulWidget {
  const _LostForm(this.deal);
  final Deal deal;

  @override
  State<_LostForm> createState() => _LostFormState();
}

class _LostFormState extends State<_LostForm> with _Saves<_LostForm> {
  final TextEditingController _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String? reason = _text(_reason);
    return _form(<Widget>[
      Text(l.crmLostBody, style: AppTextStyles.body),
      _gap,
      Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: <Widget>[
        for (final String r in <String>[
          l.crmLostPrice,
          l.crmLostCompetitor,
          l.crmLostBudget,
          l.crmLostSilent,
          l.crmLostFit
        ])
          RqChip(label: r, selected: r == reason, onTap: () => setState(() => _reason.text = r)),
      ]),
      _gap,
      RqField(controller: _reason, label: l.crmLostReason, onChanged: clearError),
      button(
        l.crmMarkLost,
        reason == null
            ? null
            : () => save(getIt<MoveDeal>()(widget.deal.id, DealStage.lost, lostReason: reason),
                (_) => Navigator.of(context).pop(true)),
      ),
    ]);
  }
}

// ── Lead ───────────────────────────────────────────────────────────────────

class _LeadForm extends StatefulWidget {
  const _LeadForm(this.lead, {this.company});
  final Contact? lead;
  final String? company;

  @override
  State<_LeadForm> createState() => _LeadFormState();
}

class _LeadFormState extends State<_LeadForm> with _Saves<_LeadForm> {
  late final Contact? _old = widget.lead;
  late final TextEditingController _name = TextEditingController(text: _old?.name);
  late final TextEditingController _phone = TextEditingController(text: _old?.phone);
  late final TextEditingController _email = TextEditingController(text: _old?.email);
  late final TextEditingController _company = TextEditingController(text: _old?.company ?? widget.company);
  late final TextEditingController _value =
      TextEditingController(text: _old?.estimatedValue == null ? null : _plain(_old!.estimatedValue!));
  late final TextEditingController _notes = TextEditingController(text: _old?.notes);
  late String? _source = _old?.source;

  @override
  void dispose() {
    for (final TextEditingController c in <TextEditingController>[_name, _phone, _email, _company, _value, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final AppLocalizations l = AppLocalizations.of(context)!;
    if (_text(_phone) == null && _text(_email) == null) return setState(() => error = l.crmLeadReach);
    save(
      getIt<SaveLead>()(
        LeadDraft(
          name: _name.text.trim(),
          phone: _text(_phone),
          email: _text(_email),
          company: _text(_company),
          source: _source,
          estimatedValue: numberOf(_value),
          notes: _text(_notes),
        ),
        id: _old?.id,
      ),
      (Contact c) => Navigator.of(context).pop(c),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return _form(<Widget>[
      RqField(controller: _name, label: l.crmLeadName, textInputAction: TextInputAction.next, onChanged: clearError),
      _gap,
      RqField(
        controller: _phone,
        label: l.crmLeadPhone,
        hint: '+20…',
        keyboardType: TextInputType.phone,
        textDirection: TextDirection.ltr,
        textInputAction: TextInputAction.next,
        onChanged: clearError,
      ),
      _gap,
      RqSelect<String>(
        label: l.crmLeadSource,
        value: _source,
        options: <RqSelectOption<String>>[
          for (final String s in <String>{...leadSources, if (_source != null) _source!})
            RqSelectOption<String>(value: s, label: sourceLabel(l, s)),
        ],
        onChanged: (String s) => setState(() => _source = s),
      ),
      _gap,
      RqMoneyField(controller: _value, label: l.crmLeadValue, currency: getIt<BusinessContextCubit>().currencyCode),
      _gap,
      RqField(
        controller: _email,
        label: l.crmLeadEmail,
        keyboardType: TextInputType.emailAddress,
        textDirection: TextDirection.ltr,
        onChanged: clearError,
      ),
      _gap,
      RqField(controller: _company, label: l.crmLeadCompany),
      _gap,
      RqField(controller: _notes, label: l.notesOptional, hint: l.crmLeadNotesHint, maxLines: 3),
      button(l.save, _name.text.trim().isEmpty ? null : _save),
    ]);
  }
}

// ── Company ────────────────────────────────────────────────────────────────

class _CompanyForm extends StatefulWidget {
  const _CompanyForm(this.company);
  final Company? company;

  @override
  State<_CompanyForm> createState() => _CompanyFormState();
}

class _CompanyFormState extends State<_CompanyForm> with _Saves<_CompanyForm> {
  late final Company? _old = widget.company;
  late final TextEditingController _name = TextEditingController(text: _old?.name);
  late final TextEditingController _industry = TextEditingController(text: _old?.industry);
  late final TextEditingController _city = TextEditingController(text: _old?.city);
  late final TextEditingController _phone = TextEditingController(text: _old?.phone);
  late final TextEditingController _email = TextEditingController(text: _old?.email);
  late final TextEditingController _website = TextEditingController(text: _old?.website);
  late final TextEditingController _notes = TextEditingController(text: _old?.notes);

  @override
  void dispose() {
    for (final TextEditingController c in <TextEditingController>[
      _name,
      _industry,
      _city,
      _phone,
      _email,
      _website,
      _notes
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() => save(
        getIt<SaveCompany>()(
          CompanyDraft(
            name: _name.text.trim(),
            industry: _text(_industry),
            city: _text(_city),
            phone: _text(_phone),
            email: _text(_email),
            website: _text(_website),
            notes: _text(_notes),
          ),
          id: _old?.id,
        ),
        (Company c) => Navigator.of(context).pop(c),
      );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    RqField field(TextEditingController c, String label, {String? hint, TextInputType? keyboard, bool ltr = false}) =>
        RqField(
          controller: c,
          label: label,
          hint: hint,
          keyboardType: keyboard,
          textDirection: ltr ? TextDirection.ltr : null,
          textInputAction: TextInputAction.next,
          onChanged: clearError,
        );
    return _form(<Widget>[
      field(_name, l.coName),
      _gap,
      field(_industry, l.coIndustry, hint: l.coIndustryHint),
      _gap,
      field(_city, l.coCity),
      _gap,
      field(_phone, l.coPhone, hint: '+20…', keyboard: TextInputType.phone, ltr: true),
      _gap,
      field(_email, l.crmLeadEmail, keyboard: TextInputType.emailAddress, ltr: true),
      _gap,
      field(_website, l.coWebsite, keyboard: TextInputType.url, ltr: true),
      _gap,
      RqField(controller: _notes, label: l.notesOptional, maxLines: 3),
      button(l.save, _name.text.trim().isEmpty ? null : _save),
    ]);
  }
}

class _QualifyForm extends StatefulWidget {
  const _QualifyForm(this.lead);
  final Contact lead;

  @override
  State<_QualifyForm> createState() => _QualifyFormState();
}

class _QualifyFormState extends State<_QualifyForm> with _Saves<_QualifyForm> {
  late final TextEditingController _company = TextEditingController(text: widget.lead.company);
  final TextEditingController _title = TextEditingController();
  late final TextEditingController _value =
      TextEditingController(text: widget.lead.estimatedValue == null ? null : _plain(widget.lead.estimatedValue!));
  bool _withDeal = true;
  DateTime? _close;

  @override
  void dispose() {
    _company.dispose();
    _title.dispose();
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return _form(<Widget>[
      Text(l.crmQualifyBody, style: AppTextStyles.body),
      _gap,
      RqField(controller: _company, label: l.crmLeadCompany),
      _Toggle(l.crmOpenDeal, value: _withDeal, onChanged: (bool v) => setState(() => _withDeal = v)),
      if (_withDeal) ...<Widget>[
        RqField(controller: _title, label: l.crmDealName, hint: l.crmDealNameHint, onChanged: clearError),
        _gap,
        RqMoneyField(controller: _value, label: l.crmDealValue, currency: getIt<BusinessContextCubit>().currencyCode),
        _gap,
        _CloseDate(value: _close, onChanged: (DateTime d) => setState(() => _close = d)),
      ],
      button(
        l.crmQualify,
        _withDeal && _text(_title) == null
            ? null
            : () => save(
                  getIt<QualifyLead>()(
                    widget.lead.id,
                    company: _text(_company),
                    dealTitle: _withDeal ? _text(_title) : null,
                    dealValue: _withDeal ? numberOf(_value) : null,
                    expectedClose: _withDeal ? _close : null,
                  ),
                  (String? dealId) => Navigator.of(context).pop((dealId: dealId)),
                ),
      ),
    ]);
  }
}

// ── Follow-up ──────────────────────────────────────────────────────────────

class _ActivityForm extends StatefulWidget {
  const _ActivityForm({required this.link, required this.about, required this.log});
  final ActivityLink? link;
  final String? about;
  final bool log;

  @override
  State<_ActivityForm> createState() => _ActivityFormState();
}

class _ActivityFormState extends State<_ActivityForm> with _Saves<_ActivityForm> {
  final TextEditingController _note = TextEditingController();
  late ActivityKind _kind = widget.log ? ActivityKind.call : ActivityKind.followUp;
  late ActivityLink? _link = widget.link;
  late String? _about = widget.about;
  bool _planNext = true;

  /// The contact is saved; only planning the next step failed. Trying again
  /// must not write it down twice.
  bool _logged = false;
  DateTime _when = _tomorrowAtTen();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _choose() async {
    final Contact? c = await pickContact(context);
    if (c == null || !mounted) return;
    setState(() {
      _link = (customerId: c.id, dealId: null, companyId: c.companyId);
      _about = c.name;
    });
  }

  Future<void> _save() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final AddCrmActivity add = getIt<AddCrmActivity>();
    final bool plans = !widget.log || _planNext;
    if (plans && !_when.isAfter(DateTime.now())) return setState(() => error = l.crmPast);
    if (widget.log && !_logged) {
      _logged = await save<Unit>(add(_link!, _kind, kindLabel(l, _kind), body: _text(_note)));
      if (!_logged || !mounted) return;
    }
    final String title = _about == null ? l.crmFollowUp : '${l.crmFollowUp} · $_about';
    final bool ok = !plans ||
        await save<Unit>(widget.log
            ? add(_link!, ActivityKind.followUp, _short(title), dueAt: _when)
            : add(_link!, _kind, _short(_text(_note) ?? (_kind == ActivityKind.followUp ? title : kindLabel(l, _kind))),
                dueAt: _when));
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  /// The server takes 200 characters.
  static String _short(String s) => s.length > 200 ? s.substring(0, 200) : s;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return _form(<Widget>[
      if (widget.link == null) ...<Widget>[WhoRow(name: _about, onTap: saving ? null : _choose), _gap],
      Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: <Widget>[
        for (final ActivityKind k in widget.log
            ? const <ActivityKind>[
                ActivityKind.call,
                ActivityKind.whatsapp,
                ActivityKind.meeting,
                ActivityKind.email,
                ActivityKind.note
              ]
            : const <ActivityKind>[
                ActivityKind.followUp,
                ActivityKind.call,
                ActivityKind.whatsapp,
                ActivityKind.meeting,
                ActivityKind.email
              ])
          RqChip(
            label: kindLabel(l, k),
            icon: kindIcon(k),
            selected: k == _kind,
            onTap: _logged ? null : () => setState(() => _kind = k),
          ),
      ]),
      _gap,
      RqField(
        controller: _note,
        label: widget.log ? l.crmWhatHappened : l.crmWhatToDo,
        maxLines: widget.log ? 3 : 1,
        enabled: !_logged,
        onChanged: clearError,
      ),
      if (widget.log)
        _Toggle(l.crmPlanNext, value: _planNext, onChanged: (bool v) => setState(() => _planNext = v))
      else
        _gap,
      if (!widget.log || _planNext)
        _When(
            value: _when,
            onChanged: (DateTime d) => setState(() {
                  _when = d;
                  error = null;
                })),
      button(l.save, _link == null ? null : _save),
    ]);
  }
}

DateTime _tomorrowAtTen() => _daysFromNow(1, 10);
DateTime _daysFromNow(int days, int hour) {
  final DateTime n = DateTime.now();
  return DateTime(n.year, n.month, n.day + days, hour);
}

/// A day in one tap, or any day and hour.
class _When extends StatelessWidget {
  const _When({required this.value, required this.onChanged});
  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    // On the hour or half hour, and the time it already has.
    final List<DateTime> times = <DateTime>[
      for (int h = 7; h < 23; h++)
        for (final int m in const <int>[0, 30]) DateTime(value.year, value.month, value.day, h, m),
    ];
    if (!times.contains(value)) times.add(value);
    times.sort();
    return _form(<Widget>[
      Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: <Widget>[
        for (final (int days, String label) in <(int, String)>[
          (1, l.crmTomorrow),
          (3, l.crmIn3Days),
          (7, l.crmNextWeek)
        ])
          RqChip(
            label: label,
            selected: DateUtils.isSameDay(value, _daysFromNow(days, 0)),
            onTap: () => onChanged(_daysFromNow(days, value.hour).add(Duration(minutes: value.minute))),
          ),
      ]),
      _gap,
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Expanded(
          child: RqDatePicker(
            label: l.crmDay,
            valueLabel: formatDayMonth(value),
            initialDate: value.isBefore(today) ? today : value,
            firstDate: today,
            doneLabel: l.done,
            onChanged: (DateTime d) => onChanged(DateTime(d.year, d.month, d.day, value.hour, value.minute)),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: RqSelect<DateTime>(
            label: l.crmHour,
            value: value,
            options: <RqSelectOption<DateTime>>[
              for (final DateTime t in times) RqSelectOption<DateTime>(value: t, label: formatTime(t)),
            ],
            onChanged: onChanged,
          ),
        ),
      ]),
    ]);
  }
}

class _RescheduleForm extends StatefulWidget {
  const _RescheduleForm(this.activity);
  final CrmActivity activity;

  @override
  State<_RescheduleForm> createState() => _RescheduleFormState();
}

class _RescheduleFormState extends State<_RescheduleForm> with _Saves<_RescheduleForm> {
  DateTime _when = _tomorrowAtTen();

  void _save() {
    if (!_when.isAfter(DateTime.now())) return setState(() => error = AppLocalizations.of(context)!.crmPast);
    save(getIt<RescheduleActivity>()(widget.activity.id, _when), (_) => Navigator.of(context).pop(true));
  }

  @override
  Widget build(BuildContext context) => _form(<Widget>[
        Text(isolateText(widget.activity.title), style: AppTextStyles.bodyStrong),
        _gap,
        _When(
          value: _when,
          onChanged: (DateTime d) => setState(() {
            _when = d;
            error = null;
          }),
        ),
        button(AppLocalizations.of(context)!.save, _save),
      ]);
}
