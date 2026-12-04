# Saxum — base imutável derivada do Bazzite.
#
# Build local (precisa de Linux):  podman build -t saxum .
# Instalar numa máquina já Fedora: sudo bootc switch ghcr.io/atilac/saxum:stable
#
# Nada aqui é um fork: o Bazzite continua carregando kernel, Mesa, Plasma
# e Proton. Este arquivo é só o delta do Saxum.

FROM ghcr.io/ublue-os/bazzite:stable

ARG SAXUM_VERSION="0.1.0-dev"

# ─────────────────────────────────────────────────────────────────
# 1. Identidade
#
# ID fica "fedora" de propósito. dnf, ostree, bootc e vários scripts
# de terceiros ramificam nesse valor; trocar quebra coisas sutis.
# Só muda o que o usuário vê.
# ─────────────────────────────────────────────────────────────────
RUN sed -i \
      -e 's|^NAME=.*|NAME="Saxum"|' \
      -e "s|^PRETTY_NAME=.*|PRETTY_NAME=\"Saxum ${SAXUM_VERSION}\"|" \
      -e 's|^VARIANT=.*|VARIANT="Saxum"|' \
      -e 's|^VARIANT_ID=.*|VARIANT_ID=saxum|' \
      -e 's|^HOME_URL=.*|HOME_URL="https://github.com/atilac/saxumlinux"|' \
      /usr/lib/os-release

# ─────────────────────────────────────────────────────────────────
# 2. Arquivos do Saxum: lockdown do Plasma, Visor, handler de .exe
# ─────────────────────────────────────────────────────────────────
COPY files/ /

RUN chmod 0755 /usr/bin/visor

# ─────────────────────────────────────────────────────────────────
# 3. Motor do Visor
#
# O Bazzite normalmente já traz o umu-launcher. Se o build falhar
# aqui, habilite o COPR do umu antes desta linha.
# ─────────────────────────────────────────────────────────────────
RUN command -v umu-run >/dev/null 2>&1 || dnf install -y umu-launcher

# ─────────────────────────────────────────────────────────────────
# 4. OPCIONAL — esconder a cara de "console de jogos" do Bazzite.
#
# Descomente conforme você decidir o quanto o Saxum é gamer.
# Esconder != remover: o Steam continua instalado e funcional,
# só sai do menu e deixa de ser a identidade do sistema.
# ─────────────────────────────────────────────────────────────────
# RUN for d in steam lutris net.davidotek.pupgui2 com.github.Matoking.protontricks; do \
#       f="/usr/share/applications/$d.desktop"; \
#       [ -f "$f" ] && echo "NoDisplay=true" >> "$f"; \
#     done; true

# ─────────────────────────────────────────────────────────────────
# 5. Fechamento
#
# "ostree container commit" NÃO entra aqui. Ele é o comando legado da
# era rpm-ostree e falha nesta imagem com "Not in an ostree-based
# container environment" — confirmado no build 47441927512. Muito
# tutorial de imagem bootc ainda manda rodar; é instrução velha.
#
# "bootc container lint" é o substituto e passa. Fica como porteiro
# de verdade: se a imagem não for bootável, o build quebra aqui em
# vez de quebrar na máquina de alguém.
# ─────────────────────────────────────────────────────────────────
RUN dnf clean all \
 && rm -rf /var/cache/* /var/lib/dnf /tmp/* \
 && bootc container lint
