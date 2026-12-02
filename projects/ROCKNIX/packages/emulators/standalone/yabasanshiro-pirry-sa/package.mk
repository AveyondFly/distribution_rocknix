# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2022-present Shanti Gilbert (https://github.com/shantigilbert)
# Copyright (C) 2022-present 351ELEC
# Copyright (C) 2023 JELOS (https://github.com/JustEnoughLinuxOS)

PKG_NAME="yabasanshiro-pirry-sa"
PKG_VERSION="4b7b7721ad9de6039281390762372f364a1f30a6" # v1.6.4
PKG_LICENSE="GPL-2.0-or-later"
PKG_SITE="https://github.com/pirrypirrypirry/yabasanshiro-pirry"
PKG_URL="${PKG_SITE}.git"
PKG_ARCH="aarch64"
PKG_DEPENDS_TARGET="toolchain SDL2 curl libchdr libpng nlohmann-json openal-soft zlib ${OPENGLES}"
PKG_LONGDESC="Yaba Sanshiro fork optimized for RK3326 handhelds."
PKG_TOOLCHAIN="cmake-make"
GET_HANDLER_SUPPORT="git"
PKG_BUILD_FLAGS="+speed"

PKG_CMAKE_OPTS_TARGET="-DCMAKE_POLICY_VERSION_MINIMUM=3.5
                       -DYAB_PORTS=retro_arena
                       -DYAB_WANT_VULKAN=OFF
                       -DUSE_EGL=ON
                       -DYAB_WANT_DYNAREC_DEVMIYAX=ON"

post_unpack() {
  # Normalize the upstream CRLF file before applying source patches.
  sed -i 's/\r$//' "${PKG_BUILD}/yabause/src/vidogl.c"
}

configure_package() {
  PKG_CMAKE_SCRIPT="${PKG_BUILD}/yabause/CMakeLists.txt"
}

pre_configure_target() {
  export CFLAGS="${CFLAGS} -D_GNU_SOURCE"
  # Both are code generators executed by the build host.
  "${HOST_CC}" "${PKG_BUILD}/yabause/src/retro_arena/nanogui-sdl/resources/bin2c.c" -o bin2c_host
  "${HOST_CC}" "${PKG_BUILD}/yabause/src/musashi/m68kmake.c" -o m68kmake_host
}

makeinstall_target() {
  install -Dm755 src/retro_arena/yabasanshiro "${INSTALL}/usr/bin/yabasanshiro"
  install -Dm755 "${PKG_DIR}/scripts/start_yabasanshiro-pirry.sh" "${INSTALL}/usr/bin/start_yabasanshiro-pirry.sh"
  install -Dm755 "${PKG_DIR}/scripts/yabasanshiro-input-setup.sh" "${INSTALL}/usr/bin/yabasanshiro-input-setup.sh"
  install -Dm644 "${PKG_DIR}/config/config" "${INSTALL}/usr/config/yabasanshiro/.config"
  cp -a "${PKG_DIR}/config/devices" "${INSTALL}/usr/config/yabasanshiro/"
}
