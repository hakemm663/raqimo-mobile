import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/xlsx.dart';
import '../../../../core/widgets/file_sheet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/answer_chart.dart';
import 'answer_chart_card.dart';
import 'chart_pdf.dart';

/// The numbers of one chart as a table for Excel, or the picture as a PDF.
Future<void> showChartFile(BuildContext context, AnswerChart chart) => RqSheet.show<void>(
      context: context,
      title: AppLocalizations.of(context)!.accShare,
      contentPadding: RqSheet.listPadding,
      builder: (_) => _ChartFile(chart),
    );

/// Names as text, values as numbers: they add up in Excel.
XlsxSheet chartSheet(AppLocalizations l, AnswerChart c) => XlsxSheet(
      name: c.title,
      rtl: l.localeName == 'ar',
      columns: <XlsxColumn>[
        (header: l.aiChartName, type: CellType.text, width: 42),
        (
          header: c.isMoney ? l.aiChartAmount : l.aiChartCount,
          type: c.isMoney ? CellType.money : CellType.number,
          width: 18
        ),
      ],
      rows: <List<Object?>>[
        for (final ({String label, double value}) p in c.points) <Object?>[p.label, p.value],
      ],
    );

class _ChartFile extends StatefulWidget {
  const _ChartFile(this.chart);
  final AnswerChart chart;

  @override
  State<_ChartFile> createState() => _ChartFileState();
}

class _ChartFileState extends State<_ChartFile> {
  ({String name, Uint8List bytes, String type})? _file;
  bool _busy = false;
  bool _failed = false;

  Future<void> _make({required bool pdf}) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _failed = false;
    });
    final AnswerChart c = widget.chart;
    // The id goes into the name of a file.
    final String name = 'raqimo-${c.id.replaceAll(RegExp('[^A-Za-z0-9_-]'), '')}';
    try {
      final Uint8List bytes = pdf
          ? await chartPdf(
              l,
              c,
              business: switch (getIt<BusinessContextCubit>().state) {
                BusinessContextLoaded(:final String businessName) => businessName,
                _ => 'Raqimo',
              },
              day: formatDate(DateTime.now()),
              format: AnswerChartCard.format(c),
            )
          : makeXlsx(<XlsxSheet>[chartSheet(l, c)]);
      if (!mounted) return;
      setState(() => _file = (
            name: pdf ? '$name.pdf' : '$name.xlsx',
            bytes: bytes,
            type: pdf ? 'application/pdf' : 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          ));
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    if (_file case (:final String name, :final Uint8List bytes, :final String type)) {
      return FileActions(
        name: name,
        bytes: bytes,
        mimeType: type,
        subject: widget.chart.title,
        about: formatFileSize(bytes.length),
      );
    }
    return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      RqListRow(
        leading: const RqIconTile(icon: Icons.table_view_outlined, color: AppColors.positive),
        title: l.aiChartExcel,
        onTap: _busy ? null : () => _make(pdf: false),
      ),
      const RqRowDivider(startInset: 68),
      RqListRow(
        leading: const RqIconTile(icon: Icons.picture_as_pdf_outlined, color: AppColors.brandTeal),
        title: l.accPdf,
        trailing: _busy
            ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator.adaptive(strokeWidth: 2))
            : null,
        onTap: _busy ? null : () => _make(pdf: true),
      ),
      if (_failed)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: RqInlineError(l.aiChartFailed),
        ),
    ]);
  }
}
