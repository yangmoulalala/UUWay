#!/usr/bin/env bash
# Open the interactive UU desktop client (controller / login).
#
# Delegates bridge handoff, single-instance lock/raise, exit monitoring, and
# automatic bridge restoration to `uuway_cli.py open`.
set -Eeuo pipefail

root="$(cd -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/.." && pwd)"
exec /usr/bin/python3 "$root/scripts/uuway_cli.py" open "$@"
