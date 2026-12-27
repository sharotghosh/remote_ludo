/// The four colours, listed in clockwise turn order around the board.
enum PlayerColor {
  red('Red'),
  green('Green'),
  yellow('Yellow'),
  blue('Blue');

  const PlayerColor(this.label);

  final String label;
}
