#!/usr/bin/env bash
# Open the interactive UU desktop client from a desktop launcher without a terminal.
#
# Delegates locking, raise-if-running, desktop notifications, logging, and
# automatic bridge restoration to `uuway_cli.py open --notify`.
set -Eeuo pipefail

root="$(cd -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/.." && pwd)"
exec /usr/bin/python3 "$root/scripts/uuway_cli.py" open --notify "$@"
