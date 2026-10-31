/*
 * ======================================================================================
 * ĐỒ ÁN MẠNG KHÔNG DÂY - CHỦ ĐỀ 9
 * SO SÁNH HIỆU NĂNG TRUYỀN DỮ LIỆU 4G LTE QUA HTTP VÀ MQTT
 * 
 * Trường Đại học Công nghệ - Đại học Quốc gia Hà Nội (VNU-UET)
 * Giảng viên hướng dẫn: ThS./TS. Lâm Sinh Công
 * Sinh viên thực hiện:
 *   1. Nguyễn Thanh Thế - 24022911 (Trưởng nhóm)
 *   2. Phạm Quốc Hưng   - 24022877
 *   3. Phùng Khắc Tâm   - 23020871
 * 
 * Phần cứng: ESP-WROOM-32 (DevKit V1 30-pin) + Module SIMCom A7680C-LANS
 * 
 * SƠ ĐỒ ĐẤU NỐI CHÂN:
 * ESP32 Pin        SIM A7680C Pin        Ghi chú
 * --------------------------------------------------------------------------------------
 * VIN (5V)   <---> VCC                   Cực (+) tụ hóa 1000uF mắc song song lọc nguồn
 * GND        <---> GND                   Cực (-) tụ hóa
 * D17 (TX2)  <---> RX                    Truyền tín hiệu từ ESP32 sang SIM
 * D16 (RX2)  <---> TX                    Nhận tín hiệu từ SIM sang ESP32
 * ======================================================================================
 */

#include <Arduino.h>

#define RX2_PIN 16
#define TX2_PIN 17

HardwareSerial simSerial(2);

void setup() {
  Serial.begin(115200);
  simSerial.begin(115200, SERIAL_8N1, RX2_PIN, TX2_PIN);
  delay(500);

  Serial.println("\n========================================================");
  Serial.println("=== ESP32 4G BENCHMARK BRIDGE READY ===");
  Serial.println("========================================================");
}

void loop() {
  while (simSerial.available()) {
    Serial.write(simSerial.read());
  }
  while (Serial.available()) {
    simSerial.write(Serial.read());
  }
}
