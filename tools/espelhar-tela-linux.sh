#!/bin/sh
# Baixa o scrcpy (uma vez), confere o SHA-256 e espelha a tela do telefone.
# Uso: ./tools/espelhar-tela-linux.sh [opcoes extras do scrcpy]
set -eu

VERSAO=5.2
SHA256=b5a13b73dd82d39dd2816b68e28c2f1ef8944d116b29b21b7f0ffd4cda174a9d
NOME="scrcpy-linux-x86_64-v$VERSAO"
BASE="${XDG_DATA_HOME:-$HOME/.local/share}/scrcpy"

if [ "$(uname -m)" != x86_64 ]; then
    echo "Este binario serve apenas para x86_64. Veja docs/espelhar-tela-linux.md." >&2
    exit 1
fi

if [ ! -x "$BASE/$NOME/scrcpy" ]; then
    mkdir -p "$BASE"
    TMP=$(mktemp -d)
    trap 'rm -rf "$TMP"' EXIT
    wget -O "$TMP/$NOME.tar.gz" \
        "https://github.com/Genymobile/scrcpy/releases/download/v$VERSAO/$NOME.tar.gz"
    echo "$SHA256  $TMP/$NOME.tar.gz" | sha256sum -c -
    tar -xzf "$TMP/$NOME.tar.gz" -C "$BASE"
fi

"$BASE/$NOME/adb" devices
exec "$BASE/$NOME/scrcpy" --stay-awake --turn-screen-off "$@"
