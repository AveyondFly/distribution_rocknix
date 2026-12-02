# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2026-present ROCKNIX (https://github.com/ROCKNIX)

PKG_NAME="dsperate-sa"
PKG_ARCH="arm aarch64 x86_64"
PKG_VERSION="4.0.1"
PKG_LICENSE="GPL-3.0-or-later"
PKG_SITE="https://github.com/beebono/DSperate"
PKG_DEPENDS_TARGET="toolchain SDL2 p7zip"
PKG_LONGDESC="A Nintendo DS emulator reimplementing DraStic's JIT and NEON rendering with melonDS accuracy."
PKG_TOOLCHAIN="manual"

DSPERATE_ARCH="${TARGET_ARCH}"
case "${TARGET_ARCH}" in
  arm)
    DSPERATE_ARCH="armv7"
    PKG_SHA256="6ddb5816d6baac647b75d6fc38eb0c7c1eeeb49747058fdbf1823eb91a7eaf75"
    ;;
  aarch64)
    PKG_SHA256="5bfd913c236ccd17af862a407053bf48167e8c8e9d5d6c466e21350293724bb8"
    ;;
  x86_64)
    PKG_SHA256="ae4c63ecafaa02e94293a31b6e4da75963d21ed6a944563cc6b992db13bedec4"
    ;;
esac
PKG_SOURCE_DIR="dsperate-v${PKG_VERSION}-linux-${DSPERATE_ARCH}"
PKG_SOURCE_NAME="${PKG_SOURCE_DIR}.tar.gz"
PKG_URL="${PKG_SITE}/releases/download/v${PKG_VERSION}/${PKG_SOURCE_NAME}"

makeinstall_target() {
  local config="${PKG_DIR}/config/dsperate.ini"
  case "${DEVICE}" in
    H700|S922X|SDM845|SM8250|SM8550|SM8650) config="${PKG_DIR}/config/InputPlumber/dsperate.ini" ;;
    RK3588) config="${PKG_DIR}/config/RK3588/dsperate.ini" ;;
  esac

  install -Dm755 "${PKG_BUILD}/dsperate" "${INSTALL}/usr/bin/dsperate"
  install -Dm755 "${PKG_DIR}/scripts/start_dsperate.sh" "${INSTALL}/usr/bin/start_dsperate.sh"
  install -Dm644 "${config}" "${INSTALL}/usr/config/dsperate/dsperate.ini"
  if [[ "${DEVICE}" == RK3326* ]]; then
    install -Dm644 -t "${INSTALL}/usr/config/dsperate" "${PKG_DIR}"/config/RK3326/dsperate.ini.*
  fi
}
