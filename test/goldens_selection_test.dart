import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The golden tests that tool/goldens_common.sh picks for a changed file.
List<String> selected(String path) {
  const script =
      r'source tool/goldens_common.sh && printf "%s\0" "$1" | { select_golden_tests >/dev/null; '
      r'printf "%s\n" ${GOLDEN_TESTS[@]+"${GOLDEN_TESTS[@]}"}; }';
  final result = Process.runSync('bash', ['-c', script, '_', path]);
  expect(result.exitCode, 0, reason: '${result.stderr}');
  return (result.stdout as String).split('\n').where((line) => line.isNotEmpty).toList();
}

void main() {
  const examples = ['test/ar_example_mission_control_test.dart', 'test/ar_example_operator_profile_test.dart'];

  test('a component also selects the screens that show it', () {
    expect(
      selected('lib/components/ar_tag.dart'),
      unorderedEquals(['test/ar_tag_test.dart', 'test/ar_scaffold_test.dart', ...examples]),
    );
    expect(selected('lib/components/ar_scaffold.dart'), unorderedEquals(['test/ar_scaffold_test.dart', ...examples]));
  });

  test('an example helper selects both example screens', () {
    expect(selected('lib/examples/example_stat.dart'), unorderedEquals(examples));
    expect(selected('lib/examples/ar_example_mission_control.dart'), [examples.first]);
  });
}
