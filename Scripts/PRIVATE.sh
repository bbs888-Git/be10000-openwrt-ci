#!/bin/bash
set -e

# 内置一键安装 iStore 软件商店命令 /usr/bin/install-istore
# 注：OpenClash 的 clash_meta 内核体积约 55MB，刷机后直接挂载原厂闲置的 70MB mtd29 分区存放，不占用 60MB 系统分区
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
