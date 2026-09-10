import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/presentation/form_submission_state.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../domain/entities/expense.dart';
import '../cubit/create_expense_cubit.dart';
import '../cubit/create_expense_state.dart';

class CreateExpensePage extends StatelessWidget {
  const CreateExpensePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CreateExpenseCubit>(),
      child: const _CreateExpenseView(),
    );
  }
}

class _CreateExpenseView extends StatefulWidget {
  const _CreateExpenseView();
  @override
  State<_CreateExpenseView> createState() => _CreateExpenseViewState();
}

class _CreateExpenseViewState extends State<_CreateExpenseView> {
  final _descCtrl = TextEditingController();
  final _amtCtrl = TextEditingController();

  @override
  void dispose() {
    _descCtrl.dispose();
    _amtCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context) async {
    final cubit = context.read<CreateExpenseCubit>();
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (d != null) cubit.setSpentAt(d);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const RaqimoAppBar(title: 'Record expense'),
      body: BlocConsumer<CreateExpenseCubit, CreateExpenseState>(
        listener: (context, state) {
          if (state.submission is FormFailure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(
                content: Text((state.submission as FormFailure).message),
                backgroundColor: Theme.of(context).colorScheme.error,
              ));
          } else if (state.submission is FormSuccess) {
            Navigator.of(context).pop(true);
          }
        },
        builder: (context, state) {
          final cubit = context.read<CreateExpenseCubit>();
          final submitting = state.submission is FormSubmitting;
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _Card(
                  child: TextField(
                    controller: _descCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Description *', border: InputBorder.none),
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: cubit.setDescription,
                  ),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    flex: 2,
                    child: _Card(
                      child: TextField(
                        controller: _amtCtrl,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                            labelText: 'Amount *', border: InputBorder.none),
                        onChanged: (v) =>
                            cubit.setAmount(double.tryParse(v) ?? 0),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Card(
                      child: DropdownButtonFormField<String>(
                        initialValue: state.currency,
                        decoration: const InputDecoration(
                            labelText: 'Currency', border: InputBorder.none),
                        items: const ['EGP', 'SAR', 'USD']
                            .map((c) =>
                                DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (c) {
                          if (c != null) cubit.setCurrency(c);
                        },
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                _Card(
                  child: DropdownButtonFormField<String>(
                    initialValue: state.category,
                    decoration: const InputDecoration(
                        labelText: 'Category', border: InputBorder.none),
                    hint: const Text('Select category'),
                    items: kExpenseCategories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: cubit.setCategory,
                  ),
                ),
                const SizedBox(height: 12),
                _Card(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_outlined),
                    title: Text(state.spentAt == null
                        ? 'Today'
                        : '${state.spentAt!.year}-${state.spentAt!.month.toString().padLeft(2, '0')}-${state.spentAt!.day.toString().padLeft(2, '0')}'),
                    subtitle: const Text('Expense date'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _pickDate(context),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: (!state.canSubmit || submitting)
                        ? null
                        : cubit.submit,
                    child: submitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Text('Save expense'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: child,
        ),
      );
}
