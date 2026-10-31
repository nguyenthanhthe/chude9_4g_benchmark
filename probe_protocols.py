import serial
import time
import sys

def probe():
    print("=== BAT DAU PROBE HTTP VA MQTT TREN A7680C ===")
    ser = serial.Serial('COM3', 115200, timeout=1)
    time.sleep(0.5)

    def cmd(c, wait=2.0):
        print(f"\n[SEND] >>> {c}")
        ser.write((c + "\r\n").encode('utf-8'))
        t0 = time.time()
        res = ""
        while time.time() - t0 < wait:
            if ser.in_waiting > 0:
                chunk = ser.read(ser.in_waiting).decode('utf-8', errors='replace')
                sys.stdout.write(chunk)
                sys.stdout.flush()
                res += chunk
            time.sleep(0.05)
        return res

    cmd("AT", 1)
    cmd("AT+CSQ", 1)
    cmd("AT+NETOPEN", 3)
    cmd("AT+IPADDR", 2)

    # 1. Test HTTP
    print("\n--- TEST HTTP COMMANDS ---")
    cmd("AT+HTTPINIT", 2)
    cmd('AT+HTTPPARA="URL","http://httpbin.org/post"', 2)
    cmd('AT+HTTPPARA="CONTENT","application/json"', 2)
    
    # send data test
    payload = '{"test":1}'
    print(f"\n[SEND DATA] AT+HTTPDATA={len(payload)},5000")
    ser.write(f"AT+HTTPDATA={len(payload)},5000\r\n".encode('utf-8'))
    time.sleep(0.5)
    ser.write(payload.encode('utf-8'))
    time.sleep(1)
    if ser.in_waiting > 0:
        print(ser.read(ser.in_waiting).decode('utf-8', errors='replace'))

    cmd("AT+HTTPACTION=1", 8)
    cmd("AT+HTTPREAD=0,200", 3)
    cmd("AT+HTTPTERM", 2)

    # 2. Test MQTT
    print("\n--- TEST MQTT COMMANDS ---")
    cmd("AT+CMQTTSTART", 3)
    cmd('AT+CMQTTACCQ=0,"esp32_uet_test"', 2)
    cmd('AT+CMQTTCONNECT=0,"tcp://broker.emqx.io:1883",60,1', 6)
    
    topic = "uet/chude9/test"
    print(f"\n[SEND TOPIC] AT+CMQTTTOPIC=0,{len(topic)}")
    ser.write(f"AT+CMQTTTOPIC=0,{len(topic)}\r\n".encode('utf-8'))
    time.sleep(0.3)
    ser.write(topic.encode('utf-8'))
    time.sleep(0.5)
    if ser.in_waiting > 0:
        print(ser.read(ser.in_waiting).decode('utf-8', errors='replace'))

    mqtt_payload = '{"node":1,"temp":28.5}'
    print(f"\n[SEND PAYLOAD] AT+CMQTTPAYLOAD=0,{len(mqtt_payload)}")
    ser.write(f"AT+CMQTTPAYLOAD=0,{len(mqtt_payload)}\r\n".encode('utf-8'))
    time.sleep(0.3)
    ser.write(mqtt_payload.encode('utf-8'))
    time.sleep(0.5)
    if ser.in_waiting > 0:
        print(ser.read(ser.in_waiting).decode('utf-8', errors='replace'))

    cmd("AT+CMQTTPUB=0,1,60", 4)
    cmd("AT+CMQTTDISC=0,120", 3)
    cmd("AT+CMQTTREL=0", 2)
    cmd("AT+CMQTTSTOP", 2)

    ser.close()
    print("\n=== KET THUC PROBE ===")

if __name__ == '__main__':
    probe()
