#!/bin/bash
set -e

# 1. 修改默认后台 IP 为 192.168.2.1（与当前二级路由网段一致，刷完无缝衔接）
sed -i 's/192\.168\.1\.1/192.168.2.1/g' package/base-files/files/bin/config_generate
sed -i 's/192\.168\.6\.1/192.168.2.1/g' package/base-files/files/bin/config_generate

# 2. 修改默认主机名与时区
sed -i "s/hostname='.*'/hostname='RAX3000M-Pro'/g" package/base-files/files/bin/config_generate
sed -i "s/timezone='.*'/timezone='CST-8'/g" package/base-files/files/bin/config_generate
if ! grep -q "zonename='Asia/Shanghai'" package/base-files/files/bin/config_generate; then
  sed -i "/timezone='CST-8'/a\\\t\tset system.@system[-1].zonename='Asia/Shanghai'" package/base-files/files/bin/config_generate
fi

# 3. 首次启动自动配置：默认 Aurora 科技主题 + 默认关闭 IPv6（纯 IPv4 二级路由）
mkdir -p files/etc/uci-defaults
cat > files/etc/uci-defaults/99-custom-defaults << 'EOF'
#!/bin/sh

# 设置默认主题为 Aurora（后台可随时切换 KuCat / Design）
if [ -d /www/luci-static/aurora ]; then
  uci set luci.main.mediaurlbase='/luci-static/aurora'
  uci commit luci
fi

# 默认关闭 IPv6（与当前 OpenClash ipv6: false 和二级路由环境对齐）
uci -q delete network.globals.ula_prefix
uci -q set network.wan.ipv6='0'
uci -q set network.wan6.disabled='1'
uci -q set network.wan6.auto='0'
uci -q set dhcp.lan.ra='disabled'
uci -q set dhcp.lan.dhcpv6='disabled'
uci -q set dhcp.lan.ndp='disabled'
uci -q set dhcp.@dnsmasq[0].filter_aaaa='1'
uci commit network
uci commit dhcp

exit 0
EOF
chmod +x files/etc/uci-defaults/99-custom-defaults

# 4. 预置官方 Mihomo (Meta) arm64 内核到 OpenClash（下载失败不中断编译，刷机后仍可在线更新）
mkdir -p files/etc/openclash/core
META_URL=$(curl -fsSL https://api.github.com/repos/MetaCubeX/mihomo/releases/latest \
  | grep -oE 'https://[^"]+mihomo-linux-arm64-v[^"]+\.gz' \
  | grep -v 'compatible' \
  | grep -v 'go12' \
  | head -n 1 || true)

if [ -n "$META_URL" ]; then
  echo "Downloading official Mihomo Meta core: $META_URL"
  if curl -fsSL "$META_URL" -o /tmp/clash_meta.gz; then
    gzip -dc /tmp/clash_meta.gz > files/etc/openclash/core/clash_meta
    chmod +x files/etc/openclash/core/clash_meta
    rm -f /tmp/clash_meta.gz
  fi
fi
