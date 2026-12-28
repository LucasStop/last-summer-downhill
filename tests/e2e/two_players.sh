#!/usr/bin/env bash
# E2E de rede: duas instâncias sem janela, com 100 ms (ver two_players.py).
set -euo pipefail
cd "$(dirname "$0")/../.."
[ -d .godot ] || godot --headless --path . --import >/dev/null 2>&1 </dev/null
exec python3 -u -B tests/e2e/two_players.py "$@"
