#!/usr/bin/env bash
set -Eeuo pipefail
cd /workspace
echo "=== BE6500 local RAM build ==="
echo "Commit: $(git rev-parse HEAD)"
echo "Architecture: $(uname -m)"
mkdir -p staging_dir build_dir dl .ccache
export CCACHE_DIR="$PWD/.ccache"
export CCACHE_MAXSIZE=2G
# Persistent workspace cache: preserve existing host tools/toolchain outputs.
if [ ! -d staging_dir/host ]; then cp -a /prebuilt_tools/staging_dir/host staging_dir/host; fi
if [ ! -d build_dir/host ]; then cp -a /prebuilt_tools/build_dir/host build_dir/host; fi
./scripts/ext-tools.sh --refresh
cat > .config <<'EOF'
CONFIG_TARGET_qualcommbe=y
CONFIG_TARGET_qualcommbe_ipq53xx=y
CONFIG_TARGET_qualcommbe_ipq53xx_DEVICE_jdcloud_be6500_ram=y
CONFIG_DEVEL=y
CONFIG_CCACHE=y
CONFIG_KERNEL_WERROR=y
CONFIG_KERNEL_NVMEM=y
CONFIG_KERNEL_NVMEM_LAYOUTS=y
CONFIG_KERNEL_NVMEM_BLOCK=y
CONFIG_TARGET_ROOTFS_INITRAMFS=y
CONFIG_TARGET_INITRAMFS_FORCE=y
CONFIG_TARGET_INITRAMFS_COMPRESSION_NONE=y
CONFIG_PACKAGE_kmod-dsa-qca8k=y
CONFIG_PACKAGE_kmod-mhi-bus=y
CONFIG_PACKAGE_kmod-qrtr=y
CONFIG_PACKAGE_kmod-qrtr-mhi=y
CONFIG_PACKAGE_kmod-qcom-qmi-helpers=y
CONFIG_PACKAGE_kmod-ath=y
CONFIG_PACKAGE_kmod-ath12k=y
CONFIG_DRIVER_11AC_SUPPORT=y
CONFIG_DRIVER_11AX_SUPPORT=y
CONFIG_DRIVER_11BE_SUPPORT=y
# CONFIG_TARGET_ROOTFS_SQUASHFS is not set
# CONFIG_TARGET_ROOTFS_EXT4FS is not set
# CONFIG_TARGET_ROOTFS_UBIFS is not set
# CONFIG_TARGET_ROOTFS_INITRAMFS_SEPARATE is not set
EOF
./scripts/feeds update packages luci fanchmwrt
./scripts/feeds install -a -p packages
./scripts/feeds install -a -p luci
./scripts/feeds install -a -p fanchmwrt
cat >> .config <<'EOF'
CONFIG_PACKAGE_luci=y
CONFIG_PACKAGE_luci-theme-fanchmwrt=y
CONFIG_PACKAGE_kmod-fwx=y
CONFIG_PACKAGE_kmod-fwx-urlfilter=y
CONFIG_PACKAGE_qosd=y
CONFIG_PACKAGE_urlfilterd=y
CONFIG_PACKAGE_luci-app-fwx-appfilter=y
CONFIG_PACKAGE_luci-app-fwx-qos=y
CONFIG_PACKAGE_luci-app-fwx-topology=y
CONFIG_PACKAGE_luci-app-fwx-urlfilter=y
CONFIG_PACKAGE_luci-app-fwx-dashboard=y
CONFIG_PACKAGE_luci-app-fwx-feature=y
CONFIG_PACKAGE_luci-app-fwx-macfilter=y
CONFIG_PACKAGE_luci-app-fwx-network=y
CONFIG_PACKAGE_luci-app-fwx-record=y
CONFIG_PACKAGE_luci-app-fwx-resources=y
CONFIG_PACKAGE_luci-app-fwx-user=y
CONFIG_PACKAGE_luci-app-fwx-dashboard-setting=y
CONFIG_PACKAGE_luci-app-fwx-session-stat=y
CONFIG_PACKAGE_luci-app-fwx-user-record=y
CONFIG_PACKAGE_luci-app-fwx-system=y
CONFIG_PACKAGE_luci-app-fwx-mac-blacklist=y
CONFIG_PACKAGE_luci-app-fwx-record-whitelist=y
CONFIG_PACKAGE_luci-app-fwx-traffic-stat=y
CONFIG_PACKAGE_luci-app-fwx-firewall=y
CONFIG_PACKAGE_luci-app-fwx-wireless=y
EOF
make defconfig
for symbol in CONFIG_TARGET_qualcommbe CONFIG_TARGET_qualcommbe_ipq53xx CONFIG_TARGET_qualcommbe_ipq53xx_DEVICE_jdcloud_be6500_ram CONFIG_TARGET_ROOTFS_INITRAMFS CONFIG_TARGET_INITRAMFS_FORCE CONFIG_PACKAGE_kmod-ath12k CONFIG_PACKAGE_kmod-dsa-qca8k CONFIG_PACKAGE_kmod-fwx CONFIG_PACKAGE_luci-app-fwx-appfilter; do
  grep -Fxq "$symbol=y" .config || { echo "Required config missing: $symbol"; exit 1; }
done
if grep -Eq '^CONFIG_(TARGET_MULTI_PROFILE|TARGET_qualcommbe_ipq95xx|TARGET_ROOTFS_INITRAMFS_SEPARATE|TARGET_ROOTFS_SQUASHFS|TARGET_ROOTFS_EXT4FS|TARGET_ROOTFS_UBIFS)=y$' .config; then
  echo "Unexpected target or non-RAM image configuration"; exit 1
fi
./scripts/diffconfig.sh
# Build incrementally in the persistent checkout; do not clean reusable outputs.
make tools/install -j"$(nproc)" BUILD_LOG=1
make toolchain/install -j"$(nproc)" BUILD_LOG=1
make -j"$(nproc)" BUILD_LOG=1
out=bin/targets/qualcommbe/ipq53xx
shopt -s nullglob
fits=("$out"/*jdcloud_be6500_ram-initramfs-uImage.itb)
dtbs=(build_dir/target-*/linux-qualcommbe_ipq53xx/image-ipq5332-jdcloud-be6500.dtb)
if [ "${#fits[@]}" -ne 1 ] || [ "${#dtbs[@]}" -ne 1 ]; then
  echo "Expected exactly one BE6500 RAM FIT and matching DTB"
  ls -la "$out" || true
  exit 1
fi
mkdir -p ram-artifacts
cp "${fits[0]}" "${dtbs[0]}" ram-artifacts/
staging_dir/host/bin/mkimage -l "${fits[0]}" | tee ram-artifacts/fit-info.txt
cp .config ram-artifacts/build-config.txt
git rev-parse HEAD > ram-artifacts/source-commit.txt
(cd ram-artifacts && sha256sum -- *.itb *.dtb > sha256sums)
printf '%s\n' 'Experimental RAM-only image; not hardware-validated.' 'Do not flash to eMMC, edit GPT, or use sysupgrade.' 'Factory/MAC/calibration preservation has not been hardware-validated.' > ram-artifacts/README.txt
echo "=== BUILD_SUCCESS ==="
