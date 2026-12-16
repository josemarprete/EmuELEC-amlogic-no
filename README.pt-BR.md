# EmuELEC – fork Amlogic-no

[English](README.md) | **Português (Brasil)**

[![Versão](https://img.shields.io/github/v/release/josemarprete/EmuELEC-amlogic-no?label=vers%C3%A3o)](https://github.com/josemarprete/EmuELEC-amlogic-no/releases/latest)
[![Licença GPL-2.0](https://shields.io/badge/licen%C3%A7a-GPL2-blue)](licenses/GPL-2.0-only.txt)

Emulação retrô para TV boxes e placas com chip Amlogic.

**Discord:** entre no [servidor do discord](https://discord.com/invite/nUYf23cEZx) para ajuda e novidades.

**Vídeo de instalação** (clique para assistir):

<a href="https://www.youtube.com/watch?v=VjWARO0Yuow"><img src="https://img.youtube.com/vi/VjWARO0Yuow/maxresdefault.jpg" alt="Vídeo de instalação" width="560"></a>

> **Este é um fork não oficial do [EmuELEC](https://github.com/EmuELEC/EmuELEC).** Ele não é afiliado à equipe do EmuELEC nem tem suporte dela. Por favor, não relate a eles problemas deste fork.

O fork é baseado no branch `dev` do EmuELEC e compila o dispositivo `Amlogic-no` (kernel Linux 5.15.153, 64 bits). Ele traz correções para telas pretas, controles, salvamento, RetroAchievements, scrapers, Wi-Fi e Bluetooth, listadas abaixo.

**O EmuELEC é gratuito. Ele não pode ser vendido, nem distribuído junto com aparelhos ou ROMs.** Nenhuma ROM ou BIOS está incluída.

## Download

Baixe as imagens na [versão mais recente](https://github.com/josemarprete/EmuELEC-amlogic-no/releases/latest).

| Imagem | Para usar em | Chip |
|---|---|---|
| `Generic` | **TV boxes** | S905X2, S905Y2, S905X3, S905X4, S905Y4, S905W2, S922X, S928X |
| `Khadas_VIM1S` | Khadas VIM1S | S905Y4 |
| `Khadas_VIM4` | Khadas VIM4 | A311D2 |
| `Odroid_C4` | Odroid C4 | S905X3 |
| `Odroid_N2` | Odroid N2 / N2+ | S922X |
| `Radxa_Zero` | Radxa Zero | S905Y2 |
| `Radxa_Zero2` | Radxa Zero 2 | A311D |
| `Alta` | Libre Computer Alta | A311D |
| `Solitude` | Libre Computer Solitude | S905D3 |

As imagens das placas saem da mesma compilação que a `Generic`, mas não foram testadas.

### Aparelhos testados

A imagem `Generic` foi testada em:

| Chip | Aparelho |
|---|---|
| S905Y4 | Tanix KP1, Izy Play 4K, Hako Pro |
| S905W2 | Aquário STV 3000 Plus |
| S905X2 | Super Console X2 Pro, Mecool KM9 |
| S905X3 | T95 Max Plus, H96 Max X3, Vontar X3 |
| S905X4 | Tanix X4 |
| S922X | Beelink GT King |
| S928X | H96 Max M12 (com `s5_s928x_ugoos_sk1_8g.dtb`) |

Outras boxes com esses chips também devem funcionar, mas podem precisar de outro arquivo de device tree (veja o passo 2 abaixo).

## Instalação

1. Grave a imagem em um cartão SD ou pendrive. O [Raspberry Pi Imager](https://www.raspberrypi.com/software/) aceita o arquivo `.img.gz` diretamente. Isso apaga tudo o que houver no cartão ou pendrive.
2. **Somente na imagem `Generic`:** abra a partição `EMUELEC` no computador. Copie o arquivo do seu aparelho da pasta `device_trees` para a raiz da partição e renomeie para `dtb.img`. Escolha de acordo com o chip e a quantidade de RAM, por exemplo `s4_s905y4_4g.dtb` para um S905Y4 com 4 GB.
3. Ligue a box pelo cartão ou pendrive. A primeira inicialização redimensiona o sistema e cria a partição `EEROMS` para os jogos, formatada em exFAT.
4. Copie seus jogos para a pasta de cada sistema na `EEROMS`. Sistemas com a pasta vazia ficam ocultos.

Para usar outro sistema de arquivos nos jogos, crie um arquivo chamado `ee_fstype` na partição `EMUELEC` antes da primeira inicialização, contendo `vfat`, `ntfs`, `ext4`, `exfat` ou `no` (sem partição separada).

O login SSH é `root` / `emuelec`.

> **Não use a atualização de sistema embutida.** Ela procura versões oficiais do EmuELEC, não as deste fork. Para atualizar, baixe uma nova imagem desta página.

## O que foi alterado e corrigido

### Emuladores
- **PPSSPP (PSP):** corrigida a tela preta com som. O core PPSSPP do libretro também passou a ser incluído.
- **OpenBOR e OpenBORff:** corrigida a tela preta com som.
- **Dolphin (GameCube/Wii):**
  - Os controles agora são mapeados corretamente. Antes, o direcional não funcionava e, em alguns controles, todos os botões ficavam trocados.
  - Salvar em um jogo de Wii não abre mais o menu Home do Wii, o que travava o jogo.
- **Nintendo 64 (standalone):** agora é possível salvar e carregar pelo controle. Apertar L1 + R1 não fecha mais o jogo.
- **FBNeo (standalone):**
  - Agora é possível salvar e carregar pelo controle.
  - Os saves, recordes e configurações de cada jogo agora são realmente guardados.
  - Os jogadores 2 a 4 têm cada um o seu próprio direcional.
- **Instalador do DraStic (Nintendo DS):** não remove mais o melonDS e o DeSmuME.
- **Emuladores padrão:** escolhidos novamente depois dos testes. Todos os outros continuam disponíveis para seleção.

| Sistema | Emulador padrão |
|---|---|
| PSP | PPSSPP (standalone) |
| PlayStation | DuckStation (standalone) |
| Dreamcast, NAOMI, Atomiswave | Flycast (standalone) |
| Nintendo 64 | Mupen64Plus 32 bits (libretro) |
| FinalBurn Neo, Neo Geo | FB Alpha 2012 (libretro) |
| MAME, MVEM, TI-99 | MAME (libretro) |
| Intellivision | FreeIntv (libretro) |

### EmulationStation
- **Skyscraper** adicionado ao menu de scrapers. Funciona com a sua conta normal do ScreenScraper.
- **Screenscraper** funcionando nas imagens disponibilizadas.
- **O scraper ArcadeDB** voltou a funcionar.
- A seleção de emulador mostra **`AUTO (nome)`**, para você saber qual emulador está em uso.

### Sistema
- **RetroAchievements:** voltou a funcionar. Um erro herdado do EmuELEC oficial deixava o recurso desligado em todos os jogos, qualquer que fosse a configuração. A correção também foi [enviada ao EmuELEC oficial](https://github.com/EmuELEC/EmuELEC/pull/1708).
- **Menu RetroAchievements:** mostra seu perfil em vez do erro "Unauthenticated". Se você compilar sua própria imagem, digite sua chave da API web (de retroachievements.org/settings) no novo campo **WEB API KEY**.
- **Pastas de jogos:** todos os sistemas agora têm a pasta criada na primeira inicialização. Faltavam 69, entre elas GameCube, Wii e 3DS.
- **Partição de jogos:** exFAT por padrão, então aceita arquivos maiores que 4 GB e abre no Windows, macOS e Linux.

### Hardware
- **Wi-Fi e Bluetooth MediaTek MT7663:** o firmware está incluído, o driver que travava a inicialização foi bloqueado e o Wi-Fi é tentado de novo se falhar ao ligar.
- **S905X2 / S905Y2 com Wi-Fi Realtek SDIO:** a box não fica mais reiniciando sem parar no logo. O Wi-Fi fica desligado nesses aparelhos.
- **Display frontal e controle remoto IR:** os dois serviços agora iniciam junto com o sistema.

A lista técnica completa (em inglês) está em [documentation/AMLOGIC-NO-CHANGES.md](documentation/AMLOGIC-NO-CHANGES.md).

## Salvar e carregar pelo controle

Segure **Select** ou **Home** e aperte o segundo botão:

| Ação | Nintendo 64 (standalone) | FBNeo (standalone) | Dolphin (GameCube/Wii) |
|---|---|---|---|
| Salvar | R1 | R1 | R2 |
| Carregar | L1 | L1 | L2 |
| Próximo slot | Direcional para cima | – | Direcional para cima/baixo troca o slot |
| Sair | Start | Start | Start |

Nos jogos de Wii, use **Home** como primeiro botão, porque o Select também é o botão **–** do Wii. Para abrir o menu Home do Wii, segure só o Home por um instante.

## Problemas conhecidos

- **S905X2 / S905Y2 com Wi-Fi Realtek SDIO** (por exemplo RTL8821CS): o Wi-Fi não funciona. Use cabo de rede ou um adaptador USB.
- **MT7663:** não conecta em redes de 5 GHz. Em 2,4 GHz funciona, e o Wi-Fi pode levar cerca de 30 segundos para aparecer depois de ligar.
- **Bluetooth Amlogic W1** (box com S905W2): não funciona. Use um adaptador Bluetooth USB.
- **Dolphin:** pesado demais para os chips mais fracos, nos quais os jogos podem travar.
- **Jogos antigos de OpenBOR:** alguns precisam do core `OpenBORff`, escolhido nas opções do jogo.
- **RetroAchievements em jogos de arcade:** alguns fazem login mas não carregam conquistas, porque os cores FB Alpha 2012 e FBNeo não compartilham a memória do jogo (por exemplo, 1944). Os jogos de console funcionam.
- **RetroAchievements no PPSSPP (PSP):** o PPSSPP não segue a configuração global de hardcore e vem com o próprio modo hardcore ligado. Para usar save states, desligue o modo hardcore nas configurações **Tools** (Ferramentas) do PPSSPP.
- **Comandos duplicados, ou segurar um botão não funciona:** verifique se o turbo do controle está desligado.

## Compile você mesmo

No Ubuntu 22.04 (funciona no WSL2), com cerca de 200 GB livres:

```bash
git clone -b amlogic-no https://github.com/josemarprete/EmuELEC-amlogic-no.git
cd EmuELEC-amlogic-no
PROJECT=Amlogic-ce DEVICE=Amlogic-no ARCH=aarch64 DISTRO=EmuELEC make image
```

As imagens ficam em `target/`. Os pacotes xz e u-boot-tools agora baixam de links que funcionam, porque os antigos não respondem mais (pull requests [1705](https://github.com/EmuELEC/EmuELEC/pull/1705) e [1706](https://github.com/EmuELEC/EmuELEC/pull/1706) do Dargor no EmuELEC). Veja o [guia de compilação](documentation/BUILDING.md) (em inglês) para os pacotes necessários e a solução de problemas, e [documentation/FORK.md](documentation/FORK.md) para notas de desenvolvimento.

## Créditos

O EmuELEC é feito pela [equipe do EmuELEC](https://github.com/EmuELEC/EmuELEC), e todo o crédito é dela. Ele é baseado no [CoreELEC](https://github.com/CoreELEC/CoreELEC) e no [Lakka](https://github.com/libretro/Lakka-LibreELEC), com partes do [Batocera](https://github.com/batocera-linux/batocera.linux) e muitos emuladores standalone. Este fork só acrescenta correções ao trabalho deles.

Para o projeto oficial, o fórum e a wiki, acesse [EmuELEC/EmuELEC](https://github.com/EmuELEC/EmuELEC) e [emuelec.org](https://emuelec.org/).

## Licença

Este é um resumo. O texto que vale é o da [versão em inglês](README.md#license).

- O EmuELEC é baseado no CoreELEC e licenciado sob a GPLv2 (os arquivos próprios do EmuELEC, sob GPLv2 ou posterior). As correções em outros projetos seguem a licença de cada projeto.
- O sistema inclui muitos emuladores, bibliotecas e cores não comerciais. Por isso, **não pode ser vendido, nem incluído em produtos comerciais** como TV boxes, aparelhos Android, smart TVs, portáteis, computadores ou placas.
- Os logos, vídeos, imagens e a marca EmuELEC pertencem à equipe do EmuELEC. Podem ser usados em forks totalmente abertos e gratuitos, com os devidos créditos, mas não em aplicações comerciais sem permissão.
