import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/ai_chat/data/models/chat_message_model.dart';
import 'package:raqimo/features/ai_chat/domain/entities/chat_message.dart';

void main() {
  test('parses proposal summary and problems; problems block confirm', () {
    final result = AiAskResultModel.fromJson(<String, dynamic>{
      'type': 'proposal',
      'conversationId': 'c1',
      'message': 'Review this',
      'proposals': <dynamic>[
        <String, dynamic>{
          'id': 'p1',
          'tool': 'create_invoice',
          'arguments': <String, dynamic>{
            'customer_name': 'Mona',
            'items': <dynamic>[
              <String, dynamic>{'description': 'Logo', 'quantity': 1, 'unit_price': null}
            ],
          },
          'summary': 'Invoice for Mona: 1 × Logo',
          'problems': <dynamic>['A price is missing.'],
        },
      ],
    });
    final AiProposal p = result.message.proposals.single;
    expect(p.summary, 'Invoice for Mona: 1 × Logo');
    expect(p.problems, <String>['A price is missing.']);
    expect(p.canConfirm, isFalse);
  });

  test('a proposal without problems can be confirmed', () {
    final result = AiAskResultModel.fromJson(<String, dynamic>{
      'type': 'proposal',
      'proposals': <dynamic>[
        <String, dynamic>{
          'id': 'p2',
          'tool': 'record_expense',
          'arguments': <String, dynamic>{'amount': 50}
        }
      ],
    });
    expect(result.message.proposals.single.canConfirm, isTrue);
  });
}
