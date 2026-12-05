// Layout padrão do Saxum — doze decisões transcritas.
//
// Iterar na máquina de teste sem reiniciar a sessão:
//   qdbus6 org.kde.plasmashell /PlasmaShell \
//     org.kde.PlasmaShell.evaluateScript "$(cat org.kde.plasma.desktop-layout.js)"
//
// Exportar o que você montou clicando:
//   qdbus6 org.kde.plasmashell /PlasmaShell \
//     org.kde.PlasmaShell.dumpCurrentLayoutJS

// ─────────────────────────────────────────────────────────────────
// Área de trabalho — item 10
//
// Ícones permitidos, entregues vazios. Widgets travados fica por
// conta do kdeglobals, não daqui.
//
// TODO(validar): confirmar no primeiro boot se o containment que o
// Bazzite entrega é org.kde.plasma.folder (mostra ícones) ou
// desktopcontainment (não mostra). Trocar o tipo de containment não
// se faz por aqui — se vier errado, vai no [Containments] do
// appletsrc, via defaults.
// ─────────────────────────────────────────────────────────────────
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "/usr/share/wallpapers/Saxum/");
}

// ─────────────────────────────────────────────────────────────────
// Painel — itens 1, 2, 3
//
// Estética de dock SEM flutuar. O que faz um dock parecer dock é
// ícone grande, espaçamento folgado e tile arredondado — não o
// descolamento da borda. Mantendo ancorado, os dois cantos
// continuam sendo alvos infinitos, que é o que os itens 2 e 7
// precisam pra conviver.
// ─────────────────────────────────────────────────────────────────
var panel = new Panel;
panel.location  = "bottom";
panel.alignment = "left";     // ícones crescem da esquerda pra direita
panel.height    = 58;         // 44px de ícone + respiro = cara de dock
panel.hiding    = "none";     // padrão; usuário troca pelos Ajustes (item 1)

// ── Esquerda: lançador travado na primeira posição ──
var kickoff = panel.addWidget("org.kde.plasma.kickoff");
kickoff.currentConfigGroup = ["General"];
kickoff.writeConfig("icon", "org.saxum.launcher");

// ── Fixados + abertos — item 4 ──
// Visor saiu daqui de propósito: ícone chamado "Visor" no dock
// contradiz a tese de que o usuário nunca aprende um conceito novo.
// O gerenciamento dele vive dentro do Ajustes Saxum.
// Os fixados são 100% livres: o usuário troca, remove e inclui.
var tasks = panel.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", [
    "applications:firefox.desktop",
    "applications:org.kde.dolphin.desktop",
    "applications:org.saxum.ajustes.desktop",
    "applications:org.kde.discover.desktop"
].join(","));

// ── Empurra o grupo da direita pra borda ──
var spacer = panel.addWidget("org.kde.plasma.panelspacer");
spacer.currentConfigGroup = ["General"];
spacer.writeConfig("expanding", true);

// ── Direita: control center, relógio, mostrar-desktop ──
//
// Item 13 + revisão do item 5. Um botão só, no lugar de rede +
// bluetooth + volume + bateria espalhados pela barra. Estado crítico
// aparece como badge no próprio ícone, como no macOS e no GNOME.
//
// ESTÁGIO 1 (vale hoje, só configuração): usar a bandeja do Plasma
// com TODOS os itens marcados como ocultos. O painel passa a mostrar
// apenas a setinha do expansor, e o popup já contém rede, bluetooth,
// volume e bateria. Interação idêntica, zero código.
//
// ESTÁGIO 2 (produto): trocar por org.saxum.controlcenter, o plasmoid
// próprio — ver files/usr/share/plasma/plasmoids/org.saxum.controlcenter
var tray = panel.addWidget("org.kde.plasma.systemtray");
tray.currentConfigGroup = ["General"];

// SEMPRE VISÍVEL na barra — item 14.
//
// Central de controle consolida CONTROLES. Status que precisa ser
// monitorado passivamente fica à vista. Bateria é o caso claro: é o
// único estado sensível ao tempo e consequente — você precisa saber
// antes dos 5%, e ninguém clica preventivamente pra descobrir.
// macOS e GNOME também mostram bateria permanentemente.
//
// Fica DENTRO da bandeja, em shownItems, e não solto no painel: o
// applet da bandeja se esconde sozinho em máquina sem bateria.
// Solto no painel ele renderiza vazio num desktop.
tray.writeConfig("shownItems", [
    // Item 16 — Wi-Fi: nível de sinal e estado ligado/desligado.
    // Status à vista; escolher rede, VPN e cabo fica na Central.
    // O macOS duplica assim de propósito: barra de menus mostra o
    // sinal, Control Center tem o bloco de Wi-Fi. Relance x controle.
    //
    // TODO(estágio 2): o applet do Plasma é status E gerenciamento no
    // mesmo widget — clicar abre a UI completa de rede, que é
    // justamente o que deveria morar na Central. A versão polida é um
    // org.saxum.wifistatus só-status, delegando o clique pra Central.
    // Stock resolve por ora: o ícone já mostra força de sinal e muda
    // quando o rádio está desligado.
    "org.kde.plasma.networkmanagement",
    "org.kde.plasma.batterymonitor"
].join(","));

// Tudo que é controle vai pro popup — e o que SOBRA no popup passa a
// ser exatamente os indicadores de aplicativo (item 15).
//
// É daí que sai o botão de apps de graça: tirando rede, volume,
// bluetooth e brilho (que foram pra Central) e deixando a bateria
// visível, o que resta no expansor da bandeja são só os SNI que os
// aplicativos registram. O expansor VIRA o botão de apps, sem código.
//
// Limites honestos desta versão:
//   - o ícone é um chevron genérico, não um ícone com significado
//   - o popup é uma GRADE de ícones, não a lista vertical que você
//     pediu; a grade não é configurável na bandeja padrão
//
// A versão de produto é org.saxum.appindicators, com lista vertical
// e NOME do aplicativo ao lado do ícone. Risco a investigar antes de
// prometer: não está claro se um plasmoid de terceiro consegue ler o
// modelo de SNI sem importar org.kde.plasma.private.systemtray —
// "private" significa instável entre versões. Se a única rota for
// patch na bandeja do Plasma, isso é fork, e fork é o que a gente
// decidiu nunca manter.
// TODO(validar): confirmar os ids no systemtray do Bazzite — variam
// conforme quais applets estão instalados. O id da bateria é
// "batterymonitor", não "battery" (já corrigido aqui).
tray.writeConfig("hiddenItems", [
    "org.kde.plasma.notifications",   // item 18 — vai direto no painel
    "org.kde.plasma.bluetooth",
    "org.kde.plasma.volume",
    "org.kde.plasma.brightness",
    "org.kde.plasma.clipboard",
    "org.kde.plasma.devicenotifier",
    "org.kde.plasma.printmanager",
    "org.kde.kdeconnect"
].join(","));
tray.writeConfig("showAllItems", false);

// TODO(captura): a porcentagem ao lado do ícone é config do applet
// aninhado (showPercentage), e applet dentro da bandeja não se
// configura pelo layout.js. Ligue na interface e promova a chave com
// tools/capture-config.sh — ela cai no appletsrc, no containment da
// bandeja.

// ── Ordem definida — item 17 ──
//
//   [apps▾] [wifi] [bateria] [central] [Fri 3 Dec 2026 19:09] [notif] [desktop]
//
// A Central fica à ESQUERDA do relógio — igual macOS e Win11.

// ESTÁGIO 2 — a Central entra exatamente aqui, entre bateria e
// relógio. Descomente quando o plasmoid estiver ligado aos backends;
// hoje é só esqueleto QML e quebraria o painel.
//
// Até lá, o expansor da bandeja acumula TRÊS papéis: botão de apps,
// Central e status. Eles só se separam no estágio 2, quando o
// controlcenter assume rede, bluetooth, volume e brilho e sobra no
// expansor apenas o que os aplicativos registram.
//
// panel.addWidget("org.saxum.controlcenter");

// ── Relógio e calendário — item 20 ──
//
// Formato:  sex 3 dez 2026  19:14   (pt_BR)
//           Fri 3 Dec 2026  19:14   (en)
//
// Idioma é escolhido na instalação, primeiro passo — não há locale
// padrão fixo. O padrão de formato abaixo é o mesmo nos dois casos;
// só as palavras seguem o locale, que é o comportamento desejado.
var clock = panel.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
// TODO(validar): grupo "Appearance" e nomes de chave conferidos via
// tools/capture-config.sh no primeiro boot.
clock.writeConfig("showDate", true);
clock.writeConfig("dateFormat", "custom");
// Valor de partida. A ORDEM correta é reescrita no primeiro login
// por /usr/libexec/saxum-clock-format, que a deriva do d_fmt do
// locale — D-M-A em pt_BR, M-D-A em en_US, A-M-D em ja/zh.
// O layout.js não tem acesso ao locale, daí o script separado.
clock.writeConfig("customDateFormat", "ddd d MMM yyyy");
clock.writeConfig("dateDisplayFormat", "BesideTime");
clock.writeConfig("use24hFormat", 1);
clock.writeConfig("showSeconds", false);

// O popup de calendário ao clicar JÁ É padrão do Plasma: grade do
// mês, navegação, dia de hoje marcado.
//
// Eventos IGNORADOS por ora (decidido): sem Akonadi, sem pontinhos.
// Consequência em cadeia: o botão "abrir o aplicativo de calendário"
// fica adiado junto, porque não existe aplicativo pra ele abrir.
//
// E o botão de configurações de data/hora foi pra Central (item 21).
// Resultado: o popup do relógio é SÓ CALENDÁRIO, sem nenhum botão —
// que é o desenho mais limpo dos que consideramos.

// ── Notificações — item 18 ──
//
// Estágio 1: applet padrão do Plasma. Sino no painel, popup com
// histórico e Não Perturbe. Direto no painel (não na bandeja) pra
// ficar na posição pedida, à esquerda do mostrar-desktop.
//
// ESTÁGIO 2 — org.saxum.notifications: painel alto encostado à
// direita, no modelo da Central de Notificações do macOS.
// Viável: o histórico vem de org.kde.notificationmanager, que é
// módulo QML de verdade do plasma-workspace — diferente do caso dos
// SNI, aqui a API existe e é usável.
//
// RESTRIÇÃO que decide o desenho: plasmoid não aninha plasmoid. Não
// existe como hospedar widgets arbitrários do Plasma dentro deste
// painel. Então "widgets junto das notificações" significa um
// CONJUNTO FECHADO de tiles escritos por nós (calendário, mídia,
// clima) — modelo macOS, não ecossistema KDE. Decisão de produto
// pendente, registrada no README.
panel.addWidget("org.kde.plasma.notifications");

// Item 7: alternador (não minimizador — clica e volta, nada se perde),
// no canto, à direita do relógio.
//
// TODO(largura): o applet dimensiona por conta própria e não aceita
// largura pelo layout.js. Pra ficar mais largo e evidente que o do
// Win11, as duas rotas reais são (a) margem no SVG do tema Plasma ou
// (b) applet próprio org.saxum.showdesktop. Decidir ao ver em tela.
panel.addWidget("org.kde.plasma.showdesktop");
