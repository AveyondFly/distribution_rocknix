#!/bin/bash

# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2026-present ROCKNIX (https://github.com/ROCKNIX)

. /etc/profile

set_kill set "-9 dsperate"

if [ ! -f "${1}" ]; then
  printf 'DSperate: ROM not found: %s\n' "${1}" >&2
  exit 1
fi

CONF_DIR="/storage/.config/dsperate"
DSPERATE_INI="${CONF_DIR}/dsperate.ini"

mkdir -p "${CONF_DIR}" /storage/roms/savestates/nds/dsperate /storage/.cache/dsperate \
  /storage/roms/ndsiware/.dsi_photos || exit 1

# Seed the controller profile only on first launch.
if [ ! -f "${DSPERATE_INI}" ]; then
	CONFIG_DEFAULT="/usr/config/dsperate/dsperate.ini"
	CONFIG_SOURCE="${CONFIG_DEFAULT}"
	case "${QUIRK_DEVICE}" in
		"ODROID-GO Advance") CONFIG_SOURCE+=.oga ;;
		"ODROID-GO Advance Black Edition") CONFIG_SOURCE+=.ogabe ;;
		"ODROID-GO Super") CONFIG_SOURCE+=.ogs ;;
		"Game Console R33S") CONFIG_SOURCE+=.r33s ;;
		"Powkiddy RGB20S") CONFIG_SOURCE+=.rgb20s ;;
		"Powkiddy RGB10X") CONFIG_SOURCE+=.s1_f2 ;;
		"MagicX XU10"|"MagicX XU Mini M") CONFIG_SOURCE+=.xut ;;
	esac
	[ -f "${CONFIG_SOURCE}" ] || CONFIG_SOURCE="${CONFIG_DEFAULT}"
	cp -f "${CONFIG_SOURCE}" "${DSPERATE_INI}" || exit 1
fi

# Use the same BIOS database paths as DraStic.
CHEAT_LINK="${CONF_DIR}/usrcheat.dat"
if [ ! -e "${CHEAT_LINK}" ] && [ ! -L "${CHEAT_LINK}" ]; then
	case "$(get_setting language)" in
		zh_*|zh-*) CHEAT_LOCALE=zh_CN ;;
		*) CHEAT_LOCALE=es_EN ;;
	esac
	CHEAT_DB="/storage/roms/bios/nds/${CHEAT_LOCALE}/usrcheat.dat"
	if [ -s "${CHEAT_DB}" ]; then
		ln -sT "${CHEAT_DB}" "${CHEAT_LINK}"
	fi
fi

#Ini key helper
set_ini_key() {
	if grep -q "^[[:space:]]*${1}[[:space:]]*=" "${DSPERATE_INI}"; then
		sed -i "s|^[[:space:]]*${1}[[:space:]]*=.*|${1} = ${2}|" "${DSPERATE_INI}"
	else
		sed -i "/^\[emu\]/a ${1} = ${2}" "${DSPERATE_INI}"
	fi
}

#Emulation Station Features
GAME="${1##*/}"
PLATFORM="${2##*/}"
SLAYOUT=$(get_setting screen_layout "${PLATFORM}" "${GAME}")
SCREEN=$(get_setting main_screen "${PLATFORM}" "${GAME}")
SMOOTH=$(get_setting smooth_scaling "${PLATFORM}" "${GAME}")
CHUNKY=$(get_setting chunky_pixels "${PLATFORM}" "${GAME}")
LCDGRID=$(get_setting lcd_grid "${PLATFORM}" "${GAME}")
VSYNC=$(get_setting vsync "${PLATFORM}" "${GAME}")
FRAMESKIP=$(get_setting frameskip "${PLATFORM}" "${GAME}")
FSMODE=$(get_setting frameskip_mode "${PLATFORM}" "${GAME}")
TIMING=$(get_setting cpu_timing "${PLATFORM}" "${GAME}")
DSIENH=$(get_setting dsi_enhanced "${PLATFORM}" "${GAME}")
AA=$(get_setting anti_aliasing "${PLATFORM}" "${GAME}")
GPU3D=$(get_setting 3d_renderer "${PLATFORM}" "${GAME}")
GPU3DSCALE=$(get_setting 3d_render_scale "${PLATFORM}" "${GAME}")
SGAP=$(get_setting screen_gap "${PLATFORM}" "${GAME}")
SEAM=$(get_setting pixel_seams "${PLATFORM}" "${GAME}")
ISCALE=$(get_setting integer_scale "${PLATFORM}" "${GAME}")
AUTOSAVE=$(get_setting autosave "${PLATFORM}" "${GAME}")

OPTS=("--fullscreen")

#Default layout
case "${SLAYOUT}" in
	vertical|horizontal|single|pip|dominant_v|dominant_h)
		OPTS+=("--layout" "${SLAYOUT}")
		;;
esac

#Primary/larger screen
case "${SCREEN}" in
	top|bottom)
		OPTS+=("--screen" "${SCREEN}")
		;;
esac

#Gap between screens
case "${SGAP}" in
	auto|[0-9]*)
		OPTS+=("--screen-gap" "${SGAP}")
		;;
esac

#Scaler options
if [ "${SMOOTH}" = "1" ]; then
	OPTS+=("--linear")
else
	#Chunky pixels (purposely low-res)
	[ "${CHUNKY}" = "1" ] && OPTS+=("--chunky" "mean")

	#LCD pixel grid
	case "${LCDGRID}" in
		0|"")
			;;
		*)
			OPTS+=("--lcd-grid" "${LCDGRID}")
			;;
	esac

	#Pixel seams
	case "${SEAM}" in
		dark|blend|blend_linear)
			OPTS+=("--seam" "${SEAM}")
			;;
	esac
fi

#Vsync
[ "${VSYNC}" = "0" ] && OPTS+=("--no-vsync")

#Frameskip
case "${FRAMESKIP}" in
	[0-9]*)
		OPTS+=("--frameskip" "${FRAMESKIP}")
		;;
esac

case "${FSMODE}" in
	adaptive|fixed)
		OPTS+=("--frameskip-mode" "${FSMODE}")
		;;
esac

#CPU timing model
case "${TIMING}" in
	fast|exact|turbo)
		OPTS+=("--timing" "${TIMING}")
		;;
esac

#DSi-enhanced cards as DSi
case "${DSIENH}" in
	1) OPTS+=("--dsi-enhanced") ;;
	0) OPTS+=("--no-dsi-enhanced") ;;
esac

#Forced integer scale
case "${ISCALE}" in
	off|under|over)
		OPTS+=("--integer-scale" "${ISCALE}")
		;;
esac

#Dual screen handling
[ "${DEVICE_HAS_DUAL_SCREEN}" = "true" ] && OPTS+=("--dual-window")

#3D renderer
case "${GPU3D}" in
	1) OPTS+=("--gpu3d") ;;
	0) OPTS+=("--no-gpu3d") ;;
esac

#3D render scale
case "${GPU3DSCALE}" in
	1|2|4)
		OPTS+=("--gpu3d-scale" "${GPU3DSCALE}")
		;;
esac

#3D anti-aliasing
case "${AA}" in
	1) OPTS+=("--aa") ;;
	0) OPTS+=("--no-aa") ;;
esac

#RetroAchievements
#Casual mode only: DSperate does not support hardcore (yet?).
if [ "$(get_setting "global.retroachievements")" = "1" ]; then
	RA_USER=$(get_setting "global.retroachievements.username")
	if [ -n "${RA_USER}" ]; then
		OPTS+=("--cheevos" "--cheevos-user" "${RA_USER}")
	fi
fi

#Auto Save/Load
case "${AUTOSAVE}" in
	[1-3])
		OPTS+=("--autoload")
		set_ini_key autosave true
		;;
	0)
		OPTS+=("--no-autoload")
		set_ini_key autosave false
		;;
esac

# DSperate opens .nds and .zip directly. Extract .7z into a per-launch directory.
ROM="${1}"
if [[ "${ROM,,}" == *.7z ]]; then
	TEMP=$(mktemp -d /tmp/dsperate.XXXXXX) || exit 1
	trap 'rm -rf -- "${TEMP}"' EXIT
	if ! 7z e -r -y -ssc- -o"${TEMP}" -- "${ROM}" '*.nds'; then
		printf 'DSperate: could not extract %s\n' "${ROM}" >&2
		exit 1
	fi
	shopt -s nullglob nocaseglob
	ROMS=("${TEMP}"/*.nds)
	shopt -u nullglob nocaseglob
	if [ "${#ROMS[@]}" -eq 0 ] || [ ! -f "${ROMS[0]}" ]; then
		printf 'DSperate: no .nds file found in %s\n' "${ROM}" >&2
		exit 1
	fi
	ROM="${ROMS[0]}"
fi

#Performance handling
CORES=$(get_setting "cores" "${PLATFORM}" "${GAME}")
unset EMUPERF
[ "${CORES}" = "little" ] && EMUPERF="${SLOW_CORES}"
[ "${CORES}" = "big" ] && EMUPERF="${FAST_CORES}"

${EMUPERF} /usr/bin/dsperate --config "${DSPERATE_INI}" "${OPTS[@]}" "${ROM}"
