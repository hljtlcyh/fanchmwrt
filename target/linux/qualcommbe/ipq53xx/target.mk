SUBTARGET:=ipq53xx
BOARDNAME:=Qualcomm Atheros IPQ53xx
DEFAULT_PACKAGES += kmod-dsa-qca8k

define Target/Description
	Build firmware components for Qualcomm Atheros IPQ53xx based boards.
	JDCloud ZhaoYun BE6500 supports an experimental RAM-only test image.
	Installation and upgrade images remain disabled until the boot and
	storage layouts and hardware are validated.
endef
