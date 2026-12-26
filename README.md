# 4G-UFI-5625（jz02v10）ImmortalWrt 自用编译仓库

本仓库由 [xuxin1955/Actions](https://github.com/xuxin1955/Actions) **fork** 而来，仅用于 **个人自用的 4G-UFI-5625（高通 MSM8916 / 随身 WiFi 4G 网卡）设备编译 ImmortalWrt 固件**。

> 原仓库作者的完整说明、致谢与刷机教程保留在下方（“Credits”及之后），本仓库没有改变原仓库的开源许可与署名。

## 这个 fork 用来做什么

- 目标设备：**4G-UFI-5625（板型 jz02v10，MSM8916，aarch64，高通 410 基带）**，希望把它用作 Windows 侧 4G 上网卡 / 手机网络设备。
- 编译入口：GitHub Actions → `Build_imm_8916`（手动 `workflow_dispatch`，参数 `ssh=false`、`log_switch=false` 默认值）。该 workflow 会批量编译多个 `openstick-*` msm8916 设备 profile，本设备使用其中的 **openstick-jz02v10** 产物（`squashfs-sysupgrade.bin` / `squashfs-boot.img` / `squashfs-system.img` / `flash.zip`）。
- 产物发布到本仓库的 **Releases**（tag 形如 `MSM8916-YYYY.MM.DD-Vx`），刷机方式见下方“Credits”。

## 本 fork 相对上游的改动（2026-12-26）

1. **7.4 内核补丁** `scripts/msm89xx/target/linux/msm89xx/patches-7.4/1000-rpmsg-wwan-ctrl-add-diag-qcdm.patch`
   - 在 `rpmsg_wwan_ctrl` 的 `id_table` 中增加 `{ .name = "DIAG", .driver_data = WWAN_PORT_QCDM }`；
   - 使 msm8916 的 SMD `DIAG` 通道绑定到 wwan core，生成 `/dev/wwan0qcdm0` 诊断串口（QCDM），为后续操作基带 diag 通道铺路。
2. **预检脚本修复** `scripts/msm89xx/check-kernel-patches-8916.sh`
   - `100[0-4]` 守卫块里的 5 个检查改用 `check_ath_landing`（T3 树），修复因新增 1000 号补丁触发预检必失败的问题（与补丁内容无关）。
3. **README.md**：补充本 fork 的用途说明与改动记录。

> 未改动 `config-7.4`、`modules.mk`、`netdevices.mk`、`.config`（jz02v10 等）等文件。原厂/上游的其他 workflow 与设备配置未改。

## 已编译产物与刷机备忘

- 成功构建：`Build_imm_8916` run #4（commit `5a54ef9`），Release tag **`MSM8916-2026.12.26-V4`**。
- 7.4 固件自带 `/lib/upgrade/platform.sh`：刷入 7.4 之后，后续新固件可以直接在设备内 `sysupgrade -v /tmp/<...>.bin`（或 LuCI 系统 → 备份/升级）升级；首次从旧固件刷入可用 fastboot（`adb reboot bootloader` 后 `fastboot flash boot …-squashfs-boot.img`、`fastboot flash rootfs …-squashfs-system.img`）。
- 7.4 上已验证：`/dev/wwan0qcdm0` 出现（dmesg `wwan wwan0: port wwan0qcdm0 attached`），4G 数据经 ModemManager/qmi 可拨号（wwan0 获取运营商 IP）。

## Credits（原文保留）

从 xuxin1955/Actions fork

- msm8916的包刷机 
- web在线升级没变化使用flash.zip线刷一下最新固件即可
-
- 想快速进bootloader模式线刷小技巧 重启就是bootloader模式了
- 系统内执行 dd if=/dev/zero of=/dev/mmcblk0p12 bs=4M sync
-
- 强制升级命令
- 把固件immortalwrt-msm89xx-msm8916-openstick-jz02v10-squashfs-sysupgrade.bin 推送到tmp目录
- 终端ssh登录进去执行以下命令强制刷写固件
- 
- cd /tmp
- F=immortalwrt-msm89xx-msm8916-openstick-jz02v10-squashfs-sysupgrade.bin
- B=sysupgrade-openstick-jz02v10/
- tar -xOf "$F" "${B}kernel" | dd of=/dev/mmcblk0p12 bs=4096 conv=fsync
- tar -xOf "$F" "${B}root"   | dd of=/dev/mmcblk0p14 bs=4096 conv=fsync
- sync
- 成功后强制断电上电开机！

- 


- 首次刷机下载仓库 flash.zip解压 注意不执行这一步无法开机
- immortalwrt-msm89xx-msm8916-openstick-jz02v10-squashfs-system.img改名为rootfs.img
- immortalwrt-msm89xx-msm8916-openstick-jz02v10-squashfs-boot.img改名为boot.img
- boot.img和rootfs.img放解压好的flash目录去！
- windows执行flash.bat刷机 linux系统执行./flash.sh刷机  
- 后续直接支持系统内在线升级刷机直接下载 immortalwrt-msm89xx-msm8916-openstick-jz02v10-squashfs-sysupgrade.bin 
- 其他机型按型号下载替换



- [GitHub Actions](https://github.com/features/actions)
- [OpenWrt](https://github.com/openwrt/openwrt)
- [immortalwrt](https://github.com/immortalwrt/immortalwrt)
- [lede](https://github.com/coolsnowwolf/lede)

-

- 使用 [AN758x-Stock2UBI](https://github.com/pbs05/an758x-stock2ubi) 备份原厂闪存并安装 UBI 布局。启动镜像和 Web 恢复界面由 [AN758x U-Boot](https://github.com/pbs05/uboot-an758x) 提供。
