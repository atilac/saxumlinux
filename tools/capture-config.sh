#!/usr/bin/env bash
# capture-config.sh — captura o que você configurou clicando no Plasma.
#
#   ./capture-config.sh before     # antes de tocar em qualquer coisa
#   ...configure seguindo tools/CONFIGURAR.md...
#   ./capture-config.sh after      # diff + layout do painel
#
# A saída é MATÉRIA-PRIMA, não arquivo pronto: vem misturada com
# ruído de sessão (geometria de janela, arquivos recentes, cache).
# Mande o resultado inteiro que eu separo o que vira config oficial.

set -euo pipefail

SNAP="${XDG_CACHE_HOME:-$HOME/.cache}/saxum-capture"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"

# Arquivos que mudam sozinhos e nunca viram config da distro.
NOISE='kactivitymanagerd|_stateconf|statestate|recentlyused|\.lock$|sessionrc|ksmserverrc|kded|baloo|dolphinrc|katerc|partitionmanagerrc|systemmonitor|kglobalaccel|trash|user-dirs|gtkrc|xsettings'

case "${1:-}" in
  before)
    rm -rf "$SNAP/before"; mkdir -p "$SNAP/before"
    cp -a "$CFG/." "$SNAP/before/"
    echo "Foto tirada de $CFG"
    echo "Agora configure seguindo tools/CONFIGURAR.md, depois rode: $0 after"
    ;;

  after)
    [[ -d "$SNAP/before" ]] || { echo "rode '$0 before' primeiro" >&2; exit 1; }
    rm -rf "$SNAP/after"; mkdir -p "$SNAP/after"
    cp -a "$CFG/." "$SNAP/after/"

    OUT="$SNAP/captura.txt"
    {
      echo "###############################################"
      echo "# 1. CHAVES ALTERADAS  (o que interessa)"
      echo "###############################################"
      diff -ru "$SNAP/before" "$SNAP/after" 2>/dev/null \
        | sed "s|$SNAP/||g" \
        | grep -vE "$NOISE" \
        | grep -E '^(\+\+\+|---|@@|[+-][^+-])' \
        | grep -vE '^[+-]\s*$' || echo "(nenhuma)"

      echo
      echo "###############################################"
      echo "# 2. PROVAVELMENTE RUÍDO  (confira, não cole)"
      echo "###############################################"
      diff -rq "$SNAP/before" "$SNAP/after" 2>/dev/null \
        | sed "s|$SNAP/||g" | grep -E "$NOISE" || echo "(nenhum)"

      echo
      echo "###############################################"
      echo "# 3. LAYOUT DO PAINEL  (vai pro layout.js)"
      echo "###############################################"
      if command -v qdbus6 >/dev/null; then
        qdbus6 org.kde.plasmashell /PlasmaShell \
          org.kde.PlasmaShell.dumpCurrentLayoutJS 2>&1 \
          || echo "dumpCurrentLayoutJS indisponível — tente qdbus ou qdbus-qt6"
      else
        echo "qdbus6 não encontrado. Instale: sudo dnf install qt6-qttools"
      fi

      echo
      echo "###############################################"
      echo "# 4. IMMUTABILITY POR CONTAINMENT"
      echo "###############################################"
      grep -nE '^\[Containments\]\[[0-9]+\]|^immutability=|^plugin=' \
        "$CFG/plasma-org.kde.plasma.desktop-appletsrc" 2>/dev/null \
        || echo "(appletsrc não encontrado)"
    } | tee "$OUT"

    echo
    echo ">>> salvo em $OUT — mande este arquivo inteiro"
    ;;

  final)
    # Le o ESTADO FINAL, sem depender de foto previa.
    # Mais confiavel que o diff: mostra tambem as chaves que ja
    # estavam certas por padrao, que um diff nunca revelaria.
    OUT="$SNAP/final.txt"
    mkdir -p "$SNAP"
    {
      for f in kdeglobals plasmashellrc kwinrc \
               plasma-org.kde.plasma.desktop-appletsrc; do
        echo "###############################################"
        echo "# $f"
        echo "###############################################"
        if [[ -f "$CFG/$f" ]]; then
          grep -vE '^\s*$' "$CFG/$f"
        else
          echo "(ausente)"
        fi
        echo
      done

      echo "###############################################"
      echo "# kglobalshortcutsrc  (so atalhos definidos)"
      echo "###############################################"
      # a maior parte do arquivo e "acao=none,none,Descricao" — ruido puro
      grep -vE '=none,none,|^\s*$' "$CFG/kglobalshortcutsrc" 2>/dev/null \
        || echo "(ausente)"

      echo
      echo "###############################################"
      echo "# LAYOUT DO PAINEL"
      echo "###############################################"
      if command -v qdbus6 >/dev/null; then
        qdbus6 org.kde.plasmashell /PlasmaShell \
          org.kde.PlasmaShell.dumpCurrentLayoutJS 2>&1
      else
        echo "qdbus6 ausente: sudo dnf install qt6-qttools"
      fi
    } | tee "$OUT"
    echo
    echo ">>> salvo em $OUT"
    ;;

  *) echo "uso: $0 {before|after|final}" >&2; exit 1 ;;
esac
