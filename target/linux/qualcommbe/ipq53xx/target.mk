SUBTARGET:=ipq53xx
BOARDNAME:=Qualcomm Atheros IPQ53xx
DEFAULT_PACKAGES += kmod-dsa-qca8k

define Target/Description
	Build firmware components for Qualcomm Atheros IPQ53xx based boards.
	JDCloud ZhaoYun BE6500 board image is intentionally not enabled until
	the board DTS, QCA8386 switch path, and image layout are validated.
endef
