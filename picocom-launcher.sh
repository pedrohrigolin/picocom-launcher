#!/bin/bash

# ============================================================
# picocom-launcher.sh
# Interactive dialog menu to launch picocom
# ============================================================

# ============================================================
# LANGUAGE DETECTION & CLI ARGUMENTS
# ============================================================
normalize_lang() {
    local raw="${1,,}"
    case "$raw" in
        pt|pt_br|pt-br|pt_pt|pt-pt|pt_*) echo "pt" ;;
        en|en_us|en-us|en_gb|en-gb|en_*) echo "en" ;;
        *) return 1 ;;
    esac
}

detect_lang() {
    local locale="${LC_ALL:-${LC_MESSAGES:-${LANG:-${LANGUAGE:-}}}}"
    locale="${locale%%:*}"
    locale="${locale%%.*}"
    locale="${locale%%@*}"
    case "${locale,,}" in
        pt|pt_*|pt-*) echo "pt" ;;
        *)            echo "en" ;;
    esac
}

UI_LANG=""
SHOW_HELP=0

while [ $# -gt 0 ]; do
    case "$1" in
        -l|--lang)
            if [ -z "${2:-}" ]; then
                echo "Error: missing value for $1 (expected: en or pt)" >&2
                exit 1
            fi
            if ! UI_LANG=$(normalize_lang "$2"); then
                echo "Error: unsupported language '$2' (supported: en, pt)" >&2
                exit 1
            fi
            shift 2
            ;;
        --lang=*)
            if ! UI_LANG=$(normalize_lang "${1#*=}"); then
                echo "Error: unsupported language '${1#*=}' (supported: en, pt)" >&2
                exit 1
            fi
            shift
            ;;
        -h|--help)
            SHOW_HELP=1
            shift
            ;;
        *)
            echo "Error: unknown option '$1' (use --help for usage)" >&2
            exit 1
            ;;
    esac
done

[ -z "$UI_LANG" ] && UI_LANG=$(detect_lang)

# ============================================================
# LOCALIZED STRINGS (en / pt-BR)
# ============================================================
declare -A T

load_strings() {
    case "$UI_LANG" in
        pt)
            T[backtitle]="picocom Serial Terminal Launcher | TVBox Edition"

            T[help_usage]="Uso: sudo $0 [--lang en|pt]"
            T[help_opts]="Opções:\n  -l, --lang <en|pt>   Define o idioma da interface (padrão: automático)\n  -h, --help           Exibe esta ajuda"

            T[err_root]="Este script precisa ser executado como root (sudo)."
            T[err_usage]="Uso: sudo $0"
            T[err_missing]="Erro: as seguintes ferramentas obrigatórias não estão instaladas:"
            T[err_install]="Instale-as antes de executar este script."

            T[btn_ok]=" OK "
            T[btn_select]=" Selecionar "
            T[btn_back]=" Voltar "
            T[btn_exit]=" Sair "
            T[btn_refresh]=" Atualizar "
            T[btn_reset]=" Resetar "
            T[btn_launch]=" Iniciar "

            T[title_error]=" Erro "

            T[title_main]=" Menu Principal "
            T[msg_main]="\nBem-vindo! O que você deseja fazer?\n"
            T[menu_start]="Iniciar sessão picocom"
            T[menu_start_log]="Iniciar sessão picocom com logfile"
            T[menu_dev_help]="Referência de dispositivos (ajuda)"
            T[menu_baud_help]="Referência de baudrate / SoC (ajuda)"
            T[menu_exit]="Sair"

            T[title_no_dev]=" Nenhum Dispositivo Encontrado "
            T[msg_no_dev_now]="\nNenhum dispositivo serial detectado no momento.\n\nConecte o adaptador USB-Serial e selecione Atualizar.\n"

            T[title_device]=" Selecionar Dispositivo Serial "
            T[msg_device]="\nApenas dispositivos detectados no sistema são exibidos:\n"

            T[title_baud]=" Selecionar Baudrate "
            T[msg_baud_prefix]="\nEscolha o baudrate para"

            T[title_logfile]=" Definir Logfile "
            T[msg_logfile]="\nDigite apenas um nome de arquivo para salvar em:\n  ~/picocom-launcher-logfiles/\n\nOu informe um caminho completo (ex.: /home/usuario/log.txt):\n"
            T[msg_log_empty]="\nInforme um nome ou caminho válido para o logfile.\n"
            T[msg_log_is_dir]="\nO caminho informado é um diretório.\nInclua também o nome do arquivo (ex.: /caminho/arquivo.log).\n"
            T[msg_log_no_dir_prefix]="\nO diretório abaixo não existe:\n\n  "
            T[msg_log_no_dir_suffix]="\n\nVerifique o caminho e tente novamente.\n"
            T[err_log_write]="Erro: não foi possível preparar o logfile em:"

            T[title_confirm]=" Confirmar "
            T[msg_confirm_head]="Pronto para iniciar o picocom."
            T[lbl_device]="Dispositivo:"
            T[lbl_baudrate]="Baudrate:   "
            T[lbl_logfile]="Logfile:    "
            T[msg_confirm_ask]="Iniciar o picocom?"

            T[msg_starting]="Iniciando:"
            T[msg_logfile_info]="Logfile:  "
            T[msg_to_exit]="Para sair: Ctrl-A e depois Ctrl-X"

            T[title_dev_help]=" Referência de Dispositivos "
            T[help_dev_body]="
Dispositivos que este launcher reconhece
=========================================

ttyUSB* (ttyUSB0, ttyUSB1, ...)
  Adaptadores USB-Serial (CH340, CP2102, FTDI).
  Mais comum ao usar um dongle USB-para-TTL.

ttyACM* (ttyACM0, ttyACM1, ...)
  Dispositivos CDC-ACM (Arduino, STM32, etc.).
  Aparece quando o dispositivo atua como uma
  porta COM virtual via USB.

ttyAML* (ttyAML0, ttyAML1, ...)
  UART nativa Amlogic Meson.
  Aparece ao conectar diretamente nos pinos
  UART da placa (sem adaptador USB).

ttyS0 / ttyS1
  Portas seriais nativas da placa-mãe (legado).
  Raro em equipamentos modernos.

=========================================
Apenas dispositivos detectados no sistema
são exibidos no menu de seleção.

Se não tiver certeza de qual dispositivo
usar, pesquise antes de prosseguir.
"

            T[title_baud_help]=" Referência de Baudrate / SoC "
            T[help_baud_header]="Baudrates suportados por este launcher"
            T[help_baud_soc_title]="Referência de baudrate para TV Boxes"
            T[help_baud_or]="ou"
            T[help_baud_fw_dep]="(depende do firmware)"
            T[help_baud_vendor_fw]="firmware do fabricante"
            T[help_baud_footer]="Se não tiver certeza de qual baudrate
usar, pesquise antes de prosseguir.
Se aparecer texto corrompido, tente
alternar entre 115200 e 1500000."
            ;;

        *)
            T[backtitle]="picocom Serial Terminal Launcher | TVBox Edition"

            T[help_usage]="Usage: sudo $0 [--lang en|pt]"
            T[help_opts]="Options:\n  -l, --lang <en|pt>   Set interface language (default: auto-detect)\n  -h, --help           Show this help message"

            T[err_root]="This script must be run as root (sudo)."
            T[err_usage]="Usage: sudo $0"
            T[err_missing]="Error: the following required tools are not installed:"
            T[err_install]="Please install them before running this script."

            T[btn_ok]=" OK "
            T[btn_select]=" Select "
            T[btn_back]=" Back "
            T[btn_exit]=" Exit "
            T[btn_refresh]=" Refresh "
            T[btn_reset]=" Reset "
            T[btn_launch]=" Launch "

            T[title_error]=" Error "

            T[title_main]=" Main Menu "
            T[msg_main]="\nWelcome! What would you like to do?\n"
            T[menu_start]="Start picocom session"
            T[menu_start_log]="Start picocom session with logfile"
            T[menu_dev_help]="Device reference (help)"
            T[menu_baud_help]="Baudrate / SoC reference (help)"
            T[menu_exit]="Exit"

            T[title_no_dev]=" No Devices Found "
            T[msg_no_dev_now]="\nNo serial devices detected right now.\n\nConnect your USB-Serial adapter and select Refresh.\n"

            T[title_device]=" Select Serial Device "
            T[msg_device]="\nOnly devices detected on this system are shown:\n"

            T[title_baud]=" Select Baudrate "
            T[msg_baud_prefix]="\nChoose the baudrate for"

            T[title_logfile]=" Set Logfile "
            T[msg_logfile]="\nEnter a file name only to save in:\n  ~/picocom-launcher-logfiles/\n\nOr enter a full path (e.g., /home/user/log.txt):\n"
            T[msg_log_empty]="\nPlease enter a valid file name or path for the logfile.\n"
            T[msg_log_is_dir]="\nThe specified path is a directory.\nPlease include a file name as well (e.g., /path/file.log).\n"
            T[msg_log_no_dir_prefix]="\nThe directory below does not exist:\n\n  "
            T[msg_log_no_dir_suffix]="\n\nCheck the path and try again.\n"
            T[err_log_write]="Error: could not prepare logfile at:"

            T[title_confirm]=" Confirm "
            T[msg_confirm_head]="Ready to launch picocom."
            T[lbl_device]="Device:   "
            T[lbl_baudrate]="Baudrate: "
            T[lbl_logfile]="Logfile:  "
            T[msg_confirm_ask]="Launch picocom?"

            T[msg_starting]="Starting:"
            T[msg_logfile_info]="Logfile:  "
            T[msg_to_exit]="To exit:  Ctrl-A then Ctrl-X"

            T[title_dev_help]=" Device Reference "
            T[help_dev_body]="
Devices this launcher can recognize
=====================================

ttyUSB* (ttyUSB0, ttyUSB1, ...)
  USB-Serial adapters (CH340, CP2102, FTDI).
  Most common when using a USB-to-TTL dongle.

ttyACM* (ttyACM0, ttyACM1, ...)
  CDC-ACM devices (Arduino, STM32, etc.).
  Shows up when the device acts as a
  virtual COM port over USB.

ttyAML* (ttyAML0, ttyAML1, ...)
  Amlogic Meson onboard UART.
  Appears when connecting directly to the
  board's UART pins (not via USB adapter).

ttyS0 / ttyS1
  Native motherboard serial ports (legacy).
  Rare on modern setups.

=====================================
Only devices detected on your system
are shown in the selection menu.

If you are unsure which device to use,
look it up before proceeding.
"

            T[title_baud_help]=" Baudrate / SoC Reference "
            T[help_baud_header]="Baudrates this launcher supports"
            T[help_baud_soc_title]="Baudrate reference for TV Boxes"
            T[help_baud_or]="or"
            T[help_baud_fw_dep]="(firmware dependent)"
            T[help_baud_vendor_fw]="vendor firmware"
            T[help_baud_footer]="If you are unsure which baudrate
to use, look it up before proceeding.
If you see garbage output, try
switching between 115200 and 1500000."
            ;;
    esac
}

load_strings
BACKTITLE="${T[backtitle]}"

if [ "$SHOW_HELP" -eq 1 ]; then
    echo "${T[help_usage]}"
    echo ""
    echo -e "${T[help_opts]}"
    exit 0
fi

# --- Check sudo ---
if [ "$EUID" -ne 0 ]; then
    echo "${T[err_root]}"
    echo "${T[err_usage]}"
    exit 1
fi

# --- Check dependencies ---
MISSING=()
command -v dialog  &>/dev/null || MISSING+=("dialog")
command -v picocom &>/dev/null || MISSING+=("picocom")

if [ ${#MISSING[@]} -gt 0 ]; then
    echo "${T[err_missing]}"
    for pkg in "${MISSING[@]}"; do
        echo "  - $pkg"
    done
    echo ""
    echo "${T[err_install]}"
    exit 1
fi

# ============================================================
# DIALOG SIZING (TERMINAL CLAMP)
# ============================================================
TERMINAL_FALLBACK_ROWS=24
TERMINAL_FALLBACK_COLS=80
DIALOG_MARGIN_ROWS=8
DIALOG_MARGIN_COLS=4
DIALOG_MIN_ROWS=8
DIALOG_MIN_COLS=40

# Measures the terminal and sets TERMINAL_ROWS and TERMINAL_COLS. stty reads the terminal of stdin, and
# /dev/tty covers a stdin that was redirected. A size is accepted only when both numbers are positive
# (a serial console often reports 0 0). When nothing works, the fallback size is set and 1 is returned.
get_terminal_size() {
    local method
    local size
    local rows
    local cols

    for method in stty_stdin stty_tty environment; do
        case "$method" in
            stty_stdin)     size=$(stty size 2>/dev/null) ;;
            stty_tty)       size=$( { stty size < /dev/tty; } 2>/dev/null) ;;
            environment)    size="${LINES:-} ${COLUMNS:-}" ;;
        esac

        read -r rows cols <<< "$size"

        if [[ "$rows" =~ ^[0-9]{1,6}$ && "$cols" =~ ^[0-9]{1,6}$ ]] && [ "$((10#$rows))" -gt 0 ] && [ "$((10#$cols))" -gt 0 ]; then
            TERMINAL_ROWS=$(( 10#$rows ))
            TERMINAL_COLS=$(( 10#$cols ))
            return 0
        fi
    done

    TERMINAL_ROWS=$TERMINAL_FALLBACK_ROWS
    TERMINAL_COLS=$TERMINAL_FALLBACK_COLS
    return 1
}

# Chooses the size of a dialog from the maximum the caller wants and from the size of the terminal.
# The terminal minus a margin (DIALOG_MARGIN_ROWS and DIALOG_MARGIN_COLS) is the largest size a dialog
# gets. Each dimension is decided on its own:
#   - a number that fits is kept; a number that does not fit becomes the size that fits
#   - auto, a missing or an invalid value becomes the size that fits
#   - 0 is passed as it is: dialog sizes that dimension by itself, with no margin
# The optional third value is the height of the list of a menu, checklist or radiolist. When the height
# had to be reduced, the list is reduced in the same proportion (never below 1 line). With auto, the list
# is the height of the dialog minus 8, as in the build script of Armbian; a number is also kept within it
# when the height is auto.
# Arguments: $1 - height; $2 - width; $3 - height of the list (optional).
# Sets DIALOG_SIZE (array): height, width and, when a third value was given, the height of the list.
# Use it as "${DIALOG_SIZE[@]}" right after the call.
dialog_size() {
    local -a requested=("${1:-}" "${2:-}" "${3:-}")
    local -a kind=()
    local -a value=()
    local avail_h
    local avail_w
    local h
    local w
    local l
    local i

    for i in 0 1 2; do
        if [ -z "${requested[i]}" ] || [ "${requested[i]}" = "auto" ]; then
            kind[i]="auto"
        elif [[ "${requested[i]}" =~ ^[0-9]{1,6}$ ]]; then
            value[i]=$(( 10#${requested[i]} ))
            kind[i]="num"
            [ "${value[i]}" -eq 0 ] && kind[i]="zero"
        else
            kind[i]="auto"
        fi
    done

    get_terminal_size

    avail_h=$(( TERMINAL_ROWS - DIALOG_MARGIN_ROWS ))
    avail_w=$(( TERMINAL_COLS - DIALOG_MARGIN_COLS ))

    [ "$avail_h" -lt "$DIALOG_MIN_ROWS" ] && avail_h=$DIALOG_MIN_ROWS
    [ "$avail_w" -lt "$DIALOG_MIN_COLS" ] && avail_w=$DIALOG_MIN_COLS

    case "${kind[0]}" in
        zero)   h=0 ;;
        num)    h=${value[0]}; [ "$h" -gt "$avail_h" ] && h=$avail_h ;;
        *)      h=$avail_h ;;
    esac

    case "${kind[1]}" in
        zero)   w=0 ;;
        num)    w=${value[1]}; [ "$w" -gt "$avail_w" ] && w=$avail_w ;;
        *)      w=$avail_w ;;
    esac

    DIALOG_SIZE=("$h" "$w")

    if [ "$#" -ge 3 ]; then
        case "${kind[2]}" in
            zero)
                l=0
                ;;
            num)
                l=${value[2]}
                if [ "${kind[0]}" = "num" ] && [ "$h" -lt "${value[0]}" ]; then
                    # The height was reduced: the list follows in the same proportion
                    l=$(( l * h / value[0] ))
                elif [ "${kind[0]}" = "auto" ] && [ "$l" -gt $(( h - 8 )) ]; then
                    l=$(( h - 8 ))
                fi
                [ "$l" -lt 1 ] && l=1
                ;;
            *)
                l=0
                if [ "$h" -ne 0 ]; then
                    l=$(( h - 8 ))
                    [ "$l" -lt 1 ] && l=1
                fi
                ;;
        esac

        DIALOG_SIZE+=("$l")
    fi
}

# ============================================================
# DEVICE DETECTION
# ============================================================
# Dynamically scans /dev for USB-Serial, CDC-ACM, and Amlogic UART devices,
# plus legacy ttyS0/ttyS1 (avoiding a wildcard on ttyS* which would list
# up to 32 phantom 8250 ports on x86 Linux).
scan_devices() {
    AVAILABLE_DEVICES=()
    DEVICE_ITEMS=()

    local path dev
    for path in /dev/ttyUSB* /dev/ttyACM* /dev/ttyAML* /dev/ttyS0 /dev/ttyS1; do
        [ -c "$path" ] || continue
        dev="${path#/dev/}"
        [[ "$dev" =~ ^tty(USB|ACM|AML)[0-9]+$ || "$dev" =~ ^ttyS[01]$ ]] || continue

        AVAILABLE_DEVICES+=("$dev")
        DEVICE_ITEMS+=("$dev" "$path")
    done
}

# ============================================================
# BAUDRATES LIST
# ============================================================
BAUDRATES=(
    "9600"
    "19200"
    "38400"
    "57600"
    "115200"
    "230400"
    "460800"
    "921600"
    "1500000"
    "3000000"
)

# ============================================================
# HELP: DEVICE REFERENCE
# ============================================================
show_device_help() {
    dialog_size 28 56
    dialog \
        --backtitle "$BACKTITLE" \
        --ok-label "${T[btn_ok]}" \
        --title "${T[title_dev_help]}" \
        --msgbox "${T[help_dev_body]}" \
        "${DIALOG_SIZE[@]}"
}

# ============================================================
# HELP: BAUDRATE / SOC REFERENCE
# ============================================================
show_baudrate_help() {
    dialog_size 34 56
    dialog \
        --backtitle "$BACKTITLE" \
        --ok-label "${T[btn_ok]}" \
        --title "${T[title_baud_help]}" \
        --msgbox "\

${T[help_baud_header]}
======================================
9600 / 19200 / 38400 / 57600
115200 / 230400 / 460800 / 921600
1500000 / 3000000

======================================
${T[help_baud_soc_title]}

--- AMLOGIC ---
S905 / S905X / S905W / S905D   115200
S905X2 / S905X3 / S912         115200
S922X / A311D                   115200
S905X4                          115200 ${T[help_baud_or]} 1500000
                                ${T[help_baud_fw_dep]}

--- ROCKCHIP ---
RK3228 / RK3328                 1500000
RK3399 (${T[help_baud_vendor_fw]})
                                1500000
RK3399 (ChromeOS / Theobroma)  115200
RK3568 / RK3588                 1500000

--- ALLWINNER ---
A64 / H5 / H6                  115200
H616 / H618                    115200

======================================
${T[help_baud_footer]}

" \
        "${DIALOG_SIZE[@]}"
}

# ============================================================
# LOGFILE HELPERS
# ============================================================
REAL_USER="${SUDO_USER:-${USER:-root}}"
REAL_HOME=$(getent passwd "$REAL_USER" 2>/dev/null | cut -d: -f6)
[ -z "$REAL_HOME" ] && REAL_HOME="${HOME:-/root}"
DEFAULT_LOG_DIR="$REAL_HOME/picocom-launcher-logfiles"

chown_to_real_user() {
    local target="$1"
    if [ -n "${SUDO_USER:-}" ]; then
        local grp
        grp=$(id -gn "$SUDO_USER" 2>/dev/null) || grp="$SUDO_USER"
        chown "$SUDO_USER:$grp" "$target" 2>/dev/null || true
    fi
}

prepare_logfile() {
    local filepath="$1"
    local parent_dir
    local existed_nonempty=0

    parent_dir=$(dirname "$filepath")

    if [ ! -d "$parent_dir" ]; then
        mkdir -p "$parent_dir" || return 1
        chown_to_real_user "$parent_dir"
    fi

    [ -s "$filepath" ] && existed_nonempty=1

    if [ ! -e "$filepath" ]; then
        : > "$filepath" || return 1
        chown_to_real_user "$filepath"
    fi

    {
        [ "$existed_nonempty" -eq 1 ] && echo ""
        echo "# ============================================================"
        echo "# picocom-launcher"
        echo "# Date:     $(date '+%Y-%m-%d %H:%M:%S %z')"
        echo "# Device:   /dev/$SELECTED_DEVICE"
        echo "# Baudrate: $SELECTED_BAUD bps"
        echo "# ============================================================"
        echo ""
    } >> "$filepath" || return 1
}

# ============================================================
# MAIN LOOP
# ============================================================
BAUD_ITEMS=()
for baud in "${BAUDRATES[@]}"; do
    BAUD_ITEMS+=("$baud" "bps")
done

USE_LOGFILE=0
LOGFILE_INPUT=""
LOGFILE_PATH=""
STEP="main"

while true; do
    case "$STEP" in

        # ---- MAIN MENU ----
        main)
            dialog_size 15 62 5
            CHOICE=$(dialog \
                --backtitle "$BACKTITLE" \
                --ok-label "${T[btn_select]}" \
                --cancel-label "${T[btn_exit]}" \
                --title "${T[title_main]}" \
                --menu "${T[msg_main]}" \
                "${DIALOG_SIZE[@]}" \
                "1" "${T[menu_start]}" \
                "2" "${T[menu_start_log]}" \
                "3" "${T[menu_dev_help]}" \
                "4" "${T[menu_baud_help]}" \
                "5" "${T[menu_exit]}" \
                3>&1 1>&2 2>&3)

            case $? in
                1|255) clear; exit 0 ;;
            esac

            case "$CHOICE" in
                1) USE_LOGFILE=0; LOGFILE_PATH=""; STEP="device" ;;
                2) USE_LOGFILE=1; LOGFILE_INPUT=""; LOGFILE_PATH=""; STEP="device" ;;
                3) show_device_help ;;
                4) show_baudrate_help ;;
                5) clear; exit 0 ;;
            esac
            ;;

        # ---- SELECT DEVICE ----
        device)
            scan_devices

            if [ ${#AVAILABLE_DEVICES[@]} -eq 0 ]; then
                dialog_size 9 58
                dialog \
                    --backtitle "$BACKTITLE" \
                    --yes-label "${T[btn_refresh]}" \
                    --no-label "${T[btn_back]}" \
                    --title "${T[title_no_dev]}" \
                    --yesno "${T[msg_no_dev_now]}" \
                    "${DIALOG_SIZE[@]}"

                if [ $? -eq 0 ]; then
                    STEP="device"
                else
                    STEP="main"
                fi
                continue
            fi

            dialog_size 15 60 10
            SELECTED_DEVICE=$(dialog \
                --backtitle "$BACKTITLE" \
                --ok-label "${T[btn_select]}" \
                --extra-button \
                --extra-label "${T[btn_refresh]}" \
                --cancel-label "${T[btn_back]}" \
                --title "${T[title_device]}" \
                --menu "${T[msg_device]}" \
                "${DIALOG_SIZE[@]}" \
                "${DEVICE_ITEMS[@]}" \
                3>&1 1>&2 2>&3)

            case $? in
                0) STEP="baudrate" ;;
                3) STEP="device" ;;
                *) STEP="main" ;;
            esac
            ;;

        # ---- SELECT BAUDRATE ----
        baudrate)
            dialog_size 18 56 12
            SELECTED_BAUD=$(dialog \
                --backtitle "$BACKTITLE" \
                --ok-label "${T[btn_select]}" \
                --cancel-label "${T[btn_back]}" \
                --title "${T[title_baud]}" \
                --menu "${T[msg_baud_prefix]} /dev/$SELECTED_DEVICE:\n" \
                "${DIALOG_SIZE[@]}" \
                "${BAUD_ITEMS[@]}" \
                3>&1 1>&2 2>&3)

            if [ $? -ne 0 ]; then
                STEP="device"
            elif [ "$USE_LOGFILE" -eq 1 ]; then
                STEP="logfile"
            else
                STEP="confirm"
            fi
            ;;

        # ---- SET LOGFILE ----
        logfile)
            [ -z "$LOGFILE_INPUT" ] && LOGFILE_INPUT="${SELECTED_DEVICE}_$(date +%Y-%m-%d_%H-%M-%S).log"

            dialog_size 14 66
            RAW_INPUT=$(dialog \
                --backtitle "$BACKTITLE" \
                --ok-label "${T[btn_select]}" \
                --extra-button \
                --extra-label "${T[btn_reset]}" \
                --cancel-label "${T[btn_back]}" \
                --title "${T[title_logfile]}" \
                --inputbox "${T[msg_logfile]}" \
                "${DIALOG_SIZE[@]}" \
                "$LOGFILE_INPUT" \
                3>&1 1>&2 2>&3)

            case $? in
                0) ;;
                3) LOGFILE_INPUT=""; continue ;;
                *) STEP="baudrate"; continue ;;
            esac

            # Trim leading and trailing whitespace
            RAW_INPUT="${RAW_INPUT#"${RAW_INPUT%%[![:space:]]*}"}"
            RAW_INPUT="${RAW_INPUT%"${RAW_INPUT##*[![:space:]]}"}"
            LOGFILE_INPUT="$RAW_INPUT"

            if [ -z "$RAW_INPUT" ]; then
                dialog_size 8 56
                dialog \
                    --backtitle "$BACKTITLE" \
                    --ok-label "${T[btn_ok]}" \
                    --title "${T[title_error]}" \
                    --msgbox "${T[msg_log_empty]}" \
                    "${DIALOG_SIZE[@]}"
                continue
            fi

            if [[ "$RAW_INPUT" == */ ]] || [ "$RAW_INPUT" = "~" ]; then
                dialog_size 9 62
                dialog \
                    --backtitle "$BACKTITLE" \
                    --ok-label "${T[btn_ok]}" \
                    --title "${T[title_error]}" \
                    --msgbox "${T[msg_log_is_dir]}" \
                    "${DIALOG_SIZE[@]}"
                continue
            fi

            case "$RAW_INPUT" in
                \~/*) LOGFILE_PATH="$REAL_HOME/${RAW_INPUT#\~/}" ;;
                /*)   LOGFILE_PATH="$RAW_INPUT" ;;
                ./*|../*)
                    LOGFILE_PATH=$(realpath -m "$RAW_INPUT" 2>/dev/null || echo "$PWD/$RAW_INPUT")
                    ;;
                *)    LOGFILE_PATH="$DEFAULT_LOG_DIR/$RAW_INPUT" ;;
            esac

            if [ -d "$LOGFILE_PATH" ]; then
                dialog_size 9 62
                dialog \
                    --backtitle "$BACKTITLE" \
                    --ok-label "${T[btn_ok]}" \
                    --title "${T[title_error]}" \
                    --msgbox "${T[msg_log_is_dir]}" \
                    "${DIALOG_SIZE[@]}"
                continue
            fi

            LOGFILE_DIR=$(dirname "$LOGFILE_PATH")
            if [ "$LOGFILE_DIR" != "$DEFAULT_LOG_DIR" ] && [ ! -d "$LOGFILE_DIR" ]; then
                dialog_size 11 64
                dialog \
                    --backtitle "$BACKTITLE" \
                    --ok-label "${T[btn_ok]}" \
                    --title "${T[title_error]}" \
                    --msgbox "${T[msg_log_no_dir_prefix]}${LOGFILE_DIR}${T[msg_log_no_dir_suffix]}" \
                    "${DIALOG_SIZE[@]}"
                continue
            fi

            STEP="confirm"
            ;;

        # ---- CONFIRM ----
        confirm)
            if [ "$USE_LOGFILE" -eq 1 ]; then
                dialog_size 13 68
                CONFIRM_BODY="\
\n${T[msg_confirm_head]}\n\
\n\
  ${T[lbl_device]} /dev/$SELECTED_DEVICE\n\
  ${T[lbl_baudrate]} $SELECTED_BAUD bps\n\
  ${T[lbl_logfile]} $LOGFILE_PATH\n\
\n\
${T[msg_confirm_ask]}\n"
            else
                dialog_size 12 52
                CONFIRM_BODY="\
\n${T[msg_confirm_head]}\n\
\n\
  ${T[lbl_device]} /dev/$SELECTED_DEVICE\n\
  ${T[lbl_baudrate]} $SELECTED_BAUD bps\n\
\n\
${T[msg_confirm_ask]}\n"
            fi

            dialog \
                --backtitle "$BACKTITLE" \
                --yes-label "${T[btn_launch]}" \
                --no-label "${T[btn_back]}" \
                --title "${T[title_confirm]}" \
                --yesno "$CONFIRM_BODY" \
                "${DIALOG_SIZE[@]}"

            if [ $? -eq 0 ]; then
                STEP="launch"
            elif [ "$USE_LOGFILE" -eq 1 ]; then
                STEP="logfile"
            else
                STEP="baudrate"
            fi
            ;;

        # ---- LAUNCH ----
        launch)
            clear
            if [ "$USE_LOGFILE" -eq 1 ]; then
                if ! prepare_logfile "$LOGFILE_PATH"; then
                    echo "${T[err_log_write]} $LOGFILE_PATH" >&2
                    exit 1
                fi
                echo "${T[msg_starting]} picocom -b $SELECTED_BAUD --logfile $LOGFILE_PATH /dev/$SELECTED_DEVICE"
                echo "${T[msg_logfile_info]} $LOGFILE_PATH"
                echo "${T[msg_to_exit]}"
                echo ""
                sleep 1
                exec picocom -b "$SELECTED_BAUD" --logfile "$LOGFILE_PATH" "/dev/$SELECTED_DEVICE"
            else
                echo "${T[msg_starting]} picocom -b $SELECTED_BAUD /dev/$SELECTED_DEVICE"
                echo "${T[msg_to_exit]}"
                echo ""
                sleep 1
                exec picocom -b "$SELECTED_BAUD" "/dev/$SELECTED_DEVICE"
            fi
            ;;
    esac
done
