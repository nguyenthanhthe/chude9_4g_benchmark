#set document(
  title: "Nghiên cứu so sánh hiệu năng truyền dữ liệu IoT qua mạng di động 4G LTE: HTTP vs MQTT",
  author: "Nguyễn Thanh Thế, Phạm Quốc Hưng, Phùng Khắc Tâm"
)

#set page(
  paper: "a4",
  margin: (top: 2cm, bottom: 2cm, left: 1.8cm, right: 1.8cm),
  header: context {
    if here().page() > 1 [
      #text(10pt, font: "Times New Roman", fill: luma(100))[
        Báo cáo Đồ án Mạng không dây (Chủ đề 9) -- So sánh hiệu năng 4G LTE: HTTP vs MQTT
        #h(1fr)
        Trường ĐH Công nghệ -- ĐHQGHN
      ]
      #v(-3pt)
      #line(length: 100%, stroke: 0.5pt + luma(180))
    ]
  },
  footer: context [
    #line(length: 100%, stroke: 0.5pt + luma(180))
    #v(3pt)
    #text(10pt, font: "Times New Roman", fill: luma(100))[
      Trường Đại học Công nghệ -- Đại học Quốc gia Hà Nội
      #h(1fr)
      Trang #here().page() / #counter(page).final().at(0)
    ]
  ]
)

// Thiết lập font Times New Roman, cỡ chữ 14pt theo đúng yêu cầu học phần
#set text(
  font: "Times New Roman",
  size: 14pt,
  lang: "vi"
)

#set par(
  justify: true,
  leading: 0.68em,
  first-line-indent: 1cm
)

#show heading.where(level: 1): it => block(above: 14pt, below: 6pt)[
  #set text(14.5pt, weight: "bold", fill: rgb("#0f172a"))
  #it.body
]

#show heading.where(level: 2): it => block(above: 10pt, below: 5pt)[
  #set text(14pt, weight: "bold", fill: rgb("#1e293b"))
  #it.body
]

// -------------------------------------------------------------------------
// TIÊU ĐỀ & TÁC GIẢ BÀI BÁO (FULL-WIDTH 1 CỘT CHUẨN IEEE)
// -------------------------------------------------------------------------
#align(center)[
  #text(13pt, weight: "bold")[ĐẠI HỌC QUỐC GIA HÀ NỘI -- TRƯỜNG ĐẠI HỌC CÔNG NGHỆ]\
  #text(12pt, style: "italic")[Khoa Công nghệ Thông tin -- Bộ môn Mạng và Truyền thông máy tính]\
  #v(10pt)
  #text(17pt, weight: "bold", fill: rgb("#1a365d"))[NGHIÊN CỨU SO SÁNH HIỆU NĂNG TRUYỀN DỮ LIỆU IOT\ QUA MẠNG DI ĐỘNG 4G LTE: HTTP/REST VS MQTT]\
  #v(6pt)
  #text(13pt, weight: "bold")[ĐỒ ÁN HỌC PHẦN MẠNG KHÔNG DÂY -- CHỦ ĐỀ 9]\
  #v(8pt)
  #grid(
    columns: (1fr, 1fr, 1fr),
    align: center,
    [
      *Nguyễn Thanh Thế*\
      MSSV: 24022911\
      _Trưởng nhóm / Firmware_
    ],
    [
      *Phạm Quốc Hưng*\
      MSSV: 24022877\
      _Xử lý & Đồ thị số liệu_
    ],
    [
      *Phùng Khắc Tâm*\
      MSSV: 23020871\
      _Lý thuyết & Biên soạn báo cáo_
    ]
  )
  #v(6pt)
  #text(12.5pt, style: "italic")[*Giảng viên hướng dẫn:* ThS./TS. Lâm Sinh Công]\
  #text(11pt)[Hà Nội, Ngày 31 Tháng 10 Năm 2026]
]

#v(8pt)

// -------------------------------------------------------------------------
// TÓM TẮT (ABSTRACT) & TỪ KHÓA (KEYWORDS)
// -------------------------------------------------------------------------
#rect(width: 100%, stroke: 0.5pt + rgb("#cbd5e1"), fill: rgb("#f8fafc"), radius: 3pt, inset: 10pt)[
  #set par(first-line-indent: 0cm, leading: 0.6em)
  #text(weight: "bold")[Tóm tắt ---] Trong các hệ thống mạng cảm biến diện rộng và IoT công nghiệp (Cellular IoT), việc lựa chọn giao thức tầng ứng dụng tối ưu khi truyền qua hạ tầng mạng di động 4G LTE đóng vai trò quyết định đến độ trễ, mức tiêu thụ năng lượng và chi phí gói cước dữ liệu. Bài báo này trình bày nghiên cứu thực nghiệm định lượng so sánh hiệu năng giữa hai giao thức phổ biến nhất hiện nay: Hypertext Transfer Protocol (HTTP POST) và Message Queuing Telemetry Transport (MQTT Publish với QoS 1). Hệ thống thực nghiệm được xây dựng hoàn chỉnh trên vi điều khiển ESP-WROOM-32 kết nối với module SIMCom A7680C-LANS trên nền tảng mạng 4G LTE VinaPhone thực tế tại phòng trọ kín. Toàn bộ quá trình đo đạc được tự động hóa, thu thập các chỉ số: độ trễ Round-Trip (RTT), độ biến thiên trễ (Jitter), phân vị độ trễ (P95), tỉ lệ gửi thành công (PDR), và chi phí đóng gói tiêu hao (Header Overhead). Kết quả thực nghiệm khẳng định MQTT đạt độ trễ trung bình 264.43 ms (nhanh hơn 2.21 lần so với HTTP đạt 584.67 ms) và tiết kiệm hơn 87% chi phí băng thông, đồng thời duy trì tỉ lệ gửi thành công tuyệt đối 100%.

  #v(4pt)
  #text(weight: "bold")[Từ khóa ---] 4G LTE, Cellular IoT, ESP32, SIMCom A7680C, HTTP POST, MQTT QoS 1, Round-Trip Latency, Packet Delivery Ratio, Header Overhead.
]

#v(8pt)

// -------------------------------------------------------------------------
// BẮT ĐẦU CHIA 2 CỘT CHUẨN IEEE (TWO-COLUMN FORMAT)
// -------------------------------------------------------------------------
#show: rest => columns(2, rest)

= I. ĐẶT VẤN ĐỀ VÀ BỐI CẢNH
Mạng di động thế hệ thứ tư (4G LTE) ngày càng được ứng dụng phổ biến trong các hệ thống IoT phân tán cự ly xa như giám sát nông nghiệp, quan trắc môi trường và xe tự hành. Khác với mạng cục bộ không dây (WLAN/Wi-Fi) hay Bluetooth Low Energy (BLE) vốn có cự ly hoạt động ngắn và không giới hạn dung lượng, các thiết bị IoT trên mạng di động 4G phải đối mặt với hai thách thức kỹ thuật lớn:
1. *Chi phí cước băng thông (Data Overhead):* Cước dữ liệu di động được tính trên từng Megabyte, đòi hỏi giao thức phải tối thiểu hóa lượng dữ liệu tiêu hao cho phần tiêu đề.
2. *Suy hao kênh truyền và độ trễ vô tuyến (Channel Fading):* Môi trường trong nhà (phòng trọ kín) có suy hao tường bê tông lớn, ảnh hưởng đến quá trình bắt tay TCP và khả năng duy trì kết nối của thiết bị.

Hai giao thức ứng dụng thống trị hiện nay là *HTTP (RESTful API)* và *MQTT (Publish-Subscribe)*. Đồ án này tập trung triển khai mô hình đo lường tự động, thu thập và phân tích định lượng hiệu năng truyền thông của HTTP và MQTT trên module 4G A7680C nhằm cung cấp căn cứ khoa học xác đáng cho việc thiết kế các hệ thống IoT diện rộng.

= II. CƠ SỞ LÝ THUYẾT VÀ GIAO THỨC

== 1. Giao thức HTTP (Hypertext Transfer Protocol)
HTTP là giao thức truyền thông điệp theo mô hình Hỏi - Đáp (Request-Response) trên nền TCP. Mỗi lần gửi dữ liệu cảm biến:
- Thiết bị phải đóng gói kèm tiêu đề văn bản (HTTP Request Header) gồm các trường bắt buộc như `Host`, `Content-Type`, `Content-Length`, `Connection`... Kích thước phần header này chiếm tới $350 - 500$ bytes, lớn gấp nhiều lần so với bản thân dữ liệu cảm biến (payload chỉ khoảng $50 - 65$ bytes).
- Do tính chất phi trạng thái (stateless), nếu không duy trì persistent connection, mỗi giao dịch đòi hỏi quy trình bắt tay 3 bước TCP (SYN, SYN-ACK, ACK), gây phát sinh thêm độ trễ Round-Trip đáng kể.

== 2. Giao thức MQTT (Message Queuing Telemetry Transport)
MQTT là giao thức truyền thông điệp theo cơ chế Xuất bản - Đăng ký (Publish-Subscribe) siêu nhẹ:
- Tiêu đề cố định (Fixed Header) của gói tin MQTT chỉ từ $2$ bytes, tối ưu hóa triệt để cho các đường truyền băng thông hẹp.
- Thiết bị duy trì một kết nối TCP liên tục tới Broker và gửi các gói tin `PINGREQ/PINGRESP` định kỳ (Keep-Alive) để giữ kết nối luôn sẵn sàng.
- Cơ chế bảo đảm chất lượng dịch vụ: Nghiên cứu áp dụng mức *QoS 1* (At least once), yêu cầu Broker phải phản hồi gói tin xác nhận `PUBACK` (`+CMQTTPUB: 0,0`), tạo cơ sở so sánh độ trễ đối ứng tương đương với mã phản hồi `200 OK` của HTTP.

#figure(
  table(
    columns: (1fr, 1.2fr, 1.2fr),
    inset: 4.5pt,
    stroke: 0.5pt + rgb("#94a3b8"),
    align: (left, left, left),
    table.header(
      [*Đặc tính kỹ thuật*], [*HTTP (REST)*], [*MQTT (QoS 1)*]
    ),
    [Mô hình truyền thông], [Request / Response], [Publish / Subscribe],
    [Header Overhead], [350 -- 500 Bytes], [*2 -- 4 Bytes*],
    [Trạng thái TCP], [Mở/đóng theo phiên], [*Persistent Socket*],
    [Xác nhận tin cậy], [Mã trạng thái 200 OK], [*Gói tin PUBACK*],
    [Trường hợp tối ưu], [Tải cấu hình, OTA], [*Dữ liệu cảm biến định kỳ*]
  ),
  caption: [So sánh đặc tính kỹ thuật giữa HTTP và MQTT]
)

= III. THIẾT KẾ MÔ HÌNH THỰC NGHIỆM

== 1. Kiến trúc phần cứng và Ghép nối
Hệ thống phần cứng bao gồm:
- *Bộ vi điều khiển:* ESP-WROOM-32 (32-bit Xtensa dual-core, 240 MHz).
- *Module truyền thông 4G:* SIMCom A7680C-LANS hỗ trợ chuẩn LTE Cat-1 (băng tần B1/B3/B5/B8, tốc độ download 10 Mbps, upload 5 Mbps).
- *Khối nguồn điện:* Nối chân VIN (5V) của ESP32 sang VCC của module SIMCom qua tụ hóa lọc nguồn $1000mu"F"$ mắc song song để chống sụt áp nguồn đột ngột khi bộ khuếch đại công suất RF (PA) phát sóng.
- *Giao tiếp UART:* Chân `GPIO17 (TX2)` nối tới `RX`, chân `GPIO16 (RX2)` nối tới `TX`, cấu hình UART2 tốc độ baud $115200" bps"$.

#align(center)[
  #block(stroke: 0.5pt + rgb("#cbd5e1"), fill: rgb("#f1f5f9"), inset: 6pt, radius: 3pt)[
    #text(10pt, font: "Courier New")[
      ESP32 GPIO17 (TX2) ------> A7680C RX\
      ESP32 GPIO16 (RX2) \<- - - A7680C TX\
      ESP32 VIN (5V)     --(+) [1000uF]-- VCC\
      ESP32 GND          --(-) [1000uF]-- GND
    ]
  ]
]

== 2. Môi trường đo đạc và Thiết lập máy chủ
- *Vị trí đo đạc:* Thử nghiệm trực tiếp trong phòng trọ kín nhiều tường bao quanh, cường độ sóng đo được thực tế là $14/31$ đến $16/31$ ($"RSSI" approx -77" dBm"$).
- *Mạng viễn thông:* SIM 4G VinaPhone (MNC: 452-02, trạm phát LTE Band 3 tần số 1800 MHz).
- *Hạ tầng Server & Broker:*
  - HTTP Server: Endpoint `http://httpbin.org/post` tiếp nhận POST JSON.
  - MQTT Broker: Máy chủ `broker.emqx.io:1883` tiếp nhận Publish trên topic `uet/mangkhongday/chude9/sensor`.
- *Phương pháp tính thời gian:* Bấm giờ ($t_"start"$) ngay trước khi phát lệnh truyền qua UART, và dừng giờ ($t_"end"$) khi nhận chỉ báo hoàn tất (`+HTTPACTION: 1,200,...` hoặc `+CMQTTPUB: 0,0`). Độ trễ khứ hồi: $Delta T = (t_"end" - t_"start") times 1000" (ms)"$.

= IV. KẾT QUẢ THỰC NGHIỆM VÀ PHÂN TÍCH

== 1. Phân phối độ trễ Round-Trip (Latency)
Số liệu đo đạc thực nghiệm từ 100 gói tin (50 gói HTTP POST và 50 gói MQTT QoS 1) được tổng hợp chi tiết trong Bảng 2. Kết quả chỉ ra sự vượt trội rõ rệt của giao thức MQTT:
- *MQTT (QoS 1):* Đạt độ trễ trung bình cực kỳ thấp là *$264.43" ms"$*, trung vị *$260.24" ms"$*, với độ lệch chuẩn chỉ $18.38" ms"$. Phân vị 95% (P95) đạt $280.14" ms"$. Nhờ socket TCP được duy trì liên tục và gói tin nhị phân siêu gọn, Broker xử lý và gửi trả `PUBACK` gần như tức thì.
- *HTTP POST:* Có độ trễ trung bình lên tới *$584.67" ms"$* (chậm hơn 2.21 lần), trung vị $583.42" ms"$, và phân vị P95 là $600.38" ms"$. Nguyên nhân chính là do chi phí xử lý và truyền tải khối Request Header dạng văn bản qua trạm phát vô tuyến di động.

#figure(
  table(
    columns: (1.2fr, 1fr, 1fr),
    inset: 4.5pt,
    stroke: 0.5pt + rgb("#94a3b8"),
    align: (left, center, center),
    table.header(
      [*Chỉ số hiệu năng*], [*HTTP POST*], [*MQTT (QoS 1)*]
    ),
    [Tổng số gói tin đo đạc], [50], [50],
    [Tỉ lệ thành công (PDR)], [*100.0%*], [*100.0%*],
    [Độ trễ trung bình (Mean)], [584.67 ms], [*264.43 ms*],
    [Độ trễ trung vị (Median)], [583.42 ms], [*260.24 ms*],
    [Độ lệch chuẩn (Std Dev)], [13.06 ms], [*18.38 ms*],
    [Phân vị 95% (P95)], [600.38 ms], [*280.14 ms*],
    [Overhead trung bình / gói], [~350 Bytes], [*~4 Bytes*]
  ),
  caption: [Bảng số liệu thống kê hiệu năng đo đạc thực tế]
)

#align(center)[
  #image("plots/fig1_latency_distribution.png", width: 98%)
  #text(11pt, style: "italic")[Hình 1: Biểu đồ hộp phân phối độ trễ Round-Trip (HTTP vs MQTT)]
]

== 2. Biến thiên độ trễ theo thời gian (Jitter)
Hình 2 biểu diễn sự biến thiên độ trễ của từng gói tin theo trình tự gửi. Cả hai giao thức đều thể hiện tính ổn định cao trong điều kiện phòng trọ kín, không xảy ra hiện tượng rớt mạng. Tuy nhiên, MQTT luôn giữ khoảng cách độ trễ cách biệt ở dải dưới 280 ms, trong khi HTTP luôn dao động ở dải 560 – 600 ms.

#align(center)[
  #image("plots/fig2_latency_time_series.png", width: 98%)
  #text(11pt, style: "italic")[Hình 2: Biến thiên độ trễ theo chuỗi gói tin (Jitter Analysis)]
]

Hàm phân phối tích lũy (CDF) trên Hình 3 chứng minh: $100%$ số gói tin MQTT hoàn tất trong khoảng thời gian dưới $380" ms"$, trong khi $100%$ số gói tin HTTP nằm trong khoảng từ $550" ms"$ đến $645" ms"$.

#align(center)[
  #image("plots/fig3_cdf_latency.png", width: 98%)
  #text(11pt, style: "italic")[Hình 3: Hàm phân phối tích lũy (CDF) của độ trễ Round-Trip]
]

== 3. Đánh giá chi phí tiêu hao băng thông (Overhead)
Hình 4 so sánh kích thước dữ liệu tiêu hao cho phần Header so với Payload hữu ích ($approx 52" Bytes"$).
- Với MQTT, tỷ lệ dữ liệu hữu ích đạt trên $92.8%$, chỉ tiêu tốn khoảng $7.2%$ cho tiêu đề điều khiển.
- Với HTTP, phần Header chiếm tới hơn $87.1%$ tổng dung lượng truyền qua sóng 4G. Đối với các thiết bị IoT vận hành bằng pin và SIM 4G gói cước giới hạn, sử dụng HTTP sẽ tiêu hao dữ liệu nhanh gấp gần 8 lần so với MQTT.

#align(center)[
  #image("plots/fig4_overhead_comparison.png", width: 98%)
  #text(11pt, style: "italic")[Hình 4: So sánh kích thước Payload và Header Overhead]
]

= V. ĐỀ XUẤT ỨNG DỤNG THỰC TIỄN
Từ kết quả thực nghiệm, nhóm nghiên cứu đề xuất các khuyến nghị kỹ thuật:
1. *Ứng dụng tối ưu cho MQTT:*
   - Các hệ thống giám sát môi trường, cảm biến thời gian thực đòi hỏi gửi dữ liệu định kỳ với tần suất cao ($1 - 10" s/lần"$).
   - Thiết bị chạy bằng pin hoặc ắc quy cần rút ngắn thời gian kích hoạt bộ khuếch đại công suất RF (PA) để tối đa hóa tuổi thọ pin.
   - Khu vực có cường độ sóng yếu ($"RSSI" < 14$), nơi kích thước gói tin nhỏ của MQTT giúp giảm thiểu tỷ lệ lỗi bit và va chạm khung vô tuyến.
2. *Ứng dụng tối ưu cho HTTP/REST:*
   - Các giao dịch không thường xuyên (gửi báo cáo định kỳ $1" lần/ngày"$).
   - Quy trình cập nhật firmware từ xa (FOTA) cần truyền file nhị phân lớn.
   - Tích hợp trực tiếp vào hệ thống Web Server doanh nghiệp sẵn có mà không phát sinh chi phí duy trì hạ tầng MQTT Broker.

= VI. KẾT LUẬN
Đồ án đã thiết kế và thử nghiệm thành công hệ thống đánh giá hiệu năng 4G LTE tự động giữa vi điều khiển ESP32 và module SIMCom A7680C. Kết quả đo đạc thực tế khẳng định MQTT vượt trội hoàn toàn về độ trễ ($264.43" ms"$ so với $584.67" ms"$) và khả năng tiết kiệm dữ liệu di động (tiêu hao chỉ bằng $1/8$ so với HTTP), với độ tin cậy tuyệt đối 100% PDR.

= TÀI LIỆU THAM KHẢO
#set enum(indent: 0cm)
+ SIMCom Wireless Solutions, _A76XX Series AT Command Manual_, Version 1.06, 2024.
+ R. A. Light, "Mosquitto: server and client implementation of the MQTT protocol," _The Journal of Open Source Software_, vol. 2, no. 13, 2017.
+ A. Al-Fuqaha, M. Guizani, M. Mohammadi, M. Aledhari and M. Ayyash, "Internet of Things: A Survey on Enabling Technologies, Protocols, and Applications," _IEEE Communications Surveys & Tutorials_, vol. 17, no. 4, pp. 2347-2376, 2015.
+ 3GPP, _Evolved Universal Terrestrial Radio Access (E-UTRA); User Equipment (UE) radio transmission and reception_, 3GPP TS 36.101, 2022.
+ Y. Chen and T. Kunz, "Performance evaluation of IoT protocols under a constrained wireless network," in _Proc. Int. Conf. on Selected Topics in Mobile & Wireless Networking (MoWNeN)_, 2016, pp. 1-6.
