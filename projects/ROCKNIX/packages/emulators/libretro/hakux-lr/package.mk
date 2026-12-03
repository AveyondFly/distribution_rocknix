# SPDX-License-Identifier: GPL-2.0
# Copyright (C) 2026-present ROCKNIX (https://github.com/ROCKNIX)

PKG_NAME="hakux-lr"
PKG_VERSION="0.39.1"
PKG_SHA256="94829c40abd9e9f85bc95de2eca177fe4f8aa7bae7fb70331804216b3f0e9f52"
PKG_LICENSE="GPL-3.0-or-later"
PKG_SITE="https://github.com/portare-ch/hakuX-lr"
PKG_URL="${PKG_SITE}/releases/download/linux-v${PKG_VERSION}/hakux-lr-${PKG_VERSION}-aarch64.tar.gz"
PKG_SOURCE_DIR="hakux-lr-${PKG_VERSION}"
PKG_ARCH="aarch64"
PKG_DEPENDS_TARGET="toolchain zlib vulkan-loader"
PKG_LONGDESC="hakuX-lr is a libretro core for the original Xbox."
PKG_TOOLCHAIN="manual"

makeinstall_target() {
  local core="${PKG_BUILD}/lib/libretro/hakux-lr_libretro"
  install -Dm755 "${core}.so" "${INSTALL}/usr/lib/libretro/hakux-lr_libretro.so"
  install -Dm644 "${core}.info" "${INSTALL}/usr/lib/libretro/hakux-lr_libretro.info"
  install -Dm644 "${PKG_DIR}/config/hakux-lr-append.cfg" "${INSTALL}/usr/config/retroarch/hakux-lr-append.cfg"
}
