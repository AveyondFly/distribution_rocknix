# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2024-present ROCKNIX (https://github.com/ROCKNIX)

PKG_NAME="armsx2-sa"
PKG_VERSION="378e6bce00345886eb3f42851f8d8c8e7c29a99f" # 2.9.5
PKG_SHA256="0c09d9e3d7927de4179019b57ba3729a8f86b9c979241c1cc7e87fd119bd6ebf"
PKG_LICENSE="GPL-3.0-or-later"
PKG_SITE="https://github.com/ARMSX2/ARMSX2"
PKG_URL="${PKG_SITE}/archive/${PKG_VERSION}.tar.gz"
PKG_ARCH="aarch64"
PKG_DEPENDS_TARGET="toolchain llvm:host SDL3 libpng zlib libjpeg-turbo zstd lz4 libwebp \
                    freetype fontconfig plutosvg curl libpcap ffmpeg dbus libX11 libXext libXi libXrandr \
                    qt6 shaderc ecm wayland ${VULKAN}"
PKG_LONGDESC="ARMSX2 is a native AArch64 PlayStation 2 emulator based on PCSX2."
PKG_TOOLCHAIN="manual"
PKG_BUILD_FLAGS="speed"

case "${DEVICE}" in
  RK3566|RK356X|RK3588|S922X)
    PKG_DEPENDS_TARGET+=" malisx2"
    ;;
esac

configure_target() {
  export CFLAGS="${CFLAGS//-mabi=lp64/}"
  export CXXFLAGS="${CXXFLAGS//-mabi=lp64/}"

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
        -DQT_HOST_PATH="${TOOLCHAIN}/usr/local/qt6" \
        -DCMAKE_FIND_ROOT_PATH_MODE_PROGRAM=NEVER \
        -DCMAKE_FIND_ROOT_PATH_MODE_LIBRARY=ONLY \
        -DCMAKE_FIND_ROOT_PATH_MODE_INCLUDE=ONLY \
        -DCMAKE_FIND_ROOT_PATH_MODE_PACKAGE=ONLY \
        -DARMSX2_VERSION=2.9.5 \
        -DENABLE_SDL_FRONTEND=OFF \
        -DENABLE_QT_UI=ON \
        -DENABLE_QT_DEBUGGER=OFF \
        -DENABLE_TESTS=OFF \
        -DUSE_BACKTRACE=OFF \
        -DUSE_OPENGL=ON \
        -DUSE_VULKAN=ON \
        -DWAYLAND_API=ON \
        -DX11_API=ON
}

make_target() {
  ninja -C "${PKG_BUILD}/.${TARGET_NAME}" ${NINJA_OPTS} pcsx2-qt
}

makeinstall_target() {
  local bin="${PKG_BUILD}/.${TARGET_NAME}/bin"
  install -Dm755 "${bin}/armsx2-qt" "${INSTALL}/usr/share/armsx2-sa/armsx2-qt"
  cp -a "${bin}/resources" "${bin}/translations" "${INSTALL}/usr/share/armsx2-sa/"
  install -Dm755 "${PKG_DIR}/scripts/start_armsx2.sh" "${INSTALL}/usr/bin/start_armsx2.sh"
  install -Dm644 "${PKG_DIR}/config/PCSX2.ini" "${INSTALL}/usr/config/ARMSX2/inis/PCSX2.ini"
}
