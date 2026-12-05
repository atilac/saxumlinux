# Como autorar a configuração oficial do Saxum

Você configura o Plasma **clicando**, numa VM descartável. O script
captura o que mudou. Eu transformo em config da distro.

Ninguém adivinha nome de chave. Você clica, o Plasma escreve, a gente lê.

## A bancada

Fedora KDE **aarch64** numa VM no Mac Apple Silicon — VMware Fusion Pro
(gratuito) ou UTM, os dois em modo de virtualização nativa.

Pode parecer errado usar ARM pra um sistema x86-64, mas não é: as chaves
de configuração do Plasma são **idênticas nas duas arquiteturas**. A VM
não vira Saxum, ela é só onde você desenha.

**Clipboard entre Mac e VM não funciona em sessão Wayland** — o
open-vm-tools depende de X11. A saída é entrar por SSH a partir do
Terminal do Mac, e aí copiar e colar volta a ser nativo:

```sh
# na VM, uma vez
sudo systemctl enable --now sshd
ip -4 addr show | grep inet        # o endereco vem sem a mascara /24

# no Mac
ssh usuario@IP-DA-VM
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$(id -u)/bus
```

Esse `export` é obrigatório por conexão: sem ele o script não enxerga a
sessão do Plasma e a seção do layout volta vazia.

Nada a instalar além do git: o script fala com o Plasma via `gdbus`,
que vem com o glib e já está presente. O nome do binário `qdbus` muda
entre distros e versões do Qt, então evitamos depender dele.

Se o hypervisor permitir snapshot, tire um com o sistema limpo — assim
você refaz a captura do zero quantas vezes quiser.

## O ciclo

Configure o desktop clicando, pela lista abaixo. No fim, um comando só:

```sh
cd ~/saxumlinux && git pull && ./tools/capture-config.sh final
```

Ele lê o estado final dos arquivos, sem depender de foto prévia. Mande a
saída inteira. **Não edite nada antes** — o ruído me ajuda a saber o que
descartar.

## A lista

Ordem pensada pra você não ter que voltar em nenhuma tela.

### Barra de tarefas — itens 1, 2, 3, 4, 13..18
Clique direito no painel → Editar painel

O ícone do lançador já foi aplicado por comando; não precisa mexer nele.

- [ ] Altura **58 px**, largura total, **ancorado na borda** (não flutuante)
- [ ] Ocultamento: **sempre visível**
- [ ] Ordem, da esquerda pra direita:
      lançador · tarefas · espaçador expansível ·
      bandeja · relógio · notificações · mostrar-desktop
- [ ] Lançador: **Kickoff**, primeiro à esquerda
- [ ] Tarefas: **Ícones apenas**, crescendo pra direita
- [ ] Fixe só: Firefox · Arquivos · Ajustes do Sistema · Discover
- [ ] Mostrar-desktop: deixe **o mais largo que conseguir**

### Bandeja — itens 5, 14, 16
Clique direito na bandeja → Configurar

- [ ] **Sempre mostrar**: Rede · Bateria
- [ ] **Sempre ocultar**: Bluetooth · Volume · Brilho · Área de
      transferência · Dispositivos removíveis · Impressoras · KDE Connect
- [ ] Na bateria: ligue **mostrar porcentagem**

### Relógio — item 20
Clique direito no relógio → Configurar

- [ ] Data **ao lado** da hora
- [ ] Formato de data: **personalizado** → `ddd d MMM yyyy`
- [ ] **24 horas**, sem segundos

### Aparência — itens 8, 9
Ajustes do Sistema → Aparência

- [ ] Tema global **claro**
- [ ] Estilo de janela e decoração: **Breeze**
- [ ] Botões de janela **à direita** (minimizar, maximizar, fechar)
- [ ] Efeitos da área de trabalho: deixe o padrão e **anote o que mudar**

### Atalhos — item 11
Ajustes do Sistema → Atalhos

- [ ] `Super` → abrir o lançador
- [ ] `Super+E` → Dolphin
- [ ] `Super+D` → mostrar a área de trabalho
- [ ] `Ctrl+Shift+Esc` → Monitor do Sistema
- [ ] `Super+Shift+S` → Spectacle, captura retangular

### Travamento — item 19
- [ ] Deixe os **widgets do painel travados** (sair do modo de edição)
- [ ] Deixe a **área de trabalho destravada** — adicione um widget
      qualquer nela e remova, só pra confirmar que é permitido

Isso é o que resolve a chave mais incerta de todas: eu preciso ver
`immutability` escrito de verdade, em qual containment, pra saber
separar painel travado de desktop livre.

### Não configure
Papel de parede, cor de destaque, fonte, mouse, energia. São livres pro
usuário (item 12) ou irrelevantes — e só virariam ruído na captura.

## O que acontece depois

Da captura saem três coisas:

| Seção | Vira |
|---|---|
| 1. Chaves alteradas | `/etc/xdg/*rc` e `contents/defaults` |
| 3. Layout do painel | `layout.js` do look-and-feel |
| 4. Immutability | a regra painel-travado / desktop-livre |

A seção 2 eu descarto. Ela existe só pra eu não confundir estado de
sessão com decisão de produto.
