import 'package:flutter_test/flutter_test.dart';
import 'package:orangze/core/utils/sort_utils.dart';

void main() {
  test('compares names case-insensitively with a stable ID tie-breaker', () {
    final values = [('Beta', '2'), ('alpha', '3'), ('Alpha', '1')];

    values.sort(
      (left, right) => compareNames(
        leftName: left.$1,
        leftId: left.$2,
        rightName: right.$1,
        rightId: right.$2,
      ),
    );

    expect(values, [('Alpha', '1'), ('alpha', '3'), ('Beta', '2')]);
  });
}
