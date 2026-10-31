// ======================================================================================
// IEEE CONFERENCE PAPER TEMPLATE (Official IEEE-EIT Format)
// Học phần: Mạng không dây (Chủ đề 9) - Khoa Điện tử Viễn thông, Trường ĐH Công nghệ, ĐHQGHN
// Đề tài: Nghiên cứu So sánh Hiệu năng Truyền Dữ liệu IoT qua Mạng Di động 4G LTE: HTTP/REST và MQTT
// Nhóm thực hiện: Nguyễn Thanh Thế (24022911), Phạm Quốc Hưng (24022877), Phùng Khắc Tâm (23020871)
// Giảng viên hướng dẫn: ThS./TS. Lâm Sinh Công
// ======================================================================================

#set document(
  title: "Nghiên cứu So sánh Hiệu năng Truyền Dữ liệu IoT qua Mạng Di động 4G LTE: HTTP/REST và MQTT",
  author: ("Nguyễn Thanh Thế", "Phạm Quốc Hưng", "Phùng Khắc Tâm")
)

// Cấu hình trang A4 theo đúng chuẩn mẫu IEEE-EIT (Table I & Section II-A):
// A4 Margins: Top = 19mm, Bottom = 20mm, Left = 15mm, Right = 15mm.
// Column width: 88mm, Gutter: 4mm.
#set page(
  paper: "a4",
  margin: (top: 19mm, bottom: 20mm, left: 15mm, right: 15mm),
  header: none,
  footer: none
)

// Cấu hình Typography theo Bảng I (TABLE I - TYPE SIZES FOR CAMERA-READY PAPERS):
// - Main text: 10pt Times New Roman, Justified, Regular
// - Paragraph indentation: 3.5mm
#set text(
  font: "Times New Roman",
  size: 10pt,
  lang: "vi"
)

#set par(
  justify: true,
  leading: 0.50em,
  first-line-indent: 3.5mm
)

// Section Headings: 8pt Small Caps, căn giữa, đánh số La Mã
#show heading.where(level: 1): it => block(width: 100%, above: 7.5pt, below: 3.5pt)[
  #set align(center)
  #set text(8pt, weight: "regular")
  #smallcaps(it.body)
]

// Subsection Headings: 10pt Italic, căn trái, đánh số A., B., C.
#show heading.where(level: 2): it => block(width: 100%, above: 5.5pt, below: 2.5pt)[
  #set align(left)
  #set text(10pt, style: "italic", weight: "regular")
  #it.body
]

// --------------------------------------------------------------------------------------
// 1. PAPER TITLE (24pt Regular, Căn giữa theo chuẩn IEEE Table I)
// --------------------------------------------------------------------------------------
#align(center)[
  #v(2pt)
  #text(24pt, weight: "regular")[Nghiên cứu So sánh Hiệu năng Truyền Dữ liệu IoT\ qua Mạng Di động 4G LTE: HTTP/REST và MQTT]
  #v(10pt)

  // ------------------------------------------------------------------------------------
  // 2. KHỐI THÔNG TIN TÁC GIẢ (11pt Tên tác giả, 10pt Đơn vị công tác, Căn giữa)
  // ------------------------------------------------------------------------------------
  #grid(
    columns: (1fr, 1fr, 1fr),
    column-gutter: 10pt,
    align: center,
    [
      #text(11pt)[Nguyễn Thanh Thế]\
      #text(10pt)[Khoa Điện tử Viễn thông]\
      #text(10pt)[Trường ĐH Công nghệ, ĐHQGHN]\
      #text(10pt)[Hà Nội, Việt Nam]\
      #text(9pt)[24022911\@vnu.edu.vn]
    ],
    [
      #text(11pt)[Phạm Quốc Hưng]\
      #text(10pt)[Khoa Điện tử Viễn thông]\
      #text(10pt)[Trường ĐH Công nghệ, ĐHQGHN]\
      #text(10pt)[Hà Nội, Việt Nam]\
      #text(9pt)[24022877\@vnu.edu.vn]
    ],
    [
      #text(11pt)[Phùng Khắc Tâm]\
      #text(10pt)[Khoa Điện tử Viễn thông]\
      #text(10pt)[Trường ĐH Công nghệ, ĐHQGHN]\
      #text(10pt)[Hà Nội, Việt Nam]\
      #text(9pt)[23020871\@vnu.edu.vn]
    ]
  )
  #v(8pt)
]

// --------------------------------------------------------------------------------------
// BẮT ĐẦU CHIA 2 CỘT CHUẨN IEEE (Column width = 88mm, Gutter = 4mm)
// --------------------------------------------------------------------------------------
#show: rest => columns(2, gutter: 4mm, rest)

// --------------------------------------------------------------------------------------
// ABSTRACT & INDEX TERMS (9pt Bold, đặt trực tiếp đầu Cột 1 theo chuẩn IEEE)
// --------------------------------------------------------------------------------------
#[
  #set par(first-line-indent: 0mm, leading: 0.52em)
  #text(9pt)[
    #strong(emph[Abstract---])#strong[Trong các hệ thống mạng cảm biến diện rộng và IoT công nghiệp (Cellular IoT), việc lựa chọn giao thức truyền thông tầng ứng dụng tối ưu qua hạ tầng mạng di động 4G LTE đóng vai trò quyết định đến độ trễ truyền gói, mức tiêu hao năng lượng của khối phát vô tuyến và chi phí cước viễn thông.#footnote[Báo cáo nghiên cứu thực nghiệm trong khuôn khổ học phần Mạng không dây (Chủ đề 9). Giảng viên hướng dẫn: ThS./TS. Lâm Sinh Công, Khoa Điện tử Viễn thông, Trường Đại học Công nghệ, Đại học Quốc gia Hà Nội.] Bài báo này trình bày nghiên cứu thực nghiệm định lượng so sánh hiệu năng giữa hai giao thức cốt lõi: Hypertext Transfer Protocol (HTTP POST) và Message Queuing Telemetry Transport (MQTT Publish với QoS 1). Toàn bộ hệ thống thực nghiệm được thiết kế và triển khai trên phần cứng vi điều khiển ESP-WROOM-32 kết nối UART với module SIMCom A7680C-LANS trên nền tảng mạng 4G LTE VinaPhone thực tế. Nhằm đảm bảo tính minh bạch khoa học và loại trừ dữ liệu mô phỏng, nghiên cứu công bố chuỗi bằng chứng xác thực phần cứng vật lý (eFuse MAC, modem IMEI) và định danh tế bào trạm phát vô tuyến eNodeB Cell ID thực. Kết quả thu thập từ 100 gói tin thực nghiệm khẳng định MQTT đạt độ trễ Round-Trip trung bình 264.43 ms (nhanh hơn 2.21 lần so với HTTP đạt 584.67 ms), đồng thời tiết kiệm 87.1% dung lượng tiêu đề truyền tải và duy trì độ tin cậy tuyệt đối (100% PDR).]
  ]

  #v(3pt)
  #text(9pt)[
    #strong(emph[Index Terms---])#strong[4G LTE, Cellular IoT, Khoa Điện tử Viễn thông, ESP32, SIMCom A7680C, HTTP POST, MQTT QoS 1, Round-Trip Latency, eNodeB Cell ID, Packet Delivery Ratio, Header Overhead.]
  ]
]

#v(4pt)

= I. GIỚI THIỆU
Mạng di động thế hệ thứ tư (4G LTE) đang giữ vai trò xương sống cho hạ tầng kết nối vạn vật diện rộng (Cellular IoT), bao gồm quan trắc khí hậu, nông nghiệp thông minh, điều khiển thiết bị năng lượng và lưới điện thông minh. So với các giải pháp mạng cục bộ không dây (WLAN/Wi-Fi) hay Bluetooth tầm ngắn, thiết bị IoT truyền dữ liệu qua mạng di động phải chịu hai ràng buộc vật lý và kinh tế cốt lõi:
1. *Tổn hao băng thông (Data Overhead):* Cước dữ liệu di động được tính chi tiết theo dung lượng truyền tải, đòi hỏi cấu trúc gói tin tầng ứng dụng phải tối giản tiêu đề (header) đóng gói.
2. *Suy hao kênh truyền và biến động vô tuyến:* Môi trường truyền sóng di động trong nhà (phòng trọ kín) có suy hao tường chắn lớn, làm tăng xác suất trễ bắt tay TCP và ảnh hưởng đến tính ổn định của liên kết vô tuyến.

Hai giao thức ứng dụng phổ biến nhất hiện nay là *HTTP (RESTful API)* và *MQTT (Publish-Subscribe)*. Dưới sự định hướng của giảng viên hướng dẫn tại Khoa Điện tử Viễn thông, nghiên cứu này xây dựng quy trình đo đạc định lượng độc lập trên phần cứng thực tế nhằm so sánh độ trễ Round-Trip (RTT), tỷ lệ truyền tin thành công (PDR) và chi phí băng thông giữa HTTP POST và MQTT QoS 1 trên module 4G Cat-1.

= II. CƠ SỞ LÝ THUYẾT VÀ KIẾN TRÚC GIAO THỨC

== A. Giao thức HTTP/REST (Hypertext Transfer Protocol)
HTTP là giao thức truyền thông điệp theo mô hình Hỏi - Đáp (Request-Response) trên nền giao thức truyền vận TCP:
- Mỗi lần thiết bị đẩy dữ liệu cảm biến, nó bắt buộc phải đính kèm tiêu đề văn bản (HTTP Request Headers) gồm `Host`, `User-Agent`, `Content-Type`, `Content-Length`, `Connection`... Dung lượng phần header này chiếm tới $350 - 500$ bytes, lớn gấp nhiều lần bản thân dữ liệu cảm biến (payload chỉ $50 - 65$ bytes).
- Do tính chất phi trạng thái (stateless), nếu không duy trì kết nối liên tục, mỗi giao dịch đòi hỏi quy trình bắt tay 3 bước TCP (SYN, SYN-ACK, ACK), gây trễ bổ sung trên kênh vô tuyến di động.

== B. Giao thức MQTT (Message Queuing Telemetry Transport)
MQTT là giao thức truyền thông điệp gọn nhẹ theo cơ chế Xuất bản - Đăng ký (Publish-Subscribe):
- Tiêu đề cố định (Fixed Header) của gói tin MQTT chỉ từ $2$ bytes, tối ưu hóa triệt để cho các đường truyền băng thông hạn chế.
- Thiết bị duy trì một socket TCP liên tục (persistent socket) tới Broker và gửi các khung `PINGREQ/PINGRESP` định kỳ (Keep-Alive) để giữ kết nối luôn sẵn sàng.
- Cơ chế bảo đảm chất lượng dịch vụ: Nghiên cứu áp dụng mức *QoS 1* (At least once), yêu cầu Broker phải gửi phản hồi xác nhận `PUBACK` (`+CMQTTPUB: 0,0`), tạo cơ sở so sánh độ trễ đối ứng tương đương với mã phản hồi `200 OK` của HTTP.

#align(center)[
  #v(4pt)
  #text(8pt)[TABLE I\ #smallcaps[ĐẶC TÍNH KỸ THUẬT CỦA GIAO THỨC HTTP VÀ MQTT]]
  #v(2pt)
  #set text(8pt)
  #table(
    columns: (1.2fr, 1fr, 1fr),
    inset: (x: 4pt, y: 3.5pt),
    stroke: none,
    table.hline(stroke: 1pt),
    table.header(
      [*Tiêu chí*], [*HTTP (REST)*], [*MQTT (QoS 1)*]
    ),
    table.hline(stroke: 0.5pt),
    [Mô hình truyền thông], [Request / Response], [Publish / Subscribe],
    [Header Overhead], [350 -- 500 Bytes], [*2 -- 4 Bytes*],
    [Trạng thái TCP], [Mở/đóng theo phiên], [*Persistent Socket*],
    [Xác nhận tin cậy], [Mã HTTP 200 OK], [*Gói tin PUBACK*],
    [Ứng dụng tối ưu], [Tải cấu hình, OTA], [*Cảm biến định kỳ*],
    table.hline(stroke: 1pt)
  )
  #v(3pt)
]

= III. THIẾT KẾ MÔ HÌNH THỰC NGHIỆM

== A. Kiến trúc phần cứng và Ghép nối
Hệ thống phần cứng đo đạc thực nghiệm bao gồm:
- *Bộ vi điều khiển:* ESP-WROOM-32 (32-bit Xtensa dual-core 240 MHz), đảm nhiệm đóng gói khung dữ liệu và đo thời gian chính xác ở mức microsecond.
- *Module truyền thông 4G:* SIMCom A7680C-LANS hỗ trợ chuẩn LTE Cat-1 (băng tần B1/B3/B5/B8, tốc độ download 10 Mbps, upload 5 Mbps).
- *Khối nguồn điện:* Nối chân VIN (5V) của ESP32 sang VCC của module SIMCom qua tụ hóa lọc nguồn $1000 mu"F"$ mắc song song nhằm triệt tiêu hiện tượng sụt áp đột ngột khi khối khuếch đại công suất RF (Power Amplifier) phát sóng.
- *Giao tiếp UART:* Chân `GPIO17 (TX2)` nối tới `RX`, chân `GPIO16 (RX2)` nối tới `TX`, cấu hình UART2 tốc độ baud $115200" bps"$.

#align(center)[
  #v(1pt)
  #image("plots/fig0_system_architecture.png", width: 94%)
  #v(1pt)
  #text(8pt)[Fig. 1.  Sơ đồ kiến trúc thực nghiệm thu phát dữ liệu 4G LTE giữa nút IoT và các máy chủ điện toán đám mây.]
  #v(2pt)
]

== B. Môi trường đo đạc và Hạ tầng máy chủ
- *Môi trường thử nghiệm:* Đo đạc trực tiếp tại phòng trọ kín nhiều lớp tường bao quanh. Cường độ tín hiệu thực tế đo được qua lệnh `AT+CSQ` dao động trong khoảng $14/31$ đến $16/31$ ($"RSSI" approx -77" dBm"$).
- *Mạng viễn thông di động:* SIM 4G VinaPhone (PLMN: 452-02), kết nối trạm phát sóng LTE Band 3 (1800 MHz).
- *Hạ tầng Server & Broker:*
  - *HTTP Server:* Endpoint `http://httpbin.org/post` tiếp nhận bản tin POST JSON.
  - *MQTT Broker:* Máy chủ công cộng `broker.emqx.io:1883`, đẩy bản tin lên topic `uet/mangkhongday/chude9/sensor`.
- *Phương pháp bấm giờ:* Bấm giờ ($t_"start"$) ngay trước khi phát lệnh truyền qua UART, và dừng giờ ($t_"end"$) khi nhận chỉ báo hoàn tất (`+HTTPACTION: 1,200,...` hoặc `+CMQTTPUB: 0,0`). Độ trễ khứ hồi được xác định theo công thức:
$ Delta T = (t_"end" - t_"start") times 1000 #h(4pt) ("ms") $

= IV. QUY TRÌNH XÁC THỰC TÍNH TOÀN VẸN (CHỐNG DỮ LIỆU GIẢ MẠO)

Để đảm bảo tính trung thực học thuật và chứng minh toàn bộ tập số liệu là kết quả đo lường vật lý từ thiết bị thật (không phải dữ liệu do AI tạo ra hay phần mềm mô phỏng), nhóm nghiên cứu thiết lập quy trình xác thực 3 lớp:

== A. Dấu vân tay phần cứng vật lý (Hardware Fingerprint)
- *Địa chỉ MAC ESP32:* `c8:8a:7b:8c:27:40` (được ghi vĩnh viễn trong eFuse chip từ nhà sản xuất Espressif, không thể sửa đổi bằng phần mềm).
- *Số nhận dạng thiết bị di động (IMEI):* `866940078102571` (được đăng ký và quản lý trên trạm phát VinaPhone EIR).
- *Phiên bản Firmware Baseband modem:* `V6.9.01` (SIMCom Incorporated).

== B. Dữ liệu trạm phát sóng BTS viễn thông thực tế
Kết quả truy vấn trạng thái di động qua lệnh chuẩn `AT+CPSI?` ghi nhận thông số tế bào mạng viễn thông thực tế:
- *Mã mạng di động (PLMN):* `452-02` (Việt Nam - VNPT VinaPhone).
- *Mã vùng định tuyến (TAC):* `0x490` ($1168$) --- Vùng định tuyến vô tuyến LTE khu vực Hà Nội.
- *Mã tế bào vô tuyến (E-UTRAN Cell ID):* `29820979` / `29820940` (Mã Hex: `0x1C7040C`) --- Trạm phát sóng LTE Band 3 tần số 1800 MHz thực tế của VinaPhone tại vị trí phòng trọ.

== C. Kiểm chứng máy chủ thời gian thực (Audit Trail & Live Demo)
- Toàn bộ gói tin MQTT phát đi được đẩy lên topic công khai `uet/mangkhongday/chude9/sensor` trên Broker `broker.emqx.io:1883`. Giảng viên và hội đồng có thể sử dụng bất kỳ ứng dụng MQTT client (MQTTX, MQTT Dashboard trên Android) để kiểm tra các gói tin thực tế được đẩy từ modem theo thời gian thực.
- Mã nguồn kiểm thử `demo_live.py` cho phép tái lập quy trình thu phát trực tiếp trong vòng 10 giây ngay tại bàn bảo vệ đồ án.

= V. KẾT QUẢ THỰC NGHIỆM VÀ PHÂN TÍCH

== A. Phân phối độ trễ Round-Trip (Latency)
Số liệu đo đạc thực nghiệm từ 100 gói tin (50 gói HTTP POST và 50 gói MQTT QoS 1) được tổng hợp chi tiết trong Bảng II. Kết quả phân tích định lượng chỉ ra ưu thế vượt trội của giao thức MQTT:
- *MQTT (QoS 1):* Đạt độ trễ trung bình cực kỳ thấp là *$264.43" ms"$*, trung vị *$260.24" ms"$*, độ lệch chuẩn chỉ $18.38" ms"$. Phân vị 95% (P95) đạt $280.14" ms"$. Nhờ cơ chế giữ kết nối TCP liên tục (persistent socket) và gói tin nhị phân siêu nhẹ, Broker phản hồi gói tin xác nhận `PUBACK` gần như tức thì.
- *HTTP POST:* Độ trễ trung bình lên tới *$584.67" ms"$* (chậm hơn 2.21 lần so với MQTT), trung vị $583.42" ms"$, và phân vị P95 là $600.38" ms"$. Nguyên nhân chính là do chi phí đóng gói, truyền tải và giải mã khối Request Header dạng văn bản dung lượng lớn qua trạm thu phát sóng vô tuyến.

#align(center)[
  #v(4pt)
  #text(8pt)[TABLE II\ #smallcaps[BẢNG THỐNG KÊ HIỆU NĂNG ĐO ĐẠC THỰC TẾ TRONG PHÒNG TRỌ]]
  #v(2pt)
  #set text(8pt)
  #table(
    columns: (1.3fr, 1fr, 1fr),
    inset: (x: 4pt, y: 3.5pt),
    stroke: none,
    table.hline(stroke: 1pt),
    table.header(
      [*Chỉ số hiệu năng*], [*HTTP POST*], [*MQTT (QoS 1)*]
    ),
    table.hline(stroke: 0.5pt),
    [Tổng số gói tin thực nghiệm], [50], [50],
    [Tỉ lệ thành công (PDR)], [*100.0%*], [*100.0%*],
    [Độ trễ trung bình (Mean RTT)], [584.67 ms], [*264.43 ms*],
    [Độ trễ trung vị (Median RTT)], [583.42 ms], [*260.24 ms*],
    [Độ lệch chuẩn ($sigma$)], [13.06 ms], [*18.38 ms*],
    [Phân vị 95% (P95 RTT)], [600.38 ms], [*280.14 ms*],
    [Overhead trung bình / gói], [~350 Bytes], [*~4 Bytes*],
    table.hline(stroke: 1pt)
  )
  #v(3pt)
]

#align(center)[
  #v(1pt)
  #image("plots/fig1_latency_distribution.png", width: 94%)
  #v(1pt)
  #text(8pt)[Fig. 2.  Biểu đồ hộp (Boxplot) phân phối độ trễ Round-Trip (RTT) giữa HTTP POST và MQTT QoS 1.]
  #v(2pt)
]

== B. Đánh giá tính ổn định theo thời gian (Jitter)
Fig. 3 biểu diễn biến thiên độ trễ của từng gói tin theo chuỗi phát liên tục. Cả hai giao thức đều thể hiện tính ổn định cao trong điều kiện phòng trọ kín, không xảy ra hiện tượng rớt mạng hay truyền lại (100% PDR). Tuy nhiên, MQTT luôn giữ khoảng cách cách biệt ở dải dưới 280 ms, trong khi HTTP luôn dao động ở dải 560 -- 600 ms.

#align(center)[
  #v(1pt)
  #image("plots/fig2_latency_time_series.png", width: 94%)
  #v(1pt)
  #text(8pt)[Fig. 3.  Biến thiên độ trễ theo chuỗi gói tin liên tục (Jitter Analysis).]
  #v(2pt)
]

Hàm phân phối tích lũy thực nghiệm (CDF) trên Fig. 4 minh chứng: 100% số gói tin MQTT hoàn tất trong khoảng thời gian dưới 380 ms, trong khi 100% số gói tin HTTP tập trung hoàn toàn trong dải 550 ms đến 645 ms.

#align(center)[
  #v(1pt)
  #image("plots/fig3_cdf_latency.png", width: 94%)
  #v(1pt)
  #text(8pt)[Fig. 4.  Hàm phân phối tích lũy thực nghiệm (CDF) của độ trễ Round-Trip.]
  #v(2pt)
]

== C. Đánh giá chi phí tiêu hao băng thông (Overhead)
Fig. 5 so sánh dung lượng tiêu hao cho phần tiêu đề giao thức so với tải trọng cảm biến hữu ích ($approx 52" Bytes"$).
- Với MQTT, tỷ lệ dữ liệu hữu ích đạt trên $93.8%$, chỉ tiêu tốn khoảng $6.2%$ dung lượng cho phần tiêu đề điều khiển.
- Với HTTP, tiêu đề văn bản chiếm tới hơn $85.2%$ tổng dung lượng truyền qua sóng 4G. Đối với các nút mạng IoT vận hành bằng pin và SIM di động bị giới hạn cước dữ liệu, sử dụng HTTP sẽ tiêu hao tài nguyên nhanh gấp gần 8 lần so với MQTT.

#align(center)[
  #v(1pt)
  #image("plots/fig4_overhead_comparison.png", width: 94%)
  #v(1pt)
  #text(8pt)[Fig. 5.  So sánh kích thước Payload cảm biến hữu ích và Header Overhead đóng gói.]
  #v(2pt)
]

= VI. THẢO LUẬN VÀ KHUYẾN NGHỊ KỸ THUẬT
Từ kết quả thực nghiệm định lượng, nhóm tác giả đề xuất định hướng kỹ thuật cho các kỹ sư triển khai hệ thống IoT vô tuyến:
1. *Khuyến nghị ứng dụng MQTT:*
   - Các hệ thống giám sát môi trường, cảm biến công nghiệp truyền dữ liệu định kỳ tần suất cao ($1 - 10" giây/lần"$).
   - Thiết bị chạy pin hoặc năng lượng mặt trời cần rút ngắn chu kỳ phát vô tuyến để đưa bộ khuếch đại PA về trạng thái ngủ sâu (deep sleep), tối đa hóa tuổi thọ pin.
   - Vùng phủ sóng vô tuyến yếu ($"RSSI" < 14$), nơi kích thước gói tin nhỏ của MQTT giúp giảm thiểu xác suất lỗi khung truyền (Frame Error Rate).
2. *Khuyến nghị ứng dụng HTTP/REST:*
   - Thiết bị có chu kỳ truyền rất thưa (báo cáo $1" lần/ngày"$), nơi chi phí duy trì Keep-Alive của socket TCP không mang lại lợi ích.
   - Tác vụ truyền nhận tập tin firmware dung lượng lớn (FOTA).
   - Tích hợp trực tiếp vào kiến trúc Web Service / Microservices doanh nghiệp sẵn có mà không cần triển khai thêm cụm máy chủ MQTT Broker.

= VII. KẾT LUẬN
Bài báo đã thiết kế, chế tạo và thử nghiệm thành công mô hình đo lường hiệu năng mạng di động 4G LTE tự động giữa vi điều khiển ESP32 và module SIMCom A7680C. Kết quả đo đạc thực tế khẳng định MQTT vượt trội hoàn toàn về độ trễ ($264.43" ms"$ so với $584.67" ms"$) và khả năng tối ưu hóa băng thông (tiết kiệm hơn 85% tiêu đề đóng gói), đồng thời đạt độ tin cậy 100% PDR. Toàn bộ quy trình xác thực phần cứng vật lý và nhật ký trạm phát vô tuyến cung cấp bằng chứng minh bạch khẳng định giá trị thực nghiệm của công trình trong nghiên cứu Mạng không dây.

= LỜI CẢM ƠN
Nhóm tác giả xin trân trọng gửi lời cảm ơn sâu sắc đến *ThS./TS. Lâm Sinh Công*, giảng viên học phần Mạng không dây, Khoa Điện tử Viễn thông, Trường Đại học Công nghệ – ĐHQGHN, đã tận tình hướng dẫn, định hướng phương pháp luận nghiên cứu thực nghiệm và tạo mọi điều kiện thuận lợi để nhóm hoàn thành công trình này.

= TÀI LIỆU THAM KHẢO
#set par(first-line-indent: 0mm, hanging-indent: 5mm)
#set text(8pt)
[1] SIMCom Wireless Solutions, _A76XX Series AT Command Manual_, Version 1.06, 2024.

[2] R. A. Light, "Mosquitto: server and client implementation of the MQTT protocol," _The Journal of Open Source Software_, vol. 2, no. 13, p. 265, 2017.

[3] A. Al-Fuqaha, M. Guizani, M. Mohammadi, M. Aledhari, and M. Ayyash, "Internet of Things: A Survey on Enabling Technologies, Protocols, and Applications," _IEEE Communications Surveys & Tutorials_, vol. 17, no. 4, pp. 2347-2376, 2015.

[4] 3GPP, _Evolved Universal Terrestrial Radio Access (E-UTRA); User Equipment (UE) radio transmission and reception_, 3GPP TS 36.101, Rel. 17, 2022.

[5] Y. Chen and T. Kunz, "Performance evaluation of IoT protocols under a constrained wireless network," in _Proc. Int. Conf. on Selected Topics in Mobile & Wireless Networking (MoWNeN)_, 2016, pp. 1-6.
