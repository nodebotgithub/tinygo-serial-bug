BOARD_FQBN := esp32:esp32:XIAO_ESP32C3
TINYGO_TARGET := xiao-esp32c3
MICROPYTHON_FIRMWARE ?= $(wildcard micropython/firmware/*.bin)

.PHONY: help flash-arduino flash-tinygo flash-micropython-firmware flash-micropython monitor clean

help:
	@echo "Targets:"
	@echo "  make flash-arduino              Compile+upload the Arduino sketch (control, works)"
	@echo "  make flash-tinygo               Compile+flash the TinyGo sketch (silent-serial bug)"
	@echo "  make flash-micropython-firmware Erase + install MicroPython firmware (one-time)"
	@echo "  make flash-micropython          Upload micropython/main.py to a MicroPython board"
	@echo "  make monitor                    Read /dev/cu.usbmodem* — Ctrl-C to stop"
	@echo "  make clean                      Remove Arduino build artifacts"

flash-arduino:
	@PORT=$$(/bin/ls /dev/cu.usbmodem* 2>/dev/null | head -n1); \
	if [ -z "$$PORT" ]; then echo "No /dev/cu.usbmodem* device found"; exit 1; fi; \
	echo "Using port $$PORT"; \
	arduino-cli compile --fqbn $(BOARD_FQBN) arduino && \
	arduino-cli upload --fqbn $(BOARD_FQBN) --port $$PORT arduino

flash-tinygo:
	cd tinygo && tinygo flash -target=$(TINYGO_TARGET) .

flash-micropython-firmware:
	@if [ -z "$(MICROPYTHON_FIRMWARE)" ] || [ ! -f "$(MICROPYTHON_FIRMWARE)" ]; then \
	  echo "No MicroPython firmware found."; \
	  echo "Download the ESP32_GENERIC_C3 build from"; \
	  echo "  https://micropython.org/download/ESP32_GENERIC_C3/"; \
	  echo "and drop the .bin into micropython/firmware/ (or set MICROPYTHON_FIRMWARE=path/to.bin)."; \
	  exit 1; \
	fi; \
	PORT=$$(/bin/ls /dev/cu.usbmodem* 2>/dev/null | head -n1); \
	if [ -z "$$PORT" ]; then echo "No /dev/cu.usbmodem* device found"; exit 1; fi; \
	echo "Using port $$PORT with firmware $(MICROPYTHON_FIRMWARE)"; \
	esptool.py --chip esp32c3 --port $$PORT erase_flash && \
	esptool.py --chip esp32c3 --port $$PORT --baud 460800 write_flash 0x0 $(MICROPYTHON_FIRMWARE)

flash-micropython:
	@command -v mpremote >/dev/null 2>&1 || { \
	  echo "mpremote not found — install with 'pip install mpremote' or 'brew install mpremote'"; exit 1; }
	@PORT=$$(/bin/ls /dev/cu.usbmodem* 2>/dev/null | head -n1); \
	if [ -z "$$PORT" ]; then echo "No /dev/cu.usbmodem* device found"; exit 1; fi; \
	echo "Using port $$PORT"; \
	mpremote connect $$PORT fs cp micropython/main.py :main.py && \
	mpremote connect $$PORT reset

monitor:
	@PORT=$$(/bin/ls /dev/cu.usbmodem* 2>/dev/null | head -n1); \
	if [ -z "$$PORT" ]; then echo "No /dev/cu.usbmodem* device found"; exit 1; fi; \
	echo "Reading $$PORT — press Ctrl-C to stop"; \
	exec /bin/cat $$PORT

clean:
	rm -rf arduino/build
