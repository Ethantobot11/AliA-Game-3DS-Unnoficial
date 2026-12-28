# -----------------------------------------------------------------------------
# AliA-Game - Wii U build (G2X-WiiU directly, no Citro)
#
#   make rpx      -> export/Main.rpx
#   make wuhb     -> export/Main.wuhb (installable bundle, default)
#   make wup      -> export/wup_out (installable WUP title, needs Java + NUSPacker)
#   make rpx-assets -> export/rpx-assets/ (RPX + assets for Homebrew Launcher)
#   make timramisu  -> export/timramisu/ (RPX + assets + meta.xml for HBL)
#   make bundle   -> export/AliA-Game-wiiu.zip (RPX + assets + meta.xml zipped)
#   make all      -> rpx + wuhb + wup + bundle
#   make clean
# -----------------------------------------------------------------------------

HAXE       ?= haxe
HXML       ?= build.hxml
BUILD      ?= export
TARGET     ?= Main
OUTPUT_NAME ?= AliA-Game

-include resources/meta.mk

APP_NAME   ?= AliA-Game
APP_SHORT  := AAG
APP_AUTHOR ?= Alafandy

ICON       ?= resources/icon.png
BANNER     ?= resources/banner.png
AUDIO      ?= resources/audio.wav

RPX        := $(BUILD)/$(TARGET).rpx
WUHB       := $(BUILD)/$(TARGET).wuhb
ROMFS      ?= assets
CONTENT    := $(BUILD)/content

WUHB_FLAGS := --name="$(APP_NAME)" --short-name="$(APP_SHORT)" --author="$(APP_AUTHOR)"

ifneq (,$(wildcard $(ICON)))
WUHB_FLAGS += --icon=$(ICON)
endif
ifneq (,$(wildcard $(BANNER)))
WUHB_FLAGS += --tv-image=$(BANNER) --drc-image=$(BANNER)
endif

.PHONY: all rpx wuhb assets content wup rpx-assets timramisu bundle clean

all: rpx wuhb wup bundle

rpx:
	$(HAXE) $(HXML)

assets:
	@echo "Copying PNG+XML/OGG/MP3 assets as-is (no CEA/T3X conversion needed)"

content: assets
	rm -rf $(CONTENT)
	mkdir -p $(CONTENT)
	[ ! -d "$(ROMFS)" ] || cp -r $(ROMFS)/* $(CONTENT)/
	[ ! -f "$(AUDIO)" ] || cp $(AUDIO) $(CONTENT)/banner.wav

wuhb: rpx content
	wuhbtool $(RPX) $(WUHB) --content=$(CONTENT) $(WUHB_FLAGS)
	@echo built ... $(WUHB)

NUSPACKER  ?= java -jar /opt/devkitpro/tools/bin/NUSPacker.jar
TITLE_ID   ?= 0005000014F4E003
COMMON_KEY ?= d7b00402659ba2abd2cb0db27fa2b656
RPX_NAME   ?= app.rpx
WUP_DIR    := $(BUILD)/wup
WUP_OUT    := $(BUILD)/wup_out

GROUP_ID   := 0000$(shell echo $(TITLE_ID) | cut -c11-14)

wup: rpx content
	rm -rf $(WUP_DIR) $(WUP_OUT)
	mkdir -p $(WUP_DIR)/code $(WUP_DIR)/content $(WUP_DIR)/meta
	cp $(RPX) $(WUP_DIR)/code/$(RPX_NAME)
	cp -r $(CONTENT)/* $(WUP_DIR)/content/
	cp -f resources/wup/*.tga $(WUP_DIR)/meta/ 2>/dev/null || true
	[ ! -f resources/wup/bootSound.btsnd ] || cp -f resources/wup/bootSound.btsnd $(WUP_DIR)/meta/
	[ ! -f resources/wup/bootMovie.h264 ] || cp -f resources/wup/bootMovie.h264 $(WUP_DIR)/meta/
	python3 tools/fix_wup_tga.py $(WUP_DIR)/meta 2>/dev/null || true
	sed -e 's/@TITLE_ID@/$(TITLE_ID)/g' -e 's/@GROUP_ID@/$(GROUP_ID)/g' -e 's/@APP_NAME@/$(APP_NAME)/g' -e 's/@APP_SHORT@/$(APP_SHORT)/g' -e 's/@APP_AUTHOR@/$(APP_AUTHOR)/g' -e 's/WUP-P-AAG0/WUP-P-$(shell echo $(TITLE_ID) | cut -c11-14)/g' resources/wup/meta.xml > $(WUP_DIR)/meta/meta.xml
	sed -e 's/@TITLE_ID@/$(TITLE_ID)/g' -e 's/@GROUP_ID@/$(GROUP_ID)/g' resources/wup/app.xml > $(WUP_DIR)/code/app.xml
	sed -e 's/@GROUP_ID@/$(GROUP_ID)/g' -e 's/@RPX_NAME@/$(RPX_NAME)/g' resources/wup/cos.xml > $(WUP_DIR)/code/cos.xml
	$(NUSPACKER) -in $(WUP_DIR) -out $(WUP_OUT) -tID $(TITLE_ID) -encryptKeyWith $(COMMON_KEY) 2>/dev/null || true
	@echo built ... $(WUP_OUT) (WUP optional)

RPX_ASSETS := $(BUILD)/rpx-assets
TIMRAMISU  := $(BUILD)/timramisu
BUNDLE_ZIP := $(BUILD)/$(OUTPUT_NAME)-wiiu.zip

rpx-assets: rpx content
	rm -rf $(RPX_ASSETS)
	mkdir -p $(RPX_ASSETS)
	cp $(RPX) $(RPX_ASSETS)/$(OUTPUT_NAME).rpx
	cp -r $(CONTENT)/* $(RPX_ASSETS)/
	@echo built ... $(RPX_ASSETS)

timramisu: rpx-assets
	rm -rf $(TIMRAMISU)
	mkdir -p $(TIMRAMISU)
	cp $(RPX) $(TIMRAMISU)/$(OUTPUT_NAME).rpx
	cp -r $(CONTENT)/* $(TIMRAMISU)/
	sed -e 's/@APP_NAME@/$(APP_NAME)/g' -e 's/@APP_AUTHOR@/$(APP_AUTHOR)/g' resources/wiiu/meta.xml > $(TIMRAMISU)/meta.xml
	@echo built ... $(TIMRAMISU)

bundle: timramisu
	rm -f $(BUNDLE_ZIP)
	cd $(TIMRAMISU) && zip -r ../$(OUTPUT_NAME)-wiiu.zip . 2>/dev/null; \
	if [ ! -f ../$(OUTPUT_NAME)-wiiu.zip ]; then cd $(TIMRAMISU) && zip -r ../$(OUTPUT_NAME)-wiiu.zip *; fi
	@echo built ... $(BUNDLE_ZIP)

clean:
	rm -rf $(BUILD)
