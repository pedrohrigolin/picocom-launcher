# picocom-launcher

> **Language / Idioma:** **[🟢 English]** | [Português](README.md)

I constantly use picocom to monitor the serial log of TV boxes, and I kept forgetting the right baudrate for each SoC or wasting time looking up settings I use all the time. I got tired of it and decided to create a small interactive menu with the most common options already pre-configured.

The script was developed with the help of Claude (Anthropic) and Gemini (Google) and reviewed by me. I'm making it available for anyone who finds themselves in the same situation.

---

## What it does

`picocom-launcher` is an interactive wrapper for `picocom`. Under the hood, it assembles and runs the following command:

```bash
picocom -b <baudrate> /dev/<device>
# or, when logging is enabled:
picocom -b <baudrate> --logfile <file> /dev/<device>
```

All the launcher does is help you pick the right serial device, baudrate, and optionally record the session to a log file through menus, without having to memorize or look anything up. It also auto-detects the system language (**English** or **Portuguese**), automatically adapts dialog dimensions to fit your terminal size, and lets you refresh the device list without closing the launcher.

---

## Dependencies

- `dialog`
- `picocom`

The launcher checks whether both are installed before starting and warns you if anything is missing.

---

## Installation

**1. Clone the repository:**

```bash
git clone https://github.com/pedrohrigolin/picocom-launcher.git
cd picocom-launcher
```

**2. Copy the script to the system directory:**

```bash
sudo cp picocom-launcher.sh /usr/local/bin/picocom-launcher
```

**3. Make it executable:**

```bash
sudo chmod +x /usr/local/bin/picocom-launcher
```

That's it. The launcher can now be called from anywhere on the system.

**4. (Optional) Install the icon and desktop menu shortcut:**

```bash
sudo install -Dm644 extras/picocom_launcher.svg /usr/local/share/icons/hicolor/scalable/apps/picocom_launcher.svg
sudo install -Dm644 extras/picocom-launcher.desktop /usr/local/share/applications/picocom-launcher.desktop
sudo gtk-update-icon-cache -f /usr/local/share/icons/hicolor 2>/dev/null || true
sudo update-desktop-database /usr/local/share/applications 2>/dev/null || true
```

---

## How to use

Run with sudo from anywhere:

```bash
sudo picocom-launcher
```

The interface language is auto-detected (`en` or `pt-BR`), and can also be overridden via CLI:

```bash
sudo picocom-launcher --lang en
sudo picocom-launcher --lang pt
```

Run `picocom-launcher --help` to see all available options.

### Main menu

On startup, you'll see the main menu with five options:

- **Start picocom session** — begins the selection process and opens picocom
- **Start picocom session with logfile** — begins the selection process and records serial output to a file using `--logfile`
- **Device reference (help)** — lists all devices the launcher can recognize with a brief description of each
- **Baudrate / SoC reference (help)** — lists all available baudrates and a reference table by SoC (Amlogic, Rockchip, Allwinner)
- **Exit** — closes the launcher

### Device selection

Shows only the serial devices dynamically detected on the system at the time of selection (`ttyUSB*`, `ttyACM*`, `ttyAML*`, `ttyS0`, and `ttyS1`). The list is rescanned automatically every time you enter this screen — if you forgot to plug in your adapter before opening the launcher, just connect it and select **Refresh** without having to close and reopen the program.

### Baudrate selection

Shows all available baudrates. Use the reference table in the help menu if you're unsure which one to use for your SoC.

### Setting the logfile

Shown only when choosing **Start picocom session with logfile**. The field is pre-filled with a suggested name (`<device>_<YYYY-MM-DD_HH-MM-SS>.log`):

- **File name only** (e.g., `boot.log`) — saved in `~/picocom-launcher-logfiles/` (the folder is created automatically on launch and owned by your regular user rather than `root`).
- **Full or relative path** (e.g., `/home/user/logfile.txt` or `~/Desktop/boot.log`) — validates that the target directory exists and saves there.
- **Reset** — restores the default suggested file name at any time.

At the top of the logfile, the launcher automatically writes a session header with the date/time, device, and baudrate (if the file already exists, the new session is appended with a fresh header).

### Confirmation

Before opening picocom, a confirmation screen is shown with the selected device, baudrate, and (when enabled) logfile path. Confirm with **Launch** or go back with **Back**.

### Navigation

On any selection screen, the **Back** button returns to the previous screen without closing the program. The **Exit** button only appears in the main menu.

### Exiting picocom

Inside picocom, use:

```
Ctrl-A  →  Ctrl-X
```

---

## Device reference

| Device | When it appears |
|---|---|
| `ttyUSB*` (`ttyUSB0`, `ttyUSB1`, ...) | USB-Serial adapters (CH340, CP2102, FTDI) |
| `ttyACM*` (`ttyACM0`, `ttyACM1`, ...) | CDC-ACM devices (Arduino, STM32, etc.) |
| `ttyAML*` (`ttyAML0`, `ttyAML1`, ...) | Amlogic Meson onboard UART (direct connection to board pins) |
| `ttyS0` / `ttyS1` | Native motherboard serial ports (legacy) |

---

## Baudrate reference by SoC

| Manufacturer | SoC | Baudrate |
|---|---|---|
| Amlogic | S905 / S905X / S905W / S905D | 115200 |
| Amlogic | S905X2 / S905X3 / S912 | 115200 |
| Amlogic | S922X / A311D | 115200 |
| Amlogic | S905X4 | 115200 or 1500000 (firmware dependent) |
| Rockchip | RK3228 / RK3328 | 1500000 |
| Rockchip | RK3399 (vendor firmware) | 1500000 |
| Rockchip | RK3399 (ChromeOS / Theobroma) | 115200 |
| Rockchip | RK3568 / RK3588 | 1500000 |
| Allwinner | A64 / H5 / H6 / H616 / H618 | 115200 |

> If you see garbage output in the terminal, try switching between 115200 and 1500000.

---

## License

This project is licensed under the [MIT License](LICENSE).
