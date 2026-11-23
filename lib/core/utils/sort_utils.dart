int compareNames({
  required String leftName,
  required String leftId,
  required String rightName,
  required String rightId,
}) {
  final byName = leftName.toLowerCase().compareTo(rightName.toLowerCase());
  return byName != 0 ? byName : leftId.compareTo(rightId);
}
