import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_game_no_ads/core/constants.dart';
import 'package:ludo_game_no_ads/domain/models/game_state.dart';
import 'package:ludo_game_no_ads/networking/protocol/messages.dart';
import 'package:ludo_game_no_ads/networking/server/game_server.dart';
import 'package:ludo_game_no_ads/state/providers/session_provider.dart';

/// Talks to the host over a real socket, the way another phone would.
class _Peer {
  _Peer(this.socket) {
    socket.listen((raw) {
      received.add(jsonDecode(raw as String) as Map<String, dynamic>);
      _changed.add(null);
    }, onDone: closed.complete);
  }

  static Future<_Peer> connect(GameServer server) async =>
      _Peer(await WebSocket.connect('ws://127.0.0.1:${server.boundPort}'));

  final WebSocket socket;
  final received = <Map<String, dynamic>>[];
  final closed = Completer<void>();
  final _changed = StreamController<void>.broadcast();

  void send(Map<String, dynamic> message) => socket.add(jsonEncode(message));

  void join(String id, {String name = 'Guest', String token = 'none'}) => send({
    'type': 'JOIN_GAME',
    'commandId': 'join-$id-$token-${identityHashCode(this)}',
    'name': name,
    'playerId': id,
    'reconnectToken': token,
  });

  Future<Map<String, dynamic>> waitFor(String type) async {
    while (true) {
      for (final message in received) {
        if (message['type'] == type) return message;
      }
      await _changed.stream.first.timeout(const Duration(seconds: 5));
    }
  }
}

Map<String, String> tokensIn(Map<String, dynamic> message) => {
  for (final player in (message['game'] as Map)['players'] as List)
    (player as Map)['playerId'] as String: player['reconnectToken'] as String,
};

void main() {
  late GameServer server;

  setUp(() async {
    server = GameServer(port: 0);
    await server.start(
      hostName: 'Host',
      hostPlayerId: 'host',
      reconnectToken: 'host-token',
    );
    server.attachLocalHost((_) {}, 'host');
  });

  tearDown(() => server.stop());

  Future<_Peer> joined(String id) async {
    final peer = await _Peer.connect(server);
    peer.join(id);
    await peer.waitFor('CURRENT_GAME_STATE');
    return peer;
  }

  Future<void> until(bool Function() test) async {
    for (var i = 0; i < 200 && !test(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(test(), isTrue);
  }

  void startWithReadyPlayers() {
    server.handleLocal(ReadyMessage(commandId: 'r', ready: true), 'host');
    server.handleLocal(StartGameMessage(commandId: 's'), 'host');
    expect(server.state!.status, GameStatus.active);
  }

  test('each guest only ever receives its own reconnect token', () async {
    final a = await joined('a');
    final b = await joined('b');
    await until(() => a.received.any((m) => tokensIn(m).containsKey('b')));

    for (final (peer, id) in [(a, 'a'), (b, 'b')]) {
      for (final message in peer.received.where((m) => m['game'] != null)) {
        tokensIn(message).forEach((playerId, token) {
          expect(token, playerId == id ? isNotEmpty : isEmpty);
        });
      }
    }
  });

  test('the host seat cannot be claimed over the network', () async {
    final peer = await _Peer.connect(server);
    peer.join('host', token: 'host-token');
    await peer.waitFor('ERROR');
    peer.send({'type': 'SET_AI_ENABLED', 'commandId': 'x', 'enabled': true});
    await until(
      () => peer.received.where((m) => m['type'] == 'ERROR').length > 1,
    );
    expect(server.state!.aiEnabled, isFalse);
  });

  test('one connection cannot take several seats', () async {
    final peer = await joined('a');
    peer.join('b');
    await peer.waitFor('ERROR');
    expect(server.state!.players, hasLength(2));
  });

  test('long names are shortened', () async {
    final peer = await _Peer.connect(server);
    peer.join('a', name: 'x' * 500);
    await peer.waitFor('CURRENT_GAME_STATE');
    expect(
      server.state!.playerById('a')!.name,
      hasLength(NetworkConstants.maxPlayerNameLength),
    );
  });

  test('stopping with a guest connected frees the port', () async {
    await joined('a');
    final port = server.boundPort!;
    await server.stop();
    final socket = await ServerSocket.bind(InternetAddress.anyIPv4, port);
    await socket.close();
  });

  test('a new game replaces one that was never left', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final session = container.read(sessionProvider.notifier);
    await session.startPassAndPlay(playerCount: 2, names: const []);
    for (var i = 0; i < 5; i++) {
      session.rollDice();
      final moves = container.read(sessionProvider).game!.validMoves;
      if (moves.isNotEmpty) session.moveToken(moves.first);
    }
    final first = container.read(sessionProvider).game!;
    await session.startPassAndPlay(playerCount: 2, names: const []);
    final second = container.read(sessionProvider).game!;
    expect(second.gameId, isNot(first.gameId));
    expect(second.revision, lessThan(first.revision));
  });

  test('oversized messages close the connection', () async {
    final peer = await _Peer.connect(server);
    peer.socket.add('x' * (NetworkConstants.maxMessageLength + 1));
    await peer.closed.future.timeout(const Duration(seconds: 5));
  });

  test('connections beyond the limit are closed', () async {
    // The host's in-process session takes one of the places.
    for (var i = 1; i < NetworkConstants.maxConnections; i++) {
      await _Peer.connect(server);
    }
    final extra = await _Peer.connect(server);
    await extra.closed.future.timeout(const Duration(seconds: 5));
  });

  test('browser pages are refused', () async {
    await expectLater(
      WebSocket.connect(
        'ws://127.0.0.1:${server.boundPort}',
        headers: {'Origin': 'https://example.com'},
      ),
      throwsA(isA<WebSocketException>()),
    );
  });

  test('a guest who drops from the lobby does not block the start', () async {
    final peer = await joined('a');
    await peer.socket.close();
    await until(() => server.state!.players.length == 1);
  });

  test('a replaced socket does not disconnect the rejoined player', () async {
    final old = await joined('a');
    final token = tokensIn(await old.waitFor('CURRENT_GAME_STATE'))['a']!;
    old.send({'type': 'READY', 'commandId': 'ra', 'ready': true});
    await old.waitFor('PLAYER_READY');
    startWithReadyPlayers();

    final fresh = await _Peer.connect(server);
    fresh.join('a', token: token);
    await fresh.waitFor('CURRENT_GAME_STATE');
    await old.closed.future.timeout(const Duration(seconds: 5));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(server.state!.playerById('a')!.isConnected, isTrue);
  });

  test('the AI plays on when the player before it disconnects', () async {
    // Turn order decides who follows whom, so put the guest right before an
    // AI seat by letting the AI fill the other two colours.
    final peer = await joined('a');
    peer.send({'type': 'READY', 'commandId': 'ra', 'ready': true});
    await peer.waitFor('PLAYER_READY');
    server.handleLocal(
      SetAiEnabledMessage(commandId: 'ai', enabled: true),
      'host',
    );
    startWithReadyPlayers();

    await until(() {
      final state = server.state!;
      if (state.currentPlayerId == 'host') {
        if (state.canRoll) {
          server.handleLocal(
            RollDiceMessage(commandId: 'roll-${state.revision}'),
            'host',
          );
        } else if (state.canMove) {
          server.handleLocal(
            MoveTokenMessage(
              commandId: 'move-${state.revision}',
              tokenId: state.validMoves.first,
            ),
            'host',
          );
        }
      }
      return server.state!.currentPlayerId == 'a';
    });

    await peer.socket.close();
    await until(() => server.state!.currentPlayerId != 'a');
    expect(server.state!.currentPlayer!.isAi, isTrue);
    final stalledAt = server.state!.revision;
    await until(() => server.state!.revision > stalledAt);
  });
}
