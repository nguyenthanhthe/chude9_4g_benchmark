# Đồ án Mạng không dây - Chủ đề 9: So sánh hiệu năng truyền dữ liệu 4G bằng HTTP và MQTT

**Trường Đại học Công nghệ – Đại học Quốc gia Hà Nội (VNU-UET)**  
**Khoa Điện tử Viễn thông – Bộ môn Mạng và Truyền thông**  
**Học phần:** Mạng không dây  
**Giảng viên hướng dẫn:** ThS./TS. Lâm Sinh Công  
**Quy chuẩn bài báo:** Theo chuẩn mẫu bài báo hội nghị quốc tế IEEE (`IEEE-EIT-Paper_template.pdf`): 2 cột cân đối (88mm column, 4mm gutter), font Times New Roman, phân bố cỡ chữ chuẩn Table I, bảng Booktabs không viền dọc.  

---

## 📊 Trạng thái triển khai dự án (Implementation Roadmap)

- [x] **Giai đoạn 1: Thiết kế phần cứng & Nạp Firmware ESP32** (Hoàn thành 100%)
  - Đấu nối ESP-WROOM-32 với module SIMCom A7680C-LANS qua UART2 (`GPIO17` TX2, `GPIO16` RX2, tốc độ 115200 bps).
  - Mắc tụ hóa $1000\mu\text{F}$ song song với đường nguồn VIN 5V triệt tiêu sụt áp RF.
  - Nạp firmware cầu nối không độ trễ `firmware_esp32.ino` trên cổng `COM3`.
- [x] **Giai đoạn 2: Đo đạc thực nghiệm 4G LTE trên mạng VinaPhone thực tế** (Hoàn thành 100%)
  - Kịch bản tự động `run_benchmark.py` thực hiện đo đạc 100 gói tin (50 HTTP POST tới `httpbin.org/post` và 50 MQTT QoS 1 tới `broker.emqx.io:1883`).
  - Dữ liệu đo đạc trực tiếp trong phòng trọ ($RSSI = 14 \sim 16/31$, E-UTRAN Cell ID `29820979`, LTE Band 3 1800 MHz).
  - Toàn bộ kết quả lưu trữ minh bạch tại `results_indoor.csv`.
- [x] **Giai đoạn 3: Xử lý số liệu & Đồ thị chuẩn IEEE** (Hoàn thành 100%)
  - Module `plot_results.py` / `generate_ieee_plots.py` phân tích thống kê đầy đủ: Mean, Median, P95, Std Dev, Overhead.
  - Xuất 5 hình ảnh chất lượng cao vào `plots/`: Sơ đồ kiến trúc (Fig. 1), Boxplot RTT (Fig. 2), Jitter theo thời gian (Fig. 3), Hàm CDF (Fig. 4), So sánh Overhead (Fig. 5).
- [x] **Giai đoạn 4: Soạn thảo Bài báo Khoa học chuẩn IEEE** (Hoàn thành 100%)
  - Báo cáo định dạng chuẩn IEEE Conference Paper (`bao_cao_chude9.typ` $\to$ `bao_cao_chude9.pdf`).
  - Đúng tỷ lệ A4, font Times New Roman, cấu trúc chuẩn hóa, cân đối đúng 3 trang đầy đặn.
- [x] **Giai đoạn 5: Hệ thống Bằng chứng Chống Giả mạo AI** (Hoàn thành 100%)
  - Hồ sơ xác thực `VERIFICATION_EVIDENCE.md` công bố đầy đủ eFuse MAC chip, IMEI, trạm phát eNodeB.
  - Kịch bản `demo_live.py` sẵn sàng chạy biểu diễn trực tiếp trong 10 giây tại bàn chấm thi.
- [ ] **Giai đoạn 6: Báo cáo & Bảo vệ trước Giảng viên** (Sẵn sàng thực hiện)

## 👥 Thành viên nhóm thực hiện

| STT | Họ và tên | Mã sinh viên | Vai trò & Nhiệm vụ chính |
| :---: | :--- | :---: | :--- |
| 1 | **Nguyễn Thanh Thế** (Trưởng nhóm) | **24022911** | Thiết kế phần cứng, lập trình Firmware ESP32, thu thập dữ liệu thực nghiệm 4G qua COM3. |
| 2 | **Phạm Quốc Hưng** | **24022877** | Xây dựng pipeline xử lý dữ liệu, phân tích thống kê (Mean, Median, P95, Jitter, Overhead), sinh đồ thị. |
| 3 | **Phùng Khắc Tâm** | **23020871** | Nghiên cứu lý thuyết tầng ứng dụng & transport, phân tích kết quả, biên soạn bài báo chuẩn IEEE 2 cột. |

---

## 📌 1. Giới thiệu đề tài

Trong các hệ thống IoT phân tán cự ly xa sử dụng mạng di động băng rộng (Cellular IoT - 4G LTE), hai giao thức truyền thông tầng ứng dụng chiếm ưu thế là:
1. **HTTP/REST (Hypertext Transfer Protocol):** Mô hình Hỏi - Đáp (Request-Response), hướng kết nối phi trạng thái, định dạng văn bản (text-based headers).
2. **MQTT (Message Queuing Telemetry Transport):** Mô hình Xuất bản - Đăng ký (Publish-Subscribe), thiết kế nhị phân siêu nhẹ, duy trì kết nối TCP thường trực (persistent connection).

Đồ án này xây dựng một hệ thống đo lường thực nghiệm tự động để so sánh định lượng hai giao thức trên hạ tầng 4G LTE thực tế (nhà mạng VinaPhone) với các chỉ số:
- **Độ trễ khứ hồi (Round-Trip Latency & Jitter)**
- **Tỉ lệ phân phát gói thành công (Packet Delivery Ratio - PDR)**
- **Chi phí tiêu hao băng thông (Header Overhead / Băng thông lãng phí)**

---

## 🔌 2. Sơ đồ kết nối phần cứng (Hardware Pinout)

Hệ thống sử dụng vi điều khiển **ESP-WROOM-32** ghép nối với module **SIMCom A7680C-LANS** qua chuẩn giao tiếp UART2:

| Chân ESP32 | Chân SIM A7680C | Mô tả chức năng |
| :--- | :--- | :--- |
| **VIN (5V)** | **VCC** | Cấp nguồn chính (Mắc song song cực dương tụ hóa 1000uF để chống sụt áp khi phát sóng RF) |
| **GND** | **GND** | Nối đất chung (Mắc cực âm tụ hóa 1000uF) |
| **GPIO17 (TX2)** | **RX** | Đường truyền dữ liệu AT Commands từ ESP32 sang Module SIM |
| **GPIO16 (RX2)** | **TX** | Đường nhận phản hồi và URC từ Module SIM về ESP32 |

---

## 📱 3. Tích hợp Thiết bị Cầu nối Android (Android Device Bridge)

Hệ thống được thiết kế để có thể mở rộng tích hợp với thiết bị di động Android chuyên dụng:
- **Thiết bị:** Samsung Galaxy A03s (`SM-A037F`), Android 13 One UI Core 5.1
- **Kết nối điều khiển:** ADB qua Wi-Fi / USB (`D:\Project\android-device`)
- **Vai trò trong hệ thống IoT:**
  - Hoạt động như một **Mobile Edge Dashboard / Telemetry Subscriber**: Điện thoại chạy ứng dụng MQTT Subscriber nhận dữ liệu thời gian thực được đẩy từ ESP32 qua Broker 4G, minh chứng tính hoàn thiện của chu trình truyền thông IoT End-to-End (Thiết bị $\to$ Trạm phát 4G $\to$ Cloud Broker $\to$ Ứng dụng người dùng cuối).

---

## 🚀 4. Cấu trúc thư mục dự án

```
chude9_4g_benchmark/
│── firmware_esp32/
│   └── firmware_esp32.ino    # Mã nguồn C++/Arduino cho ESP32 (UART Bridge 115200)
│── plots/                    # Thư mục chứa biểu đồ phân tích khoa học
│── AGENTS.md                 # Quy tắc chuẩn mực kỹ thuật và phân công nhiệm vụ
│── README.md                 # Tài liệu hướng dẫn đồ án toàn diện
│── run_benchmark.py          # Script Python tự động đo đạc 4G (HTTP & MQTT)
│── plot_results.py           # Script Python phân tích thống kê và xuất đồ thị
│── bao_cao_chude9.typ        # Báo cáo định dạng bài báo chuẩn IEEE 2 cột (Typst)
│── results_indoor.csv        # Dữ liệu thực nghiệm đo đạc thực tế tại phòng trọ
└── .gitignore
```

---

## 🛠️ 5. Hướng dẫn chạy thử nghiệm & Biên dịch báo cáo

### Bước 1: Kết nối phần cứng và kiểm tra cổng COM
Cắm cáp microUSB nối ESP32 với máy tính. Xác định cổng kết nối (mặc định là `COM3`).

### Bước 2: Chạy kịch bản thu thập dữ liệu thực nghiệm
Chạy lệnh Python để tự động thực hiện đo độ trễ cho cả HTTP và MQTT:
```powershell
python -u run_benchmark.py --packets 50 --interval 0.5 --output results_indoor.csv
```

### Bước 3: Phân tích số liệu và sinh đồ thị khoa học
```powershell
python plot_results.py results_indoor.csv
```
Các đồ thị Boxplot, chuỗi thời gian, CDF và Overhead sẽ tự động được lưu vào thư mục `plots/`.

### Bước 4: Biên dịch bài báo khoa học chuẩn IEEE 2 cột
Sử dụng trình biên dịch Typst có sẵn để xuất file PDF bài báo với font Times New Roman:
```powershell
typst compile bao_cao_chude9.typ bao_cao_chude9.pdf
```
File PDF tạo ra tuân thủ đầy đủ chuẩn mực xuất bản hội nghị khoa học IEEE.
