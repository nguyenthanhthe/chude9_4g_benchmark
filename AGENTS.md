# AGENTS.md - Quy tắc Thực thi và Chuẩn mực Kỹ thuật cho Đồ án Mạng không dây (Chủ đề 9)

## 1. Mục tiêu và Phạm vi Dự án
- **Tên đề tài:** Nghiên cứu so sánh hiệu năng truyền dữ liệu IoT qua mạng di động 4G LTE: HTTP/REST vs MQTT.
- **Học phần:** Mạng không dây (Wireless Networks) - Trường Đại học Công nghệ, ĐHQGHN (VNU-UET).
- **Giảng viên hướng dẫn:** ThS./TS. Lâm Sinh Công.
- **Nhóm sinh viên thực hiện:**
  1. Nguyễn Thanh Thế - MSSV: 24022911 (Trưởng nhóm / Firmware & Thu thập thực nghiệm)
  2. Phạm Quốc Hưng - MSSV: 24022877 (Thành viên / Xử lý số liệu & Đồ thị phân tích)
  3. Phùng Khắc Tâm - MSSV: 23020871 (Thành viên / Nghiên cứu lý thuyết & Biên soạn báo cáo)

---

## 2. Các Bất biến Kỹ thuật (Technical Invariants)
1. **Tính xác thực của dữ liệu (Data Authenticity):**
   - 100% dữ liệu đo đạc phải xuất phát từ phần cứng thực tế: Vi điều khiển ESP32 kết nối UART2 (`D16/D17`) với Module SIMCom A7680C-LANS và SIM 4G VinaPhone.
   - Tuyệt đối không sinh số liệu giả lập ngẫu nhiên mà không qua kênh truyền vật lý.
   - Mỗi gói tin ghi nhận phải có đầy đủ trường: `seq`, `protocol`, `payload_bytes`, `latency_ms`, `rssi`, `status`, `retry_count`, `timestamp`.

2. **Quy chuẩn đo lường Round-Trip Latency:**
   - **Với HTTP:** Tính từ thời điểm phát lệnh `AT+HTTPACTION=1` đến khi nhận được chỉ báo mạng `+HTTPACTION: 1,200,...`.
   - **Với MQTT:** Bắt buộc sử dụng chất lượng dịch vụ **QoS 1**. Đo từ thời điểm phát lệnh `AT+CMQTTPUB=0,1,60` đến khi nhận được phản hồi xác nhận `PUBACK` (`+CMQTTPUB: 0,0`) từ MQTT Broker.

3. **Phần cứng và Nguồn điện:**
   - Nguồn cấp cho SIM A7680C phải có tụ điện dung lượng tối thiểu 470uF - 1000uF mắc song song giữa VCC và GND nhằm triệt tiêu hiện tượng sụt áp tức thời trong các xung phát công suất cao (PA burst) của LTE.
   - Tốc độ baudrate cố định: `115200 bps`, cấu hình 8-N-1.

4. **Chuẩn mực Báo cáo Khoa học (IEEE Standard Two-Column):**
   - Trình bày định dạng bài báo 2 cột chuẩn IEEE Conference / Journal Paper.
   - Font chữ chủ đạo: **Times New Roman**, cỡ chữ **14pt**.
   - Ngôn ngữ học thuật chuẩn mực, trích dẫn tài liệu tham khảo đúng định dạng IEEE.

---

## 3. Quy trình Kiểm định Chất lượng (Verification Checklist)
- [ ] Module SIM khởi tạo thành công (`AT` -> `OK`, `AT+CPIN?` -> `+CPIN: READY`).
- [ ] Đo được cường độ sóng RSSI ổn định qua `AT+CSQ`.
- [ ] Đăng ký mạng 4G VinaPhone (`AT+COPS?` -> `+COPS: 0,2,"45202",7`).
- [ ] Kích hoạt ngăn xếp mạng dữ liệu thành công (`AT+NETOPEN` -> `+NETOPEN: 0`).
- [ ] File log `results_indoor.csv` ghi nhận đầy đủ các bản ghi.
- [ ] File báo cáo `bao_cao_chude9.typ` biên dịch không lỗi ra `bao_cao_chude9.pdf`.
