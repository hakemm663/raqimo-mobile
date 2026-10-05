import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';

/// Static privacy policy page. Content is rendered entirely from
/// hard-coded strings here — no network call required.
class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: const RaqimoAppBar(title: 'Privacy Policy'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: <Widget>[
          _Header(isDark: isDark),
          const SizedBox(height: 24),
          const _Section(
            title: '1. Information We Collect',
            body: 'Raqimo collects information you provide directly:\n\n'
                '• Account data — your name, email address, and password when '
                'you create an account.\n'
                '• Business data — your business name, logo, tax number, and '
                'payment details you enter.\n'
                '• Transaction data — invoices, expenses, customers, products, '
                'and payments you create inside the app.\n'
                '• Device data — your device type, operating system version, '
                'and a push-notification token (FCM) so we can deliver alerts.',
          ),
          const _Section(
            title: '2. How We Use Your Information',
            body: 'We use your information solely to provide and improve Raqimo:\n\n'
                '• Delivering the features you request (invoicing, expenses, '
                'reports, AI insights).\n'
                '• Sending push notifications about invoice views, payments, '
                'and overdue alerts — only when you have enabled them.\n'
                '• Diagnosing errors and improving app reliability.\n'
                '• Processing your subscription through our payment partner.',
          ),
          const _Section(
            title: '3. Data Storage and Security',
            body: 'Your data is stored on Supabase (supabase.com), a '
                'SOC 2 Type II certified infrastructure provider hosted in '
                'the EU. All data is encrypted in transit (TLS 1.3) and at '
                'rest (AES-256). We never sell, rent, or trade your personal '
                'information.',
          ),
          const _Section(
            title: '4. Third-Party Services',
            body: 'Raqimo integrates with the following third parties:\n\n'
                '• Supabase — database and authentication.\n'
                '• Firebase Cloud Messaging — push notifications.\n'
                '• Paymob — subscription billing (card data never touches '
                'our servers).\n'
                '• Google Sign-In / Apple Sign-In — optional OAuth login.\n\n'
                'Each third party has its own privacy policy which governs '
                'the data they process.',
          ),
          const _Section(
            title: '5. Data Retention',
            body: 'We retain your data for as long as your account is active. '
                'If you delete your account, all personal data and business '
                'records are permanently erased within 30 days. Anonymised '
                'aggregate statistics may be retained for product analytics.',
          ),
          const _Section(
            title: '6. Your Rights',
            body: 'You may at any time:\n\n'
                '• Access — request a copy of your data.\n'
                '• Correct — update inaccurate information in the app.\n'
                '• Delete — remove your account and all associated data from '
                'the Account & security screen.\n'
                '• Portability — request an export of your data.\n\n'
                'To exercise these rights, email raqimosupport@gmail.com.',
          ),
          const _Section(
            title: '7. Children\'s Privacy',
            body: 'Raqimo is designed for business use by adults. We do not '
                'knowingly collect personal information from anyone under the '
                'age of 18.',
          ),
          const _Section(
            title: '8. Changes to This Policy',
            body: 'We may update this privacy policy from time to time. When '
                'we do, we will update the "Last updated" date below and, '
                'for material changes, notify you via email or an in-app '
                'notice.',
          ),
          const _Section(
            title: '9. Contact Us',
            body: 'Questions, requests, or complaints about this privacy '
                'policy:\n\n'
                'Email: raqimosupport@gmail.com\n'
                'Website: raqimo.com',
          ),
          const SizedBox(height: 8),
          Text(
            'Last updated: 1 October 2025',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            AppColors.brandBlue.withValues(alpha: 0.12),
            AppColors.brandTeal.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.brand.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.brand.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.shield_outlined,
                color: AppColors.brand, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Privacy Policy',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'How Raqimo collects, uses, and protects your data.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.brand,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.55,
                ),
          ),
        ],
      ),
    );
  }
}
