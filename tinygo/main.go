// Minimal TinyGo sketch that prints a counter over the default serial
// output once per second. Modeled after tinygo/src/examples/echo/echo.go.
//
// Expected on `xiao-esp32c3`: "boot", then "tick 0", "tick 1", ... on the
// board's USB-CDC endpoint (`/dev/cu.usbmodem*` on macOS).
// Actual on xiao-esp32c3 / macOS 15.7.4 / TinyGo 0.41.1: no output at all.
package main

import (
	"machine"
	"time"
)

var uart = machine.Serial

func main() {
	uart.Configure(machine.UARTConfig{})
	uart.Write([]byte("boot\r\n"))
	for i := 0; ; i++ {
		uart.Write([]byte("tick "))
		uart.Write(itoa(i))
		uart.Write([]byte("\r\n"))
		time.Sleep(time.Second)
	}
}

func itoa(n int) []byte {
	if n == 0 {
		return []byte{'0'}
	}
	var buf [20]byte
	i := len(buf)
	for n > 0 {
		i--
		buf[i] = byte('0' + n%10)
		n /= 10
	}
	return buf[i:]
}
