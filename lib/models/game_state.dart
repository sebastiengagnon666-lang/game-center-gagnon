import 'dart:math';
import 'card_model.dart';
import 'pile.dart';

enum GameMode { cooperative, solo, competitive }
enum GameStatus { menu, playing, won, lost }

class Player {
  final String name;
  final bool isAI;
  List<GameCard> hand = [];

  Player(this.name, {this.isAI = false});

  void clearHand() => hand.clear();
}

class GameState {
  GameMode mode = GameMode.cooperative;
  GameStatus status = GameStatus.menu;

  late List<Pile> piles;
  late List<GameCard> deck;
  late Player player1;
  Player? player2;

  int currentPlayerIndex = 0;
  bool isPlayer1Turn = true;

  final Random _random = Random();

  void startGame(GameMode selectedMode) {
    mode = selectedMode;
    status = GameStatus.playing;

    // Create deck 2-99
    deck = List.generate(98, (i) => GameCard(i + 2));
    deck.shuffle(_random);

    // Piles
    piles = [
      Pile(PileType.ascending),
      Pile(PileType.ascending),
      Pile(PileType.descending),
      Pile(PileType.descending),
    ];

    player1 = Player("Toi");
    player2 = null;

    int handSize = 6;

    if (mode == GameMode.solo) {
      handSize = 8;
      _deal(player1, handSize);
    } else if (mode == GameMode.cooperative) {
      player2 = Player("IA Partenaire", isAI: true);
      _deal(player1, handSize);
      _deal(player2!, handSize);
    } else {
      // competitive
      player2 = Player("IA Adversaire", isAI: true);
      _deal(player1, handSize);
      _deal(player2!, handSize);
    }

    currentPlayerIndex = 0;
    isPlayer1Turn = true;
  }

  void _deal(Player player, int count) {
    for (int i = 0; i < count && deck.isNotEmpty; i++) {
      player.hand.add(deck.removeLast());
    }
    player.hand.sort((a, b) => a.value.compareTo(b.value));
  }

  Player get currentPlayer => isPlayer1Turn ? player1 : player2!;

  int get minCardsToPlay {
    if (mode == GameMode.solo) return 2;
    if (deck.isEmpty) return 1;
    return 2;
  }

  bool canPlayCard(GameCard card, Pile pile) {
    return pile.canPlay(card);
  }

  bool playCard(GameCard card, Pile pile) {
    if (!canPlayCard(card, pile)) return false;
    if (!currentPlayer.hand.contains(card)) return false;

    currentPlayer.hand.remove(card);
    pile.play(card);
    return true;
  }

  void endTurn() {
    // Draw back to hand size
    int target = mode == GameMode.solo ? 8 : 6;
    while (currentPlayer.hand.length < target && deck.isNotEmpty) {
      currentPlayer.hand.add(deck.removeLast());
    }
    currentPlayer.hand.sort((a, b) => a.value.compareTo(b.value));

    // Check win
    if (player1.hand.isEmpty && (player2 == null || player2!.hand.isEmpty) && deck.isEmpty) {
      status = GameStatus.won;
      return;
    }

    // Switch turn
    if (mode != GameMode.solo) {
      isPlayer1Turn = !isPlayer1Turn;
    }

    // If AI turn
    if (!isPlayer1Turn && player2 != null && player2!.isAI) {
      // AI will be called from UI
    }
  }

  // Very simple AI
  List<Map<String, dynamic>> getAIMoves() {
    final moves = <Map<String, dynamic>>[];
    final ai = player2!;
    final available = List<GameCard>.from(ai.hand);

    int needed = minCardsToPlay;
    int played = 0;

    // Try to play as many as possible smartly
    for (final card in List<GameCard>.from(available)) {
      for (final pile in piles) {
        if (pile.canPlay(card)) {
          moves.add({'card': card, 'pile': pile});
          available.remove(card);
          played++;
          break;
        }
      }
      if (played >= needed + 2) break; // play a bit more
    }

    return moves;
  }

  bool hasAnyValidMove(Player player) {
    for (final card in player.hand) {
      for (final pile in piles) {
        if (pile.canPlay(card)) return true;
      }
    }
    return false;
  }

  void checkLoseCondition() {
    if (!hasAnyValidMove(currentPlayer) && currentPlayer.hand.length >= minCardsToPlay) {
      // Can't play enough cards
      status = GameStatus.lost;
    }
  }
}
