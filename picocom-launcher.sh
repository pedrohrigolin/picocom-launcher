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

# Filter only devices present on the system right now
AVAILABLE_DEVICES=()
for dev in "${ALL_DEVICES[@]}"; do
    if [ -e "/dev/$dev" ]; then
        AVAILABLE_DEVICES+=("$dev")
    fi
done

if [ ${#AVAILABLE_DEVICES[@]} -eq 0 ]; then
    dialog \
        --backtitle "$BACKTITLE" \
        --ok-label " OK " \
        --title " Error " \
        --msgbox "\nNo serial devices found on this system.\n\nMake sure your USB-Serial adapter is connected.\n" \
        8 55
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
        28 52
}

# ============================================================
# HELP: BAUDRATE / SOC REFERENCE
# ============================================================
show_baudrate_help() {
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
        34 52
}

# ============================================================
# MAIN LOOP
# ============================================================
DEVICE_ITEMS=()
for dev in "${AVAILABLE_DEVICES[@]}"; do
    DEVICE_ITEMS+=("$dev" "/dev/$dev")
done

BAUD_ITEMS=()
for baud in "${BAUDRATES[@]}"; do
    BAUD_ITEMS+=("$baud" "bps")
done

STEP="main"

while true; do
    case "$STEP" in

        # ---- MAIN MENU ----
        main)
            CHOICE=$(dialog \
                --backtitle "$BACKTITLE" \
                --ok-label " Select " \
                --cancel-label " Exit " \
                --title " Main Menu " \
                --menu "\nWelcome! What would you like to do?\n" \
                14 50 4 \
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
            SELECTED_DEVICE=$(dialog \
                --backtitle "$BACKTITLE" \
                --ok-label " Select " \
                --cancel-label " Back " \
                --title " Select Serial Device " \
                --menu "\nOnly devices detected on this system are shown:\n" \
                15 55 10 \
                "${DEVICE_ITEMS[@]}" \
                3>&1 1>&2 2>&3)

            if [ $? -ne 0 ]; then
                STEP="main"
            else
                STEP="baudrate"
            fi
            ;;

        # ---- SELECT BAUDRATE ----
        baudrate)
            SELECTED_BAUD=$(dialog \
                --backtitle "$BACKTITLE" \
                --ok-label " Select " \
                --cancel-label " Back " \
                --title " Select Baudrate " \
                --menu "\nChoose the baudrate for /dev/$SELECTED_DEVICE:\n" \
                18 50 12 \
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
                12 50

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
