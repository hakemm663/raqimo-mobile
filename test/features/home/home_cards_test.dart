import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/home/domain/entities/home_cards.dart';

void main() {
  test('retail default set when context not loaded yet', () {
    expect(
      homeCardsFor('retail'),
      <HomeCard>[HomeCard.todaysSales, HomeCard.openShift, HomeCard.lowStock, HomeCard.ordersToPrepare],
    );
  });

  test('unknown type falls back to other (deals, invoices, tasks)', () {
    expect(homeCardsFor(null), <HomeCard>[HomeCard.deals, HomeCard.invoices, HomeCard.tasks]);
    expect(homeCardsFor('mystery'), <HomeCard>[HomeCard.deals, HomeCard.invoices, HomeCard.tasks]);
  });

  test('cards are filtered by enabled modules', () {
    // Retail with POS turned off drops both pos cards, keeps stock + orders.
    final List<HomeCard> cards = homeCardsFor('retail', modules: <String>{'inventory', 'orders'});
    expect(cards, <HomeCard>[HomeCard.lowStock, HomeCard.ordersToPrepare]);
  });

  test('services without projects module drops projects-at-risk', () {
    final List<HomeCard> cards = homeCardsFor('services', modules: <String>{'crm', 'proposals'});
    expect(cards, <HomeCard>[HomeCard.dealsToFollowUp, HomeCard.proposalsWaiting]);
  });

  test('no card appears twice', () {
    final List<HomeCard> cards = homeCardsFor('furniture', modules: <String>{'orders', 'invoices', 'deliveries'});
    expect(cards.toSet().length, cards.length);
  });
}
