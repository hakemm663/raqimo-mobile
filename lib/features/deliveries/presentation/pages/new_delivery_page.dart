import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../orders/domain/entities/order.dart';
import '../../../team/presentation/widgets/team_map.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../domain/entities/new_delivery.dart';
import '../cubit/new_delivery_cubit.dart';

/// Send an order, or anything with an address, to a customer. Pops `true` once created.
class NewDeliveryPage extends StatelessWidget {
  const NewDeliveryPage({super.key, this.orderId});

  /// Chosen already when the page opens from an order.
  final String? orderId;

  @override
  Widget build(BuildContext context) => BlocProvider<NewDeliveryCubit>(
        create: (_) => getIt<NewDeliveryCubit>()..load(),
        child: _View(orderId: orderId),
      );

  @visibleForTesting
  static Widget buildForTest(NewDeliveryCubit cubit) =>
      BlocProvider<NewDeliveryCubit>.value(value: cubit, child: const _View());
}

class _View extends StatelessWidget {
  const _View({this.orderId});
  final String? orderId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.deliveriesNew),
      body: BlocConsumer<NewDeliveryCubit, NewDeliveryState>(
        listener: (BuildContext ctx, NewDeliveryState s) {
          if (s is NewDeliverySaved) {
            AppSnackbar.success(ctx, l.deliveriesCreated);
            Navigator.of(ctx).pop(true);
          } else if (s case NewDeliveryReady(:final error?)) {
            AppSnackbar.error(ctx, failureText(l, error));
          }
        },
        // Saved closes the page: keep the form on screen while it slides away.
        buildWhen: (_, NewDeliveryState s) => s is! NewDeliverySaved,
        builder: (BuildContext ctx, NewDeliveryState s) => s is NewDeliveryReady
            ? _Form(state: s, orderId: orderId)
            : const RqSkeletonPage(),
      ),
    );
  }
}

class _Form extends StatefulWidget {
  const _Form({required this.state, this.orderId});
  final NewDeliveryReady state;
  final String? orderId;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _city = TextEditingController();
  late String? _orderId =
      widget.state.orders.any((CommerceOrder o) => o.id == widget.orderId) ? widget.orderId : null;
  String? _courierId;
  LatLng? _pin;

  @override
  void dispose() {
    for (final TextEditingController c in <TextEditingController>[_name, _phone, _address, _city]) {
      c.dispose();
    }
    super.dispose();
  }

  NewDelivery get _delivery => NewDelivery(
        orderId: _orderId,
        courierUserId: _courierId,
        recipientName: _name.text,
        recipientPhone: _phone.text,
        address: _address.text,
        city: _city.text,
        destination: _pin == null ? null : GeoPoint(_pin!.latitude, _pin!.longitude),
      );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final NewDeliveryReady s = widget.state;
    final TextStyle soft = AppTextStyles.caption.copyWith(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkTextSecondary
            : AppColors.lightTextSecondary);
    const SizedBox gap = SizedBox(height: AppSpacing.md);
    return ListView(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, pageBottomPadding(context)),
      children: <Widget>[
        if (s.orders.isNotEmpty) ...<Widget>[
          RqSelect<String?>(
            label: l.deliveriesOrder,
            value: _orderId,
            onChanged: (String? v) => setState(() => _orderId = v),
            options: <RqSelectOption<String?>>[
              RqSelectOption<String?>(value: null, label: l.deliveriesNoOrder),
              for (final CommerceOrder o in s.orders)
                RqSelectOption<String?>(
                  value: o.id,
                  label: <String>[
                    o.orderNumber,
                    if (o.customerName case final String n when n.isNotEmpty) isolateText(n),
                    formatMoney(o.total, currencyCode: o.currency),
                  ].join(' · '),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(l.deliveriesOrderHint, style: soft),
          gap,
        ],
        if (s.couriers.isNotEmpty) ...<Widget>[
          RqSelect<String?>(
            label: l.deliveriesCourier,
            value: _courierId,
            onChanged: (String? v) => setState(() => _courierId = v),
            options: <RqSelectOption<String?>>[
              RqSelectOption<String?>(value: null, label: l.deliveriesAssignLater),
              for (final TeamMember m in s.couriers) RqSelectOption<String?>(value: m.userId, label: m.label),
            ],
          ),
          gap,
        ],
        RqField(controller: _name, label: l.deliveriesRecipient, textInputAction: TextInputAction.next),
        gap,
        RqField(
          controller: _phone,
          label: l.deliveriesPhone,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
        ),
        gap,
        RqField(controller: _address, label: l.deliveriesAddress, textInputAction: TextInputAction.next),
        gap,
        RqField(controller: _city, label: l.deliveriesCity),
        const SizedBox(height: AppSpacing.xl),
        Text(l.deliveriesPin, style: AppTextStyles.bodyStrong),
        const SizedBox(height: AppSpacing.sm),
        RqMapCard(
          height: 220,
          footer: Text(_pin == null ? l.deliveriesPinHint : l.deliveriesPinned, style: soft),
          child: TeamMap(
            people: const [],
            geofence: s.shop,
            myLocation: _pin,
            interactive: true,
            onTap: (LatLng at) => setState(() => _pin = at),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        ListenableBuilder(
          listenable: _address,
          builder: (_, __) => RqButton.primary(
            label: l.deliveriesCreate,
            icon: Icons.local_shipping_outlined,
            loading: s.saving,
            onPressed: s.saving || !_delivery.isComplete
                ? null
                : () => context.read<NewDeliveryCubit>().save(_delivery),
          ),
        ),
      ],
    );
  }
}
