# Saxum

Sistema operacional de base imutável com KDE Plasma travado e programas
de Windows abrindo com dois cliques.

- **Saxum** é o sistema: imagem OCI bootável derivada do Bazzite.
- **Visor** é a camada de compatibilidade: `umu-launcher` + `protonfixes`
  por baixo, com um ambiente isolado por aplicativo.

Não é um fork de distro. É um delta por cima de uma imagem existente —
kernel, Mesa, Plasma e Proton continuam sendo mantidos pelo upstream.

## Estado

| Peça | Situação |
|---|---|
| Containerfile, identidade, CI | esqueleto pronto, **nunca buildado** |
| Shell: 21 decisões de produto | **fechadas** — painel, lançador, bandeja, atalhos, travado/livre |
| `layout.js` do painel | transcrito, **nunca executado** |
| Lockdown do Plasma (Kiosk) | escrito, **chave por chave a validar** |
| Atalhos do Windows | escritos, **nomes de ação a confirmar via captura** |
| Handler de `.exe` → Visor | pronto |
| `visor`: ambiente por aplicativo | pronto |
| Central de Controle (item 13) | estágio 1 por config; plasmoid é **esqueleto QML** |
| Bateria sempre visível (item 14) | pronto; `showPercentage` via captura |
| Botão de indicadores de app (item 15) | estágio 1 por config; lista vertical **a investigar** |
| Wi-Fi sempre visível (item 16) | pronto; applet só-status é estágio 2 |
| Ordem do grupo direito (item 17) | pronto |
| Notificações (item 18) | estágio 1 pronto; painel lateral é estágio 2 |
| Painel travado / desktop livre (item 19) | decidido; `immutability` por containment **a verificar** |
| Ícone do lançador | pronto — `org.saxum.launcher`, gerado por `tools/gen-launcher-icon.py` |
| Relógio + calendário (item 20) | formato por locale pronto, **nunca executado**; popup estilizado é estágio 2 |
| Sandbox com bubblewrap | **não feito** — ver TODO em `files/usr/bin/visor` |
| Ajustes Saxum | **não feito** — abriga o gerenciamento do Visor |
| Interface do Visor | só protótipo de design |

Tema padrão: **claro**. Escuro a um clique.

### Decisões resolvidas

**Widgets: fechado ou ecossistema?** Resolvido pelo item 19 — o desktop
hospeda widgets reais do Plasma, livres. Então o painel de notificações
não precisa hospedar nada, e a escolha deixou de existir. E o item 20 tirou o
calendário de lá também — o estágio 2 do item 18 fica só com notificações.

**Locale padrão.** Não existe: o idioma é escolhido na instalação, como
primeiro passo. O Anaconda, que o Bazzite já usa, abre com seleção de
idioma — então isso sai de graça pelo caminho padrão de ISO.

**Eventos no calendário.** Ignorados por ora. Sem Akonadi, sem pontinhos,
sem aplicativo de calendário — e portanto sem o botão que o abriria.

## Build

O build roda no GitHub Actions a cada push e todo dia às 07:00 UTC,
publicando em `ghcr.io/atilac/saxum:stable`. Repositório público torna
CI e registry gratuitos e sem limite.

Localmente (precisa de Linux):

```sh
podman build -t saxum .
```

## Instalar numa máquina

A partir de qualquer Fedora Atomic (Kinoite, Bazzite, Aurora):

```sh
sudo bootc switch ghcr.io/atilac/saxum:stable
sudo systemctl reboot
```

Voltar atrás, se algo quebrar:

```sh
sudo bootc rollback
```

## Validação pendente

Seis chaves foram escritas por dedução e **nunca executadas**. Todas se
resolvem numa sessão com `tools/capture-config.sh` numa máquina real:

1. `showPercentage` da bateria — applet aninhado na bandeja
2. ids dos itens da bandeja (`shownItems` / `hiddenItems`)
3. nomes de ação em `kglobalshortcutsrc`
4. `immutability` por containment — painel travado, desktop livre
5. grupo de config do relógio (`Appearance`)
6. `evaluateScript` encontrar o applet do relógio em `saxum-clock-format`
