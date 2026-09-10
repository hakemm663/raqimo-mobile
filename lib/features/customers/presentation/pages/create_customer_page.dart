import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../domain/entities/customer.dart';
import '../cubit/create_customer_cubit.dart';

/// Add-customer form. If [onCreated] is provided, the caller is treated
/// as a picker flow — this page pops itself with the new customer
/// instead of just popping empty-handed.
class CreateCustomerPage extends StatelessWidget {
  const CreateCustomerPage({this.onCreated, super.key});

  final ValueChanged<Customer>? onCreated;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CreateCustomerCubit>(
      create: (_) => getIt<CreateCustomerCubit>(),
      child: _CreateCustomerView(onCreated: onCreated),
    );
  }
}

class _CreateCustomerView extends StatefulWidget {
  const _CreateCustomerView({this.onCreated});

  final ValueChanged<Customer>? onCreated;

  @override
  State<_CreateCustomerView> createState() => _CreateCustomerViewState();
}

class _CreateCustomerViewState extends State<_CreateCustomerView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _email = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _importFromContacts() async {
    try {
      final Contact? picked = await FlutterContacts.native.showPicker(
        properties: {
          ContactProperty.name,
          ContactProperty.phone,
          ContactProperty.email,
        },
      );

      if (picked == null || !mounted) return;

      setState(() {
        _name.text = picked.displayName!;

        if (picked.phones.isNotEmpty) {
          _phone.text = picked.phones.first.number;
        }

        if (picked.emails.isNotEmpty) {
          _email.text = picked.emails.first.address;
        }
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Could not open contacts: $e'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const RaqimoAppBar(title: 'New customer'),
      body: SafeArea(
        child: BlocListener<CreateCustomerCubit, FormSubmissionState>(
          listener: (BuildContext context, FormSubmissionState state) {
            if (state is FormFailure) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.message)));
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
                      return ElevatedButton(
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
                        child: loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Save customer'),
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
