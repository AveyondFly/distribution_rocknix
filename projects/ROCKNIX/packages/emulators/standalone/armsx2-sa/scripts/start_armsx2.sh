#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later

. /etc/profile

export XDG_CONFIG_HOME=/storage/.config
export SDL_AUDIO_DRIVER=pulseaudio
export QT_QPA_PLATFORM=wayland

settings="${XDG_CONFIG_HOME}/ARMSX2/inis/PCSX2.ini"
mkdir -p "${settings%/*}" /storage/roms/bios/armsx2 /storage/roms/savestates/ps2 || exit 1
if [ ! -f "${settings}" ]; then
  cp /usr/config/ARMSX2/inis/PCSX2.ini "${settings}" || exit 1
fi

set_kill set "armsx2-qt"
if [ -n "${1:-}" ]; then
  exec /usr/share/armsx2-sa/armsx2-qt -bigpicture -fullscreen "${1}"
fi
exec /usr/share/armsx2-sa/armsx2-qt -bigpicture -fullscreen
