# SPDX-License-Identifier: GPL-2.0-or-later

PKG_NAME="malisx2"
PKG_VERSION="0.6.1"
PKG_SHA256="a73f1a32c931a535f2b0eb22dcd07bbaf248564bde7541be24b7333a56cfdd33"
PKG_LICENSE="MIT"
PKG_SITE="https://github.com/bmdhacks/malisx2"
PKG_URL="${PKG_SITE}/releases/download/v${PKG_VERSION}/malisx2-${PKG_VERSION}-aarch64.tar.gz"
PKG_SOURCE_DIR="malisx2/${PKG_VERSION}"
PKG_ARCH="aarch64"
PKG_LONGDESC="MaliSX2 Vulkan driver pack for ARMSX2 on devices with Mali kbase."
PKG_TOOLCHAIN="manual"
PKG_BUILD_FLAGS="-strip"

makeinstall_target() {
  local id="malisx2-v${PKG_VERSION}"
  local dest="${INSTALL}/usr/share/armsx2-sa/drivers/${id}"
  local manifest="malisx2_icd.aarch64.json"

  install -Dm644 "${PKG_BUILD}/libvulkan_malisx2.so" "${dest}/libvulkan_malisx2.so"
  install -Dm644 "${PKG_BUILD}/MANIFEST.json" "${dest}/MANIFEST.json"
  install -Dm644 "${PKG_DIR}/LICENSE" "${INSTALL}/usr/share/licenses/malisx2/LICENSE"

  # Use a path relative to the ICD so the pack loads from the image or from /storage.
  sed 's|"library_path": "[^"]*"|"library_path": "./libvulkan_malisx2.so"|' \
    "${PKG_BUILD}/${manifest}" > "${dest}/${manifest}"

  cat > "${dest}/meta.json" <<EOF
{
  "schemaVersion": 1,
  "id": "${id}",
  "name": "malisx2 ${PKG_VERSION}",
  "version": "v${PKG_VERSION}",
  "feed": "malisx2",
  "sourceUrl": "${PKG_URL}",
  "archiveSha256": "${PKG_SHA256}",
  "manifest": "${manifest}",
  "library": "libvulkan_malisx2.so",
  "buildTag": "${PKG_VERSION}",
  "driverInfoToken": "malisx2.${PKG_VERSION}.",
  "gpu": "mali-kbase"
}
EOF
}
