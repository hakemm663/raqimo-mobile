import '../../domain/entities/inbox.dart';

DateTime? _time(dynamic v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;
String? _text(dynamic v) => v is String && v.trim().isNotEmpty ? v : null;
Map<String, dynamic> _map(dynamic v) => v is Map<String, dynamic> ? v : const <String, dynamic>{};

Chat chatFromJson(Map<String, dynamic> j) {
  final Map<String, dynamic> channel = _map(j['channel']);
  final Map<String, dynamic> ai = _map(j['ai_summary']);
  return Chat(
    id: j['id'] as String,
    platform: ChatPlatform.of(j['platform'] as String?),
    name: _text(j['display_name']) ?? _text(_map(j['customer'])['name']),
    isOpen: j['status'] != 'closed',
    unread: (j['unread_count'] as num?)?.toInt() ?? 0,
    preview: _text(j['last_message_preview']),
    lastAt: _time(j['last_message_at']),
    waitingMinutes: (j['waiting_minutes'] as num?)?.toInt(),
    windowOpen: j['window_open'] == true,
    windowClosesAt: _time(j['window_closes_at']),
    personUntil: _time(j['human_agent_until']),
    assigneeId: j['assigned_user_id'] as String?,
    aiPaused: j['ai_paused'] == true,
    aiOn: channel['ai_mode'] == 'suggest' || channel['ai_mode'] == 'auto',
    needsPerson: ai['handoff'] == true,
    handoffReason: _text(ai['reason']),
    customerId: j['customer_id'] as String?,
    channelName: _text(channel['name']),
    photoUrl: _text(j['avatar_url']),
    phone: _text(_map(j['customer'])['phone']) ??
        (j['platform'] == 'whatsapp' && j['external_user_id'] is String ? '+${j['external_user_id']}' : null),
  );
}

/// Null for a suggestion that was dropped: it was never sent.
ChatMessage? messageFromJson(Map<String, dynamic> j) {
  if (j['status'] == 'discarded') return null;
  return ChatMessage(
    id: j['id'] as String,
    author: j['direction'] == 'in'
        ? ChatAuthor.customer
        : j['author'] == 'ai'
            ? ChatAuthor.ai
            : ChatAuthor.team,
    kind: j['kind'] as String? ?? 'text',
    status: switch (j['status']) {
      'pending_approval' => MessageStatus.suggestion,
      'queued' => MessageStatus.sending,
      'sent' => MessageStatus.sent,
      'delivered' => MessageStatus.delivered,
      'read' => MessageStatus.read,
      'failed' => MessageStatus.failed,
      _ => MessageStatus.received,
    },
    at: _time(j['created_at']) ?? DateTime.now(),
    text: _text(j['body']),
    mediaUrl: _text(j['media_url']),
    templateName: _text(j['template_name']),
    reaction: _text(j['reaction']),
    customerReaction: _text(j['customer_reaction']),
    error: _text(j['error']),
  );
}

ChatThread threadFromJson(Map<String, dynamic> j) {
  final List<Map<String, dynamic>> rows =
      (j['messages'] as List<dynamic>? ?? const <dynamic>[]).cast<Map<String, dynamic>>();
  return (
    chat: chatFromJson(j),
    messages: <ChatMessage>[
      for (final Map<String, dynamic> m in rows)
        if (messageFromJson(m) case final ChatMessage message) message,
    ],
    hasMore: j['hasMore'] == true,
    // From the rows, not the messages: the first one may be a dropped suggestion.
    oldest: rows.isEmpty ? null : _time(rows.first['created_at']),
  );
}

Map<String, String?> chatQuery(ChatFilter filter, ChatPlatform? platform, String? search) => <String, String?>{
      'status': filter == ChatFilter.done ? 'closed' : 'open',
      ...switch (filter) {
        ChatFilter.waiting => <String, String?>{'waiting': 'true', 'sort': 'waiting'},
        ChatFilter.unread => <String, String?>{'unread': 'true'},
        ChatFilter.mine => <String, String?>{'assigned': 'me'},
        ChatFilter.unassigned => <String, String?>{'assigned': 'none'},
        ChatFilter.open || ChatFilter.done => const <String, String?>{},
      },
      if (platform != null) 'platform': platform.name,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    };
