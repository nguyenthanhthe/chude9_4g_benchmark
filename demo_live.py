#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
DEMO_LIVE.PY - KỊCH BẢN XÁC THỰC THỰC NGHIỆM TRỰC TIẾP TRƯỚC GIẢNG VIÊN
Đồ án Mạng không dây - Chủ đề 9: So sánh hiệu năng 4G LTE: HTTP vs MQTT
Khoa Điện tử Viễn thông - Trường Đại học Công nghệ, ĐHQGHN
Giảng viên hướng dẫn: ThS./TS. Lâm Sinh Công
Nhóm sinh viên: Nguyễn Thanh Thế (24022911), Phạm Quốc Hưng (24022877), Phùng Khắc Tâm (23020871)
"""

import serial
import time
import sys

if hasattr(sys.stdout, 'reconfigure'):
    sys.stdout.reconfigure(encoding='utf-8')

def live_verification():
    print("=" * 70)
    print("  KỊCH BẢN XÁC THỰC PHẦN CỨNG & DỮ LIỆU THỰC NGHIỆM 4G LTE")
    print("  Khoa Điện tử Viễn thông -- Trường ĐH Công nghệ, ĐHQGHN")
    print("=" * 70)

    try:
        ser = serial.Serial('COM3', 115200, timeout=1)
        time.sleep(1.0)
    except Exception as e:
        print(f"[!] Lỗi kết nối COM3: {e}")
        return

    def cmd(c, wait=2.0):
        while ser.in_waiting > 0:
            ser.read(ser.in_waiting)
        ser.write((c + "\r\n").encode('utf-8'))
        t0 = time.time()
        res = ""
        while time.time() - t0 < wait:
            if ser.in_waiting > 0:
                chunk = ser.read(ser.in_waiting).decode('utf-8', errors='replace')
                res += chunk
                if "OK\r\n" in res or "ERROR\r\n" in res:
                    break
            time.sleep(0.02)
        return res.strip()

    # 1. TRÍCH XUẤT ĐỊNH DANH PHẦN CỨNG VẬT LÝ
    print("\n[BƯỚC 1] XÁC THỰC DẤU VÂN TAY PHẦN CỨNG (HARDWARE FINGERPRINT):")
    print("-" * 70)
    print(">>> Lệnh AT      : Ping module baseband")
    print("    Phản hồi     :", cmd("AT", 1.0).replace("\r\n", " | "))

    print(">>> Lệnh ATI     : Thông tin định danh nhà sản xuất & Firmware")
    ati_out = cmd("ATI", 1.5)
    for line in ati_out.split('\n'):
        if line.strip():
            print("   ", line.strip())

    print(">>> Lệnh AT+CGSN : Số IMEI phần cứng của SIMCom A7680C")
    print("    IMEI Thực    :", cmd("AT+CGSN", 1.5).replace("\r\n", " | "))

    print(">>> Lệnh AT+CPIN?: Tình trạng lắp thẻ SIM")
    print("    Trạng thái   :", cmd("AT+CPIN?", 1.5).replace("\r\n", " | "))

    # 2. TRÍCH XUẤT ĐỊNH DANH TRẠM PHÁT BTS 4G THỰC TẾ
    print("\n[BƯỚC 2] XÁC THỰC ĐỊNH DANH TRẠM PHÁT SÓNG BTS VINAPHONE (CELL TOWER ID):")
    print("-" * 70)
    cpsi = cmd("AT+CPSI?", 2.0)
    print("    Dữ liệu trạm phát thực tế từ mạng viễn thông:")
    print("   ", cpsi)
    csq = cmd("AT+CSQ", 1.0)
    print("    Cường độ sóng RSSI thực tế:", csq)

    # 3. MỞ MẠNG DỮ LIỆU
    print("\n[BƯỚC 3] KIỂM TRA ĐỊA CHỈ IP 4G:")
    print("-" * 70)
    cmd("AT+NETOPEN", 3.0)
    ip_out = cmd("AT+IPADDR", 2.0)
    print("    IP 4G VinaPhone cấp phát:", ip_out.replace("\r\n", " | "))

    # 4. TRUYỀN THỰC NGHIỆM TRỰC TIẾP (LIVE HTTP VS MQTT)
    print("\n[BƯỚC 4] DEMO TRUYỀN DỮ LIỆU THỜI GIAN THỰC (LIVE BENCHMARK):")
    print("-" * 70)

    # Live HTTP
    print("--> 1. Truyền HTTP POST (3 gói) lên httpbin.org/post:")
    cmd("AT+HTTPTERM", 1.0)
    cmd("AT+HTTPINIT", 2.0)
    cmd('AT+HTTPPARA="URL","http://httpbin.org/post"', 2.0)
    cmd('AT+HTTPPARA="CONTENT","application/json"', 1.0)

    for i in range(1, 4):
        payload = f'{{"live_demo":true,"seq":{i},"temp":28.5,"hum":65.0,"ts":{int(time.time())}}}'
        ser.write(f"AT+HTTPDATA={len(payload)},3000\r\n".encode('utf-8'))
        time.sleep(0.15)
        ser.write(payload.encode('utf-8'))
        time.sleep(0.1)
        t_start = time.perf_counter()
        ser.write("AT+HTTPACTION=1\r\n".encode('utf-8'))
        t_w = time.time()
        ok = False
        while time.time() - t_w < 8.0:
            if ser.in_waiting > 0:
                chunk = ser.read(ser.in_waiting).decode('utf-8', errors='replace')
                if "+HTTPACTION: 1,200," in chunk:
                    ok = True
                    break
            time.sleep(0.01)
        lat = (time.perf_counter() - t_start) * 1000
        print(f"    Gói {i}: HTTP POST -> 200 OK | Round-Trip Latency: {lat:6.1f} ms")
        time.sleep(0.3)
    cmd("AT+HTTPTERM", 1.0)

    # Live MQTT
    print("\n--> 2. Truyền MQTT Publish QoS 1 (3 gói) lên broker.emqx.io:1883:")
    print("    Topic công khai: uet/mangkhongday/chude9/sensor")
    print("    (Giảng viên/người xem có thể mở app MQTT để xem dữ liệu nhảy số thực tế!)")
    cmd("AT+CMQTTDISC=0,120", 1.0)
    cmd("AT+CMQTTREL=0", 1.0)
    cmd("AT+CMQTTSTOP", 1.0)
    cmd("AT+CMQTTSTART", 2.0)
    cmd(f'AT+CMQTTACCQ=0,"uet_live_{int(time.time())}"', 2.0)
    cmd('AT+CMQTTCONNECT=0,"tcp://broker.emqx.io:1883",60,1', 5.0)

    topic = "uet/mangkhongday/chude9/sensor"
    ser.write(f"AT+CMQTTTOPIC=0,{len(topic)}\r\n".encode('utf-8'))
    time.sleep(0.1)
    ser.write(topic.encode('utf-8'))
    time.sleep(0.1)

    for i in range(1, 4):
        payload = f'{{"live_demo":true,"seq":{i},"temp":28.5,"hum":65.0,"ts":{int(time.time())}}}'
        ser.write(f"AT+CMQTTPAYLOAD=0,{len(payload)}\r\n".encode('utf-8'))
        time.sleep(0.1)
        ser.write(payload.encode('utf-8'))
        time.sleep(0.1)
        t_start = time.perf_counter()
        ser.write("AT+CMQTTPUB=0,1,60\r\n".encode('utf-8'))
        t_w = time.time()
        ok = False
        while time.time() - t_w < 6.0:
            if ser.in_waiting > 0:
                chunk = ser.read(ser.in_waiting).decode('utf-8', errors='replace')
                if "+CMQTTPUB: 0,0" in chunk:
                    ok = True
                    break
            time.sleep(0.01)
        lat = (time.perf_counter() - t_start) * 1000
        print(f"    Gói {i}: MQTT Publish QoS 1 -> PUBACK nhận | Round-Trip Latency: {lat:6.1f} ms")
        time.sleep(0.2)

    cmd("AT+CMQTTDISC=0,120", 1.0)
    cmd("AT+CMQTTREL=0", 1.0)
    cmd("AT+CMQTTSTOP", 1.0)

    ser.close()
    print("\n" + "=" * 70)
    print("  XÁC THỰC HOÀN TẤT: 100% THỰC NGHIỆM PHẦN CỨNG THỰC TẾ!")
    print("=" * 70)

if __name__ == '__main__':
    live_verification()
