# RAX3000M 算力版 (eMMC) 专属云编译工程

针对 **CMCC RAX3000M 算力版（1GB RAM + 64GB eMMC，官方 FIT `.itb` U-Boot）** 量身定制：

| 项目 | 定制规格 |
| :--- | :--- |
| **底包与驱动** | `chasey-dev/immortalwrt-mt798x-rebase`（`25.12` / ImmortalWrt 25.12 / Linux 6.12 + **MTK 闭源无线驱动 + 20261117 MT7981 固件** + 原生 eMMC FIT `.itb`） |
| **科技感主题** | **`Aurora`（极光，默认）** + **`KuCat`（酷猫毛玻璃）** + **`Design`（极简暗黑）**，后台随时秒切 |
| **科学上网** | **OpenClash**（预置官方 Mihomo Meta `arm64` 内核 + `dnsmasq-full` / `kmod-tun` / `nftables` 全套依赖） |
| **内网穿透/反代** | **Lucky**（DDNS / 反向代理 / 端口转发 / 自动 SSL 证书） |
| **轻 NAS 共享** | **Ksmbd**（内核级 SMB 共享，支持 `ext4/f2fs/exfat/ntfs3` + 自动挂载，充分利用多余 47GB eMMC 和 USB 口） |
| **基础维护** | 网页终端 `ttyd`、磁盘管理 `diskman`、UPnP、远程唤醒 `WOL`、`htop`、`lsblk`、`parted`（不含 Docker） |
| **默认网络** | 后台 **`http://192.168.2.1`**，默认 **关闭 IPv6**（纯 IPv4 二级路由，开箱即用） |

---

## 一、如何云编译（3 步出固件）

1. 在 GitHub 新建一个仓库（公开或私有均可），把本目录所有文件（含隐藏文件夹 `.github/`）上传 / 推送到仓库根目录。
2. 打开仓库页面 → 点击顶部 **Actions** → 左侧选择 **`Build RAX3000M eMMC (24.10-6.6 闭源驱动 + 科技主题)`**。
3. 点击右侧 **Run workflow** → 等待约 60–90 分钟编译完成。
4. 编译结束后，在仓库右侧 **Releases**（或本次运行的 Artifacts）里下载 **`*rax3000m*squashfs-sysupgrade.itb`**。

---

## 二、安全刷机步骤（无需动 U-Boot！）

你当前的分区布局已经是标准 FIT `.itb` 架构（`root=/dev/fit0`、`mmcblk0p5 production 10G`），**绝对不要重刷 U-Boot 或 GPT 分区表**。

1. **备份现有配置**（务必先做）：
   - 备份 OpenClash 配置文件（`股票日日发.yaml` / `人定胜天-OpenClash优化版.yaml`）
   - 在 Lucky 后台导出备份配置
2. **网页直刷**：
   - 登录路由器 LuCI → **系统 → 备份与升级 → 刷写新的固件**
   - 选择下载好的 **`*rax3000m*squashfs-sysupgrade.itb`**
   - **务必取消勾选「保留配置」**（OpenWrt 跨刷 ImmortalWrt 不可保留旧配置）
   - 点击刷写，等待约 2–3 分钟自动重启
3. **刷后恢复**：
   - 访问 `http://192.168.2.1` 设置管理密码
   - 重新配置 Wi-Fi 名称和密码
   - 导入 OpenClash 配置与 Lucky 备份
   - 如需把剩余 47GB（`mmcblk0p7`）共享给局域网电脑/手机：在「系统 → 挂载点」挂载后，进入「服务 → 网络共享 (Ksmbd)」添加共享目录即可
   - **注意**：如果开启 OpenClash TUN 模式后发现分流或测速异常，在防火墙 / 硬件加速设置里关闭 HNAT 硬件加速即可。
