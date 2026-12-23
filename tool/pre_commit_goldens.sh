#!/usr/bin/env bash
# Arsenal pre-commit hook (install with `make install-hooks`).
#
# If any staged Arsenal source files have changed, regenerate the affected golden
# PNGs and stage the ones this run wrote, so they are included in the commit.

set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

# This script runs from the hooks directory, so the shared code is read from the
# checkout being committed. Hooks are shared by all worktrees; an older branch may
# not have the file.
if [ ! -f tool/goldens_common.sh ]; then
  echo "pre-commit: tool/goldens_common.sh not found; skipping golden regeneration." >&2
  exit 0
fi
# shellcheck source=tool/goldens_common.sh
source tool/goldens_common.sh

scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
git diff --cached --name-only --no-renames -z >"$scratch/staged"

select_golden_tests <"$scratch/staged"
[ ${#GOLDEN_TESTS[@]} -eq 0 ] && exit 0

touch "$scratch/started"
regenerate_goldens

# Stage only the PNGs written by this run, not whatever else sits in test/goldens.
find test/goldens -type f -name '*.png' -newer "$scratch/started" -print0 >"$scratch/written"
while IFS= read -r -d '' golden; do
  git add -- "$golden"
done <"$scratch/written"
