#!/usr/bin/env bash
# Instala neko, la mascota de escritorio, con la especie elegida por el usuario.
# Uso: ./install-neko.sh [gato|perro|conejo|sabrina|ajolote] instala o cambia de mascota
#      ./install-neko.sh --desinstalar         quita el programa y el autoarranque

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="$HOME/.local/bin/neko"
CFG="$HOME/.config/neko.toml"
AUTOSTART="$HOME/.config/autostart/neko.desktop"
RULE_ID="53f61a8f-1bcc-4529-8177-3a86d1a7c814"
MASCOTAS=(gato perro conejo sabrina ajolote)
QDBUS="$(command -v qdbus || command -v qdbus-qt6 || command -v qdbus6 || true)"

say(){  printf '\n\033[1;35m> %s\033[0m\n' "$1"; }
ok(){   printf '  \033[1;32m+\033[0m %s\n' "$1"; }
warn(){ printf '  \033[1;33m!\033[0m %s\n' "$1"; }

detener(){ pkill -f "python3 $BIN" 2>/dev/null || true; }

if [ "${1:-}" = "--desinstalar" ]; then
  detener
  rm -f "$BIN" "$AUTOSTART"
  ok "neko desinstalado (se conservan $CFG y la regla de KWin)"
  exit 0
fi

mascota_actual(){
  [ -f "$CFG" ] && sed -n 's/^[[:space:]]*mascota[[:space:]]*=[[:space:]]*"\([a-z]*\)".*/\1/p' "$CFG" | head -n1 || true
}

elegir(){
  local actual i opcion
  actual="$(mascota_actual)"; actual="${actual:-gato}"
  printf '\n\033[1;35m¿Qué mascota quieres?\033[0m\n' >&2
  for i in "${!MASCOTAS[@]}"; do
    printf '  %d) %s%s\n' "$((i+1))" "${MASCOTAS[$i]}" \
      "$([ "${MASCOTAS[$i]}" = "$actual" ] && echo '  (actual)')" >&2
  done
  read -rp "Opción [1-${#MASCOTAS[@]}, Enter = $actual]: " opcion
  if [ -z "$opcion" ]; then echo "$actual"; return; fi
  if [[ "$opcion" =~ ^[0-9]+$ ]] && [ "$opcion" -ge 1 ] && [ "$opcion" -le "${#MASCOTAS[@]}" ]; then
    echo "${MASCOTAS[$((opcion-1))]}"
  else
    echo "$opcion"
  fi
}

MASCOTA="${1:-}"
if [ -z "$MASCOTA" ]; then
  if [ -t 0 ]; then MASCOTA="$(elegir)"; else MASCOTA="gato"; fi
fi
if [[ ! " ${MASCOTAS[*]} " =~ " $MASCOTA " ]]; then
  echo "Mascota no válida: '$MASCOTA'. Opciones: ${MASCOTAS[*]}" >&2
  exit 1
fi

say "Comprobando dependencias..."
if ! command -v python3 >/dev/null 2>&1; then
  warn "Falta python3"; exit 1
fi
if python3 -c 'import PyQt6' 2>/dev/null; then
  ok "PyQt6 presente"
else
  warn "Falta PyQt6. Instálalo con:  sudo dnf install python3-pyqt6"
fi

say "Instalando neko ($MASCOTA)..."
install -Dm755 "$REPO/bin/neko" "$BIN"
ok "Programa en $BIN"

mkdir -p "$(dirname "$CFG")"
[ -f "$CFG" ] || cp "$REPO/neko.toml.example" "$CFG"
python3 - "$CFG" "$MASCOTA" <<'PY'
import re, sys
path, mascota = sys.argv[1:]
s = open(path).read()
linea = f'mascota = "{mascota}"'
existente = re.compile(r'^#?[ \t]*mascota[ \t]*=.*$', re.M)
seccion = re.compile(r'^\[ajustes\][ \t]*$', re.M)
if existente.search(s):
    s = existente.sub(linea, s, count=1)
elif seccion.search(s):
    s = seccion.sub('[ajustes]\n' + linea, s, count=1)
else:
    s = (s.rstrip('\n') + '\n\n' if s.strip() else '') + '[ajustes]\n' + linea + '\n'
open(path, 'w').write(s)
PY
ok "Mascota guardada en $CFG"

install -Dm644 "$REPO/autostart/neko.desktop" "$AUTOSTART"
ok "Autoarranque en $AUTOSTART"

say "Regla de ventana de KWin (sin marco)..."
if command -v kwriteconfig6 >/dev/null 2>&1; then
  awk -v id="[$RULE_ID]" '$0==id{f=1;next} /^\[/{f=0} f && /=/' "$REPO/kwin/kwinrulesrc" |
    while IFS='=' read -r clave valor; do
      kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key "$clave" "$valor"
    done
  orden="$(kreadconfig6 --file kwinrulesrc --group General --key Order)"
  reglas="$(kreadconfig6 --file kwinrulesrc --group General --key rules)"
  if [ -n "$orden" ] || [ -z "$reglas" ]; then
    if [[ ",$orden," != *",$RULE_ID,"* ]]; then
      kwriteconfig6 --file kwinrulesrc --group General --key Order "${orden:+$orden,}$RULE_ID"
    fi
  elif [[ ",$reglas," != *",$RULE_ID,"* ]]; then
    reglas="$reglas,$RULE_ID"
    kwriteconfig6 --file kwinrulesrc --group General --key rules "$reglas"
    kwriteconfig6 --file kwinrulesrc --group General --key count "$(tr ',' '\n' <<<"$reglas" | grep -c .)"
  fi
  [ -n "$QDBUS" ] && "$QDBUS" org.kde.KWin /KWin org.kde.KWin.reconfigure >/dev/null 2>&1 || true
  ok "Regla añadida sin tocar tus otras reglas"
else
  warn "kwriteconfig6 no disponible: importa kwin/kwinrulesrc desde Preferencias → Reglas de ventana"
fi

if [ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ]; then
  detener
  (setsid python3 "$BIN" >/dev/null 2>&1 &)
  ok "neko iniciado"
fi

printf '\n\033[1;35mListo.\033[0m Para cambiar de mascota vuelve a ejecutar \033[1m%s\033[0m\n\n' "$0"
