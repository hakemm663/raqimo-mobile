import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../payments/domain/entities/payment.dart';
import '../cubit/invoice_detail_cubit.dart';
import '../cubit/invoice_detail_state.dart';
import 'invoice_pdf_sheet.dart';
import 'invoice_record_payment_sheet.dart';
import 'invoice_remind_sheet.dart';
import 'invoice_share_sheet.dart';

String _whatsAppMessage(
    BuildContext context, InvoiceDetailLoaded state, String url) {
  final String amount = formatMoney(
      state.invoice.outstanding > 0
          ? state.invoice.outstanding
          : state.invoice.total,
      currencyCode: state.invoice.currency);
  final String name = state.invoice.customer?.name ?? '';
  return AppLocalizations.of(context)!
      .whatsAppInvoiceMessage(name, state.invoice.invoiceNumber, amount, url);
}

Future<void> invoiceShare(
    BuildContext context, InvoiceDetailLoaded state) async {
  final InvoiceDetailCubit cubit = context.read<InvoiceDetailCubit>();
  final (String? url, String? error) = await cubit.share();
  if (!context.mounted) return;
  if (url == null) {
    AppSnackbar.error(
        context, error ?? AppLocalizations.of(context)!.couldNotCreateShareLink);
    return;
  }
  await RqSheet.show<void>(
    context: context,
    builder: (_) => InvoiceShareSheet(
      url: url,
      message: _whatsAppMessage(context, state, url),
      phone: state.invoice.customer?.phone,
      onShared: cubit.markShared,
    ),
  );
}

Future<void> invoiceSend(BuildContext context) async {
  final String? error = await context.read<InvoiceDetailCubit>().send();
  if (!context.mounted) return;
  if (error != null) {
    AppSnackbar.error(context, error);
  } else {
    AppSnackbar.success(
        context, AppLocalizations.of(context)!.invoiceSentShareLink);
  }
}

Future<void> invoicePdf(
    BuildContext context, InvoiceDetailLoaded state) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final (List<int>? bytes, String? error) =
      await context.read<InvoiceDetailCubit>().pdf();
  if (!context.mounted) return;
  if (bytes == null) {
    AppSnackbar.error(context, error ?? l.pdfCouldNotBeCreated);
    return;
  }
  final String name = '${state.invoice.invoiceNumber}.pdf';
  File? tmpFile;
  try {
    tmpFile = File('${Directory.systemTemp.path}/$name');
    await tmpFile.writeAsBytes(bytes, flush: true);
  } catch (_) {
    tmpFile = null;
  }
  if (!context.mounted) return;
  await RqSheet.show<void>(
    context: context,
    builder: (_) => InvoicePdfSheet(
      name: name,
      bytes: bytes,
      tmpFile: tmpFile,
      invoiceNumber: state.invoice.invoiceNumber,
    ),
  );
}

Future<void> invoiceVoid(BuildContext context) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog.adaptive(
      title: Text(l.voidInvoiceTitle),
      content: Text(l.voidInvoiceBody),
      actions: <Widget>[
        TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l.keep)),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: TextButton.styleFrom(foregroundColor: AppColors.negative),
          child: Text(l.voidAction),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  final String? error =
      await context.read<InvoiceDetailCubit>().voidInvoice();
  if (!context.mounted) return;
  if (error != null) {
    AppSnackbar.error(context, error);
  } else {
    AppSnackbar.success(context, AppLocalizations.of(context)!.invoiceVoided);
  }
}

Future<void> invoiceRemind(BuildContext context) async {
  final String? channel = await RqSheet.show<String>(
    context: context,
    builder: (_) => const InvoiceRemindSheet(),
  );
  if (channel == null || !context.mounted) return;
  final String? error =
      await context.read<InvoiceDetailCubit>().remind(channel: channel);
  if (!context.mounted) return;
  if (error == null) {
    AppSnackbar.success(
        context, AppLocalizations.of(context)!.reminderSentSuccess);
  } else {
    AppSnackbar.error(context, error);
  }
}

Future<void> invoiceRecordPayment(
    BuildContext context, InvoiceDetailLoaded state) async {
  final InvoiceDetailCubit cubit = context.read<InvoiceDetailCubit>();
  final PaymentFormResult? result = await RqSheet.show<PaymentFormResult>(
    context: context,
    builder: (_) => InvoiceRecordPaymentSheet(invoice: state.invoice),
  );
  if (result == null || !context.mounted) return;
  final String? error = await cubit.recordPayment(
    amount: result.amount,
    currency: state.invoice.currency,
    method: result.method.wire,
    reference: result.reference,
    paidAt: result.paidAt,
  );
  if (!context.mounted) return;
  if (error == null) {
    AppSnackbar.success(
        context, AppLocalizations.of(context)!.paymentRecorded);
  } else {
    AppSnackbar.error(context, error);
  }
}

Future<void> invoiceDeletePayment(BuildContext context, Payment p) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final bool? ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog.adaptive(
      title: Text(l.removePaymentTitle),
      content: Text(l.removePaymentBody),
      actions: <Widget>[
        TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l.cancel)),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: TextButton.styleFrom(foregroundColor: AppColors.negative),
          child: Text(l.remove),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  final String? error =
      await context.read<InvoiceDetailCubit>().deletePayment(p.id);
  if (!context.mounted) return;
  if (error != null) AppSnackbar.error(context, error);
}
