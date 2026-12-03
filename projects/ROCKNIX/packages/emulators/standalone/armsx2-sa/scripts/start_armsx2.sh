#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later

. /etc/profile

export XDG_CONFIG_HOME=/storage/.config
export SDL_AUDIO_DRIVER=pulseaudio
export QT_QPA_PLATFORM=wayland

config_dir="${XDG_CONFIG_HOME}/ARMSX2"
settings="${config_dir}/inis/PCSX2.ini"
mkdir -p "${settings%/*}" /storage/roms/bios/armsx2 /storage/roms/savestates/ps2 || exit 1
if [ ! -f "${settings}" ]; then
  cp /usr/config/ARMSX2/inis/PCSX2.ini "${settings}" || exit 1
fi

# Reuse the image's CJK font for the Simplified Chinese OSD.
system_font=/usr/share/fonts/TTF/DejaVuSansMono.ttf
cjk_font="${config_dir}/resources/fonts/NotoSansSC-Regular.ttf"
if [ -s "${system_font}" ] && [ ! -s "${cjk_font}" ]; then
  mkdir -p "${cjk_font%/*}" && ln -sfnT "${system_font}" "${cjk_font}"
fi

# Register bundled drivers on first launch after installation or an image update.
if [ -c /dev/mali0 ]; then
  drivers_dir="${config_dir}/drivers"
  for pack in /usr/share/armsx2-sa/drivers/malisx2-v*; do
    [ -f "${pack}/meta.json" ] || continue
    dest="${drivers_dir}/${pack##*/}"
    [ -e "${dest}" ] || [ -L "${dest}" ] || (
      mkdir -p "${drivers_dir}" || exit 1
      stage=$(mktemp -d "${drivers_dir}/.bundled-malisx2.XXXXXX") || exit 1
      trap 'rm -rf -- "${stage}"' EXIT
      cp -R "${pack}/." "${stage}/" && chmod 755 "${stage}" && mv -nT "${stage}" "${dest}"
    ) || echo "Could not install bundled ARMSX2 driver ${pack##*/}" >&2
  done
fi

set_kill set "armsx2-qt"
if [ -n "${1:-}" ]; then
  exec /usr/share/armsx2-sa/armsx2-qt -bigpicture -fullscreen "${1}"
fi
exec /usr/share/armsx2-sa/armsx2-qt -bigpicture -fullscreen
