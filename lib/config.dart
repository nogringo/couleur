import 'package:dostr_core/dostr_core.dart' show RelayUrl;
import 'package:flutter/foundation.dart' show kIsWeb;

final chatRelays = [
  'wss://relay.primal.net',
  'wss://relay.damus.io',
  'wss://relay.snort.social',
  'wss://nostr21.com',
  'wss://offchain.pub',
].map(RelayUrl.parse).toList();

// How long a relay that is unreachable, or that ended the rooms subscription,
// is left alone. Longer on the web, where Chrome slows down the sockets of a
// page after repeated failures.
const relayRetryDelay = Duration(seconds: kIsWeb ? 30 : 10);

const globalRoom = "bc_21m";
const appTitle = "Couleur";

// Popular room configuration
const popularRoomTimeWindowMinutes = 5;
const popularRoomMinMessages = 2;
const popularRoomMinUniqueUsers = 2;
const popularRoomMaxDisplay = 5;

// Proof of Work configuration
const defaultMinimumPowDifficulty = 0;

// How long sending waits for our own profile before dropping the "n" tag
const nTagLookupTimeout = Duration(milliseconds: 300);
