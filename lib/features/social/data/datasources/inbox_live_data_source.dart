import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Tells when a chat or message of the business changes. It carries no data:
/// the page reads again through the API. Row security limits it to this user.
class InboxLiveDataSource {
  InboxLiveDataSource(this._client, this._businessId);
  final SupabaseClient Function() _client;
  final String? Function() _businessId;

  /// Two pages must not share a topic: supabase would hand back the first one.
  static int _topic = 0;

  Stream<void> watch() {
    RealtimeChannel? channel;
    late final StreamController<void> out;
    out = StreamController<void>(
      onListen: () {
        final String? business = _businessId();
        if (business == null) return;
        void changed(PostgresChangePayload _) {
          if (!out.isClosed) out.add(null);
        }

        final PostgresChangeFilter mine =
            PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'business_id', value: business);
        channel = _client().channel('inbox-$business-${++_topic}')
          ..onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'social_messages',
              filter: mine,
              callback: changed)
          ..onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'social_conversations',
              filter: mine,
              callback: changed)
          ..subscribe();
      },
      onCancel: () {
        if (channel case final RealtimeChannel c) unawaited(_client().removeChannel(c));
      },
    );
    return out.stream;
  }
}
