# BE6500 Ethernet bring-up only. Do not generate an installable image until
# bootloader, stock GPT and post-flash GPT layouts are independently verified.
define Device/jdcloud_be6500_ram
	$(call Device/FitImage)
	DEVICE_VENDOR := JDCloud
	DEVICE_MODEL := ZhaoYun BE6500
	DEVICE_VARIANT := RAM test only
	DEVICE_DTS := ipq5332-jdcloud-be6500
	SOC := ipq5332
	SUPPORTED_DEVICES := jdcloud,be6500
	DEVICE_PACKAGES := -uboot-envtools -wpad-basic-mbedtls \
		-kmod-usb3 -kmod-usb-dwc3 -kmod-usb-dwc3-qcom
	IMAGES :=
	KERNEL_INSTALL :=
endef
TARGET_DEVICES += jdcloud_be6500_ram

# Preserve the independent device-tree validation target.
ifeq ($(IB),)
ifneq ($(DUMP),1)
  $(eval $(call Device/Build/dtb,ipq5332-jdcloud-be6500,$(DTS_DIR)/qcom,ipq5332-jdcloud-be6500))
endif
endif
