#!/bin/bash
# DeepSeek İşçi kurulumu. Tekrar çalıştırmak güvenlidir: mevcut config dosyalarının üzerine yazmaz.
#   ./install.sh                 # kurulum
#   BIN_DIR=~/.local/bin ./install.sh
#   ./install.sh --no-deps       # python/node paketlerini atla
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd -P)"
CONF="$ROOT/config"
DEPS=1
[ "${1:-}" = "--no-deps" ] && DEPS=0

say(){ printf '• %s\n' "$*"; }
need(){ command -v "$1" >/dev/null 2>&1 || { echo "Gerekli: $1 ($2)"; exit 1; }; }

[ "$(uname -s)" = Darwin ] || echo "Uyarı: ds macOS için yazıldı (Keychain, sandbox). Başka sistemde DEEPSEEK_API_KEY ile kısmen çalışır."
need jq "brew install jq"
need python3 "brew install python"

# 1) config/ şablonlardan (varsa dokunma)
mkdir -p "$CONF/skills" "$ROOT/sessions"
for f in settings.json CLAUDE.md mcp.json; do
  if [ -e "$CONF/$f" ]; then say "config/$f zaten var, atlandı"; else cp "$ROOT/templates/$f" "$CONF/$f"; say "config/$f oluşturuldu"; fi
done
if [ -e "$CONF/skills/web-arama" ]; then say "config/skills/web-arama zaten var, atlandı"
else cp -R "$ROOT/templates/skills/web-arama" "$CONF/skills/"; say "web-arama skill'i kopyalandı"; fi

# 2) Bağımlılıklar
if [ "$DEPS" = 1 ]; then
  [ -d "$ROOT/venv" ] || { say "Python venv kuruluyor"; python3 -m venv "$ROOT/venv"; }
  "$ROOT/venv/bin/pip" install -q --upgrade pip
  "$ROOT/venv/bin/pip" install -q -r "$ROOT/requirements.txt"
  say "Python paketleri hazır"
  if command -v npm >/dev/null 2>&1; then
    (cd "$ROOT/node" && npm install --silent --no-audit --no-fund)
    say "Node paketleri hazır"
  else
    say "npm yok, Node paketleri atlandı (docx/pptx üretimi Python ile yine çalışır)"
  fi
fi

# 3) PATH kısayolları
BIN_DIR="${BIN_DIR:-}"
if [ -z "$BIN_DIR" ]; then
  for d in /opt/homebrew/bin /usr/local/bin "$HOME/.local/bin"; do
    [ -d "$d" ] && [ -w "$d" ] && { BIN_DIR="$d"; break; }
  done
fi
if [ -n "$BIN_DIR" ]; then
  mkdir -p "$BIN_DIR"
  ln -sf "$ROOT/bin/ds" "$BIN_DIR/ds"
  ln -sf "$ROOT/bin/ds-anahtar" "$BIN_DIR/ds-anahtar"
  say "ds ve ds-anahtar → $BIN_DIR"
else
  say "Yazılabilir bir PATH klasörü bulunamadı; BIN_DIR=... ./install.sh ile tekrar dene"
fi

# 4) Claude tarafı skill (isteğe bağlı)
SK="$HOME/.claude/skills/deepseek-isci"
if [ -e "$SK" ]; then say "$SK zaten var, atlandı"
else
  printf "Claude Code'a orkestrasyon skill'i kurulsun mu (%s)? [e/H] " "$SK"
  read -r ans || ans=""
  case "$ans" in e|E|y|Y) mkdir -p "$(dirname "$SK")"; cp -R "$ROOT/claude-skill/deepseek-isci" "$SK"; say "skill kuruldu";; *) say "skill atlandı";; esac
fi

command -v claude >/dev/null 2>&1 || [ -n "${DS_CLAUDE:-}" ] || \
  ls -d "$HOME/Library/Application Support/Claude/claude-code/"*/*/claude.app >/dev/null 2>&1 || \
  echo "Uyarı: claude bulunamadı. Claude Code'u kur ya da DS_CLAUDE=/yol/claude ver."

echo
echo "Bitti. Sıradaki adım: ds-anahtar   (DeepSeek API anahtarını Keychain'e kaydeder)"
