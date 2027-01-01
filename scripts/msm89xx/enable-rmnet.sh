#!/bin/bash
# Enable the Qualcomm RmNet USB gadget function (1002 kernel patch) in the
# OpenWrt build. Run from the openwrt tree after package/. has been copied.
set -eu
python3 - <<'PY'
from pathlib import Path
p = Path('package/kernel/linux/modules/usb.mk')
s = p.read_text()
if 'KernelPackage/usb-gadget-rmnet' not in s:
    block = '''define KernelPackage/usb-gadget-rmnet
  TITLE:=USB Qualcomm RmNet gadget function (BAM-DMUX)
  KCONFIG:=CONFIG_USB_F_RMNET
  FILES:= $(LINUX_DIR)/drivers/usb/gadget/function/usb_f_rmnet.ko
  AUTOLOAD:=$(call AutoLoad,52,usb_f_rmnet)
  $(call AddDepends/usbgadget,+kmod-usb-lib-composite +kmod-bam-dmux)
endef
define KernelPackage/usb-gadget-rmnet/description
  Qualcomm RmNet USB gadget function using qcom_bam_dmux.
endef
$(eval $(call KernelPackage,usb-gadget-rmnet))

'''
    marker = 'define KernelPackage/usb-gadget-serial\n'
    if marker not in s:
        raise SystemExit('usb-gadget-serial marker not found')
    s = s.replace(marker, block + marker, 1)
    p.write_text(s)
    print('usb.mk: added kmod-usb-gadget-rmnet')
PY
grep -q '^CONFIG_PACKAGE_kmod-usb-gadget-rmnet=' .config || echo 'CONFIG_PACKAGE_kmod-usb-gadget-rmnet=y' >> .config
# Also enable the kernel symbol itself: kmod KCONFIG is a dependency check,
# it does not turn the new kernel Kconfig symbol on by itself.
if [ -f target/linux/msm89xx/config-7.4 ]; then
	grep -q '^CONFIG_USB_F_RMNET=' target/linux/msm89xx/config-7.4 || echo 'CONFIG_USB_F_RMNET=m' >> target/linux/msm89xx/config-7.4
	echo 'kernel config USB_F_RMNET=m enabled'
fi
echo 'rmnet gadget enabled'
