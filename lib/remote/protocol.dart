import '../models/player.dart';

/// Shared by both phones so that they cannot disagree about names.
PlayerColor? colorFromName(Object? name) {
  for (final c in PlayerColor.values) {
    if (c.name == name) return c;
  }
  return null;
}

Set<PlayerColor> colorsFrom(Object? list) => {
  if (list is List)
    for (final n in list) ?colorFromName(n),
};
