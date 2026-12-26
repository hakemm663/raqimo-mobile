import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/customer.dart';
import '../../domain/usecases/save_customer.dart';

/// Adds a customer, or changes [initialCustomer]. Pops the saved customer.
class CreateCustomerPage extends StatefulWidget {
  const CreateCustomerPage({this.initialCustomer, super.key});
  final Customer? initialCustomer;

  @override
  State<CreateCustomerPage> createState() => _CreateCustomerPageState();
}

class _CreateCustomerPageState extends State<CreateCustomerPage> {
  late final Customer? _old = widget.initialCustomer;
  late final TextEditingController _name = TextEditingController(text: _old?.name);
  late final TextEditingController _phone = TextEditingController(text: _old?.phone);
  late final TextEditingController _email = TextEditingController(text: _old?.email);
  late final TextEditingController _company = TextEditingController(text: _old?.company);
  late final TextEditingController _address = TextEditingController(text: _old?.address);
  late final TextEditingController _tax = TextEditingController(text: _old?.taxNumber);
  bool _saving = false;

  @override
  void dispose() {
    for (final TextEditingController c in <TextEditingController>[_name, _phone, _email, _company, _address, _tax]) {
      c.dispose();
    }
    super.dispose();
  }

  CustomerDraft get _draft => CustomerDraft(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        email: _email.text.trim(),
        company: _company.text.trim(),
        address: _address.text.trim(),
        taxNumber: _tax.text.trim(),
      );

  void _changed(String _) => setState(() {});

  Future<void> _fromContacts() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    try {
      final PermissionStatus status = await FlutterContacts.permissions.request(PermissionType.read);
      if (!mounted) return;
      if (status != PermissionStatus.granted && status != PermissionStatus.limited) {
        return AppSnackbar.error(context, l.custNoContactsAccess);
      }
      final Contact? c = await FlutterContacts.native.showPicker(
        properties: <ContactProperty>{ContactProperty.name, ContactProperty.phone, ContactProperty.email},
      );
      if (c == null || !mounted) return;
      setState(() {
        _name.text = c.displayName ?? _name.text;
        if (c.phones.isNotEmpty) _phone.text = c.phones.first.number;
        if (c.emails.isNotEmpty) _email.text = c.emails.first.address;
      });
    } catch (_) {
      if (mounted) AppSnackbar.error(context, l.custContactsFailed);
    }
  }

  Future<void> _save() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    setState(() => _saving = true);
    final Either<Failure, Customer> r = await getIt<SaveCustomer>()(_draft, id: _old?.id);
    if (!mounted) return;
    setState(() => _saving = false);
    r.fold((Failure f) => AppSnackbar.error(context, failureText(l, f)), (Customer c) {
      AppSnackbar.success(context, l.custSaved);
      Navigator.of(context).pop(c);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final CustomerDraft d = _draft;
    const SizedBox gap = SizedBox(height: AppSpacing.xl);
    return Scaffold(
      appBar: RqAppBar(title: _old == null ? l.createNewCustomer : l.custEdit),
      bottomNavigationBar: RqActionBar(
        primary: RqButton.primary(label: l.save, loading: _saving, onPressed: d.isReady && !_saving ? _save : null),
      ),
      body: ListView(
        padding: AppSpacing.page.copyWith(bottom: AppSpacing.xxl),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: <Widget>[
          if (_old == null) ...<Widget>[
            RqCard(
              padding: EdgeInsets.zero,
              child: RqListRow(
                leading: const RqIconTile(icon: Icons.contacts_outlined, color: AppColors.brandTeal),
                title: l.custImport,
                onTap: _fromContacts,
              ),
            ),
            gap,
          ],
          RqGroup.form(title: l.custContact, children: <Widget>[
            RqField(
              controller: _name,
              label: l.custName,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.name],
              onChanged: _changed,
            ),
            RqField(
              controller: _phone,
              label: l.crmLeadPhone,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              textInputAction: TextInputAction.next,
              onChanged: _changed,
            ),
            RqField(
              controller: _email,
              label: l.empEmail,
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              textInputAction: TextInputAction.next,
              errorText: d.emailLooksWrong && _email.text.contains('@') ? l.authInvalidEmail : null,
              onChanged: _changed,
            ),
          ]),
          gap,
          RqGroup.form(title: l.custBilling, children: <Widget>[
            RqField(controller: _company, label: l.custCompany, textInputAction: TextInputAction.next),
            RqField(controller: _address, label: l.custAddress, maxLines: 2),
            RqField(controller: _tax, label: l.custTax, textDirection: TextDirection.ltr),
          ]),
        ],
      ),
    );
  }
}
