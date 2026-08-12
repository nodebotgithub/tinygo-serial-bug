// Control sketch — functionally identical to tinygo/main.go.
// Prints "tick N" over Serial once per second.
//
// Actual on xiao-esp32c3 / macOS 15.7.4 / arduino-cli 1.5.1 / esp32:esp32 3.3.11:
// prints as expected.

void setup() {
  Serial.begin(115200);
}

int n = 0;
void loop() {
  Serial.print("tick ");
  Serial.println(n++);
  delay(1000);
}
