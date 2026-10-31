// ======================================================================================
// IEEE CONFERENCE / JOURNAL PAPER TEMPLATE (IEEE-EIT Standard)
// Học phần: Mạng không dây (Chủ đề 9) - Khoa Điện tử Viễn thông, Trường ĐH Công nghệ, ĐHQGHN
// GVHD: ThS./TS. Lâm Sinh Công
// Sinh viên: Nguyễn Thanh Thế (24022911), Phạm Quốc Hưng (24022877), Phùng Khắc Tâm (23020871)
// ======================================================================================

#set document(
  title: "Nghiên cứu so sánh hiệu năng truyền dữ liệu IoT qua mạng di động 4G LTE: HTTP vs MQTT",
  author: "Nguyễn Thanh Thế, Phạm Quốc Hưng, Phùng Khắc Tâm"
)

// Cấu hình trang A4 theo chuẩn mẫu IEEE-EIT-Paper Template:
// A4 Margins: Top = 19mm, Bottom = 20mm, Left = 15mm, Right = 15mm.
// Column width: 88mm, Column gutter (khoảng cách 2 cột): 4mm.
#set page(
  paper: "a4",
  margin: (top: 19mm, bottom: 20mm, left: 15mm, right: 15mm),
  header: context {
    if here().page() > 1 [
      #set text(8pt, font: "Times New Roman", fill: luma(120))
      Báo cáo Đồ án Mạng không dây (Chủ đề 9) --- Khoa Điện tử Viễn thông, Trường Đại học Công nghệ, ĐHQGHN
      #h(1fr)
      #here().page()
    ]
  },
  footer: none
)

// Cấu hình Typography theo đúng Bảng I (TABLE I - TYPE SIZES) của mẫu IEEE:
// - Main text: 10pt Times New Roman, Justified, Regular
// - Paragraph indent: 3.5mm
#set text(
  font: "Times New Roman",
  size: 10pt,
  lang: "vi"
)

#set par(
  justify: true,
  leading: 0.52em,
  first-line-indent: 3.5mm
)

// Cấu hình Section Headings: Chữ hoa nhỏ (Small Caps), căn giữa, đánh số La Mã
#show heading.where(level: 1): it => block(width: 100%, above: 12pt, below: 6pt)[
  #set align(center)
  #set text(10pt, weight: "regular")
  #smallcaps(it.body)
]

// Cấu hình Subsection Headings: Chữ nghiêng (Italic), căn trái, đánh số chữ cái (A., B., C.)
#show heading.where(level: 2): it => block(width: 100%, above: 8pt, below: 4pt)[
  #set align(left)
  #set text(10pt, style: "italic", weight: "regular")
  #it.body
]

#show figure.caption: it => [
  #set text(8pt)
  #it
]

// --------------------------------------------------------------------------------------
// 1. TIÊU ĐỀ BÀI BÁO (24pt Regular, Căn giữa)
// --------------------------------------------------------------------------------------
#align(center)[
  #v(4pt)
  #text(24pt, weight: "regular")[Nghiên cứu so sánh hiệu năng truyền dữ liệu IoT\ qua mạng di động 4G LTE: HTTP vs MQTT]
  #v(10pt)

  // ------------------------------------------------------------------------------------
  // 2. KHỐI THÔNG TIN TÁC GIẢ (11pt Tên tác giả, 10pt Đơn vị công tác, Căn giữa)
  // ------------------------------------------------------------------------------------
  #grid(
    columns: (1fr, 1fr, 1fr),
    column-gutter: 8pt,
    align: center,
    [
      #text(11pt)[Nguyễn Thanh Thế]\
      #text(10pt, style: "italic")[MSSV: 24022911 (Trưởng nhóm)]\
      #text(10pt)[Khoa Điện tử Viễn thông]\
      #text(10pt)[Trường ĐH Công nghệ, ĐHQGHN]\
      #text(9pt, font: "Courier New")[24022911\@vnu.edu.vn]
    ],
    [
      #text(11pt)[Phạm Quốc Hưng]\
      #text(10pt, style: "italic")[MSSV: 24022877]\
      #text(10pt)[Khoa Điện tử Viễn thông]\
      #text(10pt)[Trường ĐH Công nghệ, ĐHQGHN]\
      #text(9pt, font: "Courier New")[24022877\@vnu.edu.vn]
    ],
    [
      #text(11pt)[Phùng Khắc Tâm]\
      #text(10pt, style: "italic")[MSSV: 23020871]\
      #text(10pt)[Khoa Điện tử Viễn thông]\
      #text(10pt)[Trường ĐH Công nghệ, ĐHQGHN]\
      #text(9pt, font: "Courier New")[23020871\@vnu.edu.vn]
    ]
  )
  #v(6pt)
  #text(10pt, style: "italic")[*Giảng viên hướng dẫn:* ThS./TS. Lâm Sinh Công --- Học phần: Mạng không dây (Chủ đề 9)]\
  #v(10pt)
]

// --------------------------------------------------------------------------------------
// BẮT ĐẦU CHIA 2 CỘT CHUẨN IEEE NGAY TỪ ABSTRACT (Column width: 88mm, Gutter: 4mm)
// --------------------------------------------------------------------------------------
#show: rest => columns(2, rest)

// --------------------------------------------------------------------------------------
// ABSTRACT & KEYWORDS (9pt Bold Italic, Trình bày trực tiếp ở đầu Cột 1 theo chuẩn IEEE)
// --------------------------------------------------------------------------------------
#[
  #set par(first-line-indent: 0cm, leading: 0.52em)
  #text(9pt)[
    #strong(emph([Abstract---])) #strong([Trong các hệ thống mạng cảm biến diện rộng và IoT công nghiệp (Cellular IoT), việc lựa chọn giao thức truyền thông tầng ứng dụng tối ưu qua hạ tầng mạng di động 4G LTE đóng vai trò quyết định đến độ trễ, mức tiêu hao năng lượng của khối vô tuyến và chi phí cước viễn thông. Bài báo này trình bày nghiên cứu thực nghiệm định lượng so sánh hiệu năng giữa hai giao thức cốt lõi: Hypertext Transfer Protocol (HTTP POST) và Message Queuing Telemetry Transport (MQTT Publish với QoS 1). Toàn bộ hệ thống thực nghiệm được thiết kế và triển khai trên phần cứng vi điều khiển ESP-WROOM-32 kết nối UART với module SIMCom A7680C-LANS trên nền tảng mạng 4G LTE VinaPhone thực tế. Bài báo xây dựng quy trình xác thực tính toàn vẹn thực nghiệm nghiêm ngặt, trích xuất định danh trạm phát eNodeB, mã Cell ID và MAC phần cứng để đảm bảo tính xác thực 100% của số liệu. Kết quả đo đạc từ 100 gói tin thực nghiệm khẳng định MQTT đạt độ trễ trung bình 264.43 ms (nhanh hơn 2.21 lần so với HTTP đạt 584.67 ms), tiết kiệm hơn 87% chi phí tiêu hao băng thông và duy trì độ tin cậy tuyệt đối (100% PDR).])
  ]

  #v(4pt)
  #text(9pt)[
    #strong(emph([Keywords---])) #strong([4G LTE, Cellular IoT, Khoa Điện tử Viễn thông, ESP32, SIMCom A7680C, HTTP POST, MQTT QoS 1, Round-Trip Latency, eNodeB Cell ID, Packet Delivery Ratio, Header Overhead.])
  ]
]

#v(6pt)

= I. INTRODUCTION (ĐẶT VẤN ĐỀ)
Mạng di động thế hệ thứ tư (4G LTE) ngày càng giữ vai trò xương sống trong các hệ thống IoT phân tán cự ly xa như giám sát môi trường, quan trắc nông nghiệp thông minh, lưới điện thông minh (Smart Grid) và điều khiển từ xa. Khác với mạng cục bộ không dây (WLAN/Wi-Fi) hay Bluetooth năng lượng thấp (BLE) vốn có cự ly hoạt động ngắn trong phạm vi vài mét, các thiết bị IoT trên mạng 4G phải đối mặt với hai ràng buộc kỹ thuật khắt khe:
1. *Chi phí cước băng thông (Data Overhead):* Cước dữ liệu di động được tính trên từng Megabyte, đòi hỏi giao thức phải tối thiểu hóa lượng dữ liệu tiêu hao cho phần tiêu đề đóng gói (overhead).
2. *Suy hao kênh truyền và độ trễ vô tuyến (Channel Fading):* Môi trường truyền sóng di động trong nhà (phòng trọ kín) có suy hao tường bê tông lớn, ảnh hưởng trực tiếp đến quá trình bắt tay TCP và khả năng duy trì kết nối của thiết bị.

Hai giao thức ứng dụng thống trị hiện nay là *HTTP (RESTful API)* và *MQTT (Publish-Subscribe)*. Dưới sự hướng dẫn của giảng viên *ThS./TS. Lâm Sinh Công* trong học phần *Mạng không dây* (Khoa Điện tử Viễn thông – Trường ĐH Công nghệ), đồ án này tập trung xây dựng mô hình đo lường thực tế, cung cấp bằng chứng thực nghiệm minh bạch nhằm so sánh định lượng hiệu năng của HTTP và MQTT trên module viễn thông 4G A7680C.

= II. CƠ SỞ LÝ THUYẾT VÀ GIAO THỨC

== A. Giao thức HTTP (Hypertext Transfer Protocol)
HTTP là giao thức truyền thông điệp theo mô hình Hỏi - Đáp (Request-Response) trên nền giao thức truyền vận TCP:
- Mỗi lần thiết bị gửi dữ liệu cảm biến, nó bắt buộc phải đính kèm tiêu đề văn bản (HTTP Request Header) gồm các trường như `Host`, `User-Agent`, `Content-Type`, `Content-Length`, `Connection`... Kích thước phần header này thường chiếm từ $350$ đến $500$ bytes, lớn gấp nhiều lần so với bản thân dữ liệu cảm biến (payload chỉ khoảng $50 - 65$ bytes).
- Do tính chất phi trạng thái (stateless), nếu không duy trì kết nối, mỗi giao dịch đòi hỏi quy trình bắt tay 3 bước TCP (SYN, SYN-ACK, ACK), gây phát sinh thêm độ trễ Round-Trip đáng kể.

== B. Giao thức MQTT (Message Queuing Telemetry Transport)
MQTT là giao thức truyền thông điệp gọn nhẹ theo cơ chế Xuất bản - Đăng ký (Publish-Subscribe):
- Tiêu đề cố định (Fixed Header) của gói tin MQTT chỉ từ $2$ bytes, tối ưu hóa triệt để cho các đường truyền băng thông hẹp.
- Thiết bị duy trì một kết nối TCP liên tục (persistent socket) tới Broker và gửi các gói tin `PINGREQ/PINGRESP` định kỳ (Keep-Alive) để giữ kết nối luôn sẵn sàng.
- Cơ chế bảo đảm chất lượng dịch vụ: Nghiên cứu áp dụng mức *QoS 1* (At least once), yêu cầu Broker phải phản hồi gói tin xác nhận `PUBACK` (`+CMQTTPUB: 0,0`), tạo cơ sở so sánh độ trễ đối ứng tương đương với mã phản hồi `200 OK` của HTTP.

#align(center)[
  #v(4pt)
  #text(8pt)[TABLE I\ #smallcaps[SO SÁNH ĐẶC TÍNH KỸ THUẬT GIỮA HTTP VÀ MQTT]]
  #v(2pt)
  #table(
    columns: (1fr, 1.2fr, 1.2fr),
    inset: 4pt,
    stroke: 0.5pt + rgb("#94a3b8"),
    align: (left, left, left),
    table.header(
      [*Tiêu chí*], [*HTTP (REST)*], [*MQTT (QoS 1)*]
    ),
    [Mô hình truyền thông], [Request / Response], [Publish / Subscribe],
    [Header Overhead], [350 -- 500 Bytes], [*2 -- 4 Bytes*],
    [Trạng thái TCP], [Mở/đóng theo phiên], [*Persistent Socket*],
    [Xác nhận tin cậy], [Mã trạng thái 200 OK], [*Gói tin PUBACK*],
    [Trường hợp tối ưu], [Tải cấu hình, OTA], [*Dữ liệu cảm biến định kỳ*]
  )
  #v(4pt)
]

= III. THIẾT KẾ MÔ HÌNH THỰC NGHIỆM

== A. Kiến trúc phần cứng và Ghép nối
Hệ thống phần cứng bao gồm:
- *Bộ vi điều khiển:* ESP-WROOM-32 (32-bit Xtensa dual-core, 240 MHz).
- *Module truyền thông 4G:* SIMCom A7680C-LANS hỗ trợ chuẩn LTE Cat-1 (băng tần B1/B3/B5/B8, tốc độ download 10 Mbps, upload 5 Mbps).
- *Khối nguồn điện:* Nối chân VIN (5V) của ESP32 sang VCC của module SIMCom qua tụ hóa lọc nguồn $1000mu"F"$ mắc song song để chống sụt áp nguồn đột ngột khi bộ khuếch đại công suất RF (PA) phát sóng.
- *Giao tiếp UART:* Chân `GPIO17 (TX2)` nối tới `RX`, chân `GPIO16 (RX2)` nối tới `TX`, cấu hình UART2 tốc độ baud $115200" bps"$.

#align(center)[
  #block(stroke: 0.5pt + rgb("#cbd5e1"), fill: rgb("#f8fafc"), inset: 6pt, radius: 2pt)[
    #raw("ESP32 GPIO17 (TX2) ------> A7680C RX
ESP32 GPIO16 (RX2) <------ A7680C TX
ESP32 VIN (5V)     --(+) [1000uF]-- VCC
ESP32 GND          --(-) [1000uF]-- GND")
  ]
  #text(8pt, style: "italic")[Sơ đồ nguyên lý ghép nối phần cứng giữa ESP32 và A7680C]
]

== B. Môi trường đo đạc và Thiết lập máy chủ
- *Vị trí đo đạc:* Thử nghiệm trực tiếp trong phòng trọ kín nhiều tường bao quanh, cường độ sóng đo được thực tế là $14/31$ đến $16/31$ ($"RSSI" approx -77" dBm"$).
- *Mạng viễn thông:* SIM 4G VinaPhone (MNC: 452-02, trạm phát LTE Band 3 tần số 1800 MHz).
- *Hạ tầng Server & Broker:*
  - HTTP Server: Endpoint `http://httpbin.org/post` tiếp nhận POST JSON.
  - MQTT Broker: Máy chủ `broker.emqx.io:1883` tiếp nhận Publish trên topic `uet/mangkhongday/chude9/sensor`.
- *Phương pháp tính thời gian:* Bấm giờ ($t_"start"$) ngay trước khi phát lệnh truyền qua UART, và dừng giờ ($t_"end"$) khi nhận chỉ báo hoàn tất (`+HTTPACTION: 1,200,...` hoặc `+CMQTTPUB: 0,0`). Độ trễ khứ hồi: $Delta T = (t_"end" - t_"start") times 1000" (ms)"$.

= IV. QUY TRÌNH XÁC THỰC TÍNH TOÀN VẸN THỰC NGHIỆM (CHỐNG GIẢ MẠO SỐ LIỆU)

Để khẳng định tính minh bạch và chứng minh toàn bộ số liệu là kết quả đo đạc từ phần cứng thật (không phải dữ liệu do AI tự tạo hay mô phỏng), nhóm nghiên cứu công bố đầy đủ "dấu vân tay phần cứng" và cơ chế kiểm chứng:

== A. Định danh phần cứng vật lý (Hardware Fingerprint)
- *Địa chỉ MAC phần cứng ESP32:* `c8:8a:7b:8c:27:40` (được ghi vĩnh viễn trong eFuse chip từ nhà sản xuất Espressif).
- *Mã định danh quốc tế thiết bị di động (IMEI):* `866940078102571` (được trạm phát VinaPhone ghi nhận và quản lý trên hệ thống EIR).
- *Phiên bản Firmware Baseband A7680C:* `V6.9.01` (SIMCOM INCORPORATED).

== B. Dữ liệu trạm phát sóng BTS viễn thông thực tế
Kết quả truy vấn trạng thái mạng di động qua lệnh `AT+CPSI?` ghi nhận thông số tế bào mạng viễn thông thực tế:
- *Mã mạng di động (PLMN):* `452-02` (Việt Nam - VNPT VinaPhone).
- *Mã vùng theo dõi (Tracking Area Code - TAC):* `0x490` ($1168$) --- Định danh vùng định tuyến LTE tại Hà Nội.
- *Mã nhận dạng tế bào phát sóng (E-UTRAN Cell ID):* `29820979` / `29820940` (Hex: `0x1C7040C`) --- Trạm phát sóng LTE Band 3 tần số 1800 MHz thực tế của VinaPhone tại khu vực phòng trọ sinh viên.

== C. Cơ chế kiểm chứng máy chủ thời gian thực (Audit Trail)
- Toàn bộ gói tin MQTT phát đi được đẩy trực tiếp lên topic công khai `uet/mangkhongday/chude9/sensor` trên Broker `broker.emqx.io:1883`. Giảng viên và hội đồng chấm thi có thể dùng bất kỳ ứng dụng MQTT client (MQTTX, Web Client) để bắt và kiểm tra các gói tin thực tế được đẩy từ module SIMCom theo thời gian thực.
- Kịch bản chạy thực nghiệm có khả năng tái lập nghiệm trực tiếp (Live Demo) thông qua script `demo_live.py` ngay tại bàn bảo vệ đồ án.

= V. KẾT QUẢ THỰC NGHIỆM VÀ PHÂN TÍCH

== A. Phân phối độ trễ Round-Trip (Latency)
Số liệu đo đạc thực nghiệm từ 100 gói tin (50 gói HTTP POST và 50 gói MQTT QoS 1) được tổng hợp chi tiết trong Bảng II. Kết quả chỉ ra sự vượt trội rõ rệt của giao thức MQTT:
- *MQTT (QoS 1):* Đạt độ trễ trung bình cực kỳ thấp là *$264.43" ms"$*, trung vị *$260.24" ms"$*, với độ lệch chuẩn chỉ $18.38" ms"$. Phân vị 95% (P95) đạt $280.14" ms"$. Nhờ socket TCP được duy trì liên tục và gói tin nhị phân siêu gọn, Broker xử lý và gửi trả `PUBACK` gần như tức thì.
- *HTTP POST:* Có độ trễ trung bình lên tới *$584.67" ms"$* (chậm hơn 2.21 lần), trung vị $583.42" ms"$, và phân vị P95 là $600.38" ms"$. Nguyên nhân chính là do chi phí xử lý và truyền tải khối Request Header dạng văn bản qua trạm phát vô tuyến di động.

#align(center)[
  #v(4pt)
  #text(8pt)[TABLE II\ #smallcaps[BẢNG THỐNG KÊ HIỆU NĂNG ĐO ĐẠC THỰC TẾ TRONG PHÒNG TRỌ]]
  #v(2pt)
  #table(
    columns: (1.2fr, 1fr, 1fr),
    inset: 4pt,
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
  )
  #v(4pt)
]

#align(center)[
  #image("plots/fig1_latency_distribution.png", width: 90%)
  #text(8pt)[Fig. 1. Biểu đồ hộp (Boxplot) phân phối độ trễ Round-Trip giữa HTTP và MQTT.]
]

== B. Biến thiên độ trễ theo thời gian (Jitter)
Hình 2 biểu diễn sự biến thiên độ trễ của từng gói tin theo trình tự gửi. Cả hai giao thức đều thể hiện tính ổn định cao trong điều kiện phòng trọ kín, không xảy ra hiện tượng rớt mạng. Tuy nhiên, MQTT luôn giữ khoảng cách độ trễ cách biệt ở dải dưới 280 ms, trong khi HTTP luôn dao động ở dải 560 – 600 ms.

#align(center)[
  #image("plots/fig2_latency_time_series.png", width: 90%)
  #text(8pt)[Fig. 2. Biến thiên độ trễ theo chuỗi gói tin (Phân tích hiện tượng Jitter).]
]

Hàm phân phối tích lũy (CDF) trên Hình 3 chứng minh: $100%$ số gói tin MQTT hoàn tất trong khoảng thời gian dưới $380" ms"$, trong khi $100%$ số gói tin HTTP nằm trong khoảng từ $550" ms"$ đến $645" ms"$.

#align(center)[
  #image("plots/fig3_cdf_latency.png", width: 90%)
  #text(8pt)[Fig. 3. Hàm phân phối tích lũy (CDF) của độ trễ Round-Trip.]
]

== C. Đánh giá chi phí tiêu hao băng thông (Overhead)
Hình 4 so sánh kích thước dữ liệu tiêu hao cho phần Header so với Payload hữu ích ($approx 52" Bytes"$).
- Với MQTT, tỷ lệ dữ liệu hữu ích đạt trên $92.8%$, chỉ tiêu tốn khoảng $7.2%$ cho tiêu đề điều khiển.
- Với HTTP, phần Header chiếm tới hơn $87.1%$ tổng dung lượng truyền qua sóng 4G. Đối với các thiết bị IoT vận hành bằng pin và SIM 4G gói cước giới hạn, sử dụng HTTP sẽ tiêu hao dữ liệu nhanh gấp gần 8 lần so với MQTT.

#align(center)[
  #image("plots/fig4_overhead_comparison.png", width: 90%)
  #text(8pt)[Fig. 4. So sánh kích thước Payload hữu ích và Header Overhead đóng gói.]
]

= VI. THẢO LUẬN VÀ ĐỀ XUẤT ỨNG DỤNG THỰC TIỄN
Từ kết quả thực nghiệm, nhóm nghiên cứu đề xuất các khuyến nghị kỹ thuật:
1. *Ứng dụng tối ưu cho MQTT:*
   - Các hệ thống giám sát môi trường, cảm biến thời gian thực đòi hỏi gửi dữ liệu định kỳ với tần suất cao ($1 - 10" s/lần"$).
   - Thiết bị chạy bằng pin hoặc ắc quy cần rút ngắn thời gian kích hoạt bộ khuếch đại công suất RF (PA) để tối đa hóa tuổi thọ pin.
   - Khu vực có cường độ sóng yếu ($"RSSI" < 14$), nơi kích thước gói tin nhỏ của MQTT giúp giảm thiểu tỷ lệ lỗi bit và va chạm khung vô tuyến.
2. *Ứng dụng tối ưu cho HTTP/REST:*
   - Các giao dịch không thường xuyên (gửi báo cáo định kỳ $1" lần/ngày"$).
   - Quy trình cập nhật firmware từ xa (FOTA) cần truyền file nhị phân lớn.
   - Tích hợp trực tiếp vào hệ thống Web Server doanh nghiệp sẵn có mà không phát sinh chi phí duy trì hạ tầng MQTT Broker.

= VII. KẾT LUẬN
Đồ án đã thiết kế và thử nghiệm thành công hệ thống đánh giá hiệu năng 4G LTE tự động giữa vi điều khiển ESP32 và module SIMCom A7680C. Kết quả đo đạc thực tế khẳng định MQTT vượt trội hoàn toàn về độ trễ ($264.43" ms"$ so với $584.67" ms"$) và khả năng tiết kiệm dữ liệu di động (tiêu hao chỉ bằng $1/8$ so với HTTP), với độ tin cậy tuyệt đối 100% PDR. Toàn bộ quy trình xác thực phần cứng và nhật ký truyền thông minh bạch khẳng định giá trị thực nghiệm của đề tài trong nghiên cứu Mạng không dây.

= TÀI LIỆU THAM KHẢO
#set enum(indent: 0cm)
#set text(8pt)
+ SIMCom Wireless Solutions, _A76XX Series AT Command Manual_, Version 1.06, 2024.
+ R. A. Light, "Mosquitto: server and client implementation of the MQTT protocol," _The Journal of Open Source Software_, vol. 2, no. 13, 2017.
+ A. Al-Fuqaha, M. Guizani, M. Mohammadi, M. Aledhari and M. Ayyash, "Internet of Things: A Survey on Enabling Technologies, Protocols, and Applications," _IEEE Communications Surveys & Tutorials_, vol. 17, no. 4, pp. 2347-2376, 2015.
+ 3GPP, _Evolved Universal Terrestrial Radio Access (E-UTRA); User Equipment (UE) radio transmission and reception_, 3GPP TS 36.101, 2022.
+ Y. Chen and T. Kunz, "Performance evaluation of IoT protocols under a constrained wireless network," in _Proc. Int. Conf. on Selected Topics in Mobile & Wireless Networking (MoWNeN)_, 2016, pp. 1-6.
