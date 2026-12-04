# SPDX-License-Identifier: GPL-2.0-or-later

PKG_NAME="retroarch-bezels"
PKG_VERSION="latest"
PKG_LICENSE="unknown"
PKG_SITE="https://github.com/AveyondFly/bezels"
PKG_DEPENDS_TARGET="retroarch"
PKG_LONGDESC="Resolution-specific bezel archives for RetroArch."
PKG_TOOLCHAIN="manual"

makeinstall_target() {
  local release_json bezel_urls bezel_url

  release_json=$(curl -fsSL --retry 3 https://api.github.com/repos/AveyondFly/bezels/releases/latest) || \
    die "${PKG_NAME}: could not fetch the latest bezel release"

  bezel_urls=$(sed -n 's|.*"browser_download_url": "\(https://github\.com/AveyondFly/bezels/releases/download/[^"/]*/bezels_[^"/]*\.zip\)".*|\1|p' <<< "${release_json}")
  [ -n "${bezel_urls}" ] || die "${PKG_NAME}: no bezel ZIPs in the latest release"

  mkdir -p "${INSTALL}/usr/share/misc"
  while IFS= read -r bezel_url; do
    curl -fsSL --retry 3 -o "${INSTALL}/usr/share/misc/${bezel_url##*/}" "${bezel_url}" || \
      die "${PKG_NAME}: could not download ${bezel_url}"
  done <<< "${bezel_urls}"
}
