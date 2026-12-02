#!/bin/bash

# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2021-present Shanti Gilbert (https://github.com/shantigilbert)
# Copyright (C) 2023 JELOS (https://github.com/JustEnoughLinuxOS)

# Source predefined functions and variables
. /etc/profile
set_kill set "-9 yabasanshiro"

ROM_DIR="/storage/roms/saturn/yabasanshiro"
CONFIG_DIR="/storage/.config/yabasanshiro"
SOURCE_DIR="/usr/config/yabasanshiro"
BIOS_BACKUP="/storage/roms/bios/yabasanshiro"
SAVESTATE_DIR="/storage/roms/savestates/saturn/yabasanshiro/"

if [ ! -d "${ROM_DIR}" ]
then
  mkdir -p "${ROM_DIR}"
fi

if [ ! -d "${BIOS_BACKUP}" ]
then
  mkdir -p "${BIOS_BACKUP}"
fi

if [ ! -d "${CONFIG_DIR}" ]
then
  mkdir -p "${CONFIG_DIR}"
fi

if [ ! -d "${SAVESTATE_DIR}" ]
then
  mkdir -p "${SAVESTATE_DIR}"
fi

if [ ! -e "${CONFIG_DIR}/input.cfg" ]
then
  INPUT_SETUP="/usr/bin/yabasanshiro-input-setup.sh"
  for candidate in \
    /usr/bin/yabasanshiro-input-setup.sh \
    /storage/.local/bin/yabasanshiro-input-setup.sh \
    /storage/yabasanshiro-input-setup.sh
  do
    if [ -x "${candidate}" ]; then
      INPUT_SETUP="${candidate}"
      break
    fi
  done

  if [ -x "${INPUT_SETUP}" ]; then
    "${INPUT_SETUP}" --quiet
  fi
fi

BIOS_ARGS=()
GAME="${1##*/}"
PLATFORM="${2##*/}"
if [ "$(get_setting use_hlebios "${PLATFORM}" "${GAME}")" = 1 ]; then
  for name in saturn_bios.bin sega_101.bin mpr-17933.bin mpr-18811-mx.ic1 mpr-19367-mx.ic1; do
    BIOS=$(find -L /storage/roms/bios -type f -name "${name}" -print -quit 2>/dev/null)
    if [ -n "${BIOS}" ]; then
      BIOS_ARGS=(-b "${BIOS}")
      break
    fi
  done
fi

# Pirry creates a config for the first disc when launching a playlist.
if [[ "${GAME,,}" != *.m3u ]]; then
  GAME_CONFIG="${CONFIG_DIR}/${GAME%.*}.config"
  if [ ! -e "${GAME_CONFIG}" ] && [ ! -e "${CONFIG_DIR}/${GAME}.config" ]; then
    cp -f "${SOURCE_DIR}/.config" "${GAME_CONFIG}"
  fi
fi

#Set the cores to use
CORES=$(get_setting "cores" "${PLATFORM}" "${GAME}")
if [ "${CORES}" = "little" ]
then
  EMUPERF="${SLOW_CORES}"
elif [ "${CORES}" = "big" ]
then
  EMUPERF="${FAST_CORES}"
else
  ### All..
  unset EMUPERF
fi

{
  printf 'Command: yabasanshiro'
  printf ' %q' -r 3 -i "${1}" "${BIOS_ARGS[@]}"
  printf '\n'
  ${EMUPERF} yabasanshiro -r 3 -i "${1}" "${BIOS_ARGS[@]}" || :
} >>/var/log/exec.log 2>&1
