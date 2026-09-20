# picocom-launcher

> **Language / Idioma:** [English](README.en.md) | **[🟢 Português]**

Eu uso o picocom constantemente para monitorar o log serial de TV boxes, e vivia esquecendo o baudrate certo para cada SoC ou perdendo tempo pesquisando configurações que uso com frequência. Cansei disso e resolvi criar um pequeno menu interativo com as opções mais comuns já pré-configuradas.

O script foi desenvolvido com a ajuda do Claude (Anthropic) e revisado por mim. Estou disponibilizando para quem passar pela mesma situação.

---

## O que ele faz

O `picocom-launcher` é um wrapper interativo para o `picocom`. Por baixo dos panos, ele monta e executa o seguinte comando:

```bash
picocom -b <baudrate> /dev/<device>
```

Tudo que o launcher faz é te ajudar a escolher o device serial e o baudrate certos através de menus, sem precisar decorar ou pesquisar nada.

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

---

## Como usar

Execute com sudo de qualquer lugar:

```bash
sudo picocom-launcher
```

### Menu principal

Ao iniciar, você verá o menu principal com quatro opções:

- **Start picocom session** — inicia o processo de seleção e abre o picocom
- **Device reference (help)** — lista todos os devices que o launcher reconhece com uma breve descrição de cada um
- **Baudrate / SoC reference (help)** — lista todos os baudrates disponíveis e uma tabela de referência por SoC (Amlogic, Rockchip, Allwinner)
- **Exit** — encerra o launcher

### Seleção de device

Exibe apenas os devices seriais detectados no sistema no momento da execução. Devices não conectados não aparecem na lista.

### Seleção de baudrate

Exibe todos os baudrates disponíveis. Use a tabela de referência do menu de ajuda se não souber qual usar para o seu SoC.

### Confirmação

Antes de abrir o picocom, é exibida uma tela de confirmação com o device e baudrate selecionados. Confirme com **Launch** ou volte com **Back**.

### Navegação

Em qualquer tela de seleção, o botão **Back** volta para a tela anterior sem encerrar o programa. O botão **Exit** só aparece no menu principal.

### Encerrando o picocom

Dentro do picocom, use:

```
Ctrl-A  →  Ctrl-X
```

---

## Referência de devices

| Device | Quando aparece |
|---|---|
| `ttyUSB0` / `ttyUSB1` / `ttyUSB2` | Adaptadores USB-Serial (CH340, CP2102, FTDI) |
| `ttyACM0` / `ttyACM1` | Dispositivos CDC-ACM (Arduino, STM32, etc.) |
| `ttyAML0` / `ttyAML1` | UART nativa Amlogic Meson (conexão direta nos pinos da placa) |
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
