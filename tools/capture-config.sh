#!/usr/bin/env bash
# capture-config.sh — descobre quais chaves do Plasma você mudou.
#
# Rodar NA MÁQUINA DE TESTE, não no Mac.
#
#   ./capture-config.sh before      # antes de mexer em nada
#   ...configure o Plasma clicando na interface...
#   ./capture-config.sh after       # mostra o diff e gera o patch
#
# A saída é a lista exata de arquivo/grupo/chave pra você promover
# pro /etc/xdg do repositório. Serve pra não adivinhar nome de chave:
# você clica na interface e lê o que o Plasma escreveu.

set -euo pipefail

SNAP="${XDG_CACHE_HOME:-$HOME/.cache}/saxum-capture"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"

case "${1:-}" in
  before)
    rm -rf "$SNAP/before"
    mkdir -p "$SNAP/before"
    cp -a "$CFG/." "$SNAP/before/"
    echo "foto tirada. agora configure o Plasma e rode: $0 after"
    ;;

  after)
    [[ -d "$SNAP/before" ]] || { echo "rode '$0 before' primeiro" >&2; exit 1; }
    rm -rf "$SNAP/after"
    mkdir -p "$SNAP/after"
    cp -a "$CFG/." "$SNAP/after/"

    echo "=== arquivos alterados ==="
    diff -rq "$SNAP/before" "$SNAP/after" 2>/dev/null \
      | sed 's|'"$SNAP"'/||g' || true

    echo
    echo "=== chaves alteradas ==="
    diff -ru "$SNAP/before" "$SNAP/after" 2>/dev/null \
      | grep -E '^[+-][^+-]' \
      | grep -vE '^[+-](#|$)' || echo "(nenhuma)"

    echo
    echo "=== layout de painel atual ==="
    echo "Em vez de copiar o appletsrc, exporte o layout como script:"
    echo
    echo "  qdbus6 org.kde.plasmashell /PlasmaShell \\"
    echo "    org.kde.PlasmaShell.dumpCurrentLayoutJS"
    echo
    echo "Cole o resultado no layout.js do pacote look-and-feel."
    echo "Nunca versione plasma-org.kde.plasma.desktop-appletsrc: os"
    echo "números de containment mudam por máquina e por monitor."
    ;;

  *)
    echo "uso: $0 {before|after}" >&2
    exit 1
    ;;
esac
