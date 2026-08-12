# Prints "tick N" over the default REPL/serial once per second — same
# behavior as arduino/arduino.ino and tinygo/main.go. On xiao-esp32c3
# running MicroPython, print() goes to the USB-CDC endpoint, so this
# exercises the exact interface that TinyGo is silent on.
import time

print("boot")
n = 0
while True:
    print("tick", n)
    n += 1
    time.sleep(1)
