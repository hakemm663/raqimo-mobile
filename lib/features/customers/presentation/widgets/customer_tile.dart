import 'package:flutter/material.dart';
import '../../domain/entities/customer.dart';

class CustomerTile extends StatelessWidget {
  const CustomerTile({required this.customer, this.onTap, super.key});

  final Customer customer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(child: Text(customer.name.isEmpty ? '?' : customer.name[0].toUpperCase())),
      title: Text(customer.name),
      subtitle: customer.phone != null || customer.email != null
          ? Text(<String>[
              if (customer.phone != null) customer.phone!,
              if (customer.email != null) customer.email!,
            ].join(' · '))
          : null,
    );
  }
}
