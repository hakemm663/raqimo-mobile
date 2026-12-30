import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/xlsx.dart';
import '../../../../core/widgets/file_sheet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/accounts.dart';
import '../../domain/statement_table.dart';
import '../cubit/accounts_cubits.dart';
import '../cubit/export_cubit.dart';
import '../export/accounts_sheets.dart';
import '../export/statement_pdf.dart';
import 'accounts_text.dart';

enum AccountsTab { overview, reports, journal, closing }

/// The file for the accountant, or only the page that is open. [startWithAll]
/// begins at once: the button said what it does.
Future<void> showExportSheet(
  BuildContext context, {
  required BooksView view,
  required Span span,
  required AccountsTab tab,
  required ReportId report,
  bool startWithAll = false,
}) =>
    RqSheet.show<void>(
      context: context,
      title: startWithAll ? AppLocalizations.of(context)!.accSend : AppLocalizations.of(context)!.accShare,
      contentPadding: RqSheet.listPadding,
      builder: (_) => BlocProvider<ExportCubit>(
        create: (_) => getIt<ExportCubit>(),
        child: _Export(view, span, tab, report, startWithAll),
      ),
    );

class _Export extends StatefulWidget {
  const _Export(this.view, this.span, this.tab, this.report, this.startWithAll);
  final BooksView view;
  final Span span;
  final AccountsTab tab;
  final ReportId report;
  final bool startWithAll;
  @override
  State<_Export> createState() => _ExportState();
}

class _ExportState extends State<_Export> {
  /// What to do again after a failure.
  VoidCallback? _again;

  Books get _books => widget.view.books;
  String get _days => '${dayText(widget.span.from)}-${dayText(widget.span.to)}';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.startWithAll && _again == null) _start(_all);
  }

  void _start(VoidCallback job) {
    _again = job;
    job();
  }

  void _all() => context
      .read<ExportCubit>()
      .forAccountant(_books, widget.span, 'raqimo-accountant-$_days', AccountsSheets(_l).forAccountant);

  void _page() {
    final ExportCubit cubit = context.read<ExportCubit>();
    final AccountsSheets sheets = AccountsSheets(_l);
    switch (widget.tab) {
      case AccountsTab.overview:
        cubit.statements(
            _books, widget.span, 'raqimo-overview-$_days', (Statements s) => <XlsxSheet>[sheets.overview(s)]);
      case AccountsTab.reports:
        cubit.statements(_books, widget.span, 'raqimo-${widget.report.name}-$_days',
            (Statements s) => <XlsxSheet>[sheets.report(widget.report, s)]);
      case AccountsTab.journal:
        cubit.journal(widget.span, 'raqimo-journal-$_days',
            ((List<Entry>, List<Account>) d) => <XlsxSheet>[sheets.journal(d.$1, d.$2)]);
      case AccountsTab.closing:
        cubit.ready('raqimo-closing-${dayText(_books.today!)}', <XlsxSheet>[sheets.closing(_books)]);
    }
  }

  void _pdf() {
    final StatementPdf pdf = StatementPdf(_l, business: widget.view.business ?? 'Raqimo', currency: _books.currency);
    context.read<ExportCubit>().pdf(_books, widget.span, (Statements s) => pdf.make(widget.report, s));
  }

  AppLocalizations get _l => AppLocalizations.of(context)!;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = _l;
    return BlocBuilder<ExportCubit, ExportState>(
      builder: (BuildContext context, ExportState s) => switch (s) {
        ExportIdle() => _choices(l),
        ExportBusy(:final int read, :final int total) => _busy(l, read, total),
        ExportFailed(:final Failure failure) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
              RqInlineError(failureText(l, failure)),
              RqButton.primary(label: l.retry, onPressed: _again),
            ]),
          ),
        ExportDone(:final MadeFile file) => FileActions(
            name: file.name,
            bytes: file.bytes,
            mimeType: file.mimeType,
            subject: '${l.accTitle} · ${spanText(widget.span)}',
            about: file.rows == null
                ? l.accFilePages(formatNumber(file.parts), formatFileSize(file.bytes.length))
                : l.accFileSheets(
                    formatNumber(file.parts), formatNumber(file.rows!), formatFileSize(file.bytes.length)),
          ),
      },
    );
  }

  Widget _choices(AppLocalizations l) {
    final String page = switch (widget.tab) {
      AccountsTab.overview => l.accTabNow,
      AccountsTab.reports => reportName(l, widget.report),
      AccountsTab.journal => l.accTabJournal,
      AccountsTab.closing => l.accTabClose,
    };
    return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      RqListRow(
        leading: const RqIconTile(icon: Icons.table_view_outlined, color: AppColors.positive),
        title: l.accSend,
        subtitle: l.accSendHint,
        onTap: () => _start(_all),
      ),
      const RqRowDivider(startInset: 68),
      RqListRow(
        leading: const RqIconTile(icon: Icons.grid_on_outlined, color: AppColors.brandBlue),
        title: l.accThisPage,
        subtitle: l.accThisPageHint(page),
        onTap: () => _start(_page),
      ),
      if (widget.tab == AccountsTab.reports) ...<Widget>[
        const RqRowDivider(startInset: 68),
        RqListRow(
          leading: const RqIconTile(icon: Icons.picture_as_pdf_outlined, color: AppColors.brandTeal),
          title: l.accPdf,
          subtitle: page,
          onTap: () => _start(_pdf),
        ),
      ],
    ]);
  }

  Widget _busy(AppLocalizations l, int read, int total) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
          Semantics(liveRegion: true, child: Text(l.accMaking, style: AppTextStyles.bodyStrong)),
          const SizedBox(height: AppSpacing.md),
          LinearProgressIndicator(value: total == 0 ? null : (read / total).clamp(0, 1)),
          const SizedBox(height: AppSpacing.sm),
          Text(total == 0 ? '' : l.accMakingRead(formatNumber(read), formatNumber(total)),
              style: Theme.of(context).textTheme.bodySmall),
          RqButton.ghost(
            label: l.cancel,
            onPressed: () {
              context.read<ExportCubit>().cancel();
              if (widget.startWithAll) Navigator.of(context).pop();
            },
          ),
        ]),
      );
}
