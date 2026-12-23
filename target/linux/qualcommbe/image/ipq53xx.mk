# Compile the experimental BE6500 DTB without registering an installable
# firmware profile. The flash layout and boot format are not validated.
# DTB validation must not depend on a selected image profile.
ifeq ($(IB),)
ifneq ($(DUMP),1)
  $(eval $(call Device/Build/dtb,ipq5332-jdcloud-be6500,$(DTS_DIR)/qcom,ipq5332-jdcloud-be6500))
endif
endif
