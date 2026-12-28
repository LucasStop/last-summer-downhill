#!/usr/bin/env bash
# Builds para Windows, macOS e Linux com o cadastro da Epic dentro, para testar a
# sala online nas suas máquinas. Quem tem o arquivo consegue extrair as chaves: só as
# de um cliente sem permissão de gestão. Não é o pacote de lançamento: os avisos de
# terceiros da Epic entram na US-21.
#   tests/build_online.sh [caminho do .env]
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
env_file="${1:-$root/.env}"
[ -f "$env_file" ] || { echo "sem $env_file" >&2; exit 1; }
env_file="$(cd "$(dirname "$env_file")" && pwd)/$(basename "$env_file")"
cd "$root"
keys=net/eos_credentials.gd
git check-ignore -q "$keys" || { echo "$keys não está no .gitignore" >&2; exit 1; }
[ -f addons/epic-online-services-godot/eosg.gdextension ] || {
	echo "falta a biblioteca: addons/epic-online-services-godot/download.sh" >&2; exit 1
}
command -v jq >/dev/null || { echo "falta o jq" >&2; exit 1; }
log="$(mktemp)"
trap 'rm -rf "$keys" "$keys.uid" "$log"' EXIT
(
	umask 077
	names=(EOS_PRODUCT_ID EOS_SANDBOX_ID EOS_DEPLOYMENT_ID EOS_CLIENT_ID EOS_CLIENT_SECRET EOS_ENCRYPTION_KEY)
	unset "${names[@]}"
	set -a
	# shellcheck disable=SC1090
	. "$env_file"
	for name in "${names[@]:0:5}"; do
		[ -n "${!name:-}" ] || { echo "falta $name" >&2; exit 1; }
	done
	# JSON é um dicionário válido em GDScript.
	printf 'extends RefCounted\nconst VALUES := %s\n' \
		"$(jq -n '$ARGS.positional as $names | env | with_entries(select(.key | IN($names[])))' --args "${names[@]}")" >"$keys"
)
for system in Windows macOS Linux; do
	WITH_EPIC_KEYS=1 tests/export.sh "$system" >"$log" 2>&1 || {
		echo "a exportação para $system falhou; rode tests/export.sh $system sem as chaves para ver o motivo" >&2; exit 1
	}
done
echo "Builds com a Epic em build/. Não publique estes arquivos."
