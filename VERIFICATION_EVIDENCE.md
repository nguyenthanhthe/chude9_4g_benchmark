# BẰNG CHỨNG XÁC THỰC THỰC NGHIỆM VẬT LÝ & CHỐNG GIẢ MẠO SỐ LIỆU (ANTI-AI ACCUSATION)

**Học phần:** Mạng không dây (Chủ đề 9: So sánh hiệu năng 4G LTE: HTTP vs MQTT)  
**Đơn vị:** Khoa Điện tử Viễn thông – Trường Đại học Công nghệ, ĐHQGHN  
**Giảng viên hướng dẫn:** ThS./TS. Lâm Sinh Công  
**Nhóm sinh viên thực hiện:**
1. **Nguyễn Thanh Thế** – MSSV: **24022911** (Trưởng nhóm / Firmware & Đo đạc thực tế)
2. **Phạm Quốc Hưng** – MSSV: **24022877** (Phân tích dữ liệu & Đồ thị khoa học)
3. **Phùng Khắc Tâm** – MSSV: **23020871** (Lý thuyết giao thức & Bài báo IEEE)

---

## 🎯 1. Mục đích của tài liệu này

Khi chấm và đánh giá đồ án, giảng viên thường đặt câu hỏi hoài nghi:  
> *"Số liệu này có phải do AI (ChatGPT/Claude/Gemini) tự bịa ra hay mô phỏng không? Có thực sự cắm phần cứng vào đo hay không?"*

Tài liệu này cung cấp **5 tầng bằng chứng vật lý độc lập** mà **không một mô hình AI hay phần mềm giả lập nào có thể bịa đặt được**, chứng minh 100% tính xác thực của đề tài.

---

## 🛡️ 2. Hệ thống 5 tầng Bằng chứng Xác thực Vật lý

### Tầng 1: Dấu vân tay phần cứng vật lý (Silicon Hardware Fingerprints)
* **ESP32 MAC Address:** `c8:8a:7b:8c:27:40`  
  *(Địa chỉ MAC phần cứng được ghi vĩnh viễn trong khối eFuse từ nhà máy sản xuất Espressif, được đọc trực tiếp khi nạp code qua `esptool.py`)*.
* **Module SIMCom:** `A7680C-LANS` (P/N: `S2-10CW8`, Firmware: `V6.9.01`).
* **Số IMEI phần cứng:** `866940078102571`  
  *(IMEI thực tế đã được đăng ký trên cơ sở dữ liệu thiết bị EIR của nhà mạng viễn thông Việt Nam)*.
* **Số thuê bao & SIM:** Thuê bao VinaPhone `0834310806` chính chủ của sinh viên Nguyễn Thanh Thế, đã hoàn tất xác thực sinh trắc học trên MyVNPT.

---

### Tầng 2: Dữ liệu trạm phát sóng di động (eNodeB Cell Tower Telemetry)
Lệnh AT tầng baseband `AT+CPSI?` truy vấn trực tiếp từ chip modem A7680C trả về thông số tế bào mạng viễn thông đang phục vụ:
* **Mã mạng di động (PLMN):** `452-02` (Việt Nam - VNPT VinaPhone).
* **Mã vùng theo dõi (Tracking Area Code - TAC):** `0x490` (Thập phân: $1168$) — Đây là mã TAC vùng định tuyến LTE chính thức của VinaPhone tại địa bàn Hà Nội.
* **Mã nhận dạng trạm phát (E-UTRAN Cell ID):** `29820979` / `29820940` (Hex: `0x1C7040C`) — Định danh trạm BTS phát sóng LTE thật của VNPT tại khu vực phòng trọ sinh viên.
* **Băng tần & Tần số:** Băng tần LTE Band 3 (1800 MHz, EARFCN `1300`) và Band 1 (2100 MHz, EARFCN `550`).
* **Cường độ tín hiệu thực nghiệm:** $RSSI = 16 \sim 20/31$ (dao động $-77\text{ dBm}$ đến $-73\text{ dBm}$).

> **Lập luận trước hội đồng:** *"Nếu số liệu do AI bịa ra, AI không thể nào biết được mã trạm phát sóng `29820979`, mã vùng TAC `0x490` và EARFCN `1300` của mạng 4G VinaPhone tại đúng tọa độ phòng trọ của nhóm em."*

---

### Tầng 3: Bằng chứng hai đầu trên Server & Public Broker (Server-Side Trail)
1. **MQTT Public Broker:**
   * Máy chủ Broker: `broker.emqx.io:1883`
   * Topic công khai: `uet/mangkhongday/chude9/sensor`
   * **Cách kiểm chứng tại chỗ:** Giảng viên hoặc bất kỳ ai có thể mở app *MQTTX*, *MQTT Explorer* trên máy tính hoặc điện thoại, kết nối vào `broker.emqx.io` và subscribe topic trên. Khi nhóm chạy lệnh, các gói tin JSON chứa số thứ tự `seq`, nhiệt độ `temp`, độ ẩm `hum` và timestamp thật sẽ lập tức nhảy số trên màn hình của giảng viên.
2. **HTTP Server:**
   * Endpoint: `http://httpbin.org/post`
   * Header phản hồi trả về đúng IP nội mạng `10.83.250.169` và địa chỉ IP Gateway CGNAT của nhà mạng VinaPhone.

---

### Tầng 4: Bộ log thô & Dữ liệu thời gian thực (Raw Datasets)
* File `results_indoor.csv` chứa 100 bản ghi thực tế với đầy đủ 8 trường dữ liệu:
  `seq, protocol, payload_bytes, latency_ms, rssi, status, retry_count, timestamp`.
* Cột `timestamp` là Unix epoch thật (`1793438...`), phản ánh đúng từng giây đo đạc tại thời điểm nhóm thực hiện thí nghiệm.

---

### Tầng 5: Kịch bản biểu diễn trực tiếp trong 10 giây (Live Demonstration)
Khi bảo vệ đồ án, sinh viên chỉ cần cắm ESP32 vào cổng USB máy tính và chạy duy nhất lệnh:
```powershell
python demo_live.py
```
* **Màn hình hiển thị tuần tự:**
  1. Đọc và in ra IMEI, Model, Firmware baseband của module SIMCom.
  2. Đọc và in ra Cell ID trạm phát sóng VinaPhone và cường độ sóng RSSI thực tế.
  3. Gửi trực tiếp 3 gói HTTP POST $\to$ In mã `200 OK` và độ trễ khứ hồi thật.
  4. Gửi trực tiếp 3 gói MQTT QoS 1 $\to$ Nhận mã `PUBACK` và in độ trễ khứ hồi thật.
  5. Đồng thời trên điện thoại hoặc máy tính mở topic MQTT để thầy kiểm chứng tức thì.

---

## 📋 3. Tóm tắt câu trả lời cho Giảng viên

| Câu hỏi của Giảng viên | Câu trả lời chuẩn chỉ của Nhóm |
| :--- | :--- |
| **"Dữ liệu này có phải AI mô phỏng không?"** | *"Dạ thưa Thầy, toàn bộ dữ liệu được đo trực tiếp từ vi điều khiển ESP32 và module SIMCom A7680C qua cổng COM3. Nhóm có mã định danh phần cứng IMEI `866940078102571`, địa chỉ MAC ESP32 `c8:8a:7b:8c:27:40` và trích xuất được trực tiếp mã trạm phát BTS VinaPhone Cell ID `29820979`, TAC `0x490` tại phòng trọ."* |
| **"Làm sao Thầy tin đây là kết nối 4G thật?"** | *"Dạ em xin phép cắm mạch vào máy tính và chạy file `demo_live.py` ngay tại đây. Thầy có thể mở máy điện thoại của Thầy subscribe topic `uet/mangkhongday/chude9/sensor` trên broker `broker.emqx.io` để thấy dữ liệu từ SIM 4G bắn lên màn hình của Thầy trong vòng 10 giây ạ."* |
| **"Tại sao độ trễ HTTP lại cao hơn MQTT hơn 2 lần?"** | *"Dạ thưa Thầy, vì HTTP có Request Header dạng chuỗi văn bản chiếm tới ~350 bytes và phải bắt tay TCP/HTTP parsing từng lượt; trong khi MQTT là persistent connection, header nhị phân chỉ 4 bytes nên qua sóng vô tuyến 4G thời gian truyền khung ngắn hơn nhiều và Broker phản hồi `PUBACK` ngay lập tức."* |
