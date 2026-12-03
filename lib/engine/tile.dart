/// A single numbered tile on the board.
///
/// Each tile has a stable [id] so the UI can animate it from its old
/// position to its new one (the id is used as the widget key).
class Tile {
  const Tile({
    required this.id,
    required this.value,
    required this.row,
    required this.col,
    this.isNew = false,
    this.isMerged = false,
  });

  final int id;
  final int value;
  final int row;
  final int col;

  /// True for a tile that just spawned (UI plays a "pop in" animation).
  final bool isNew;

  /// True for a tile that was just created by merging two tiles.
  final bool isMerged;

  Tile copyWith({int? value, int? row, int? col, bool? isNew, bool? isMerged}) {
    return Tile(
      id: id,
      value: value ?? this.value,
      row: row ?? this.row,
      col: col ?? this.col,
      isNew: isNew ?? this.isNew,
      isMerged: isMerged ?? this.isMerged,
    );
  }

  @override
  String toString() => 'Tile(#$id, $value @ $row,$col)';
}
