import 'card_model.dart';

enum PileType { ascending, descending }

class Pile {
  final PileType type;
  final List<GameCard> cards = [];

  Pile(this.type);

  int get topValue {
    if (cards.isEmpty) {
      return type == PileType.ascending ? 1 : 100;
    }
    return cards.last.value;
  }

  bool canPlay(GameCard card) {
    if (cards.isEmpty) return true;

    if (type == PileType.ascending) {
      // Higher or exactly -10
      return card.value > topValue || card.value == topValue - 10;
    } else {
      // Lower or exactly +10
      return card.value < topValue || card.value == topValue + 10;
    }
  }

  void play(GameCard card) {
    cards.add(card);
  }

  void reset() {
    cards.clear();
  }
}
