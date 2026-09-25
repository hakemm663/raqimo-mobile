import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/settings/cubit/locale_cubit.dart';
import '../../../../core/settings/cubit/theme_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/raqimo_header.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final email = user?.email ?? '';
    final Map<String, dynamic> meta =
        user?.userMetadata ?? const <String, dynamic>{};
    final String name =
        (meta['display_name'] as String?) ?? (meta['full_name'] as String?) ?? '';
    final String initialsSource = name.isNotEmpty ? name : email;
    final initials =
        initialsSource.isNotEmpty ? initialsSource[0].toUpperCase() : '?';

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            const RaqimoHeader(title: 'Profile'),
            Expanded(
              child: ListView(
        children: [
          // User card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: <Color>[
                AppColors.brandBlue.withValues(alpha: 0.14),
                AppColors.brand.withValues(alpha: 0.10),
              ]),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.brand.withValues(alpha: 0.25)),
            ),
            child: Row(children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient:
                      const LinearGradient(colors: AppColors.heroGradient),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(initials,
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(name.isNotEmpty ? name : email,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(name.isNotEmpty ? email : 'Business owner',
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ]),
              ),
            ]),
          ),

          // Appearance
          _Section('Appearance', children: [
            _ThemeTile(),
            _LocaleTile(),
          ]),

          // App info
          _Section('App info', children: [
            const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Version'),
              trailing: Text('0.1.0', style: TextStyle(color: AppColors.brand)),
            ),
            ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: const Text('Privacy Policy'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
          ]),

          // Sign out
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.negative,
                side: const BorderSide(color: AppColors.negative),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () => _confirmSignOut(context),
              icon: const Icon(Icons.logout),
              label: const Text('Sign out'),
            ),
          ),
          const SizedBox(height: 32),
        ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog.adaptive(
        title: const Text('Sign out?'),
        content: const Text('You will need to sign in again to access your account.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.negative),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      // This page was pushed imperatively (Navigator.push), so it sits on top
      // of the shell and would linger over the login screen after the router
      // redirects. Pop it first (capturing the cubit before the context goes
      // away), then sign out — AuthCubit -> Unauthenticated -> router sends us
      // to /sign-in and clears the session.
      final AuthCubit authCubit = context.read<AuthCubit>();
      Navigator.of(context).pop();
      await authCubit.signOut();
    }
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, {required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Text(title.toUpperCase(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: Theme.of(context).colorScheme.primary,
                )),
      ),
      Card(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(children: children),
      ),
    ]);
  }
}

class _ThemeTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, mode) => ListTile(
        leading: Icon(mode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode),
        title: const Text('Theme'),
        trailing: DropdownButton<ThemeMode>(
          value: mode,
          underline: const SizedBox.shrink(),
          items: const [
            DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
            DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
            DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
          ],
          onChanged: (m) {
            if (m != null) context.read<ThemeCubit>().setMode(m);
          },
        ),
      ),
    );
  }
}

class _LocaleTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) => ListTile(
        leading: const Icon(Icons.language),
        title: const Text('Language'),
        trailing: DropdownButton<String>(
          value: locale.languageCode,
          underline: const SizedBox.shrink(),
          items: const [
            DropdownMenuItem(value: 'en', child: Text('English')),
            DropdownMenuItem(value: 'ar', child: Text('العربية')),
          ],
          onChanged: (code) {
            if (code != null) context.read<LocaleCubit>().setLocale(Locale(code));
          },
        ),
      ),
    );
  }
}
