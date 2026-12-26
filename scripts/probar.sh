#!/usr/bin/env bash
# Prueba de humo: varios pilotos automaticos juegan la demo entera a la vez, sin ventana y a toda velocidad.
# Comprueba que no hay errores de script, que la partida se termina y que hay robos, misiles, poderes y jefes robados.
# No ve ni oye: el aspecto, el sonido, la vibracion y si divierte hay que comprobarlos jugando.
#
#   ./scripts/probar.sh [partidas]      por defecto 4
#
# Usa Godot 4.7.2: el de GODOT_BIN, el que descarga scripts/ps4-godot.sh o el "godot" del PATH.
set -euo pipefail

raiz="$(cd "$(dirname "$0")/.." && pwd)"
partidas="${1:-4}"
falla() { echo "ERROR: $*" >&2; exit 1; }

godot="${GODOT_BIN:-}"
if [ -z "$godot" ]; then
	godot="${PS4_CACHE:-$HOME/.cache/mundodemo-ps4}/godot472/Godot.app/Contents/MacOS/Godot"
	[ -x "$godot" ] || godot="$(command -v godot)" || falla "no encuentro Godot 4.7.2; indícalo con GODOT_BIN"
fi
[[ "$("$godot" --version)" == 4.7.2.* ]] || falla "$godot no es Godot 4.7.2"

tmp="$(mktemp -d)"; procesos=()
trap 'for p in ${procesos[@]+"${procesos[@]}"}; do kill "$p" 2>/dev/null || true; done' EXIT
errores() { grep -hE "SCRIPT ERROR|Parse Error|^ERROR|USER ERROR" "$@" | grep -vE "resources still in use|RID allocations|ObjectDB" | sort | uniq -c; }

"$godot" --headless --path "$raiz" --import >"$tmp/importar.log" 2>&1 || falla "no se pudo importar: $tmp/importar.log"
if errores "$tmp/importar.log"; then falla "hay errores al importar: $tmp/importar.log"; fi

for i in $(seq "$partidas"); do
	"$godot" --headless --fixed-fps 60 --path "$raiz" -- --bot --semilla="$i" >"$tmp/$i.log" 2>&1 &
	procesos+=($!)
done
mal=0
for i in $(seq "$partidas"); do
	wait "${procesos[$((i - 1))]}" || { echo "MAL partida $i: no terminó"; mal=1; }
	grep -h RESULTADO "$tmp/$i.log" || { echo "MAL partida $i: sin resultado"; mal=1; continue; }
	for dato in robos bajas_misil poderes jefes; do
		n="$(sed -nE "s/.*\"$dato\":([0-9]+).*/\1/p" "$tmp/$i.log")"
		[ "${n:-0}" -gt 0 ] || { echo "MAL partida $i: $dato = ${n:-nada}"; mal=1; }
	done
done
procesos=()
if errores "$tmp"/[0-9]*.log; then mal=1; fi
# Cada recurso importado tiene que estar en la hoja de permisos.
while read -r f; do
	grep -qF "$f," "$raiz/recursos-y-permisos.csv" || { echo "MAL falta en recursos-y-permisos.csv: $f"; mal=1; }
done < <(cd "$raiz" && find assets -type f ! -name '*.import' ! -name 'LICENCIA*' ! -name '.DS_Store' ! -name '*_*Atlas*' | sort)
[ $mal = 0 ] || falla "registros en $tmp"
echo "Todo bien"
