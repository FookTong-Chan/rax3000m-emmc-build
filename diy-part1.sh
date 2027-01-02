#!/bin/bash
set -e

mkdir -p package/custom

# 1. OpenClash (官方最新版)
git clone --depth=1 --filter=blob:none --sparse https://github.com/vernesong/OpenClash.git package/custom/OpenClash-tmp
git -C package/custom/OpenClash-tmp sparse-checkout set luci-app-openclash
mv package/custom/OpenClash-tmp/luci-app-openclash package/custom/luci-app-openclash
rm -rf package/custom/OpenClash-tmp

# 2. Lucky (DDNS / 反代 / 端口转发 / 自动证书)
git clone --depth=1 https://github.com/gdy666/luci-app-lucky.git package/custom/luci-app-lucky

# 3. 科技感主题 (Aurora 默认 + KuCat 酷猫毛玻璃)
# Aurora (现代 Vite + Tailwind 极光科技风，带 ⌘K 快捷面板)
git clone --depth=1 https://github.com/eamonxg/luci-theme-aurora.git package/custom/luci-theme-aurora
git clone --depth=1 https://github.com/eamonxg/luci-app-aurora-config.git package/custom/luci-app-aurora-config || true

# KuCat (酷猫毛玻璃流光风)
git clone --depth=1 https://github.com/sirpdboy/luci-theme-kucat.git package/custom/luci-theme-kucat
