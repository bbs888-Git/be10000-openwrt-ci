#!/bin/bash
set -e

# 1. 预置 OpenClash 的 Mihomo (Clash Meta) ARM64 内核进 SquashFS（高压缩率，开箱即用不占 overlay）
mkdir -p ./files/etc/openclash/core
MIHOMO_URL=$(curl -fsSL "https://api.github.com/repos/MetaCubeX/mihomo/releases/latest" \
  | jq -r '.assets[] | select(.name | test("^mihomo-linux-arm64-v[0-9]+\\.[0-9]+\\.[0-9]+\\.gz$")) | .browser_download_url' \
  | head -n 1 || true)

if [ -n "$MIHOMO_URL" ]; then
  echo "Downloading Mihomo core: $MIHOMO_URL"
  if curl -fsSL "$MIHOMO_URL" -o /tmp/mihomo.gz; then
    gzip -dc /tmp/mihomo.gz > ./files/etc/openclash/core/clash_meta
    chmod +x ./files/etc/openclash/core/clash_meta
    rm -f /tmp/mihomo.gz
    ls -lh ./files/etc/openclash/core/clash_meta
  else
    echo "WARN: failed to download mihomo core; can be downloaded from OpenClash UI later."
  fi
else
  echo "WARN: could not resolve latest mihomo arm64 release URL; continuing."
fi

# 2. 内置一键安装 iStore 软件商店命令 /usr/bin/install-istore
mkdir -p ./files/usr/bin
cat << 'EOF' > ./files/usr/bin/install-istore
#!/bin/sh
set -e
echo ">>> Downloading official iStore installer..."
curl -fsSL -o /tmp/istore-reinstall.run \
  "https://raw.githubusercontent.com/linkease/openwrt-app-actions/main/applications/luci-app-systools/root/usr/share/systools/istore-reinstall.run"
chmod 755 /tmp/istore-reinstall.run
/tmp/istore-reinstall.run
rm -f /tmp/istore-reinstall.run
echo ">>> iStore installed! Please refresh your OpenWrt web UI."
EOF
chmod +x ./files/usr/bin/install-istore
