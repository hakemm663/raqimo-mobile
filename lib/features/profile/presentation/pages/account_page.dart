import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../business_profile/domain/entities/business_profile.dart';
import '../cubit/account_cubit.dart';
import '../cubit/account_state.dart';

/// Account screen: owner identity + contact (persisted on the business record),
/// the read-only session email and Google link confirmation, and the
/// delete-account danger zone.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final String businessId = getIt<BusinessContextCubit>().businessId ?? '';
    return BlocProvider<AccountCubit>(
      create: (_) => getIt<AccountCubit>()..load(businessId),
      child: _AccountView(businessId: businessId),
    );
  }
}

class _AccountView extends StatefulWidget {
  const _AccountView({required this.businessId});
  final String businessId;

  @override
  State<_AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<_AccountView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _ownerName = TextEditingController();
  final TextEditingController _ownerNameAr = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  bool _seeded = false;

  @override
  void dispose() {
    _ownerName.dispose();
    _ownerNameAr.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _seed(BusinessProfile p) {
    _ownerName.text = p.ownerName;
    _ownerNameAr.text = p.ownerNameAr;
    _phone.text = p.phone;
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    context.read<AccountCubit>().save(
          widget.businessId,
          ownerName: _ownerName.text.trim(),
          ownerNameAr: _ownerNameAr.text.trim(),
          phone: _phone.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const RaqimoAppBar(title: 'Account'),
      body: SafeArea(
        child: BlocConsumer<AccountCubit, AccountState>(
          listener: (BuildContext context, AccountState state) {
            if (state is AccountReady && !_seeded) {
              _seed(state.profile);
              _seeded = true;
            }
            if (state is AccountReady && state.justSaved) {
              AppSnackbar.success(context, 'Account updated');
            }
            if (state is AccountReady && state.saveError != null) {
              AppSnackbar.error(context, state.saveError!);
            }
            if (state is AccountReady && state.deleteError != null) {
              AppSnackbar.error(context, state.deleteError!);
            }
          },
          builder: (BuildContext context, AccountState state) {
            return switch (state) {
              AccountLoading() =>
                const Center(child: CircularProgressIndicator()),
              AccountLoadFailure(:final String message) => _LoadError(
                  message: message,
                  onRetry: () =>
                      context.read<AccountCubit>().load(widget.businessId),
                ),
              AccountReady() => _content(context, state),
            };
          },
        ),
      ),
    );
  }

  Widget _content(BuildContext context, AccountReady state) {
    // Session identity comes from the AuthCubit (state observation), not the
    // auth SDK — the presentation layer never reaches into the data layer.
    final AuthState authState = context.watch<AuthCubit>().state;
    final AppUser? user = authState is Authenticated ? authState.user : null;
    final String email = user?.email ?? '';
    final bool googleLinked = user?.googleLinked ?? false;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: <Widget>[
          SectionCard(
            title: 'Owner',
            icon: Icons.person_outline,
            children: <Widget>[
              _field(_ownerName, 'Owner name'),
              _field(_ownerNameAr, 'Owner name (Arabic)',
                  textDirection: TextDirection.rtl),
            ],
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Contact',
            icon: Icons.contact_mail_outlined,
            children: <Widget>[
              _readOnly('Email', email.isEmpty ? '—' : email),
              _field(_phone, 'Phone', keyboardType: TextInputType.phone),
            ],
          ),
          const SizedBox(height: 24),
          GradientButton(
            onPressed: state.saving ? null : _save,
            label: 'Save changes',
            loading: state.saving,
          ),
          const SizedBox(height: 24),
          SectionCard(
            title: 'Sign-in methods',
            icon: Icons.shield_outlined,
            children: <Widget>[_GoogleTile(linked: googleLinked, email: email)],
          ),
          const SizedBox(height: 24),
          _DangerZone(
            deleting: state.deleting,
            onDelete: () => _confirmDelete(context),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final AccountCubit cubit = context.read<AccountCubit>();
    final bool confirmed = await showDialog<bool>(
          context: context,
          builder: (_) => const _DeleteConfirmDialog(),
        ) ??
        false;
    if (confirmed) {
      await cubit.deleteAccount();
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    TextDirection? textDirection,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        textDirection: textDirection,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _readOnly(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(value),
      ),
    );
  }
}

class _GoogleTile extends StatelessWidget {
  const _GoogleTile({required this.linked, required this.email});
  final bool linked;
  final String email;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: SvgPicture.asset(
          'assets/icons/google-icon.svg',
          width: 22,
          height: 22,
        ),
      ),
      title: const Text('Google'),
      subtitle: Text(
        linked
            ? (email.isEmpty ? 'Connected' : 'Connected — $email')
            : 'Not connected',
      ),
      trailing: linked
          ? const Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.check_circle, color: AppColors.positive, size: 18),
                SizedBox(width: 6),
                Text('Linked',
                    style: TextStyle(
                        color: AppColors.positive,
                        fontWeight: FontWeight.w600)),
              ],
            )
          : null,
    );
  }
}

class _DangerZone extends StatelessWidget {
  const _DangerZone({required this.deleting, required this.onDelete});
  final bool deleting;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'DANGER ZONE',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.negative,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
          ),
        ),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: AppColors.negative.withValues(alpha: 0.4)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Delete your account',
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(
                  'This permanently deletes your account and every business you '
                  'own — invoices, customers, expenses and payments. This cannot '
                  'be undone.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.negative,
                      side: const BorderSide(color: AppColors.negative),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: deleting ? null : onDelete,
                    icon: deleting
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.delete_outline),
                    label: Text(deleting ? 'Deleting…' : 'Delete account'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Type-to-confirm dialog: the destructive action is enabled only once the
/// user types "delete", mirroring the web app's danger-zone guard.
class _DeleteConfirmDialog extends StatefulWidget {
  const _DeleteConfirmDialog();

  @override
  State<_DeleteConfirmDialog> createState() => _DeleteConfirmDialogState();
}

class _DeleteConfirmDialogState extends State<_DeleteConfirmDialog> {
  final TextEditingController _controller = TextEditingController();
  static const String _phrase = 'delete';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool canDelete =
        _controller.text.trim().toLowerCase() == _phrase;
    return AlertDialog(
      title: const Text('Delete account?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'This is permanent and cannot be undone. Type "delete" to confirm.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: _phrase,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.negative),
          onPressed: canDelete ? () => Navigator.of(context).pop(true) : null,
          child: const Text('Delete'),
        ),
      ],
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.error_outline,
                size: 40, color: AppColors.negative),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
