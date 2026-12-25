/// One page in "Organise pages": which page of the original file it shows
/// and how far it is turned.
class PageEdit {
  const PageEdit({
    required this.id,
    required this.sourceIndex,
    this.quarterTurns = 0,
  });

  /// Unique within the edit session (duplicates get new ids).
  final int id;

  /// 0-based page index in the original file.
  final int sourceIndex;

  /// Clockwise quarter turns, 0 to 3.
  final int quarterTurns;

  PageEdit rotated() =>
      PageEdit(id: id, sourceIndex: sourceIndex, quarterTurns: (quarterTurns + 1) % 4);

  @override
  bool operator ==(Object other) =>
      other is PageEdit &&
      other.id == id &&
      other.sourceIndex == sourceIndex &&
      other.quarterTurns == quarterTurns;

  @override
  int get hashCode => Object.hash(id, sourceIndex, quarterTurns);

  @override
  String toString() => 'PageEdit($id: p${sourceIndex + 1}, $quarterTurns)';
}
