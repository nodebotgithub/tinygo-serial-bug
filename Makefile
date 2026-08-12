BOARD_FQBN := esp32:esp32:XIAO_ESP32C3
TINYGO_TARGET := xiao-esp32c3

.PHONY: help flash-arduino flash-tinygo monitor clean

help:
	@echo "Targets:"
	@echo "  make flash-arduino   Compile+upload the Arduino sketch (control, works)"
	@echo "  make flash-tinygo    Compile+flash the TinyGo sketch (silent-serial bug)"
	@echo "  make monitor         Read /dev/cu.usbmodem* for 15 seconds"
	@echo "  make clean           Remove Arduino build artifacts"

flash-arduino:
	@PORT=$$(/bin/ls /dev/cu.usbmodem* 2>/dev/null | head -n1); \
	if [ -z "$$PORT" ]; then echo "No /dev/cu.usbmodem* device found"; exit 1; fi; \
	echo "Using port $$PORT"; \
	arduino-cli compile --fqbn $(BOARD_FQBN) arduino && \
	arduino-cli upload --fqbn $(BOARD_FQBN) --port $$PORT arduino

flash-tinygo:
	cd tinygo && tinygo flash -target=$(TINYGO_TARGET) .

monitor:
	@PORT=$$(/bin/ls /dev/cu.usbmodem* 2>/dev/null | head -n1); \
	if [ -z "$$PORT" ]; then echo "No /dev/cu.usbmodem* device found"; exit 1; fi; \
	echo "Reading $$PORT — press Ctrl-C to stop"; \
	exec /bin/cat $$PORT

clean:
	rm -rf arduino/build
