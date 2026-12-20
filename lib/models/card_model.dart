class GameCard {
  final int value;

  const GameCard(this.value);

  @override
  String toString() => value.toString();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is GameCard && value == other.value;

  @override
  int get hashCode => value.hashCode;
}
