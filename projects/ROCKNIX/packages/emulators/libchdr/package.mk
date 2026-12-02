# SPDX-License-Identifier: GPL-2.0-or-later

PKG_NAME="libchdr"
PKG_VERSION="074ff1614f2a685f2b5a95b0e788bff6297d5680"
PKG_SHA256="99e65931f686b4f895c16729c962a54039c5769d9cfefc1ae0c29279d5373c47"
PKG_LICENSE="BSD-3-Clause"
PKG_SITE="https://github.com/devmiyax/libchdr"
PKG_URL="https://codeload.github.com/devmiyax/libchdr/tar.gz/${PKG_VERSION}"
PKG_SOURCE_NAME="${PKG_NAME}-${PKG_VERSION}.tar.gz"
PKG_DEPENDS_TARGET="toolchain zlib"
PKG_LONGDESC="CHD library used by YabaSanshiro-Pirry."
PKG_TOOLCHAIN="cmake-make"
PKG_CMAKE_OPTS_TARGET="-DCMAKE_POLICY_VERSION_MINIMUM=3.5"

makeinstall_target() {
  # This fork has no CMake install target. Only the linker needs these archives.
  install -Dm644 -t "${SYSROOT_PREFIX}/usr/include/libchdr" "${PKG_BUILD}"/src/{chd,cdrom,coretypes}.h
  install -Dm644 -t "${SYSROOT_PREFIX}/usr/lib" lib{chdr,flac,crypto,lzma}-static.a
}
