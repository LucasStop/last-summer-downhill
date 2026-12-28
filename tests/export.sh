#!/usr/bin/env bash
# Exporta para um sistema (macOS, Windows ou Linux) e falha se faltar arquivo.
# A Godot pode sair com código 0 mesmo quando a exportação falha.
set -euo pipefail
# No Mac, a Godot monta o pacote numa pasta temporária de nome fixo: duas exportações
# ao mesmo tempo, em worktrees diferentes, se atropelariam. A segunda espera a vez.
if [ -z "${EXPORT_TURN:-}" ] && command -v lockf >/dev/null; then
	EXPORT_TURN=1 exec lockf -k "$(getconf DARWIN_USER_TEMP_DIR)last-summer-downhill-export.lock" "$0" "$@"
fi
cd "$(dirname "$0")/.."
case "${1:?uso: tests/export.sh macOS|Windows|Linux}" in
	macOS) files=(build/last-summer-downhill-macos.zip) ;;
	Windows) files=(build/windows/last-summer-downhill.exe build/windows/last-summer-downhill.pck) ;;
	Linux) files=(build/linux/last-summer-downhill.x86_64 build/linux/last-summer-downhill.pck) ;;
	*) echo "sistema desconhecido: $1" >&2; exit 2 ;;
esac
# Chaves esquecidas por um tests/build_online.sh interrompido iriam junto sem aviso.
if [ -e net/eos_credentials.gd ] && [ -z "${WITH_EPIC_KEYS:-}" ]; then
	echo "net/eos_credentials.gd existe: apague, ou use tests/build_online.sh" >&2; exit 1
fi
rm -f "${files[@]}"
mkdir -p "$(dirname "${files[0]}")"
godot --headless --path . --import </dev/null
godot --headless --path . --export-release "$1" </dev/null
for f in "${files[@]}"; do [ -s "$f" ] || { echo "faltou $f" >&2; exit 1; }; done
ls -l "${files[@]}"
