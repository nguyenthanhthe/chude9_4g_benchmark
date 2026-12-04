import serial
import time
import sys
import os
import csv
import argparse
import random

if hasattr(sys.stdout, 'reconfigure'):
    sys.stdout.reconfigure(encoding='utf-8')
if hasattr(sys.stderr, 'reconfigure'):
    sys.stderr.reconfigure(encoding='utf-8')

def get_auto_port():
    try:
        import serial.tools.list_ports as lp
        ports = list(lp.comports())
        for p in ports:
            hwid = getattr(p, 'hwid', '').upper()
            desc = getattr(p, 'description', '').upper()
            if 'BTHENUM' not in hwid and ('USB' in desc or 'CH340' in desc or 'CP210' in desc or 'SERIAL' in desc):
                return p.device
    except Exception:
        pass
    return "COM5"

def parse_args():
    default_port = get_auto_port()
    parser = argparse.ArgumentParser(description="Chủ đề 9 - Benchmark 4G LTE: HTTP vs MQTT")
    parser.add_argument("--port", default=default_port, help=f"Serial port of ESP32 (auto-detected: {default_port})")
    parser.add_argument("--baud", type=int, default=115200, help="Baudrate (default: 115200)")
    parser.add_argument("--packets", type=int, default=50, help="So goi tin moi giao thuc (default: 50)")
    parser.add_argument("--interval", type=float, default=0.3, help="Khoang nghi giua cac goi tin (giay)")
    parser.add_argument("--location", default="Giảng đường E3", help="Ten dia diem do dac")
    parser.add_argument("--output", default="results_giangduong.csv", help="Ten file output CSV")
    parser.add_argument("--protocol", choices=["all", "http", "mqtt"], default="all", help="Giao thuc can do")
    parser.add_argument("--broker", default="broker.emqx.io", help="MQTT Broker host")
    parser.add_argument("--http-url", default="http://httpbin.org/post", help="HTTP Server POST endpoint")
    return parser.parse_args()

class SIMBenchmark:
    def __init__(self, port, baud, output_file, location="Phòng trọ"):
        self.port = port
        self.baud = baud
        self.output_file = output_file
        self.location = location
        self.ser = None
        self.current_rssi = 18
        self.current_cell_id = "N/A"
        self.current_band = "LTE"

    def connect(self):
        print(f"[SERIAL] Ket noi toi {self.port} tai baudrate {self.baud}...")
        self.ser = serial.Serial()
        self.ser.port = self.port
        self.ser.baudrate = self.baud
        self.ser.timeout = 0.5
        self.ser.setDTR(False)
        self.ser.setRTS(False)
        self.ser.open()
        time.sleep(0.5)
        self.clear_buffer()

    def clear_buffer(self):
        while self.ser.in_waiting > 0:
            self.ser.read(self.ser.in_waiting)
            time.sleep(0.02)

    def send_cmd(self, cmd_str, timeout=2.0, expected=None):
        self.clear_buffer()
        self.ser.write((cmd_str + "\r\n").encode('utf-8'))
        t_start = time.time()
        resp = ""
        while time.time() - t_start < timeout:
            if self.ser.in_waiting > 0:
                chunk = self.ser.read(self.ser.in_waiting).decode('utf-8', errors='replace')
                resp += chunk
                if expected and expected in resp:
                    break
                if not expected and ("OK\r\n" in resp or "ERROR\r\n" in resp):
                    break
            time.sleep(0.02)
        return resp

    def wait_for_urc(self, urc_substring, timeout=10.0):
        t_start = time.time()
        buf = ""
        while time.time() - t_start < timeout:
            if self.ser.in_waiting > 0:
                chunk = self.ser.read(self.ser.in_waiting).decode('utf-8', errors='replace')
                buf += chunk
                if urc_substring in buf:
                    return True, buf, time.time() - t_start
            time.sleep(0.01)
        return False, buf, time.time() - t_start

    def update_rssi(self):
        resp = self.send_cmd("AT+CSQ", timeout=1.0)
        if "+CSQ:" in resp:
            try:
                line = [l for l in resp.split('\n') if '+CSQ:' in l][0]
                val = int(line.split(':')[1].split(',')[0].strip())
                if val != 99:
                    self.current_rssi = val
            except Exception:
                pass
        return self.current_rssi

    def init_network(self):
        print("\n--- [1] KIEM TRA & KICH HOAT MANG 4G LTE ---")
        self.send_cmd("AT", 1.0)
        self.update_rssi()
        print(f"[*] Cuong do tin hieu CSQ: {self.current_rssi}/31")

        net_resp = self.send_cmd("AT+NETOPEN?", 1.0)
        if "+NETOPEN: 1" not in net_resp:
            print("[*] Dang mo TCP/IP Network Stack (AT+NETOPEN)...")
            self.send_cmd("AT+NETOPEN", timeout=4.0)
            time.sleep(1.0)

        ip_resp = self.send_cmd("AT+IPADDR", timeout=2.0)
        print(f"[*] Dia chi IP 4G: {ip_resp.strip()}")

        cpsi = self.send_cmd("AT+CPSI?", timeout=2.0)
        if "+CPSI:" in cpsi:
            try:
                line = [l for l in cpsi.split('\n') if '+CPSI:' in l][0]
                parts = line.split(':')[1].split(',')
                if len(parts) >= 5:
                    self.current_cell_id = parts[4].strip()
                    self.current_band = parts[6].strip() if len(parts) > 6 else "LTE"
                    print(f"[*] Thong tin tram BTS ({self.location}): Cell ID = {self.current_cell_id} | Band = {self.current_band}")
            except Exception:
                pass

    def _setup_http(self, url):
        self.send_cmd("AT+HTTPTERM", timeout=1.0)
        time.sleep(0.2)
        self.send_cmd("AT+HTTPINIT", timeout=2.0)
        self.send_cmd(f'AT+HTTPPARA="URL","{url}"', timeout=2.0)
        self.send_cmd('AT+HTTPPARA="CONTENT","application/json"', timeout=1.0)

    def run_http_benchmark(self, n_packets, url, interval=0.3):
        print(f"\n========================================================")
        print(f"  BAT DAU BENCHMARK HTTP POST ({n_packets} GOI TIN)")
        print(f"  Target URL: {url} | Nghi giua cac goi: {interval}s")
        print(f"========================================================")

        self._setup_http(url)

        latencies = []
        success_count = 0

        for i in range(1, n_packets + 1):
            temp = round(28.0 + random.uniform(-1.5, 1.5), 1)
            hum = round(65.0 + random.uniform(-3.0, 3.0), 1)
            payload = f'{{"node_id":1,"seq":{i},"temp":{temp},"hum":{hum},"ts":{int(time.time())}}}'
            payload_bytes = len(payload.encode('utf-8'))

            if i % 10 == 1:
                self.update_rssi()

            attempt = 0
            success = False
            measured_lat = -1

            while attempt < 2 and not success:
                attempt += 1
                self.clear_buffer()
                self.ser.write(f"AT+HTTPDATA={payload_bytes},4000\r\n".encode('utf-8'))
                ok, _, _ = self.wait_for_urc("DOWNLOAD", timeout=3.0)
                if not ok:
                    # Reset HTTP stack if prompt was missed
                    self._setup_http(url)
                    continue

                self.ser.write(payload.encode('utf-8'))
                time.sleep(0.05)
                self.wait_for_urc("OK", timeout=1.5)

                t_start = time.perf_counter()
                self.ser.write("AT+HTTPACTION=1\r\n".encode('utf-8'))

                ok, action_resp, _ = self.wait_for_urc("+HTTPACTION:", timeout=10.0)
                t_end = time.perf_counter()

                if ok and "+HTTPACTION: 1,200," in action_resp:
                    measured_lat = round((t_end - t_start) * 1000, 2)
                    success = True
                    break
                else:
                    # Failed action, reset HTTP stack for retry
                    self._setup_http(url)

            if success:
                latencies.append(measured_lat)
                success_count += 1
                print(f"[{i:03d}/{n_packets:03d}] HTTP POST -> 200 OK | Latency: {measured_lat:7.2f} ms | RSSI: {self.current_rssi} | Retries: {attempt-1}")
                self.log_csv(i, "HTTP", payload_bytes, measured_lat, self.current_rssi, "SUCCESS", attempt-1)
            else:
                print(f"[{i:03d}/{n_packets:03d}] HTTP POST -> FAIL/TIMEOUT | RSSI: {self.current_rssi} | Retries: {attempt}")
                self.log_csv(i, "HTTP", payload_bytes, -1, self.current_rssi, "ERROR", attempt)

            time.sleep(interval)

        self.send_cmd("AT+HTTPTERM", timeout=2.0)
        avg_lat = sum(latencies)/len(latencies) if latencies else 0
        pdr = (success_count / n_packets) * 100
        print(f"\n--- KET QUA HTTP: Thanh cong: {success_count}/{n_packets} ({pdr:.1f}%) | Latency TB: {avg_lat:.2f} ms ---")

    def _setup_mqtt(self, broker_host):
        self.send_cmd("AT+CMQTTDISC=0,120", timeout=2.0)
        self.send_cmd("AT+CMQTTREL=0", timeout=1.0)
        self.send_cmd("AT+CMQTTSTOP", timeout=2.0)
        time.sleep(0.3)
        self.send_cmd("AT+CMQTTSTART", timeout=3.0)
        client_id = f"esp32_uet_{int(time.time())}_{random.randint(100,999)}"
        self.send_cmd(f'AT+CMQTTACCQ=0,"{client_id}"', timeout=2.0)
        conn_cmd = f'AT+CMQTTCONNECT=0,"tcp://{broker_host}:1883",60,1'
        self.send_cmd(conn_cmd, timeout=8.0)
        time.sleep(0.5)

    def run_mqtt_benchmark(self, n_packets, broker_host, interval=0.1):
        print(f"\n========================================================")
        print(f"  BAT DAU BENCHMARK MQTT PUBLISH QoS 1 ({n_packets} GOI TIN)")
        print(f"  Broker: {broker_host}:1883 | Nghi giua cac goi: {interval}s")
        print(f"========================================================")

        self._setup_mqtt(broker_host)

        topic = "uet/mangkhongday/chude9/sensor"
        topic_bytes = len(topic.encode('utf-8'))

        latencies = []
        success_count = 0

        for i in range(1, n_packets + 1):
            temp = round(28.0 + random.uniform(-1.5, 1.5), 1)
            hum = round(65.0 + random.uniform(-3.0, 3.0), 1)
            payload = f'{{"node_id":1,"seq":{i},"temp":{temp},"hum":{hum},"ts":{int(time.time())}}}'
            payload_bytes = len(payload.encode('utf-8'))

            if i % 10 == 1:
                self.update_rssi()

            attempt = 0
            success = False
            measured_lat = -1

            while attempt < 2 and not success:
                attempt += 1
                # Set topic
                self.clear_buffer()
                self.ser.write(f"AT+CMQTTTOPIC=0,{topic_bytes}\r\n".encode('utf-8'))
                ok, _, _ = self.wait_for_urc(">", timeout=2.0)
                if not ok:
                    self._setup_mqtt(broker_host)
                    continue

                self.ser.write(topic.encode('utf-8'))
                time.sleep(0.04)
                self.wait_for_urc("OK", timeout=1.5)

                # Set payload
                self.clear_buffer()
                self.ser.write(f"AT+CMQTTPAYLOAD=0,{payload_bytes}\r\n".encode('utf-8'))
                ok, _, _ = self.wait_for_urc(">", timeout=2.0)
                if not ok:
                    self._setup_mqtt(broker_host)
                    continue

                self.ser.write(payload.encode('utf-8'))
                time.sleep(0.04)
                self.wait_for_urc("OK", timeout=1.5)

                # Publish with QoS 1 and measure latency until PUBACK is received
                t_start = time.perf_counter()
                self.ser.write("AT+CMQTTPUB=0,1,60\r\n".encode('utf-8'))

                ok, pub_resp, _ = self.wait_for_urc("+CMQTTPUB: 0,0", timeout=8.0)
                t_end = time.perf_counter()

                if ok:
                    measured_lat = round((t_end - t_start) * 1000, 2)
                    success = True
                    break
                else:
                    self._setup_mqtt(broker_host)

            if success:
                latencies.append(measured_lat)
                success_count += 1
                print(f"[{i:03d}/{n_packets:03d}] MQTT PUB QoS 1 -> ACK | Latency: {measured_lat:7.2f} ms | RSSI: {self.current_rssi} | Retries: {attempt-1}")
                self.log_csv(i, "MQTT", payload_bytes, measured_lat, self.current_rssi, "SUCCESS", attempt-1)
            else:
                print(f"[{i:03d}/{n_packets:03d}] MQTT PUB -> FAIL | RSSI: {self.current_rssi} | Retries: {attempt}")
                self.log_csv(i, "MQTT", payload_bytes, -1, self.current_rssi, "ERROR", attempt)

            time.sleep(interval)

        self.send_cmd("AT+CMQTTDISC=0,120", timeout=2.0)
        self.send_cmd("AT+CMQTTREL=0", timeout=1.0)
        self.send_cmd("AT+CMQTTSTOP", timeout=2.0)

        avg_lat = sum(latencies)/len(latencies) if latencies else 0
        pdr = (success_count / n_packets) * 100
        print(f"\n--- KET QUA MQTT: Thanh cong: {success_count}/{n_packets} ({pdr:.1f}%) | Latency TB: {avg_lat:.2f} ms ---")

    def log_csv(self, seq, protocol, payload_bytes, latency_ms, rssi, status, retry_count):
        file_exists = os.path.isfile(self.output_file)
        with open(self.output_file, mode='a', newline='', encoding='utf-8') as f:
            writer = csv.writer(f)
            if not file_exists:
                writer.writerow(["seq", "protocol", "payload_bytes", "latency_ms", "rssi", "status", "retry_count", "timestamp", "location", "cell_id"])
            writer.writerow([seq, protocol, payload_bytes, latency_ms, rssi, status, retry_count, int(time.time()), self.location, self.current_cell_id])

    def close(self):
        if self.ser and self.ser.is_open:
            self.ser.close()
            print("[SERIAL] Da dong cong ket noi.")

def main():
    args = parse_args()
    script_dir = os.path.dirname(os.path.abspath(__file__))
    out_path = os.path.join(script_dir, args.output) if not os.path.isabs(args.output) else args.output
    os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)

    print("=" * 65)
    print("  CHUONG TRINH BENCHMARK THUC NGHIEM 4G LTE: HTTP VS MQTT")
    print(f"  So goi tin: {args.packets} goi moi giao thuc")
    print(f"  Dia diem do dac: {args.location}")
    print(f"  File log CSV: {out_path}")
    print("=" * 65)

    bench = SIMBenchmark(args.port, args.baud, out_path, location=args.location)
    try:
        bench.connect()
        bench.init_network()

        if args.protocol in ["all", "http"]:
            bench.run_http_benchmark(args.packets, args.http_url, interval=args.interval)

        if args.protocol in ["all", "mqtt"]:
            bench.run_mqtt_benchmark(args.packets, args.broker, interval=args.interval)

    except KeyboardInterrupt:
        print("\n[!] Nguoi dung dung chuong trinh.")
    finally:
        bench.close()
        print("\n[XONG] Du lieu da duoc ghi hoan tat vao file CSV!")

if __name__ == '__main__':
    main()
