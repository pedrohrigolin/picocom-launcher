# picocom-launcher

> **Language / Idioma:** [English](README.en.md) | **[🟢 Português]**

Eu uso o picocom constantemente para monitorar o log serial de TV boxes, e vivia esquecendo o baudrate certo para cada SoC ou perdendo tempo pesquisando configurações que uso com frequência. Cansei disso e resolvi criar um pequeno menu interativo com as opções mais comuns já pré-configuradas.

O script foi desenvolvido com a ajuda do Claude (Anthropic) e do Gemini (Google) e revisado por mim. Estou disponibilizando para quem passar pela mesma situação.

---

## O que ele faz

O `picocom-launcher` é um wrapper interativo para o `picocom`. Por baixo dos panos, ele monta e executa o seguinte comando:

```bash
picocom -b <baudrate> /dev/<device>
# ou, no modo com logfile:
picocom -b <baudrate> --logfile <arquivo> /dev/<device>
```

Tudo que o launcher faz é te ajudar a escolher o device serial, o baudrate e, opcionalmente, gravar a sessão em um arquivo de log através de menus, sem precisar decorar ou pesquisar nada. Ele também detecta o idioma do sistema (**Português** ou **Inglês**), ajusta automaticamente o tamanho das janelas ao tamanho do terminal e permite atualizar a lista de dispositivos sem precisar fechar o programa.

---

## Dependências

- `dialog`
- `picocom`

O launcher verifica se ambos estão instalados antes de iniciar e avisa caso algum esteja faltando.

---

## Instalação

**1. Clone o repositório:**

```bash
git clone https://github.com/pedrohrigolin/picocom-launcher.git
cd picocom-launcher
```

**2. Copie o script para o diretório do sistema:**

```bash
sudo cp picocom-launcher.sh /usr/local/bin/picocom-launcher
```

**3. Dê permissão de execução:**

```bash
sudo chmod +x /usr/local/bin/picocom-launcher
```

Pronto. Agora o launcher pode ser chamado de qualquer lugar do sistema.

**4. (Opcional) Instalar o ícone e o atalho no menu de aplicativos:**

```bash
sudo install -Dm644 extras/picocom_launcher.svg /usr/local/share/icons/hicolor/scalable/apps/picocom_launcher.svg
sudo install -Dm644 extras/picocom-launcher.desktop /usr/local/share/applications/picocom-launcher.desktop
sudo gtk-update-icon-cache -f /usr/local/share/icons/hicolor 2>/dev/null || true
sudo update-desktop-database /usr/local/share/applications 2>/dev/null || true
```

---

## Como usar

Execute com sudo de qualquer lugar:

```bash
sudo picocom-launcher
```

O idioma da interface é detectado automaticamente (`pt-BR` ou `en`), mas pode ser forçado via linha de comando:

```bash
sudo picocom-launcher --lang pt
sudo picocom-launcher --lang en
```

Use `picocom-launcher --help` para ver as opções disponíveis.

### Menu principal

Ao iniciar, você verá o menu principal com cinco opções:

- **Iniciar sessão picocom** (*Start picocom session*) — inicia o processo de seleção e abre o picocom
- **Iniciar sessão picocom com logfile** (*Start picocom session with logfile*) — inicia o processo de seleção e grava a saída serial em um arquivo usando `--logfile`
- **Referência de dispositivos (ajuda)** (*Device reference*) — lista todas as famílias de devices que o launcher reconhece com uma breve descrição de cada uma
- **Referência de baudrate / SoC (ajuda)** (*Baudrate / SoC reference*) — lista todos os baudrates disponíveis e uma tabela de referência por SoC (Amlogic, Rockchip, Allwinner)
- **Sair** (*Exit*) — encerra o launcher

### Seleção de device

Exibe apenas os devices seriais detectados dinamicamente no sistema no momento da seleção (`ttyUSB*`, `ttyACM*`, `ttyAML*`, `ttyS0` e `ttyS1`). A lista é atualizada automaticamente toda vez que você entra nessa tela — e, se esquecer de plugar o adaptador antes de abrir o launcher, basta conectar e selecionar **Atualizar** (*Refresh*) sem precisar fechar o programa.

### Seleção de baudrate

Exibe todos os baudrates disponíveis. Use a tabela de referência do menu de ajuda se não souber qual usar para o seu SoC.

### Definir logfile

Exibida apenas ao escolher **Iniciar sessão picocom com logfile**. O campo já vem preenchido com uma sugestão automática (`<device>_<YYYY-MM-DD_HH-MM-SS>.log`):

- **Apenas um nome** (ex.: `boot.log`) — salva em `~/picocom-launcher-logfiles/` (a pasta é criada automaticamente ao iniciar a sessão, já pertencendo ao seu usuário normal e não ao `root`).
- **Caminho completo ou relativo** (ex.: `/home/usuario/logfile.txt` ou `~/Desktop/boot.log`) — valida se o diretório existe e salva no local informado.
- **Resetar** (*Reset*) — restaura a qualquer momento o nome sugerido padrão.

No topo do logfile, o launcher grava automaticamente um cabeçalho com data/horário, device e baudrate da sessão (se o arquivo já existir, o novo log é anexado ao final com um novo cabeçalho).

### Confirmação

Antes de abrir o picocom, é exibida uma tela de confirmação com o device, o baudrate e (quando ativo) o caminho do logfile. Confirme com **Iniciar** (*Launch*) ou volte com **Voltar** (*Back*).

### Navegação

Em qualquer tela de seleção, o botão **Voltar** (*Back*) retorna para a tela anterior sem encerrar o programa. O botão **Sair** (*Exit*) só aparece no menu principal.

### Encerrando o picocom

Dentro do picocom, use:

```
Ctrl-A  →  Ctrl-X
```

---

## Referência de devices

| Device | Quando aparece |
|---|---|
| `ttyUSB*` (`ttyUSB0`, `ttyUSB1`, ...) | Adaptadores USB-Serial (CH340, CP2102, FTDI) |
| `ttyACM*` (`ttyACM0`, `ttyACM1`, ...) | Dispositivos CDC-ACM (Arduino, STM32, etc.) |
| `ttyAML*` (`ttyAML0`, `ttyAML1`, ...) | UART nativa Amlogic Meson (conexão direta nos pinos da placa) |
| `ttyS0` / `ttyS1` | Portas seriais nativas da placa-mãe (legado) |

---

## Referência de baudrates por SoC

| Fabricante | SoC | Baudrate |
|---|---|---|
| Amlogic | S905 / S905X / S905W / S905D | 115200 |
| Amlogic | S905X2 / S905X3 / S912 | 115200 |
| Amlogic | S922X / A311D | 115200 |
| Amlogic | S905X4 | 115200 ou 1500000 (depende do firmware) |
| Rockchip | RK3228 / RK3328 | 1500000 |
| Rockchip | RK3399 (firmware do fabricante) | 1500000 |
| Rockchip | RK3399 (ChromeOS / Theobroma) | 115200 |
| Rockchip | RK3568 / RK3588 | 1500000 |
| Allwinner | A64 / H5 / H6 / H616 / H618 | 115200 |

> Se aparecer caracteres sem sentido no terminal, tente alternar entre 115200 e 1500000.

---

## Licença

Este projeto está licenciado sob a [Licença MIT](LICENSE).
