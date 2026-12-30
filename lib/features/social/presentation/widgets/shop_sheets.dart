import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit;

import '../../../../core/business/business_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/send_once.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../core/widgets/sheet_load.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../orders/presentation/widgets/order_labels.dart';
import '../../../products/domain/catalog.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/domain/usecases/product_usecases.dart';
import '../../../products/presentation/widgets/product_glyph.dart';
import '../../domain/entities/inbox.dart';
import '../../domain/usecases/inbox_usecases.dart';
import 'chat_labels.dart';

/// Chooses products and sends them. True once the server has sent them.
Future<bool> showSendProducts(BuildContext context, Chat chat, {required String text}) async =>
    await RqSheet.show<bool>(
      context: context,
      title: AppLocalizations.of(context)!.shopSendProducts,
      contentPadding: RqSheet.listPadding,
      builder: (_) => SheetLoad<Catalog>(
        load: getIt<GetCatalog>().call,
        builder: (Catalog c) => c.products.isEmpty
            ? SheetNote(AppLocalizations.of(context)!.shopNoProducts)
            : _Products(chat, c, text, getIt<BusinessContextCubit>().currencyCode),
      ),
    ) ??
    false;

/// Chooses one of this customer's orders and sends it.
Future<bool> showSendOrder(BuildContext context, Chat chat) async =>
    await RqSheet.show<bool>(
      context: context,
      title: AppLocalizations.of(context)!.shopSendOrder,
      contentPadding: RqSheet.listPadding,
      builder: (_) => SheetLoad<List<ChatOrder>>(
        load: () => getIt<GetChatOrders>()(chat.id),
        builder: (List<ChatOrder> all) =>
            all.isEmpty ? SheetNote(AppLocalizations.of(context)!.shopNoOrders) : _Orders(chat, all),
      ),
    ) ??
    false;

/// Sends one thing, says what went wrong, and closes the sheet when it went.
mixin _Sending<W extends StatefulWidget> on State<W> {
  final SendOnce _once = SendOnce();
  bool busy = false;
  String? error;

  Chat get chat;

  Future<void> send(Object what, Future<Either<Failure, Unit>> Function(String key) call) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    final Either<Failure, Unit> r = await call(_once.keyFor(what));
    final Failure? failure = r.getLeft().toNullable();
    _once.settle(failure);
    if (!mounted) return;
    if (failure == null) return Navigator.of(context).pop(true);
    final AppLocalizations l = AppLocalizations.of(context)!;
    setState(() {
      busy = false;
      error = failure is NetworkFailure ? l.shopNotSentYet : sendFailureText(l, failure, chat.platform);
    });
  }
}

class _Products extends StatefulWidget {
  const _Products(this.chat, this.catalog, this.text, this.currency);
  final Chat chat;
  final Catalog catalog;
  final String text;
  final String currency;

  @override
  State<_Products> createState() => _ProductsState();
}

class _ProductsState extends State<_Products> with _Sending<_Products> {
  final TextEditingController _search = TextEditingController();
  late final TextEditingController _line = TextEditingController(text: widget.text);

  /// In the order the customer sees them.
  final List<String> _chosen = <String>[];

  @override
  Chat get chat => widget.chat;

  @override
  void dispose() {
    _search.dispose();
    _line.dispose();
    super.dispose();
  }

  void _toggle(String id) => setState(() => _chosen.contains(id) ? _chosen.remove(id) : _chosen.add(id));

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Size screen = MediaQuery.sizeOf(context);
    final double height = math.max(
        260, math.min(screen.height * 0.66, screen.height * 0.85 - MediaQuery.viewInsetsOf(context).bottom - 80));
    final String q = _search.text.trim().toLowerCase();
    final List<Product> found = <Product>[
      for (final Product p in widget.catalog.products)
        if (<String?>[p.name, p.nameAr, p.sku, p.variantLabel]
            .any((String? v) => v?.toLowerCase().contains(q) ?? false))
          p,
    ];
    final int max = chat.maxProducts;
    return SizedBox(
      height: height,
      child: Column(children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: RqSearchField(
            controller: _search,
            hint: l.searchProducts,
            onChanged: (_) => setState(() {}),
            onClear: () => setState(_search.clear),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            itemCount: found.isEmpty ? 2 : found.length + 1,
            itemBuilder: (_, int i) {
              if (i == 0) return _intro(l);
              if (found.isEmpty) return SheetNote(l.noResultsForQuery(_search.text.trim()));
              final Product p = found[i - 1];
              final int at = _chosen.indexOf(p.id);
              final bool full = at < 0 && _chosen.length >= max;
              return Opacity(
                opacity: full ? 0.5 : 1,
                child: Semantics(
                  selected: at >= 0,
                  child: RqListRow(
                    leading: ProductGlyphTile(name: p.name, imageUrl: p.imageUrl, size: 40),
                    title: isolateText(p.fullName),
                    subtitle: p.unitPrice > 0 ? formatMoney(p.unitPrice, currencyCode: widget.currency) : l.shopNoPrice,
                    trailing: _Mark(at < 0 ? null : at + 1),
                    showChevron: false,
                    onTap: full || busy ? null : () => _toggle(p.id),
                  ),
                ),
              );
            },
          ),
        ),
        _SendBar(
          error: error,
          busy: busy,
          label: _chosen.isEmpty ? l.chatSend : l.shopSendCount(formatNumber(_chosen.length), formatNumber(max)),
          onSend: _chosen.isEmpty
              ? null
              : () {
                  final List<String> ids = List<String>.of(_chosen);
                  final String line = _line.text.trim();
                  send('${ids.join(',')}|$line',
                      (String key) => getIt<SendToCustomer>().products(chat.id, ids, text: line, key: key));
                },
        ),
      ]),
    );
  }

  Widget _intro(AppLocalizations l) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text(
              chat.platform != ChatPlatform.whatsapp
                  ? l.shopHowCards
                  : chat.hasCatalogue
                      ? l.shopHowCatalogue
                      : l.shopHowPictures,
              style: AppTextStyles.caption),
          const SizedBox(height: AppSpacing.sm),
          RqField(label: l.shopLine, controller: _line, enabled: !busy, inputFormatters: maxLength(700)),
          const SizedBox(height: AppSpacing.sm),
        ]),
      );
}

class _Orders extends StatefulWidget {
  const _Orders(this.chat, this.all);
  final Chat chat;
  final List<ChatOrder> all;

  @override
  State<_Orders> createState() => _OrdersState();
}

class _OrdersState extends State<_Orders> with _Sending<_Orders> {
  String? _chosen;

  @override
  Chat get chat => widget.chat;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Text(l.shopHowOrder, style: AppTextStyles.caption),
      ),
      ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.45),
        child: ListView(shrinkWrap: true, padding: EdgeInsets.zero, children: <Widget>[
          for (final ChatOrder o in widget.all)
            Semantics(
              selected: _chosen == o.id,
              child: RqListRow(
                leading: const RqIconTile(icon: Icons.receipt_long_outlined, color: AppColors.brandBlue),
                title: isolateText(o.number),
                subtitle: '${orderStatusLabel(l, o.status)} · ${formatMoney(o.total, currencyCode: o.currency)}',
                trailing: _Mark(null, on: _chosen == o.id),
                showChevron: false,
                onTap: busy ? null : () => setState(() => _chosen = o.id),
              ),
            ),
        ]),
      ),
      _SendBar(
        error: error,
        busy: busy,
        label: l.chatSend,
        onSend: _chosen == null
            ? null
            : () {
                final String id = _chosen!;
                send(id, (String key) => getIt<SendToCustomer>().order(chat.id, id, key: key));
              },
      ),
    ]);
  }
}

/// The place in the row of products, a tick, or an empty circle.
class _Mark extends StatelessWidget {
  const _Mark(this.place, {this.on = false});
  final int? place;
  final bool on;

  @override
  Widget build(BuildContext context) {
    final bool chosen = on || place != null;
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: chosen ? AppColors.brandBlue : null,
        border: chosen ? null : Border.all(color: Theme.of(context).dividerColor, width: 2),
      ),
      child: place != null
          ? Text(formatNumber(place!),
              textScaler: TextScaler.noScaling, style: AppTextStyles.caption.copyWith(color: Colors.white))
          : on
              ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
              : null,
    );
  }
}

class _SendBar extends StatelessWidget {
  const _SendBar({required this.error, required this.busy, required this.label, required this.onSend});
  final String? error;
  final bool busy;
  final String label;
  final VoidCallback? onSend;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          if (error case final String text) ...<Widget>[RqInlineError(text), const SizedBox(height: AppSpacing.sm)],
          RqButton.primary(label: label, icon: Icons.send_rounded, loading: busy, onPressed: busy ? null : onSend),
        ]),
      );
}
