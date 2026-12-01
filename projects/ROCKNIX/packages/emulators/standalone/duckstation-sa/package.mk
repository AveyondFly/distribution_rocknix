# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2022-present JELOS (https://github.com/JustEnoughLinuxOS)

PKG_NAME="duckstation-sa"
PKG_LICENSE="GPLv3"
PKG_DEPENDS_TARGET="toolchain"
PKG_SITE="https://github.com/stenzek/duckstation"
PKG_VERSION="0.1-12870"
PKG_LONGDESC="Fast PlayStation 1 emulator for x86-64/AArch32/AArch64 "
PKG_TOOLCHAIN="manual"

# Numbered tags no longer publish AppImages. Stable builds are the floating
# "latest" tag; PKG_VERSION is the version string inside that build.
case ${TARGET_ARCH} in
  x86_64)
    PKG_URL="${PKG_SITE}/releases/download/latest/DuckStation-x64.AppImage"
    PKG_SHA256="c1366ee5933d80a9df7ec337bf023da6ebaf92518b65df8a76c0dcc177b17a82"
  ;;
  aarch64)
    PKG_URL="${PKG_SITE}/releases/download/latest/DuckStation-arm64.AppImage"
    PKG_SHA256="3cd9e8465a6979e98eea69f5c512d4764b9f1f9d8cc58422665eede4b0a3e045"
  ;;
esac

install_script() {
  if [ ! -d "${INSTALL}/usr/config/modules" ]
  then
    mkdir -p ${INSTALL}/usr/config/modules
  fi
  cp -rf ${PKG_DIR}/sources/"${1}" ${INSTALL}/usr/config/modules
  chmod 0755 ${INSTALL}/usr/config/modules/"${1}"
}

makeinstall_target() {
  # Redefine strip or the AppImage will be stripped rendering it unusable.
  export STRIP=true
  mkdir -p ${INSTALL}/usr/bin
  cp ${PKG_BUILD}/${PKG_NAME}-${PKG_VERSION}.AppImage ${INSTALL}/usr/bin/${PKG_NAME}
  cp -rf ${PKG_DIR}/scripts/*.sh ${INSTALL}/usr/bin
  chmod 755 ${INSTALL}/usr/bin/*

  mkdir -p ${INSTALL}/usr/config/duckstation
  cp -rf ${PKG_DIR}/config/${DEVICE}/* ${INSTALL}/usr/config/duckstation

  install_script "Start Duckstation.sh"
}
