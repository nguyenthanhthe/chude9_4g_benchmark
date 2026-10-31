# AGENTS.md - Quy chuẩn Kỹ thuật & Khung Viết Báo Khoa học Chuẩn IEEE

> **Bộ công cụ tích hợp:** [CloudWave818/ieee-skills](https://github.com/CloudWave818/ieee-skills) (đã tích hợp tại `C:\Users\Admin\.gemini\config\skills\ieee-skills`)  
> **Đơn vị đào tạo:** Khoa Điện tử Viễn thông – Trường Đại học Công nghệ, ĐHQGHN (VNU-UET)  
> **Học phần:** Mạng không dây (Chủ đề 9: So sánh hiệu năng truyền dữ liệu 4G LTE: HTTP/REST vs MQTT)  
> **Giảng viên hướng dẫn:** ThS./TS. Lâm Sinh Công  
> **Nhóm nghiên cứu:**
> 1. **Nguyễn Thanh Thế** – MSSV: **24022911** (Trưởng nhóm / Firmware & Thực nghiệm vô tuyến)
> 2. **Phạm Quốc Hưng** – MSSV: **24022877** (Xử lý dữ liệu & Đồ thị phân tích)
> 3. **Phùng Khắc Tâm** – MSSV: **23020871** (Lý thuyết giao thức & Biên soạn báo cáo IEEE)

---

## 🏛️ I. NGUYÊN TẮC HỌC THUẬT & CHỐNG GIẢ MẠO AI (IEEE ANTI-AI REVIEW RISK)

Căn cứ theo tiêu chuẩn `ieee-skills/references/ieee-ai-writing-review-risk.md` và `ieee-engineering-logic.md`:

### 1. Chuỗi Luận điểm Kỹ thuật Bắt buộc (Core Claim Chain)
Mọi phát biểu, đánh giá trong bài báo và quá trình bảo vệ phải tuân thủ 6 mắt xích logic không thể tách rời:
1. **Đối tượng (Object):** Node mạng IoT dựa trên vi điều khiển ESP32 kết nối modem viễn thông LTE Cat-1 SIMCom A7680C-LANS.
2. **Điều kiện biên (Condition):** Kênh truyền vô tuyến thực tế trong nhà (phòng trọ kín nhiều vật cản bê tông), suy hao lớn ($RSSI = 14 \sim 16/31$, tương đương $-79\text{ dBm}$ đến $-75\text{ dBm}$), giới hạn cước dữ liệu di động và công suất nguồn.
3. **Tác hại kỹ thuật (Harm):** Chi phí tiêu hao tiêu đề (Overhead) làm lãng phí dung lượng 4G; độ trễ Round-Trip cao và hiện tượng Jitter làm giảm tính tức thời của hệ thống cảnh báo và hao pin do khối khuếch đại công suất RF (PA) phải hoạt động kéo dài.
4. **Hạn chế của giải pháp trước (Prior limitation):** Các tiếp cận IoT truyền thống sử dụng HTTP RESTful gây quá tải đường truyền di động do bắt tay TCP lặp lại và kích thước Header vượt quá 85% tổng lưu lượng.
5. **Cơ sở phương pháp (Method rationale):** Thiết kế kịch bản đo đạc tự động đối chiếu trực tiếp giữa HTTP POST và MQTT Publish QoS 1 trên cùng một điều kiện kênh truyền vô tuyến.
6. **Kiểm chứng định lượng (Verification):** 100 gói tin thực nghiệm ghi nhận đầy đủ RTT, Jitter, PDR, và kích thước Byte tiêu hao.

### 2. Kỷ luật Phát ngôn Khoa học (Claims Discipline)
- **Tuyệt đối không sử dụng các từ ngữ khen ngợi sáo rỗng** (như "tuyệt hảo", "vượt trội hoàn toàn", "công nghệ đột phá", "hiện đại nhất") nếu không đi kèm số liệu định lượng chứng minh.
- Mọi nhận định so sánh phải có số liệu đo đạc cụ thể:
  * *Độ trễ trung bình:* MQTT đạt $264.43\text{ ms}$ so với HTTP đạt $584.67\text{ ms}$ (nhanh hơn $2.21$ lần).
  * *Tiêu hao Header:* MQTT chiếm $7.2\%$ ($4\text{ Bytes}$) so với HTTP chiếm $87.1\%$ ($350\text{ Bytes}$).
  * *Độ tin cậy:* Đạt $100.0\%$ PDR trên cả hai giao thức trong điều kiện phòng trọ.

---

## 🔬 II. HỆ THỐNG XÁC THỰC THỰC NGHIỆM 5 TẦNG (ANTI-AI ACCUSATION)

Để bảo vệ đề tài trước nghi vấn *"Dữ liệu do AI tự tạo hay mô phỏng"*, toàn bộ quy trình phải có khả năng kiểm chứng độc lập:

| Tầng xác thực | Bằng chứng phần cứng & viễn thông | Cách thức kiểm chứng của Giảng viên |
| :--- | :--- | :--- |
| **Tầng 1: Silicon eFuse MAC** | `c8:8a:7b:8c:27:40` | Đọc trực tiếp từ thanh ghi phần cứng ESP32 khi nạp firmware qua cổng USB. |
| **Tầng 2: Modem IMEI & SIM** | IMEI `866940078102571`, Thuê bao VinaPhone `0834310806` | Đọc qua tập lệnh AT (`ATI`, `AT+CGSN`, `AT+CPIN?`). Đã xác thực chính chủ trên MyVNPT. |
| **Tầng 3: Trạm BTS Viễn thông** | VinaPhone Cell ID `29820979`, TAC `0x490` ($1168$), Band 3 / Band 1 | Đọc từ baseband qua lệnh `AT+CPSI?`. Trùng khớp tọa độ trạm phát sóng LTE của VNPT tại khu vực phòng trọ sinh viên. |
| **Tầng 4: Server Audit Trail** | Topic công khai `uet/mangkhongday/chude9/sensor` trên `broker.emqx.io:1883` | Bất kỳ ai mở MQTT Client/App đều thấy gói tin JSON nhảy số thời gian thực từ SIM 4G. |
| **Tầng 5: Live Demonstration** | Kịch bản tự động `demo_live.py` | Chạy 1 lệnh duy nhất trong 10 giây tại bàn bảo vệ, in log RTT trực tiếp trước mặt Hội đồng. |

---

## 📐 III. QUY CHUẨN ĐỊNH DẠNG BÀI BÁO (IEEE-EIT STANDARDS)

Theo tài liệu mẫu chuẩn `IEEE-EIT-Paper_template.pdf` của Khoa Điện tử Viễn thông:

1. **Khổ giấy & Căn lề:**
   - Khổ giấy: **A4** ($210 \times 297\text{ mm}$).
   - Lề trang: Top = $19\text{ mm}$, Bottom = $20\text{ mm}$, Left = $15\text{ mm}$, Right = $15\text{ mm}$.
   - Chia **2 cột cân xứng**: Chiều rộng cột $88\text{ mm}$, khoảng cách giữa 2 cột (Gutter) $4\text{ mm}$.

2. **Quy chuẩn Font chữ & Cỡ chữ (Typography - TABLE I):**
   - **Font chữ duy nhất:** `Times New Roman` cho toàn bộ tài liệu.
   - **Tiêu đề bài báo:** Cỡ **$24\text{ pt}$**, Regular, căn giữa.
   - **Tên tác giả:** Cỡ **$11\text{ pt}$**, Regular; Thông tin đơn vị & Email: Cỡ **$10\text{ pt}$**.
   - **Abstract & Keywords:** Cỡ **$9\text{ pt}$**, Bold Italic cho nhãn `Abstract---` và `Keywords---`. Bắt đầu trực tiếp ở đầu Cột 1.
   - **Nội dung thân bài:** Cỡ **$10\text{ pt}$**, Regular, giãn dòng $0.52\text{ em}$, thụt đầu dòng $3.5\text{ mm}$ ($0.35\text{ cm}$), căn đều hai bên (`justify: true`).
   - **Tiêu đề mục (Section Headings):** Cỡ **$10\text{ pt}$**, chữ in hoa nhỏ (Small Caps), đánh số La Mã (`I. INTRODUCTION`), căn giữa.
   - **Tiêu đề mục con (Subsections):** Cỡ **$10\text{ pt}$**, chữ nghiêng (Italic), đánh số chữ cái (`A. `, `B. `), căn trái.
   - **Bảng biểu & Chú thích hình:** Cỡ **$8\text{ pt}$**. Chú thích hình đặt dưới hình (`Fig. 1. ...`); chú thích bảng đặt trên bảng (`TABLE I` / `TABLE II`).

3. **Cân đối cột trang cuối:**
   - Điều chỉnh kích thước hình vẽ để toàn bộ bài báo vừa khít trong **3 trang A4**.
   - Cột trái và cột phải ở trang cuối cùng phải kết thúc ngang bằng nhau, không để sót dòng tham khảo lẻ tẻ sang trang tiếp theo.

---

## 🛠️ IV. DANH MỤC LỆNH VẬN HÀNH DỰ ÁN

```powershell
# 1. Chuyển vào thư mục dự án
cd "d:\Users\Admin\Documents\Mạng không dây\chude9_4g_benchmark"

# 2. Biên dịch và nạp firmware cầu nối tốc độ cao cho ESP32
arduino-cli compile --fqbn esp32:esp32:esp32 --upload -p COM3 firmware_esp32

# 3. Chạy đo đạc tự động 4G (HTTP & MQTT)
python -u run_benchmark.py --packets 50 --interval 0.3 --output results_indoor.csv

# 4. Phân tích số liệu và xuất đồ thị vector
python plot_results.py results_indoor.csv

# 5. Biên dịch bài báo khoa học chuẩn IEEE sang PDF
typst compile bao_cao_chude9.typ bao_cao_chude9.pdf

# 6. Chạy kịch bản biểu diễn trực tiếp trước Giảng viên (Live Demo)
python demo_live.py
```
