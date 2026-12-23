#!/usr/bin/env bash
# update_goldens.sh — Regenerate Arsenal golden PNGs only for what changed
# (staged, unstaged and untracked files). See goldens_common.sh for the mapping.

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
cd "$(git rev-parse --show-toplevel)"
# shellcheck source=tool/goldens_common.sh
source tool/goldens_common.sh

changed="$(mktemp)"
trap 'rm -f "$changed"' EXIT
git diff --name-only --no-renames -z HEAD >"$changed"
git ls-files --others --exclude-standard -z >>"$changed"

select_golden_tests <"$changed"

if [ ${#GOLDEN_TESTS[@]} -eq 0 ]; then
  echo "No Arsenal changes detected. Nothing to update."
  exit 0
fi

regenerate_goldens
