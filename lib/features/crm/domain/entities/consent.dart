/// Where a customer can get offers.
enum ConsentChannel { whatsapp, messenger, instagram, email }

/// The newest answer of a customer for one channel.
class Consent {
  const Consent({required this.granted, required this.at, this.byStop = false});
  final bool granted;
  final DateTime at;

  /// The customer wrote "stop" in a chat, and the server turned it off.
  final bool byStop;
}

/// A channel that is missing was never asked about.
typedef Consents = Map<ConsentChannel, Consent>;
