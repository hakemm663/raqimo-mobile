import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/file_sheet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../domain/entities/invoice_customer.dart';
import '../cubit/invoice_detail_cubit.dart';
import '../cubit/invoice_detail_state.dart';
import 'invoice_record_payment_sheet.dart';
import 'invoice_remind_sheet.dart';
import 'invoice_share_sheet.dart';

String _whatsAppMessage(BuildContext context, InvoiceDetailLoaded state, String url) {
  final String amount = formatMoney(state.invoice.outstanding > 0 ? state.invoice.outstanding : state.invoice.total,
      currencyCode: state.invoice.currency);
  final String name = state.invoice.customer?.name ?? '';
  return AppLocalizations.of(context)!.whatsAppInvoiceMessage(name, state.invoice.invoiceNumber, amount, url);
}

Future<void> invoiceShare(BuildContext context, InvoiceDetailLoaded state) async {
  final InvoiceDetailCubit cubit = context.read<InvoiceDetailCubit>();
  final (String? url, String? error) = await cubit.share();
  if (!context.mounted) return;
  if (url == null) {
    AppSnackbar.error(context, error ?? AppLocalizations.of(context)!.couldNotCreateShareLink);
    return;
  }
  await RqSheet.show<void>(
    context: context,
    title: AppLocalizations.of(context)!.invoiceLinkForCustomer,
    contentPadding: RqSheet.listPadding,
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
    AppSnackbar.success(context, AppLocalizations.of(context)!.invoiceSentShareLink);
  }
}

Future<void> invoicePdf(BuildContext context, InvoiceDetailLoaded state) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final (List<int>? bytes, String? error) = await context.read<InvoiceDetailCubit>().pdf();
  if (!context.mounted) return;
  if (bytes == null) {
    AppSnackbar.error(context, error ?? l.pdfCouldNotBeCreated);
    return;
  }
  await RqSheet.show<void>(
    context: context,
    title: l.invPdfTitle,
    contentPadding: RqSheet.listPadding,
    builder: (_) => FileActions(
      name: '${state.invoice.invoiceNumber}.pdf',
      bytes: Uint8List.fromList(bytes),
      mimeType: 'application/pdf',
      subject: state.invoice.invoiceNumber,
      about: formatFileSize(bytes.length),
    ),
  );
}

Future<void> invoiceVoid(BuildContext context) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final bool? confirmed = await RqDialog.confirm(
    context: context,
    title: l.voidInvoiceTitle,
    message: l.voidInvoiceBody,
    cancelLabel: l.keep,
    confirmLabel: l.voidAction,
    destructive: true,
  );
  if (confirmed != true || !context.mounted) return;
  final String? error = await context.read<InvoiceDetailCubit>().voidInvoice();
  if (!context.mounted) return;
  if (error != null) {
    AppSnackbar.error(context, error);
  } else {
    AppSnackbar.success(context, AppLocalizations.of(context)!.invoiceVoided);
  }
}

Future<void> invoiceRemind(BuildContext context, InvoiceDetailLoaded state) async {
  final InvoiceDetailCubit cubit = context.read<InvoiceDetailCubit>();
  final AppLocalizations l = AppLocalizations.of(context)!;
  final InvoiceCustomer? customer = state.invoice.customer;
  final RemindWay? way = await InvoiceRemindSheet.show(context, customer);
  if (way == null || !context.mounted) return;
  if (way == RemindWay.whatsapp) {
    final String? error = await cubit.remind(channel: way.name);
    if (!context.mounted) return;
    return error == null ? AppSnackbar.success(context, l.reminderSentSuccess) : AppSnackbar.error(context, error);
  }
  final (String? url, String? error) = await cubit.share();
  if (!context.mounted) return;
  if (url == null) return AppSnackbar.error(context, error ?? l.couldNotCreateShareLink);
  await _openWriter(
    context,
    way == RemindWay.email
        ? _writer('mailto', customer!.email!, <String, String>{
            'subject': '${l.invoiceTitle} ${state.invoice.invoiceNumber}',
            'body': _whatsAppMessage(context, state, url),
          })
        : _writer('sms', customer!.phone!, <String, String>{'body': _whatsAppMessage(context, state, url)}),
  );
}

/// Spaces go as %20: mail apps show the + of a normal query as a plus.
Uri _writer(String scheme, String to, Map<String, String> fields) => Uri(
      scheme: scheme,
      path: to.replaceAll(' ', ''),
      query: fields.entries.map((MapEntry<String, String> e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&'),
    );

Future<void> _openWriter(BuildContext context, Uri uri) async {
  final String failed = AppLocalizations.of(context)!.crmCantCall;
  bool ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok && context.mounted) AppSnackbar.error(context, failed);
}

Future<void> invoiceRecordPayment(BuildContext context, InvoiceDetailLoaded state) async {
  final InvoiceDetailCubit cubit = context.read<InvoiceDetailCubit>();
  final PaymentFormResult? result = await RqSheet.show<PaymentFormResult>(
    context: context,
    title: AppLocalizations.of(context)!.recordPayment,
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
    AppSnackbar.success(context, AppLocalizations.of(context)!.paymentRecorded);
  } else {
    AppSnackbar.error(context, error);
  }
}

Future<void> invoiceDeletePayment(BuildContext context, Payment p) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final bool? ok = await RqDialog.confirm(
    context: context,
    title: l.removePaymentTitle,
    message: l.removePaymentBody,
    cancelLabel: l.cancel,
    confirmLabel: l.remove,
    destructive: true,
  );
  if (ok != true || !context.mounted) return;
  final String? error = await context.read<InvoiceDetailCubit>().deletePayment(p.id);
  if (!context.mounted) return;
  if (error != null) AppSnackbar.error(context, error);
}
