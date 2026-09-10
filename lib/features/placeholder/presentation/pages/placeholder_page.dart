import 'package:flutter/material.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';

/// Temporary stand-in for a tab whose feature hasn't been built yet.
/// Replace with the real feature page (Invoices, Analytics, Profile) as
/// each is scaffolded in a later phase.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: RaqimoAppBar(title: title),
      body: Center(
        child: Text(
          '$title — coming soon',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}
