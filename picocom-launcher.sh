#!/bin/bash

# ============================================================
# picocom-launcher.sh
# Interactive dialog menu to launch picocom
# ============================================================

BACKTITLE="picocom Serial Terminal Launcher | TVBox Edition"

# --- Check sudo ---
if [ "$EUID" -ne 0 ]; then
    echo "This script must be run as root (sudo)."
    echo "Usage: sudo $0"
    exit 1
fi

# --- Check dependencies ---
MISSING=()
command -v dialog  &>/dev/null || MISSING+=("dialog")
command -v picocom &>/dev/null || MISSING+=("picocom")

if [ ${#MISSING[@]} -gt 0 ]; then
    echo "Error: the following required tools are not installed:"
    for pkg in "${MISSING[@]}"; do
        echo "  - $pkg"
    done
    echo ""
    echo "Please install them before running this script."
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
# KNOWN DEVICES LIST
# ============================================================
ALL_DEVICES=(
    "ttyUSB0"
    "ttyUSB1"
    "ttyUSB2"
    "ttyACM0"
    "ttyACM1"
    "ttyAML0"
    "ttyAML1"
    "ttyS0"
    "ttyS1"
)

# Scan for devices currently present on the system
scan_devices() {
    AVAILABLE_DEVICES=()
    DEVICE_ITEMS=()
    for dev in "${ALL_DEVICES[@]}"; do
        if [ -e "/dev/$dev" ]; then
            AVAILABLE_DEVICES+=("$dev")
            DEVICE_ITEMS+=("$dev" "/dev/$dev")
        fi
    done
}

scan_devices

if [ ${#AVAILABLE_DEVICES[@]} -eq 0 ]; then
    dialog_size 8 55
    dialog \
        --backtitle "$BACKTITLE" \
        --ok-label " OK " \
        --title " Error " \
        --msgbox "\nNo serial devices found on this system.\n\nMake sure your USB-Serial adapter is connected.\n" \
        "${DIALOG_SIZE[@]}"
    clear
    exit 1
fi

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
    dialog_size 28 52
    dialog \
        --backtitle "$BACKTITLE" \
        --ok-label " OK " \
        --title " Device Reference " \
        --msgbox "\

Devices this launcher can recognize
=====================================

ttyUSB0 / ttyUSB1 / ttyUSB2
  USB-Serial adapters (CH340, CP2102, FTDI).
  Most common when using a USB-to-TTL dongle.

ttyACM0 / ttyACM1
  CDC-ACM devices (Arduino, STM32, etc.).
  Shows up when the device acts as a
  virtual COM port over USB.

ttyAML0 / ttyAML1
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

" \
        "${DIALOG_SIZE[@]}"
}

# ============================================================
# HELP: BAUDRATE / SOC REFERENCE
# ============================================================
show_baudrate_help() {
    dialog_size 34 52
    dialog \
        --backtitle "$BACKTITLE" \
        --ok-label " OK " \
        --title " Baudrate / SoC Reference " \
        --msgbox "\

Baudrates this launcher supports
==================================
9600 / 19200 / 38400 / 57600
115200 / 230400 / 460800 / 921600
1500000 / 3000000

==================================
Baudrate reference for TV Boxes

--- AMLOGIC ---
S905 / S905X / S905W / S905D   115200
S905X2 / S905X3 / S912         115200
S922X / A311D                   115200
S905X4                          115200 or 1500000
                                (firmware dependent)

--- ROCKCHIP ---
RK3228 / RK3328                 1500000
RK3399 (vendor firmware)        1500000
RK3399 (ChromeOS / Theobroma)  115200
RK3568 / RK3588                 1500000

--- ALLWINNER ---
A64 / H5 / H6                  115200
H616 / H618                    115200

==================================
If you are unsure which baudrate
to use, look it up before proceeding.
If you see garbage output, try
switching between 115200 and 1500000.

" \
        "${DIALOG_SIZE[@]}"
}

# ============================================================
# MAIN LOOP
# ============================================================
BAUD_ITEMS=()
for baud in "${BAUDRATES[@]}"; do
    BAUD_ITEMS+=("$baud" "bps")
done

STEP="main"

while true; do
    case "$STEP" in

        # ---- MAIN MENU ----
        main)
            dialog_size 14 50 4
            CHOICE=$(dialog \
                --backtitle "$BACKTITLE" \
                --ok-label " Select " \
                --cancel-label " Exit " \
                --title " Main Menu " \
                --menu "\nWelcome! What would you like to do?\n" \
                "${DIALOG_SIZE[@]}" \
                "1" "Start picocom session" \
                "2" "Device reference (help)" \
                "3" "Baudrate / SoC reference (help)" \
                "4" "Exit" \
                3>&1 1>&2 2>&3)

            case $? in
                1|255) clear; exit 0 ;;
            esac

            case "$CHOICE" in
                1) STEP="device" ;;
                2) show_device_help ;;
                3) show_baudrate_help ;;
                4) clear; exit 0 ;;
            esac
            ;;

        # ---- SELECT DEVICE ----
        device)
            scan_devices

            if [ ${#AVAILABLE_DEVICES[@]} -eq 0 ]; then
                dialog_size 9 55
                dialog \
                    --backtitle "$BACKTITLE" \
                    --yes-label " Refresh " \
                    --no-label " Back " \
                    --title " No Devices Found " \
                    --yesno "\nNo serial devices detected right now.\n\nConnect your USB-Serial adapter and select Refresh.\n" \
                    "${DIALOG_SIZE[@]}"

                if [ $? -eq 0 ]; then
                    STEP="device"
                else
                    STEP="main"
                fi
                continue
            fi

            dialog_size 15 55 10
            SELECTED_DEVICE=$(dialog \
                --backtitle "$BACKTITLE" \
                --ok-label " Select " \
                --extra-button \
                --extra-label " Refresh " \
                --cancel-label " Back " \
                --title " Select Serial Device " \
                --menu "\nOnly devices detected on this system are shown:\n" \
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
            dialog_size 18 50 12
            SELECTED_BAUD=$(dialog \
                --backtitle "$BACKTITLE" \
                --ok-label " Select " \
                --cancel-label " Back " \
                --title " Select Baudrate " \
                --menu "\nChoose the baudrate for /dev/$SELECTED_DEVICE:\n" \
                "${DIALOG_SIZE[@]}" \
                "${BAUD_ITEMS[@]}" \
                3>&1 1>&2 2>&3)

            if [ $? -ne 0 ]; then
                STEP="device"
            else
                STEP="confirm"
            fi
            ;;

        # ---- CONFIRM ----
        confirm)
            dialog_size 12 50
            dialog \
                --backtitle "$BACKTITLE" \
                --yes-label " Launch " \
                --no-label " Back " \
                --title " Confirm " \
                --yesno "\
\nReady to launch picocom.\n\
\n\
  Device:    /dev/$SELECTED_DEVICE\n\
  Baudrate:  $SELECTED_BAUD bps\n\
\n\
Launch picocom?\n" \
                "${DIALOG_SIZE[@]}"

            if [ $? -eq 0 ]; then
                STEP="launch"
            else
                STEP="baudrate"
            fi
            ;;

        # ---- LAUNCH ----
        launch)
            clear
            echo "Starting: picocom -b $SELECTED_BAUD /dev/$SELECTED_DEVICE"
            echo "To exit:  Ctrl-A then Ctrl-X"
            echo ""
            sleep 1
            exec picocom -b "$SELECTED_BAUD" "/dev/$SELECTED_DEVICE"
            ;;
    esac
done
