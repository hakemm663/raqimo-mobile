import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../../../core/widgets/raqimo_button.dart';
import '../../domain/entities/customer.dart';
import '../cubit/create_customer_cubit.dart';

/// Add-customer form. If [onCreated] is provided, the caller is treated
/// as a picker flow — this page pops itself with the new customer
/// instead of just popping empty-handed.
///
/// Pass [initialCustomer] to pre-fill fields (e.g. from the detail page
/// edit button). The form still calls [CreateCustomerCubit.submit], so
/// the backend creates a new record; a full edit use-case is tracked
/// separately.
class CreateCustomerPage extends StatelessWidget {
  const CreateCustomerPage({this.onCreated, this.initialCustomer, super.key});

  final ValueChanged<Customer>? onCreated;
  final Customer? initialCustomer;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CreateCustomerCubit>(
      create: (_) => getIt<CreateCustomerCubit>(),
      child: _CreateCustomerView(
          onCreated: onCreated, initialCustomer: initialCustomer),
    );
  }
}

class _CreateCustomerView extends StatefulWidget {
  const _CreateCustomerView({this.onCreated, this.initialCustomer});

  final ValueChanged<Customer>? onCreated;
  final Customer? initialCustomer;

  @override
  State<_CreateCustomerView> createState() => _CreateCustomerViewState();
}

class _CreateCustomerViewState extends State<_CreateCustomerView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _email;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialCustomer?.name ?? '');
    _phone = TextEditingController(text: widget.initialCustomer?.phone ?? '');
    _email = TextEditingController(text: widget.initialCustomer?.email ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _importFromContacts() async {
    // Request READ_CONTACTS before opening the picker — the manifest
    // already declares the permission; we just need to ask at runtime.
    try {
      final PermissionStatus status =
          await FlutterContacts.permissions.request(PermissionType.read);
      final bool granted = status == PermissionStatus.granted ||
          status == PermissionStatus.limited;
      if (!mounted) return;
      if (!granted) {
        final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
        AppSnackbar.error(
          context,
          isAr
              ? 'لا يمكن الوصول إلى جهات الاتصال. يرجى السماح بالإذن من الإعدادات.'
              : 'Contacts permission denied. Please allow it in Settings.',
        );
        return;
      }
      final Contact? picked = await FlutterContacts.native.showPicker(
        properties: {
          ContactProperty.name,
          ContactProperty.phone,
          ContactProperty.email,
        },
      );

      if (picked == null || !mounted) return;

      setState(() {
        _name.text = picked.displayName ?? '';

        if (picked.phones.isNotEmpty) {
          _phone.text = picked.phones.first.number;
        }

        if (picked.emails.isNotEmpty) {
          _email.text = picked.emails.first.address;
        }
      });
    } catch (e) {
      if (!mounted) return;
      final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
      AppSnackbar.error(
        context,
        isAr ? 'تعذر فتح جهات الاتصال: $e' : 'Could not open contacts: $e',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: RaqimoAppBar(
        title: widget.initialCustomer != null
            ? (Localizations.localeOf(context).languageCode == 'ar'
                ? 'تعديل العميل'
                : 'Edit customer')
            : (Localizations.localeOf(context).languageCode == 'ar'
                ? 'عميل جديد'
                : 'New customer'),
      ),
      body: SafeArea(
        child: BlocListener<CreateCustomerCubit, FormSubmissionState>(
          listener: (BuildContext context, FormSubmissionState state) {
            if (state is FormFailure) {
              AppSnackbar.error(context, state.message);
            } else if (state is FormSuccess) {
              final Customer? created =
                  context.read<CreateCustomerCubit>().created;
              if (created != null) widget.onCreated?.call(created);
              Navigator.of(context).pop(created);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: ListView(
                children: <Widget>[
                  OutlinedButton.icon(
                    onPressed: _importFromContacts,
                    icon: const Icon(Icons.contacts_outlined),
                    label: const Text('Import from contacts'),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _name,
                    decoration: InputDecoration(
                      labelText: 'Customer name',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (String? v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Phone (optional)',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Email (optional)',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  BlocBuilder<CreateCustomerCubit, FormSubmissionState>(
                    builder: (BuildContext context, FormSubmissionState state) {
                      final bool loading = state is FormSubmitting;
                      final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
                      return RaqimoButton.filled(
                        loading: loading,
                        onPressed: loading
                            ? null
                            : () {
                                if (_formKey.currentState!.validate()) {
                                  context.read<CreateCustomerCubit>().submit(
                                        name: _name.text.trim(),
                                        phone: _phone.text.trim().isEmpty
                                            ? null
                                            : _phone.text.trim(),
                                        email: _email.text.trim().isEmpty
                                            ? null
                                            : _email.text.trim(),
                                      );
                                }
                              },
                        label: isAr ? 'حفظ العميل' : 'Save customer',
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
