# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2026-present ROCKNIX (https://github.com/ROCKNIX)

PKG_NAME="azahar-lr"
PKG_VERSION="fd4c9abd98345dbefff9cef07aadaf61ee1f683d" # 2127.0.1
PKG_LICENSE="GPL-3.0-or-later"
PKG_SITE="https://github.com/azahar-emu/azahar"
PKG_URL="${PKG_SITE}.git"
PKG_GIT_CLONE_DEPTH="1"
PKG_GIT_SUBMODULE_DEPTH="1"
PKG_ARCH="aarch64"
PKG_DEPENDS_TARGET="toolchain llvm:host zstd"
PKG_LONGDESC="Azahar Libretro core for Nintendo 3DS"
PKG_TOOLCHAIN="manual"

# dArkOS builds this patch series with Clang for AArch64.
# https://github.com/christianhaitian/rk3566_core_builds/tree/b905a79357aa374b817f684edad7b0acd0798555
configure_target() {
  export CFLAGS="${CFLAGS//-mabi=lp64/}"
  export CXXFLAGS="${CXXFLAGS//-mabi=lp64/} -DUSING_GLES"

  cmake -G Ninja \
        -S "${PKG_BUILD}" \
        -B "${PKG_BUILD}/.${TARGET_NAME}" \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_SYSTEM_NAME=Linux \
        -DCMAKE_SYSTEM_PROCESSOR="${TARGET_ARCH}" \
        -DCMAKE_C_COMPILER="${TOOLCHAIN}/bin/clang" \
        -DCMAKE_CXX_COMPILER="${TOOLCHAIN}/bin/clang++" \
        -DCMAKE_C_COMPILER_TARGET="${TARGET_NAME}" \
        -DCMAKE_CXX_COMPILER_TARGET="${TARGET_NAME}" \
        -DCMAKE_C_COMPILER_EXTERNAL_TOOLCHAIN="${TOOLCHAIN}" \
        -DCMAKE_CXX_COMPILER_EXTERNAL_TOOLCHAIN="${TOOLCHAIN}" \
        -DCMAKE_SYSROOT="${SYSROOT_PREFIX}" \
        -DCMAKE_FIND_ROOT_PATH_MODE_PROGRAM=NEVER \
        -DCMAKE_FIND_ROOT_PATH_MODE_LIBRARY=ONLY \
        -DCMAKE_FIND_ROOT_PATH_MODE_INCLUDE=ONLY \
        -DCMAKE_FIND_ROOT_PATH_MODE_PACKAGE=ONLY \
        -DENABLE_LIBRETRO=ON \
        -DENABLE_OPENGL=ON \
        -DENABLE_VULKAN=ON \
        -DENABLE_LTO=OFF \
        -DENABLE_TESTS=OFF
}

make_target() {
  ninja -C "${PKG_BUILD}/.${TARGET_NAME}" ${NINJA_OPTS} citra_libretro
}

makeinstall_target() {
  install -Dm755 "${PKG_BUILD}/.${TARGET_NAME}/bin/Release/azahar_libretro.so" \
    "${INSTALL}/usr/lib/libretro/azahar_libretro.so"
  install -Dm644 "${PKG_DIR}/config/azahar_libretro.info" \
    "${INSTALL}/usr/lib/libretro/azahar_libretro.info"
  install -Dm644 "${PKG_DIR}/config/azahar-append.cfg" \
    "${INSTALL}/usr/config/retroarch/azahar-append.cfg"
}
