import '../domain/channels.dart';

String? _text(dynamic v) => v is String && v.trim().isNotEmpty ? v.trim() : null;
int _count(dynamic v) => v is num ? v.round() : int.tryParse('$v') ?? 0;
double? _amount(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v');
Iterable<Map<String, dynamic>> _rows(dynamic v) =>
    v is List<dynamic> ? v.whereType<Map<String, dynamic>>() : const <Map<String, dynamic>>[];
List<String> _texts(dynamic v) => v is List<dynamic> ? v.whereType<String>().toList() : const <String>[];

Channel channelFromJson(Map<String, dynamic> j) {
  final ChannelState state = ChannelState.values.asNameMap()[j['status']] ?? ChannelState.error;
  return Channel(
    id: j['id'] as String,
    platform: ChatPlatform.of(j['platform'] as String?),
    name: _text(j['name']) ?? ChatPlatform.of(j['platform'] as String?).label,
    handle: _text(j['handle']),
    state: state,
    trouble: state != ChannelState.error
        ? null
        : switch (j['last_error_code']) {
            'token_expired' => ChannelTrouble.signedOut,
            'permission_missing' => ChannelTrouble.permission,
            'account_locked' => ChannelTrouble.locked,
            'number_not_registered' => ChannelTrouble.notRegistered,
            _ => ChannelTrouble.other,
          },
    error: _text(j['last_error']),
    aiMode: AiMode.values.asNameMap()[j['ai_mode']] ?? AiMode.off,
    instructions: _text(j['ai_instructions']),
  );
}

ChannelList channelListFromJson(Map<String, dynamic> j) => (
      channels: _rows(j['channels']).map(channelFromJson).toList(),
      ready: j['configured'] == true,
      aiReady: j['aiAgent'] == true,
    );

FirstQuestions questionsFromJson(Map<String, dynamic> j) {
  final Map<String, dynamic> s =
      j['suggested'] is Map<String, dynamic> ? j['suggested'] as Map<String, dynamic> : const <String, dynamic>{};
  return (
    now: _texts(j['questions']),
    suggested: <String, List<String>>{
      for (final String lang in <String>['en', 'ar'])
        if (_texts(s[lang]).isNotEmpty) lang: _texts(s[lang]),
    }
  );
}

ChannelCatalogue catalogueFromJson(Map<String, dynamic> j) => ChannelCatalogue(
      number: _text(j['catalogId']),
      shown: j['visible'] as bool?,
      products: _count(j['products']),
      ready: _count(j['ready']),
      withoutPicture: _count(j['withoutPicture']),
      withoutPrice: _count(j['withoutPrice']),
      listAddress: _text(j['feedUrl']) ?? '',
      found: <({String id, String name})>[
        for (final Map<String, dynamic> x in _rows(j['found']))
          (id: '${x['id']}', name: _text(x['name']) ?? '${x['id']}'),
      ],
    );

AdsReport adsFromJson(Map<String, dynamic> j, int days) => AdsReport(
      days: days,
      connected: j['connected'] == true,
      mayReadAds: j['adsPermission'] == true,
      campaigns: <Campaign>[
        for (final Map<String, dynamic> c in _rows(j['campaigns']))
          Campaign(
            name: _text(c['name']) ?? '—',
            account: _text(c['account']),
            currency: _text(c['currency']) ?? 'EGP',
            spent: _amount(c['spend']) ?? 0,
            reach: _count(c['reach']),
            clicks: _count(c['clicks']),
            leads: _count(c['leads']),
            chats: _count(c['conversations']),
            costPerLead: _amount(c['costPerLead']),
          ),
      ],
      sources: <SourceResult>[
        for (final Map<String, dynamic> r in _rows(j['attribution']))
          (
            source: _text(r['source']) ?? 'unknown',
            leads: _count(r['leads']),
            qualified: _count(r['qualified']),
            won: _amount(r['wonValue']) ?? 0,
          ),
      ],
    );
