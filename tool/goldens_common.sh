#!/usr/bin/env bash
# goldens_common.sh — shared by update_goldens.sh and pre_commit_goldens.sh.
# Source it with the repository root as the working directory.
#
# Mapping, by convention:
#   lib/examples/ar_x.dart                           -> test/ar_x_test.dart
#   lib/components/ar_x.dart, lib/src/*              -> test/ar_x_test.dart (if it exists), the example
#                                                       screens and the scaffold
#   other files in lib/examples (shared helpers)     -> the example screens
#   tokens, motion, pressable, fonts                 -> every test/*_test.dart

# Reads NUL-delimited repo-relative paths on stdin and fills GOLDEN_TESTS.
select_golden_tests() {
  local file name test_file all=0
  local examples=(test/ar_example_*_test.dart)
  GOLDEN_TESTS=()
  while IFS= read -r -d '' file; do
    case "$file" in
      lib/colors.dart | lib/spacing.dart | lib/typography.dart | lib/theme.dart | \
        lib/motion.dart | lib/components/ar_pressable.dart | lib/fonts/*)
        echo "Shared file changed ($file): all goldens are affected."
        all=1
        ;;
      lib/components/*.dart | lib/src/*.dart)
        name="${file##*/}"
        test_file="test/${name%.dart}_test.dart"
        [ -f "$test_file" ] && add_golden_test "$test_file"
        add_golden_test test/ar_scaffold_test.dart
        for test_file in "${examples[@]}"; do add_golden_test "$test_file"; done
        ;;
      lib/examples/ar_example_*.dart)
        name="${file##*/}"
        test_file="test/${name%.dart}_test.dart"
        if [ -f "$test_file" ]; then
          add_golden_test "$test_file"
        else
          echo "No $test_file for $file: nothing to regenerate for it."
        fi
        ;;
      lib/examples/*.dart)
        for test_file in "${examples[@]}"; do add_golden_test "$test_file"; done
        ;;
    esac
  done
  if [ "$all" -eq 1 ]; then
    GOLDEN_TESTS=(test/*_test.dart)
  fi
}

# Appends a test once.
add_golden_test() {
  local existing
  for existing in ${GOLDEN_TESTS[@]+"${GOLDEN_TESTS[@]}"}; do
    [ "$existing" = "$1" ] && return 0
  done
  GOLDEN_TESTS+=("$1")
}

# Runs the selected tests with --update-goldens. Git's hook variables (GIT_DIR and
# friends) are cleared so Flutter does not mistake this repository for its own SDK.
regenerate_goldens() {
  echo "Regenerating goldens for: ${GOLDEN_TESTS[*]}"
  (
    # shellcheck disable=SC2046
    unset $(git rev-parse --local-env-vars)
    fvm flutter test "${GOLDEN_TESTS[@]}" --update-goldens
  )
}
