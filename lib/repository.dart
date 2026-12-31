import 'dart:async';

import 'package:dostr_core/dostr_core.dart';
import 'package:dostr_fetchers/dostr_fetchers.dart';
import 'package:dostr_nip05/dostr_nip05.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:couleur/config.dart';
import 'package:couleur/controllers/auth_controller.dart';
import 'package:couleur/models/metadata.dart';
import 'package:couleur/models/mute_list.dart';

class Repository extends ChangeNotifier {
  Repository({
    required this.relayReqs,
    required this.relayPublishes,
    required this.nip65Fetcher,
    required this.metadataFetcher,
    required this.nip05Resolver,
    required this.cache,
    required this.box,
  }) {
    loadStarredRooms();
    loadPowSettings();
    loadClientTagSettings();
    fetchMuteList();
    AuthController.to.addListener(fetchMuteList);
  }

  static late final Repository to;

  final RelayReqs relayReqs;
  final RelayPublishes relayPublishes;
  final Nip65Fetcher nip65Fetcher;
  final MetadataFetcher metadataFetcher;
  final Nip05Resolver nip05Resolver;
  final ReplaceableEventCache cache;
  final SharedPreferences box;

  late final _muteListFetcher = OutboxFetcher(
    reqs: relayReqs,
    kind: 10000,
    name: 'mute-list',
    nip65Fetcher: nip65Fetcher,
    relays: chatRelays,
    // a mute replaces the whole list, so it must start from the latest one
    maxAge: Duration.zero,
  );

  final names = ValueNotifier<Map<String, String>>({});
  final nip05s = ValueNotifier<Map<String, String>>({});
  final Map<String, Future<Metadata?>> _metadataRequests = {};
  final Set<String> _displayedEventIds = {};
  final Map<String, ValueNotifier<List<Nip01Event>>> rooms = {
    globalRoom: ValueNotifier([]),
  };
  final starredRooms = ValueNotifier<List<String>>([]);
  MuteList? muteList;

  /// The users muted since the account was set, which [muteList] may lack.
  MuteList _mutedHere = MuteList.empty();
  final selectedRoom = ValueNotifier(globalRoom);
  final sendFieldController = TextEditingController();
  final sendFieldFocusNode = FocusNode();
  bool _listeningRooms = false;
  final minimumPowDifficulty = ValueNotifier(defaultMinimumPowDifficulty);
  final includeClientTag = ValueNotifier(true);

  void loadStarredRooms() {
    final stored = box.getStringList('starredRooms');
    if (stored == null) return;
    starredRooms.value = stored;

    for (final starredRoom in stored) {
      _ensureRoom(starredRoom);
    }
  }

  void saveStarredRooms() {
    box.setStringList('starredRooms', starredRooms.value);
  }

  void loadPowSettings() {
    final stored = box.getInt('minimumPowDifficulty');
    if (stored != null) {
      minimumPowDifficulty.value = stored;
    }
  }

  void savePowSettings() {
    box.setInt('minimumPowDifficulty', minimumPowDifficulty.value);
  }

  void setMinimumPowDifficulty(int difficulty) {
    minimumPowDifficulty.value = difficulty;
    savePowSettings();
  }

  void loadClientTagSettings() {
    final stored = box.getBool('includeClientTag');
    if (stored != null) {
      includeClientTag.value = stored;
    }
  }

  void saveClientTagSettings() {
    box.setBool('includeClientTag', includeClientTag.value);
  }

  void setIncludeClientTag(bool value) {
    includeClientTag.value = value;
    saveClientTagSettings();
  }

  void toggleStarRoom(String roomId) {
    starredRooms.value = isRoomStarred(roomId)
        ? starredRooms.value.where((room) => room != roomId).toList()
        : [...starredRooms.value, roomId];
    saveStarredRooms();
  }

  bool isRoomStarred(String roomId) {
    return starredRooms.value.contains(roomId);
  }

  ValueNotifier<List<Nip01Event>> _ensureRoom(String roomName) {
    return rooms.putIfAbsent(roomName, () => ValueNotifier([]));
  }

  void openRoom(String roomName) {
    _ensureRoom(roomName);
    selectedRoom.value = roomName;
    notifyListeners();
  }

  List<String> getPopularRooms() {
    final timeWindowAgo = DateTime.now().subtract(
      Duration(minutes: popularRoomTimeWindowMinutes),
    );

    final popularRooms =
        rooms.entries
            .map((entry) {
              // Get messages from time window
              final recentMessages = entry.value.value.where((event) {
                final eventTime = DateTime.fromMillisecondsSinceEpoch(
                  event.createdAt * 1000,
                );
                return eventTime.isAfter(timeWindowAgo);
              }).toList();

              // Count unique users
              final uniqueUsers = recentMessages
                  .map((event) => event.pubkey)
                  .toSet()
                  .length;

              // Room is popular if it meets the configured criteria
              final isPopular =
                  recentMessages.length >= popularRoomMinMessages &&
                  uniqueUsers >= popularRoomMinUniqueUsers;

              return MapEntry(entry.key, isPopular ? recentMessages.length : 0);
            })
            .where(
              (entry) => entry.value > 0,
            ) // Only rooms meeting the criteria
            .toList()
          ..sort((a, b) => b.value.compareTo(a.value));

    return popularRooms
        .take(popularRoomMaxDisplay)
        .map((entry) => entry.key)
        .toList();
  }

  void listenRooms() {
    if (_listeningRooms) return;
    _listeningRooms = true;

    final filter = Filter(
      kinds: [20000, 23333],
      since: DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
    for (final relay in chatRelays) {
      unawaited(_listenRoomsOn(relay, filter));
    }
  }

  /// One subscription per relay: a shared one stays open on the others when a
  /// relay is unreachable, and never tries that relay again.
  Future<void> _listenRoomsOn(RelayUrl relay, Filter filter) async {
    while (true) {
      final subscription = relayReqs.req(
        relays: {
          relay: [filter],
        },
        closeOnEose: false,
      );
      subscription.events.listen((received) => onEvent(received.event));

      await subscription.done;
      await Future.delayed(relayRetryDelay);
    }
  }

  Future<void> onEvent(Nip01Event event) async {
    // Check if the user is muted
    if (_isMuted(event.pubkey)) {
      return; // Skip events from muted users
    }

    // Check for proof of work
    if (!_hasValidProofOfWork(event)) {
      return; // Skip events without valid POW
    }

    String? gTag = event.getFirstTag("g");
    if (gTag != null) gTag = "bc_$gTag";

    final dTag = event.getFirstTag("d");

    final roomName = gTag ?? dTag;
    if (roomName == null) return;

    addMessage(roomName, event);
  }

  void addMessage(String roomName, Nip01Event event) {
    if (!_displayedEventIds.add(event.id)) return;

    if (!names.value.containsKey(event.pubkey)) {
      names.value = {...names.value, event.pubkey: _tagName(event)};
    }

    final messages = _ensureRoom(roomName);
    messages.value = [...messages.value, event];
    notifyListeners();

    loadMetadata(event.pubkey);
  }

  String displayName(Nip01Event event) {
    return names.value[event.pubkey] ?? _tagName(event);
  }

  /// Name for a pubkey with no event at hand to read an `n` tag from. Starts
  /// the metadata lookup on a miss; `loadMetadata` dedupes, so a rebuild costs
  /// nothing.
  String displayNameOf(String pubKey) {
    final name = names.value[pubKey];
    if (name != null) return name;

    loadMetadata(pubKey);
    return "Anon#${pubKey.substring(pubKey.length - 4)}";
  }

  String _tagName(Nip01Event event) {
    final uid = event.pubkey.substring(event.pubkey.length - 4);
    final nTag = event.getFirstTag("n");
    return nTag != null ? "$nTag#$uid" : "Anon#$uid";
  }

  void _refineName(Metadata metadata) {
    final pubKey = metadata.pubkey;

    final nip05 = metadata.cleanNip05;
    if (nip05 != null && nip05s.value[pubKey] != nip05) {
      nip05s.value = {...nip05s.value, pubKey: nip05};
    }

    final name = metadata.name;
    if (name == null || names.value[pubKey] == name) return;

    names.value = {...names.value, pubKey: name};
    notifyListeners();
  }

  /// The first profile found, which is the cached one if any. The newer ones
  /// the relays give next only refine the name.
  Future<Metadata?> loadMetadata(String pubKey) {
    return _metadataRequests.putIfAbsent(pubKey, () {
      final first = Completer<Metadata?>();
      metadataFetcher
          .watch(pubKey)
          .map(Metadata.fromEvent)
          .listen(
            (metadata) {
              _refineName(metadata);
              if (!first.isCompleted) first.complete(metadata);
            },
            onError: (_) {},
            onDone: () {
              if (!first.isCompleted) first.complete(null);
            },
          );
      return first.future;
    });
  }

  Future<void> _publish(
    String roomName,
    Nip01Event event,
    NostrSigner account,
  ) async {
    final Nip01Event signed;
    try {
      signed = await account.sign(event);
    } on SignerRequestException {
      _takeBackMessage(roomName, event, account);
      return;
    }

    relayPublishes.publish(
      signed,
      relays: chatRelays,
      auth: AuthPolicy.allow(account),
    );
  }

  /// Removes a message that could not be signed, and gives its text back to
  /// the field unless it holds another one or the account changed.
  void _takeBackMessage(
    String roomName,
    Nip01Event event,
    NostrSigner account,
  ) {
    _displayedEventIds.remove(event.id);
    final messages = _ensureRoom(roomName);
    messages.value = [
      for (final message in messages.value)
        if (message.id != event.id) message,
    ];
    notifyListeners();

    if (sendFieldController.text.isNotEmpty) return;
    if (account != AuthController.to.account) return;
    sendFieldController.value = TextEditingValue(
      text: event.content,
      selection: TextSelection.collapsed(offset: event.content.length),
    );
  }

  Future<void> sendMessage() async {
    final content = sendFieldController.text;
    if (content.isEmpty) return;

    final account = AuthController.to.account;
    final pubkey = account.publicKey;

    sendFieldController.clear();
    sendFieldFocusNode.requestFocus();

    final metadata = await loadMetadata(
      pubkey,
    ).timeout(nTagLookupTimeout, onTimeout: () => null);
    final nTag = metadata?.name;

    final roomKey = selectedRoom.value;
    final isGeoHash = roomKey.startsWith("bc_");
    final kind = isGeoHash ? 20000 : 23333;
    final tag = isGeoHash ? "g" : "d";
    final room = isGeoHash ? roomKey.substring(3) : roomKey;

    // Check if POW is required
    if (minimumPowDifficulty.value == 0) {
      // No POW required, send message directly
      final nostrEvent = Nip01Event(
        pubkey: pubkey,
        kind: kind,
        tags: [
          [tag, room],
          if (nTag != null) ["n", nTag],
          if (includeClientTag.value) ["client", appTitle],
        ],
        content: content,
      );
      addMessage(roomKey, nostrEvent);
      await _publish(roomKey, nostrEvent, account);
      return;
    }

    // Mine for proof of work
    final targetDifficulty = minimumPowDifficulty.value;
    Nip01Event? minedEvent;
    int nonce = 0;

    while (minedEvent == null) {
      final nostrEvent = Nip01Event(
        pubkey: pubkey,
        kind: kind,
        tags: [
          [tag, room],
          if (nTag != null) ["n", nTag],
          if (includeClientTag.value) ["client", appTitle],
          ["nonce", nonce.toString(), targetDifficulty.toString()],
        ],
        content: content,
      );

      // Check if this event meets the difficulty requirement
      if (_countLeadingZeroBits(nostrEvent.id) >= targetDifficulty) {
        minedEvent = nostrEvent;
        break;
      }

      nonce++;

      // Allow UI to remain responsive
      if (nonce % 1000 == 0) {
        await Future.delayed(Duration.zero);
      }
    }

    addMessage(roomKey, minedEvent);
    await _publish(roomKey, minedEvent, account);
  }

  bool _isMuted(String pubkey) =>
      _mutedHere.isMuted(pubkey) || (muteList?.isMuted(pubkey) ?? false);

  Future<void> fetchMuteList() async {
    muteList = null;
    _mutedHere = MuteList.empty();
    final account = AuthController.to.account;

    // the public mutes apply without waiting for a relay or the signer
    final cached = await _cachedMuteList(account);
    if (account != AuthController.to.account) return;
    if (cached != null) {
      muteList = MuteList.fromEventData(tags: cached.tags);
      notifyListeners();
    }

    final latest = await _latestMuteList(account);
    if (latest == null) return;

    String? privateMutes;
    try {
      privateMutes = await _decryptMutes(latest, account);
    } on SignerRequestException {
      // the public mutes still apply
    }
    if (account != AuthController.to.account) return;

    muteList = MuteList.fromEventData(
      tags: latest.tags,
      decryptedContent: privateMutes,
    );
    notifyListeners();
  }

  Future<Nip01Event?> _cachedMuteList(NostrSigner account) =>
      cache.load(kind: _muteListFetcher.kind, pubkey: account.publicKey);

  /// The newest mute list of [account], null if there is none. Waits until a
  /// relay answers, since another client may have changed the cached one.
  Future<Nip01Event?> _latestMuteList(NostrSigner account) async {
    while (account == AuthController.to.account) {
      final Nip01Event? found;
      switch (await _muteListFetcher.lookup(account.publicKey)) {
        case EventFound(:final event):
          found = event;
        case EventNotFound():
          found = null;
        case EventUnavailable():
          await Future.delayed(relayRetryDelay);
          continue;
      }

      // the relays that hold the newest one may be those that did not answer
      final cached = await _cachedMuteList(account);
      if (found == null) return cached;
      if (cached != null && cached.createdAt > found.createdAt) return cached;

      await cache.save(found);
      return found;
    }
    return null;
  }

  Future<String?> _decryptMutes(Nip01Event event, NostrSigner account) async {
    if (event.content.isEmpty) return null;
    try {
      return await account.decryptNip44(
        ciphertext: event.content,
        senderPubkey: event.pubkey,
      );
    } on SignerRequestException {
      // lists written before NIP-51 moved to nip44
      // ignore: deprecated_member_use
      return account.decryptNip04(
        ciphertext: event.content,
        senderPubkey: event.pubkey,
      );
    }
  }

  bool _hasValidProofOfWork(Nip01Event event) {
    // NIP-13: Proof of Work
    // Look for nonce tag format: ["nonce", "<nonce>", "<target_difficulty>"]
    final nonceTag = event.tags.firstWhere(
      (tag) => tag.length >= 3 && tag[0] == 'nonce',
      orElse: () => [],
    );

    if (nonceTag.isEmpty || nonceTag.length < 3) {
      // If no POW tag and minimum difficulty > 0, reject the event
      return minimumPowDifficulty.value == 0;
    }

    // Extract target difficulty from the nonce tag
    final targetDifficulty = int.tryParse(nonceTag[2]) ?? 0;

    // NIP-13: Count leading zero bits in the event ID (SHA-256 hash)
    final eventIdBits = _countLeadingZeroBits(event.id);

    // Event must meet both the tag difficulty and our minimum difficulty
    final requiredDifficulty = targetDifficulty > minimumPowDifficulty.value
        ? targetDifficulty
        : minimumPowDifficulty.value;

    return eventIdBits >= requiredDifficulty;
  }

  int _countLeadingZeroBits(String hexString) {
    int bits = 0;
    for (int i = 0; i < hexString.length; i++) {
      final char = hexString[i];
      final value = int.parse(char, radix: 16);

      // According to NIP-13: Count leading zero bits
      // Each hex character represents 4 bits
      if (value == 0) {
        bits += 4;
      } else {
        // For non-zero values, count the leading zeros in the 4-bit representation
        if (value <= 0x7) {
          // 0x1-0x7 have at least 1 leading zero bit (0001 to 0111)
          if (value <= 0x3) {
            // 0x1-0x3 have at least 2 leading zero bits (0001 to 0011)
            if (value == 0x1) {
              // 0x1 has 3 leading zero bits (0001)
              bits += 3;
            } else {
              // 0x2-0x3 have 2 leading zero bits (0010, 0011)
              bits += 2;
            }
          } else {
            // 0x4-0x7 have 1 leading zero bit (0100 to 0111)
            bits += 1;
          }
        }
        // 0x8-0xF have no leading zero bits (1000 to 1111)
        break;
      }
    }
    return bits;
  }

  Future<void> muteUser(String pubKey, {bool private = false}) async {
    final account = AuthController.to.account;

    _mutedHere = _mutedHere.addPubkey(pubKey, private: private);
    notifyListeners();

    final latest = await _latestMuteList(account);
    if (account != AuthController.to.account) return;

    // read now, to include the users muted during the lookup
    final mutedHere = private
        ? _mutedHere.privateMutedPubkeys
        : _mutedHere.publicMutedPubkeys;

    var published = MuteList.fromEventData(
      tags: latest?.tags ?? const [],
      decryptedContent: private && latest != null
          ? await _decryptMutes(latest, account)
          : null,
    );
    for (final mutedPubkey in mutedHere) {
      published = published.addPubkey(mutedPubkey, private: private);
    }

    final signed = await account.sign(
      Nip01Event(
        pubkey: account.publicKey,
        kind: 10000,
        tags: published.toPublicTags(),
        content: private
            ? await account.encryptNip44(
                plaintext: published.toPrivateContent(),
                recipientPubkey: account.publicKey,
              )
            : latest?.content ?? '',
      ),
    );

    await cache.save(signed);

    final relayList = await nip65Fetcher.fetch(account.publicKey);
    relayPublishes.publish(
      signed,
      relays: [
        ...chatRelays,
        if (relayList != null) ...writeRelaysOf(relayList),
      ],
      auth: AuthPolicy.allow(account),
    );
  }
}
