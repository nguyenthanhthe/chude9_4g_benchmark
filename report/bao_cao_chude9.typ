// ======================================================================================
// BÁO CÁO KHOA HỌC CUỐI KỲ - HỌC PHẦN MẠNG KHÔNG DÂY (2627I_ELT3295_1)
// Định dạng chính thức theo mẫu khóa học (bao-cao-template.pdf) & chuẩn IEEE Conference A4 2 cột
// Chủ đề 9: So sánh truyền dữ liệu 4G bằng HTTP và MQTT
// ======================================================================================

#set document(
  title: "So sánh Thực nghiệm Hiệu năng Truyền Dữ liệu IoT qua Mạng 4G LTE: HTTP/1.1 POST và MQTT QoS 1 tại Ba Địa điểm Đô thị",
  author: ("Nguyễn Thanh Thế", "Phạm Quốc Hưng", "Phùng Khắc Tâm")
)

// Khổ giấy A4 (210x297mm), lề chuẩn IEEE-EIT (Top 19mm, Bottom 20mm, Left/Right 15mm),
// 2 cột cân xứng với khoảng cách cột (gutter) 4.6mm, không đánh số trang theo chuẩn IEEE.
#set page(
  paper: "a4",
  margin: (top: 17.5mm, bottom: 17.5mm, left: 14mm, right: 14mm),
  columns: 2,
  header: none,
  footer: none,
)
#set columns(gutter: 4.4mm)

// Typography chuẩn IEEE: Times New Roman 10pt, căn đều hai bên, khoảng thở rõ ràng
#set text(
  font: "Times New Roman",
  size: 10pt,
  lang: "vi"
)

#set par(
  justify: true,
  leading: 0.355em,
  spacing: 0.315em,
  first-line-indent: 3.5mm
)
#set math.equation(numbering: "(1)")
#show raw: set text(font: "Consolas", size: 8.1pt)
#show table: it => {
  show raw: set text(font: "Consolas", size: 6.6pt)
  it
}

#show heading: set block(sticky: true)

// Section Headings (Level 1): 10pt Small Caps, căn giữa, đánh số La Mã
#show heading.where(level: 1): it => block(width: 100%, above: 7.0pt, below: 3.5pt, sticky: true)[
  #set align(center)
  #set par(first-line-indent: 0mm, justify: false, leading: 0.42em)
  #set text(10pt, weight: "regular")
  #smallcaps(it.body)
]

// Subsection Headings (Level 2): 10pt Italic, căn trái, đánh số chữ cái
#show heading.where(level: 2): it => block(width: 100%, above: 5.5pt, below: 2.8pt, sticky: true)[
  #set align(left)
  #set par(first-line-indent: 0mm, justify: false, leading: 0.42em)
  #set text(10pt, style: "italic", weight: "regular")
  #it.body
]

// Helpers cho Hình 1 cột & 2 cột chuẩn IEEE (8pt)
#let ieee-fig-1col(img_path, width: 100%, caption) = {
  block(breakable: false, width: 100%)[
    #v(3pt)
    #align(center)[#image(img_path, width: width)]
    #v(2pt)
    #set par(first-line-indent: 0mm, justify: true, leading: 0.38em)
    #text(8pt)[#caption]
    #v(3.5pt)
  ]
}

#let ieee-fig-2col(img_path, width: 100%, caption) = {
  place(top, scope: "parent", float: true, clearance: 6pt)[
    #block(breakable: false, width: 100%)[
      #align(center)[#image(img_path, width: width)]
      #v(2pt)
      #set par(first-line-indent: 0mm, justify: true, leading: 0.38em)
      #align(center)[#box(width: 97%)[#align(left)[#text(8pt)[#caption]]]]
      #v(1.5pt)
    ]
  ]
}

// --------------------------------------------------------------------------------------
// KHỐI TIÊU ĐỀ VÀ TÁC GIẢ 3 CỘT (Thành viên, MSSV, Tỉ lệ đóng góp theo quy tắc nhân điểm)
// --------------------------------------------------------------------------------------
#place(top, scope: "parent", float: true, clearance: 9pt)[
  #align(center)[
    #set par(first-line-indent: 0mm, justify: false, leading: 0.42em)
    #text(21pt, weight: "regular")[So sánh Thực nghiệm Hiệu năng Truyền Dữ liệu IoT qua Mạng 4G LTE: HTTP/1.1 POST và MQTT QoS 1 tại Ba Địa điểm Đô thị#super[\*]]
    #v(7pt)
    #grid(
      columns: (1fr, 1fr, 1fr),
      column-gutter: 8pt,
      [
        #set par(first-line-indent: 0mm, justify: false, leading: 0.36em)
        #text(10.5pt)[Nguyễn Thanh Thế]\
        #text(8.8pt, style: "italic")[MSSV: 24022911 — Đóng góp: 100%]\
        #text(8.8pt, style: "italic")[Khoa Điện tử – Viễn thông]\
        #text(8.8pt, style: "italic")[Trường ĐH Công nghệ, ĐHQGHN]\
        #text(8.5pt)[24022911\@vnu.edu.vn]
      ],
      [
        #set par(first-line-indent: 0mm, justify: false, leading: 0.36em)
        #text(10.5pt)[Phạm Quốc Hưng]\
        #text(8.8pt, style: "italic")[MSSV: 24022877 — Đóng góp: 100%]\
        #text(8.8pt, style: "italic")[Khoa Điện tử – Viễn thông]\
        #text(8.8pt, style: "italic")[Trường ĐH Công nghệ, ĐHQGHN]\
        #text(8.5pt)[24022877\@vnu.edu.vn]
      ],
      [
        #set par(first-line-indent: 0mm, justify: false, leading: 0.36em)
        #text(10.5pt)[Phùng Khắc Tâm]\
        #text(8.8pt, style: "italic")[MSSV: 23020871 — Đóng góp: 100%]\
        #text(8.8pt, style: "italic")[Khoa Điện tử – Viễn thông]\
        #text(8.8pt, style: "italic")[Trường ĐH Công nghệ, ĐHQGHN]\
        #text(8.5pt)[23020871\@vnu.edu.vn]
      ]
    )
  ]
]

#place(bottom, float: true, clearance: 5pt)[
  #line(length: 36%, stroke: 0.5pt + black)
  #v(1.5pt)
  #set par(first-line-indent: 0mm, justify: true, leading: 0.34em)
  #text(7.5pt)[#super[\*]Báo cáo cuối kỳ học phần Mạng không dây (`2627I_ELT3295_1`) – Chủ đề 9. Giảng viên hướng dẫn: PGS.TS. Lâm Sinh Công, Khoa Điện tử – Viễn thông, Trường Đại học Công nghệ, ĐHQGHN.]
]

// --------------------------------------------------------------------------------------
// TÓM TẮT (100 – 200 từ theo đúng mẫu nộp bài) & TỪ KHÓA
// --------------------------------------------------------------------------------------
#[
  #set par(first-line-indent: 0mm, leading: 0.40em)
  #set text(9pt)
  #strong(emph[Tóm tắt—])#strong[Báo cáo so sánh thực nghiệm HTTP/1.1 POST và MQTT v3.1.1 QoS 1 khi truyền bản tin cảm biến nhỏ (\~62 B) qua mạng 4G LTE VinaPhone. Hệ đo gồm ESP-WROOM-32 và modem LTE Cat-1 SIMCom A7680C-LANS, gửi tuần tự 1,000 gói mỗi giao thức tới `httpbin.org` và `broker.emqx.io` tại ba địa điểm ở Hà Nội (Tòa nhà E3, Circle K, Phòng trọ), tổng cộng 6,000 gói. Cả hai đạt 100.0% PDR (HTTP thử lại 1 lần; MQTT 0 lần). Trong cấu hình đo này, MQTT đạt RTT trung bình 278.49 ms (trung vị 274.53 ms) so với 616.61 ms (597.42 ms) của HTTP (Cliff's $delta = 1.00$, hai phân bố tách biệt hoàn toàn), Jitter liên tiếp 17.90 ms so với 44.04 ms, Goodput giao thức 1.78 so với 0.80 kbps (phiên thực 1.12 so với 0.60 kbps) và giảm \~75.3% byte tầng ứng dụng theo ước tính lý thuyết. Nội trạm, tương quan Spearman giữa CSQ và RTT MQTT không đáng kể ($abs(rho) <= 0.072$, $p > 0.47$). Báo cáo phân tích nguyên nhân LTE/TCP, độ nhạy warm-up và gợi ý chọn giao thức IoT.]
  #v(3.5pt)
  #strong(emph[Từ khóa—])#strong[4G LTE, Cellular IoT, ESP32, SIMCom A7680C, HTTP POST, MQTT QoS 1, RTT, Jitter, Goodput, PDR.]
]

// ======================================================================================
= I. GIỚI THIỆU
// ======================================================================================

Mạng di động thế hệ thứ tư (4G LTE) đang trở thành hạ tầng truyền dẫn chủ lực cho các hệ thống Internet vạn vật diện rộng (Cellular IoT) tại Việt Nam sau lộ trình dừng công nghệ 2G và 3G. Các ứng dụng như quan trắc môi trường, giám sát lưới điện và nông nghiệp thông minh đều có chung đặc trưng lưu lượng: nhiều nút cảm biến gửi bản tin kích thước nhỏ, đều đặn và cần tới đích đầy đủ [1].

Khác với mạng cục bộ không dây (Wi-Fi) hay mạng diện rộng công suất thấp không cấp phép (LPWAN), nút cảm biến IoT chạy trên mạng 4G LTE chịu đồng thời ba ràng buộc vận hành:
1. _Chi phí mào đầu đóng gói (Framing Overhead):_ Cước dữ liệu di động tính theo dung lượng truyền nhận, do đó tiêu đề giao thức lớn làm giảm tỷ suất dữ liệu hữu ích và tăng chi phí vận hành [1], [2].
2. _Thời gian tích cực của khối phát sóng RF:_ Trên các nút dùng pin, thời gian chờ phản hồi kéo dài buộc modem LTE duy trì trạng thái kết nối RRC tiêu thụ dòng cao lâu hơn trước khi chuyển về chế độ tiết kiệm năng lượng [3], [4].
3. _Biến động kênh vô tuyến và tải trạm gốc (eNodeB):_ Kênh 4G LTE đô thị chịu suy hao xuyên tường trong môi trường không tầm nhìn thẳng (NLOS) [5] lẫn trễ hàng đợi khi nhiều thuê bao chia sẻ tài nguyên vô tuyến tại các khu vực đông người.

Trên thực tế triển khai, hai giao thức tầng ứng dụng phổ biến nhất trên nền TCP là HTTP/1.1 (mô hình Request–Response) [2] và MQTT v3.1.1 (mô hình Publish–Subscribe ở mức QoS 1) [6], [7], bên cạnh các lựa chọn hướng UDP như CoAP [8] hoặc thế hệ mới HTTP/2 [9].

== A. Nghiên cứu Liên quan và Khoảng trống Thực nghiệm

Nhiều công trình đã đánh giá giao thức tầng ứng dụng IoT nhưng tập trung vào các bối cảnh khác nhau (Bảng I). Chen và Kunz [10] so sánh MQTT, CoAP và HTTP trong môi trường giả lập mạng suy hao nhưng không chạy trên modem vô tuyến thương mại. Ferrari và cộng sự [11] đo trễ truyền tin công nghiệp trên hạ tầng mạng băng rộng và kết nối cố định. Gần đây hơn, Sørensen và cộng sự [3] cùng Law và cộng sự [4] thực nghiệm mô hình hóa tuổi thọ pin và tiêu thụ năng lượng cho NB-IoT/LTE-M, còn Alkhafajee và cộng sự [12] phân tích chi phí độ trễ và băng thông khi bổ sung lớp bảo mật TLS cho MQTT. Tuy nhiên, số liệu đo kiểm thực địa trên modem LTE Cat-1 phổ thông (điều khiển qua tập lệnh AT tích hợp) trong mạng di động thương mại tại Việt Nam — kèm phân tích phân bố đuôi trễ, tương quan nội trạm theo CSQ và độ nhạy quá độ đầu phiên — vẫn còn hạn chế.

#block(breakable: false)[
  #align(center)[
    #v(4pt)
    #set par(first-line-indent: 0mm, justify: false, leading: 0.36em)
    #text(8pt)[BẢNG I]\
    #text(8pt)[#smallcaps[Định Vị Báo Cáo So Với Các Nghiên Cứu Liên Quan]]
    #v(2.5pt)
    #set text(7.0pt)
    #table(
      columns: (0.82fr, 0.90fr, 0.88fr, 1.15fr),
      align: (col, row) => if row == 0 { center + horizon } else { left + horizon },
      inset: (x: 2.3pt, y: 2.0pt),
      stroke: none,
      table.hline(stroke: 1.0pt + black),
      table.header(
        [*Công trình*], [*Môi trường / Mạng*], [*Giao thức*], [*Trọng tâm & Khác biệt*]
      ),
      table.hline(stroke: 0.5pt + black),
      [Chen [10] (2016)], [Giả lập suy hao], [HTTP, MQTT, CoAP], [Mất gói giả lập; không dùng phần cứng LTE.],
      [Ferrari [11] (2018)], [IIoT / Băng rộng], [MQTT, HTTP], [Đánh giá trễ đám mây công nghiệp.],
      [Alkhafajee [12] (2021)], [Mạng cục bộ / IoT], [MQTT + TLS], [Định lượng chi phí mã hóa TLS trên MQTT.],
      [Sørensen [3], Law [4] (2022–23)], [NB-IoT & LTE-M thương mại], [UDP / TCP di động], [Tập trung mô hình dòng điện & tuổi thọ pin.],
      [*Báo cáo này*], [*4G LTE Cat-1 thương mại (3 trạm)*], [*HTTP/1.1 POST vs MQTT QoS 1*], [*6,000 gói thực địa (AT modem); CDF đuôi, Jitter $J$, độ nhạy warm-up & CSQ nội trạm.*],
      table.hline(stroke: 1.0pt + black)
    )
    #v(4.5pt)
  ]
]

== B. Đóng góp Chính và Bố cục Báo cáo

Báo cáo đo trực tiếp HTTP/1.1 POST và MQTT QoS 1 trên nút phần cứng gồm ESP-WROOM-32 và modem SIMCom A7680C-LANS [13] chạy mạng 4G LTE VinaPhone, với ba đóng góp:
- Thiết kế hệ đo kiểm đồng bộ phần cứng – phần mềm tách trễ UART khỏi RTT, ghi nhận định danh trạm gốc (Cell ID), chỉ số CSQ và số lần thử lại (`retry_count`).
- Thu thập 6,000 gói thực địa (1,000 gói/giao thức/điểm) tại ba môi trường đô thị ở Hà Nội: Tòa nhà E3, cửa hàng Circle K và phòng trọ khu dân cư.
- Đánh giá định lượng bốn nhóm chỉ số (RTT, độ phân tán $sigma$ & Jitter liên tiếp $J$, Goodput chuẩn tỷ số tổng & theo phiên, PDR), thực hiện kiểm định phi tham số, phân tích độ nhạy warm-up/retry và chứng minh Nghịch lý Simpson nội trạm qua tương quan Spearman trên mẫu đọc CSQ trực tiếp.

Phần còn lại của báo cáo được tổ chức như sau: Mục II trình bày mô hình hệ thống, kiến trúc giao thức, lưu đồ đo và phạm vi so sánh; Mục III phân tích kết quả thực nghiệm, kiểm định thống kê và cơ chế mạng 4G LTE; Mục IV tổng kết, nêu hạn chế và hướng phát triển.

// ======================================================================================
= II. MÔ HÌNH HỆ THỐNG
// ======================================================================================

#ieee-fig-2col("../plots/fig0_system_architecture.svg", width: 85%)[
  *Hình 1.* Sơ đồ khối kiến trúc hệ thống đo kiểm thực nghiệm 4G LTE giữa nút cảm biến ESP32 + SIMCom A7680C và hai máy chủ công cộng HTTP/MQTT qua mạng VinaPhone (định danh MAC và IMEI được che bớt vì lý do bảo mật thiết bị).
]

== A. Kiến trúc Phần cứng, Luồng Dữ liệu và Phạm vi So sánh

Hệ thống đo kiểm được thiết kế theo mô hình đầu cuối – đám mây (End-to-Cloud) qua mạng viễn thông công cộng như trên Hình 1, gồm ba khối chính:
1. _Nút cảm biến IoT:_ Vi điều khiển ESP-WROOM-32 (USB-C) làm cầu nối UART trong suốt (115,200 bps qua UART2, GPIO16/GPIO17), còn chương trình Python trên máy tính tạo bản tin JSON, phát tập lệnh AT và ghi dấu thời gian phản hồi từ modem SIMCom A7680C-LANS kèm anten LTE [13]. Mạch hàn cố định trên bo đục lỗ, lắp tụ hóa 1,000 µF trên đường nguồn 5V–GND để chống sụt áp khi modem phát sóng RF (Hình 3(a)).
2. _Mạng truy nhập 4G LTE:_ Modem A7680C-LANS (LTE Cat-1, tốc độ tối đa lý thuyết 10 Mbps đường xuống và 5 Mbps đường lên) dùng SIM VinaPhone (PLMN `452-02`, APN `m3-world`). Lệnh `AT+NETOPEN` mở phiên dữ liệu qua mạng lõi EPC (MME báo hiệu; S-GW và P-GW chuyển tiếp gói), cấp địa chỉ IPv4 nội mạng đi ra Internet qua CGNAT [13].
3. _Hai máy chủ công cộng:_ Tại mỗi địa điểm, luồng HTTP POST gửi tới `httpbin.org` (cổng 80, chờ mã `200 OK`) trước, ngay sau đó luồng MQTT QoS 1 gửi tới `broker.emqx.io` (cổng 1883, topic `uet/mangkhongday/chude9/sensor`, chờ gói `PUBACK`) [6], [14].

Thông số phần cứng được đọc trực tiếp qua cổng nối tiếp: ESP32 có địa chỉ MAC eFuse `c8:8a:7b:xx:xx:40`, modem có IMEI `86694007810****` (che bớt các chữ số định danh vì lý do bảo mật thiết bị; bản đầy đủ lưu trong hồ sơ kiểm chứng phần cứng khi bảo vệ), firmware baseband `V6.9.01`; lệnh `AT+CPSI?` đầu mỗi phiên ghi nhận mạng LTE `452-02`, TAC `0x490` và ba định danh trạm gốc (`29288501`, `28675340`, `29820940`).

_Giới hạn phạm vi so sánh:_ Phép đo tồn tại ba yếu tố đan xen cần nêu rõ từ đầu. Thứ nhất, hai luồng đi tới hai máy chủ công cộng độc lập, khác nhau cả về định tuyến Internet lẫn kích thước phản hồi (`httpbin.org` trả lại toàn bộ thân JSON và tiêu đề yêu cầu, còn `broker.emqx.io` chỉ trả gói `PUBACK` 4 B), và nhóm chưa đo ping/TCP handshake cơ sở tới từng máy chủ; do đó RTT phản ánh độ trễ đầu cuối của hai cấu hình kết nối thực tế thay vì tách riêng chi phí giao thức. Thứ hai, tại mỗi điểm HTTP luôn đo trước MQTT ngay sau `AT+NETOPEN` và ba địa điểm đo ở ba khung giờ khác nhau, làm yếu tố vị trí, tải theo giờ và quá độ đầu phiên đan xen nhau. Thứ ba, vòng lặp quét cổng nối tiếp mỗi 10 ms tạo sai số lượng tử tối đa 10 ms trên từng mẫu RTT. Thứ tư, kịch bản phát liên tiếp (nghỉ 0.05 s) ở chế độ bản rõ (không TLS) giữ modem thường trực ở trạng thái RRC_CONNECTED, nên chưa phản ánh chi phí mã hóa hay chuyển trạng thái RRC_IDLE/PSM của nút phát thưa dùng pin. Toàn bộ tệp CSV 6,000 gói cùng mã nguồn đo kiểm được lưu kèm hồ sơ đồ án để phục vụ kiểm chứng.

== B. Kiến trúc Giao thức HTTP/1.1 và MQTT v3.1.1

Cả hai giao thức cùng chạy trên TCP/IP qua cùng kết nối dữ liệu LTE, khác biệt ở tầng ứng dụng và cách quản lý phiên TCP (Bảng II):
- _HTTP/1.1 POST [2]:_ Hoạt động theo cơ chế Hỏi – Đáp với tiêu đề văn bản ASCII (`POST /post HTTP/1.1`, `Host`, `User-Agent`, `Content-Type`, `Content-Length`). Với bản tin cảm biến \~62 B, tổng header yêu cầu và phản hồi ước tính khoảng \~350 B (chưa tính thân phản hồi JSON mà `httpbin.org` gửi trả). Chuẩn HTTP/1.1 (RFC 9112 [2]) hỗ trợ tái sử dụng kết nối (`Connection: keep-alive`), nhưng khi điều khiển qua lệnh `AT+HTTPACTION=1` trên modem, hành vi giữ hay đóng TCP sau mỗi giao dịch phụ thuộc vào cài đặt firmware modem và máy chủ.
- _MQTT v3.1.1 QoS 1 [6], [7]:_ Dùng tiêu đề nhị phân trên một kết nối TCP duy nhất giữ suốt phiên (`AT+CMQTTCONNECT`, Keep-Alive 60 s nhằm duy trì ánh xạ cổng qua CGNAT). Khung `PUBLISH` QoS 1 chỉ có 4 B header điều khiển (2 B Fixed Header + 2 B Packet Identifier); tính đủ tên topic (2 B độ dài + 30 B tên) và gói `PUBACK` 4 B, tổng phần điều khiển là 40 B.

#block(breakable: false)[
  #align(center)[
    #v(4pt)
    #set par(first-line-indent: 0mm, justify: false, leading: 0.36em)
    #text(8pt)[BẢNG II]\
    #text(8pt)[#smallcaps[So Sánh Đặc Tính Kỹ Thuật Giữa HTTP/1.1 Và MQTT v3.1.1]]
    #v(2.5pt)
    #set text(7.2pt)
    #table(
      columns: (1.05fr, 1.05fr, 1.15fr),
      align: (col, row) => if row == 0 { center + horizon } else if col == 0 { left + horizon } else { center + horizon },
      inset: (x: 2.5pt, y: 2.0pt),
      stroke: none,
      table.hline(stroke: 1.0pt + black),
      table.header(
        [*Tiêu chí kỹ thuật*], [*HTTP/1.1 (POST)*], [*MQTT v3.1.1 (QoS 1)*]
      ),
      table.hline(stroke: 0.5pt + black),
      [Mô hình giao tiếp], [Request / Response], [Publish / Subscribe],
      [Kiến trúc truyền tin], [Client – Web Server], [Client – Broker – Client],
      [Kết nối TCP], [Theo giao dịch#super[\*]], [*Giữ suốt phiên*],
      [Mào đầu điều khiển], [\~350 B (ước tính, ASCII)], [*4 B* (40 B gồm Topic + ACK)],
      [Xác nhận tin cậy], [Mã `HTTP 200 OK`], [*Gói `PUBACK` nhị phân*],
      [Lệnh AT gửi tin], [`AT+HTTPACTION=1`], [`AT+CMQTTPUB=0,1,60`],
      table.hline(stroke: 1.0pt + black)
    )
    #v(2pt)
    #align(left)[#text(7.0pt)[#super[\*]Chuẩn HTTP/1.1 hỗ trợ keep-alive [2], nhưng hành vi giữ hay đóng TCP qua `AT+HTTPACTION=1` phụ thuộc firmware modem và máy chủ; nhóm chưa bắt gói kiểm chứng.]]
    #v(4pt)
  ]
]

== C. Lưu đồ Thuật toán Đo kiểm và Định nghĩa Chỉ số Đánh giá

Kịch bản đo đồng nhất cho hai giao thức như trên Hình 2. Sau khi mở mạng (`AT+NETOPEN`), đọc Cell ID (`AT+CPSI?`) và khởi tạo phiên, chương trình lặp `seq` từ 1 đến 1,000 và đọc `AT+CSQ` mỗi 10 gói (`seq mod 10 = 1`). Payload được nạp sẵn vào bộ đệm modem trước khi ghi mốc $t_"send"$ bằng `time.perf_counter()` (dùng `AT+HTTPDATA` cho HTTP; `AT+CMQTTTOPIC` và `AT+CMQTTPAYLOAD` cho MQTT) để tách thời gian truyền UART khỏi RTT.

Ngay sau $t_"send"$, chương trình phát lệnh gửi và quét cổng nối tiếp mỗi 10 ms chờ bản tin kết quả không đồng bộ (URC: `+HTTPACTION: 1,200,...` hoặc `+CMQTTPUB: 0,0`) để ghi $t_"recv"$. Thời gian chờ tối đa đặt là 10 s cho HTTP và 8 s cho MQTT nhằm dự phòng biên độ rộng hơn cho giao dịch HTTP (có thể kèm thiết lập phiên và phản hồi dài hơn); mức bất đối xứng này không ảnh hưởng tới MQTT vì gói MQTT chậm nhất chỉ đạt 478.26 ms. Khi quá hạn chờ, chương trình khôi phục ngăn giao thức và thử lại tối đa 1 lần (`attempt < 2`). Do $t_"send"$ được ghi lại ở mỗi lần thử, RTT ghi nhận của gói phải gửi lại chỉ phản ánh lần thử cuối. Giữa hai gói liên tiếp có khoảng nghỉ 0.05 s.

#ieee-fig-1col("../plots/fig_flowchart_benchmark.svg", width: 82%)[
  *Hình 2.* Lưu đồ thuật toán đo kiểm thời gian gửi – nhận xác nhận (ACK), cập nhật chỉ số CSQ mỗi 10 gói và xử lý thử lại (Retry) trên ESP32 – SIMCom A7680C.
]

Từ nhật ký CSV (với $N = N_"success"$ gói thành công, $t_"send",i$ và $t_"recv",i$ tính bằng s, độ dài payload $L_"payload",i$ tính bằng byte), nhóm tính bảy đại lượng chuẩn hóa sau:
1) _Độ trễ khứ hồi (RTT)_ từ lúc phát lệnh gửi đến khi nhận URC xác nhận [11]:
$ "RTT"_i = (t_"recv",i - t_"send",i) times 1000 quad "(ms)", $
2) _Tỷ lệ phân phát gói thành công (PDR)_ trên tổng số gói phát $N_"total"$:
$ "PDR" = (N_"success" / N_"total") times 100%, $
3) _Độ phân tán độ trễ tổng thể_ (độ lệch chuẩn mẫu $sigma$ quanh trung bình $overline("RTT")$, phản ánh toàn bộ độ trải rộng phiên gồm cả chuyển cụm và đỉnh trễ):
$ sigma = sqrt(1 / (N - 1) sum_(i=1)^N ("RTT"_i - overline("RTT"))^2), $
4) _Jitter liên tiếp_ ($J$, đo biến động độ trễ giữa hai gói kế tiếp trong cùng phiên đo, tách biệt rõ với $sigma$):
$ J = 1 / (N - 1) sum_(i=2)^N abs("RTT"_i - "RTT"_(i-1)), $
5) _Goodput giao thức chuẩn (tỷ số tổng)_ trên tổng thời gian giao dịch (tránh sai lệch nâng lên do bất đẳng thức Jensen của trung bình $1/"RTT"_i$ theo từng gói):
$ "Goodput"_"proto" = (sum_(i=1)^N L_"payload",i times 8) / (sum_(i=1)^N "RTT"_i) quad "(kbps)", $
6) _Goodput theo đồng hồ phiên thực tế_ $T_"session"$ (s, bao gồm cả thời gian nạp lệnh AT, đọc CSQ và khoảng nghỉ 0.05 s):
$ "Goodput"_"session" = (sum_(i=1)^N L_"payload",i times 8) / (1000 times T_"session") quad "(kbps)", $
7) _Cường độ tín hiệu thu (RSSI)_ quy đổi từ CSQ theo 3GPP TS 27.007 [15]:
$ "RSSI" = 2 times "CSQ" - 113 quad "(dBm, " 0 <= "CSQ" <= 31")." $

// ======================================================================================
= III. KẾT QUẢ THỰC NGHIỆM VÀ THẢO LUẬN
// ======================================================================================

#ieee-fig-2col("../plots/fig_testbed_evidence.png", width: 90%)[
  *Hình 3.* Minh chứng triển khai thực tế: (a) Mạch hàn perfboard ghép nối ESP-WROOM-32 (USB-C), SIMCom A7680C-LANS (anten LTE) và tụ lọc nguồn 1,000 µF qua UART2; (b) Lệnh AT kiểm chứng thiết bị (IMEI đã che 4 chữ số cuối) và các bản ghi CSV gốc trích từ 3 phiên đo hiện trường (định dạng lại từ nhật ký terminal để đảm bảo độ sắc nét khi in hai cột A4).
]

== A. Thông số Thực nghiệm và Căn cứ Lựa chọn

Bộ dữ liệu gồm 6,000 gói hợp lệ (1,000 HTTP POST + 1,000 MQTT QoS 1 mỗi điểm) thu thập ngày 01/11/2026 (16:32–18:56) tại ba địa điểm ở Hà Nội thuộc ba trạm gốc eNodeB khác nhau:
- _Tòa nhà E3 (ĐH Công nghệ, ĐHQGHN):_ 16:32–16:54, Cell ID `29288501`, CSQ 20–27 (TB cả hai luồng 23.25; riêng HTTP 23.87, MQTT 22.64; $"RSSI" approx -66.5$ dBm), khu vực giảng đường đông người dùng.
- _Cửa hàng Circle K (ngoài mặt đường):_ 17:25–17:46, Cell ID `28675340`, CSQ 30–31 (TB 30.93; $"RSSI" approx -51.1$ dBm), tín hiệu mạnh.
- _Phòng trọ khu dân cư (trong nhà):_ 18:35–18:56, Cell ID `29820940`, CSQ 13–21 (TB 16.66; $"RSSI" approx -79.7$ dBm), môi trường NLOS nhiều tường bê tông.

Tại Circle K, $"CSQ" = 31$ là mức trần thang đo (tương ứng $"RSSI" >= -51$ dBm) nên không phân giải được tín hiệu mạnh hơn. Do kịch bản chỉ gọi `AT+CPSI?` một lần đầu phiên để lấy Cell ID và dùng lệnh `AT+CSQ` gọn nhẹ mỗi 10 gói trong vòng lặp, các chỉ số đặc trưng lớp vật lý LTE gồm RSRP, RSRQ, SINR và mã băng tần EARFCN (có trong chuỗi trả về của `AT+CPSI?` [13]) chưa được tách lưu theo từng gói. Bảng III tóm tắt cấu hình đo và căn cứ kỹ thuật.

#block(breakable: false)[
  #align(center)[
    #v(4pt)
    #set par(first-line-indent: 0mm, justify: false, leading: 0.36em)
    #text(8pt)[BẢNG III]\
    #text(8pt)[#smallcaps[Thông Số Cấu Hình Thực Nghiệm Và Căn Cứ Lựa Chọn]]
    #v(2.5pt)
    #set text(7.2pt)
    #table(
      columns: (0.88fr, 0.92fr, 1.38fr),
      align: (col, row) => if row == 0 { center + horizon } else { left + horizon },
      inset: (x: 2.5pt, y: 2.0pt),
      stroke: none,
      table.hline(stroke: 1.0pt + black),
      table.header(
        [*Thông số*], [*Giá trị chọn*], [*Căn cứ lựa chọn kỹ thuật*]
      ),
      table.hline(stroke: 0.5pt + black),
      [Số gói / điểm], [1,000 HTTP + 1,000 MQTT], [Đủ lớn để ước lượng phân vị P95/P99 và ghi nhận đỉnh trễ hiếm.],
      [Payload JSON], [60–63 B (TB 61.89 B)], [Bản tin cảm biến thật (`node_id`, `seq`, `temp`, `hum`, `ts`), nhạy với overhead.],
      [Chu kỳ nghỉ], [0.05 s giữa các gói], [Gửi liên tục tốc độ cao nhưng kịp xả bộ đệm UART/modem.],
      [Tốc độ UART2], [115,200 bps (8N1)], [Tốc độ mặc định ổn định của A7680C, trễ chuỗi AT < 1 ms.],
      [Timeout & Retry], [HTTP: 10 s; MQTT: 8 s; tối đa 2 lần thử (`retry ≤ 1`)], [Phát hiện treo kết nối mà không làm gián đoạn kịch bản đo.],
      [MQTT Keep-Alive], [60 s (`Clean Session = 1`)], [Duy trì ánh xạ cổng TCP qua CGNAT của nhà mạng 4G.],
      table.hline(stroke: 1.0pt + black)
    )
    #v(4.5pt)
  ]
]

== B. Minh chứng Phần cứng và Nhật ký Thực nghiệm

Hình 3 trình bày ảnh mạch hàn thực tế gồm ESP-WROOM-32, SIMCom A7680C-LANS, anten LTE và tụ lọc nguồn 1,000 µF trên bo đục lỗ (Hình 3(a)), kèm trích đoạn lệnh AT kiểm chứng thiết bị và các bản ghi CSV gốc đại diện từ ba phiên đo (Hình 3(b), được định dạng lại từ nhật ký terminal thực tế để đảm bảo độ sắc nét khi in hai cột A4). Lệnh `AT+NETOPEN` trả mã `+NETOPEN: 0` với địa chỉ IPv4 nội mạng sau CGNAT, đồng thời nhật ký CSV ghi nhận rõ gói bình thường, đỉnh trễ tại Tòa E3 (`seq = 419`, 4,685.15 ms) và gói thử lại duy nhất tại Phòng trọ (`seq = 56`, `retry_count = 1`).

#place(top, scope: "parent", float: true, clearance: 8pt)[
  #block(breakable: false, width: 100%)[
    #align(center)[
      #set par(first-line-indent: 0mm, justify: false, leading: 0.36em)
      #text(8pt)[BẢNG IV]\
      #text(8pt)[#smallcaps[Tổng Hợp Hiệu Năng 6,000 Gói Tin Thực Nghiệm Qua 3 Môi Trường Đô Thị (Đầy Đủ Phân Vị, Jitter Liên Tiếp Và Goodput)]]
      #v(2.5pt)
      #set text(7.0pt)
      #table(
        columns: (1.42fr, 0.56fr, 0.58fr, 0.58fr, 0.58fr, 0.62fr, 0.56fr, 0.52fr, 0.42fr, 0.42fr, 0.56fr, 0.56fr, 0.58fr),
        align: (col, row) => if row == 0 { center + horizon } else if col == 0 { left + horizon } else if col == 1 { center + horizon } else { right + horizon },
        inset: (x: 2.0pt, y: 1.9pt),
        stroke: none,
        table.hline(stroke: 1.0pt + black),
        table.header(
          [*Địa điểm (Cell ID)*], [*Giao thức*], [*Mean (ms)*], [*Med (ms)*], [*P95 (ms)*], [*P99 (ms)*], [*$sigma$ (ms)*], [*$J$ (ms)*], [*$>1$ s*], [*Retry*], [*PDR*], [*GP#sub[proto] (kbps)*], [*GP#sub[phiên] (kbps)*]
        ),
        table.hline(stroke: 0.5pt + black),
        [Tòa nhà E3\ (`29288501`)], [HTTP\ *MQTT*], [626.81\ *294.76*], [605.84\ *285.40*], [674.06\ *324.76*], [791.29\ *353.10*], [208.41\ *21.55*], [54.85\ *20.32*], [4\ *0*], [0\ *0*], [100.0%\ *100.0%*], [0.79\ *1.68*], [0.60\ *1.08*],
        table.hline(stroke: 0.35pt + luma(195)),
        [Circle K\ (`28675340`)], [HTTP\ *MQTT*], [597.56\ *295.69*], [595.34\ *305.69*], [653.52\ *324.24*], [699.62\ *332.59*], [31.37\ *25.77*], [29.98\ *24.31*], [0\ *0*], [0\ *0*], [100.0%\ *100.0%*], [0.83\ *1.67*], [0.62\ *1.07*],
        table.hline(stroke: 0.35pt + luma(195)),
        [Phòng trọ\ (`29820940`)], [HTTP\ *MQTT*], [625.46\ *245.04*], [592.48\ *241.26*], [873.80\ *260.63*], [1,252.92\ *271.59*], [227.73\ *9.58*], [47.29\ *9.07*], [29\ *0*], [1\ *0*], [100.0%\ *100.0%*], [0.79\ *2.02*], [0.59\ *1.21*],
        table.hline(stroke: 0.35pt + luma(195)),
        [Phòng trọ (`seq > 100`)#super[\*]], [HTTP\ *MQTT*], [592.77\ *245.05*], [587.87\ *241.24*], [625.26\ *260.64*], [676.33\ *271.61*], [96.25\ *9.79*], [25.26\ *9.20*], [1\ *0*], [0\ *0*], [100.0%\ *100.0%*], [0.84\ *2.02*], [—\ —],
        table.hline(stroke: 0.6pt + black),
        [*Toàn cục*\ *(6,000 gói)*], [*HTTP*\ *MQTT*], [*616.61*\ *278.49*], [*597.42*\ *274.53*], [*669.21*\ *323.66*], [*1,032.30*\ *335.17*], [*179.59*\ *31.09*], [*44.04*\ *17.90*], [*33*\ *0*], [*1*\ *0*], [*100.0%*\ *100.0%*], [*0.80*\ *1.78*], [*0.60*\ *1.12*],
        table.hline(stroke: 1.0pt + black)
      )
      #v(1.5pt)
      #align(left)[#text(6.9pt)[#super[\*]Phân tích độ nhạy loại bỏ 100 gói khởi động đầu phiên (`seq = 1–100`) tại Phòng trọ để tách tác động quá độ sau `AT+NETOPEN`. `GP_proto` tính theo công thức (5) (tỷ số tổng, không lệch Jensen); `GP_phiên` tính theo đồng hồ phiên thực tế $T_"session"$ ở công thức (6) (tổng thời lượng 3 phiên: 2,467 s HTTP vs 1,331 s MQTT).]]
    ]
  ]
]

#ieee-fig-2col("../plots/fig_v2_cdf_bimodal.svg", width: 91%)[
  *Hình 4.* Phân phối độ trễ khứ hồi RTT của 6,000 gói thực địa: (a) Hàm phân bố tích lũy ECDF theo trục logarit cho cả 3 địa điểm, hiển thị trọn vẹn khoảng trống tách biệt 478–530 ms (Cliff's $delta = 1.00$) và đuôi nặng của HTTP tới 5,933 ms; (b) Biểu đồ mật độ độ phân giải 2 ms của MQTT làm rõ hai cụm lệch \~40 ms tại E3/Circle K và bước lượng tử 10 ms tại Phòng trọ.
]

== C. Phân bố Độ trễ, Jitter, Kiểm định Thống kê và Độ nhạy Warm-up / Retry

Kết quả tổng hợp của 6,000 gói được trình bày trong Bảng IV và minh họa trên Hình 4 và Hình 5. Ba nhận xét định lượng chính được rút ra:

1. _Mức trễ nền và kiểm định phi tham số:_ Trên toàn cục, MQTT QoS 1 đạt RTT trung bình *278.49 ms* (trung vị *274.53 ms*, IQR 62.02 ms), thấp hơn *2.21 lần* theo trung bình và *2.18 lần* theo trung vị so với HTTP POST đạt *616.61 ms* (trung vị *597.42 ms*, IQR 30.99 ms). Đường ECDF trục logarit trên Hình 4(a) tách biệt tuyệt đối: toàn bộ 3,000 gói MQTT nằm trong khoảng 227.90–478.26 ms (P95 = 323.66 ms, P99 = 335.17 ms), tức gói MQTT chậm nhất vẫn nhanh hơn gói HTTP nhanh nhất (530.29 ms; P95 = 669.21 ms, P99 = 1,032.30 ms). Kiểm định Mann–Whitney $U$ hai phía ($U = 9.0 times 10^6$, $p < 10^(-300)$) và Bootstrap 5,000 lần (chênh lệch trung vị *322.89 ms*, KTC 95% *[318.80, 325.09] ms*; tỷ lệ *2.18× [2.15, 2.19]*) đều chỉ ra khác biệt rất rõ rệt; dù trị số $p$ và độ rộng KTC mang tính lạc quan do gói gửi cách nhau 0.05 s có tự tương quan chuỗi, kích thước hiệu ứng phi tham số Cliff's $delta = 1.000$ (0/3,000 gói chồng lấn trên cả 3 trạm) vẫn bất biến với cấu trúc tương quan. Tỷ lệ vượt quá 2 lần này khó giải thích chỉ bằng chênh lệch vài trăm byte header. Nếu firmware modem mở kết nối TCP mới cho từng lệnh `AT+HTTPACTION=1` (thay vì giữ kết nối keep-alive như chuẩn HTTP/1.1 cho phép [2]), mỗi giao dịch HTTP sẽ cần ít nhất hai vòng khứ hồi (bắt tay TCP và hỏi–đáp), khiến RTT xấp xỉ gấp đôi MQTT; phần chênh lệch còn lại có thể bắt nguồn từ tuyến Internet khác nhau và thân JSON phản hồi dài hơn của `httpbin.org`. Do chưa bắt gói và chưa đo ping cơ sở, kết quả phản ánh chênh lệch thực tế giữa cài đặt HTTP qua lệnh AT tới `httpbin.org` và phiên MQTT bền vững tới `broker.emqx.io`.

2. _Jitter liên tiếp $J$, hai cụm MQTT và bằng chứng bước lượng tử 10 ms:_ Độ phân tán tổng thể $sigma$ toàn cục của MQTT là *31.09 ms*, thấp hơn *5.78 lần* so với HTTP (*179.59 ms*), còn Jitter liên tiếp $J$ theo công thức (4) là *17.90 ms* so với *44.04 ms* (thấp hơn *2.46 lần*). Hình 4(b) cho thấy tại E3 và Circle K, RTT MQTT tách thành hai cụm quanh \~275 ms và \~315 ms (chênh \~40 ms). Tại Circle K, 55.1% gói nằm ở cụm cao (`> 295 ms`) còn 44.9% ở cụm thấp, khiến trung vị (305.69 ms) lớn hơn giá trị trung bình (295.69 ms) bị cụm thấp kéo xuống. Khoảng lệch \~40 ms có thể liên quan đến chu kỳ lập lịch hoặc chế độ thu gián đoạn kết nối (C-DRX) của eNodeB [5] tương tác với khoảng nghỉ 50 ms giữa các gói, nhưng cần đo kiểm thêm ở các chu kỳ nghỉ khác (0 ms, 100 ms hoặc ngẫu nhiên) để khẳng định. Riêng tại Phòng trọ, MQTT tập trung thành một cụm hẹp ($sigma = 9.58$ ms, $J = 9.07$ ms) và lộ rõ các đỉnh rời rạc cách nhau \~10 ms trên Hình 4(b): kiểm tra định lượng trên tệp CSV cho thấy *64.0%* sai phân liên tiếp $abs("RTT"_i - "RTT"_(i-1))$ tại Phòng trọ (và *50.1%* trên toàn bộ 3,000 gói MQTT, so với kỳ vọng ngẫu nhiên đều chỉ 30.0%) rơi vào trong $plus.minus 1.5$ ms quanh bội số của 10 ms — chứng minh dấu vết vòng quét UART 10 ms; do bước lượng tử cùng bậc độ lớn với $J = 9.07$ ms và $sigma = 9.58$ ms, biến động mạng thực tế tại Phòng trọ có thể còn nhỏ hơn mức ghi nhận.

3. _Phân tích độ nhạy loại warm-up (`seq > 100`) và tác động gói thử lại (`seq = 56`):_ Hình 5(c) cho thấy 28 trong số 29 gói HTTP vượt 1,000 ms (đỉnh 5,932.60 ms tại `seq = 7`) cùng gói thử lại duy nhất (`seq = 56`, CSQ = 21, `retry_count = 1`) tại Phòng trọ đều dồn vào 67 gói đầu ngay sau `AT+NETOPEN`. Để kiểm chứng liệu thứ tự đo cố định (HTTP trước, MQTT sau) có làm méo kết luận không, dòng bổ sung trong Bảng IV tính lại toàn bộ chỉ số tại Phòng trọ khi loại bỏ 100 gói khởi động đầu tiên (`seq = 101–1,000`): phần đuôi HTTP giảm mạnh — P95 hạ từ 873.80 xuống *625.26 ms*, P99 hạ từ 1,252.92 xuống *676.33 ms*, $sigma$ giảm từ 227.73 xuống *96.25 ms*, $J$ giảm từ 47.29 xuống *25.26 ms* và chỉ còn 1 gói `> 1 s` (3,384.22 ms tại `seq = 386`). Tuy nhiên, trung vị HTTP hầu như không đổi (592.48 xuống *587.87 ms*), vẫn cao hơn *2.44 lần* so với MQTT cùng giai đoạn ổn định (241.24 ms). Mặt khác, về độ nhạy gói thử lại `seq = 56`, RTT ghi nhận 894.50 ms chưa bao gồm 10 s hết giờ ở lần thử đầu; nếu cộng đủ 10 s timeout vào thời gian giao gói đầu cuối, RTT trung bình HTTP tại Phòng trọ tăng thêm đúng 10.00 ms (từ 625.46 lên *635.46 ms*), $sigma$ tăng từ 227.73 lên *396.54 ms*, P99 nhích nhẹ lên 1,253.83 ms, còn trung vị (592.48 ms) không đổi.

#ieee-fig-2col("../plots/fig_v2_timeseries_aligned.svg", width: 89%)[
  *Hình 5.* Diễn biến song hành theo chuỗi gói `seq = 1–1,000` tại 3 địa điểm: hàng trên là độ trễ RTT (cắt tại 1,600 ms, dấu tam giác đỏ chỉ các đỉnh vượt ngưỡng và vùng vàng đánh dấu 100 gói warm-up tại Phòng trọ); hàng dưới là Goodput giao thức chuẩn tỷ số tổng (đường mảnh từng gói, đường đậm trung bình trượt 50 gói).
]

== D. Thông lượng Hữu ích (Goodput) và Ước tính Chi phí Mào đầu

Hàng dưới của Hình 5 biểu diễn Goodput giao thức tính theo công thức (5) (tỷ số tổng bit hữu ích trên tổng RTT trong cửa sổ trượt 50 gói, khắc phục sai lệch nâng lên của trung bình $1/"RTT"_i$):
- Tính theo tổng thời gian giao dịch (`GP_proto` trong Bảng IV), MQTT đạt *1.78 kbps* (cao nhất tại Phòng trọ đạt *2.02 kbps*), gấp *2.23 lần* mức *0.80 kbps* của HTTP (0.79–0.83 kbps). Tính theo đồng hồ phiên thực tế $T_"session"$ ở công thức (6) (gồm nạp UART AT, đọc CSQ và nghỉ 0.05 s), 3,000 gói MQTT hoàn tất trong tổng *1,331 s* (410–461 s/điểm, `GP_phiên` = *1.12 kbps*) so với *2,467 s* của HTTP (799–841 s/điểm, `GP_phiên` = *0.60 kbps*, chênh *1.87×*). Do payload gần như cố định (\~61.89 B $approx$ 495 bit), các chỉ số này phản ánh tốc độ hữu ích của cơ chế dừng-và-chờ (stop-and-wait) ở tầng ứng dụng chứ không phải băng thông trần 5 Mbps của kênh LTE Cat-1.
- Trong giai đoạn khởi động đầu phiên Phòng trọ (`seq = 1–67` trên Hình 5(c)), Goodput trượt 50 gói của HTTP tụt xuống đáy *0.45 kbps* (tại `seq = 55`) do chuỗi 28 gói `> 1 s`, sau đó phục hồi về mức ổn định *0.84 kbps* (`seq > 100`), gần tương đương hai địa điểm còn lại.

_Ước tính lý thuyết chi phí mào đầu tầng ứng dụng:_ Với payload cảm biến trung bình 61.89 B, khung HTTP/1.1 POST ước tính khoảng *411.9 B* (\~350 B header văn bản ASCII, chiếm *85.0%*). Với MQTT QoS 1, header điều khiển cố định + Packet ID là 4 B (6.1% trên 65.9 B); khi tính công bằng cả tên topic `uet/mangkhongday/chude9/sensor` (2 B độ dài + 30 B chuỗi) và gói phản hồi `PUBACK` (4 B), tổng phần điều khiển là 40 B trên tổng khung *101.9 B* (39.3% overhead). Như vậy, cho một giao dịch hoàn chỉnh có xác nhận ở tầng ứng dụng, MQTT giảm ước tính khoảng *75.3%* số byte so với HTTP. Đây là ước tính lý thuyết chưa qua bắt gói Wireshark: trên đường truyền thực tế, `httpbin.org` còn phản hồi lại toàn bộ thân JSON, cả hai giao thức đều cộng thêm 40 B header TCP/IP mỗi đoạn tin, HTTP có thể phát sinh thêm gói bắt tay TCP nếu mở lại kết nối, và nếu bật mã hóa TLS 1.3 [12], [16] thì chi phí bắt tay ban đầu sẽ còn tăng đáng kể.

#ieee-fig-2col("../plots/fig_v2_csq_spearman.svg", width: 89%)[
  *Hình 6.* Phân tán độ trễ RTT theo chỉ số 3GPP CSQ phân nhóm theo từng trạm eNodeB (điểm đậm là 100 mẫu đọc `AT+CSQ` trực tiếp mỗi điểm, dấu thoi là trung vị và khoảng tứ phân vị IQR nội trạm): (a) HTTP POST thể hiện bất ổn phần đuôi ở E3 và Phòng trọ; (b) MQTT QoS 1 minh họa Nghịch lý Simpson khi tương quan Spearman nội trạm gần bằng 0 ($abs(rho) <= 0.072$, $p > 0.47$) nhưng tương quan gộp 300 mẫu lại dương giả tạo ($rho = +0.464$, $p < 10^(-16)$).
]

== E. Hiệu quả Kết nối 4G: Suy hao Vô tuyến Nội trạm vs Tải Trạm (Nghịch lý Simpson)

Đối chiếu phân tán theo CSQ trên Hình 6 làm rõ hai cơ chế đặc trưng của mạng truy nhập vô tuyến 4G LTE:

1. _Cường độ sóng nội trạm vs Tải trạm eNodeB (Nghịch lý Simpson):_ Vì `AT+CSQ` là giá trị nguyên chạm trần tại 31 và chỉ được đọc mỗi 10 gói (`seq mod 10 = 1`), nhóm đánh giá mối liên hệ CSQ–RTT bằng hệ số tương quan hạng phi tham số *Spearman $rho$ trên đúng 100 mẫu đo trực tiếp mỗi địa điểm* (tránh sai lệch nhân bản 10 lần trên chuỗi đã điền lặp). Khi gộp cả 300 mẫu đọc trực tiếp của MQTT (Hình 6(b)), RTT tại Phòng trọ (TB 245.04 ms, CSQ riêng luồng MQTT TB 16.61) thấp hơn \~50 ms so với Circle K (295.69 ms, CSQ riêng luồng MQTT TB 30.88) và Tòa nhà E3 (294.76 ms, CSQ riêng luồng MQTT TB 22.64 — khác nhẹ mức gộp hai giao thức 23.25 ở Mục III-A), tạo tương quan gộp dương giả tạo rất mạnh ($rho = +0.464$, $p = 2.18 times 10^(-17)$; tính trên trung bình từng khối 10 gói đạt $rho = +0.690$). Tuy nhiên, khi tách riêng từng trạm phát, tương quan nội trạm hoàn toàn không có ý nghĩa thống kê: $rho = -0.072$ ($p = 0.476$) ở E3, $rho = +0.058$ ($p = 0.566$) ở Circle K và $rho = +0.021$ ($p = 0.834$) ở Phòng trọ — tất cả đều thỏa $abs(rho) <= 0.072$ và $p > 0.47$. Riêng tại Circle K, CSQ chỉ nhận đúng hai giá trị nguyên 30 và 31 do chạm trần thang đo nên hệ số tương quan tại điểm này có độ phân giải thấp. Về cơ chế vô tuyến, khi tín hiệu còn trên ngưỡng $-87$ dBm ($"CSQ" >= 13$), cơ chế thích nghi điều chế và mã hóa (AMC) của LTE [5] vẫn chuyển trọn bản tin vài trăm byte trong một hai khung truyền nên RTT gần như bất biến theo CSQ; mức chênh \~50 ms giữa các địa điểm nhiều khả năng do tải trạm, định tuyến mạng lõi hoặc khung giờ đo (giờ cao điểm 16:30–17:45 ở E3/Circle K so với 18:50 ở Phòng trọ).

2. _Độ nhạy của HTTP trước điều kiện tại chỗ:_ Tại Circle K (sóng mạnh nhất, $"RSSI" approx -51.1$ dBm), HTTP ổn định với $sigma = 31.37$ ms, $J = 29.98$ ms và 0 gói vượt 1 s. Ở E3 và Phòng trọ, trung vị HTTP vẫn quanh 592–606 ms nhưng phần đuôi kéo dài rõ rệt (4 gói `> 1 s` ở E3; 29 gói `> 1 s` và 1 lần retry ở Phòng trọ, chủ yếu dồn ở giai đoạn khởi động đầu phiên). Do mỗi giao dịch HTTP gồm nhiều đoạn tin hơn và modem phải nhận đủ thân JSON phản hồi trước khi phát URC `+HTTPACTION`, mọi lần truyền lại TCP hoặc chờ lập lịch vô tuyến đều cộng dồn trực tiếp vào RTT.

== F. Đề xuất Lựa chọn Giao thức theo Ứng dụng

Từ kết quả thực nghiệm cùng bối cảnh các nghiên cứu Cellular IoT [3], [4], [8], [9], [12], Bảng V tổng hợp gợi ý chọn giao thức cho các lớp ứng dụng IoT chạy trên mạng 4G LTE Cat-1.

#block(breakable: false)[
  #align(center)[
    #v(4pt)
    #set par(first-line-indent: 0mm, justify: false, leading: 0.36em)
    #text(8pt)[BẢNG V]\
    #text(8pt)[#smallcaps[Gợi Ý Lựa Chọn Giao Thức Cho Hệ Thống IoT 4G LTE Cat-1]]
    #v(2.5pt)
    #set text(7.1pt)
    #table(
      columns: (1.05fr, 0.65fr, 1.55fr),
      align: (col, row) => if row == 0 { center + horizon } else if col == 1 { center + horizon } else { left + horizon },
      inset: (x: 2.3pt, y: 2.0pt),
      stroke: none,
      table.hline(stroke: 1.0pt + black),
      table.header(
        [*Lớp ứng dụng / Ràng buộc*], [*Gợi ý*], [*Căn cứ từ thực nghiệm#super[\*]*]
      ),
      table.hline(stroke: 0.5pt + black),
      [Quan trắc chu kỳ ngắn #box[(1–60~s)], cảnh báo gần thời gian thực], [*MQTT QoS 1*], [RTT trung vị thấp hơn 2.18× ($delta = 1.00$), Jitter $J$ thấp hơn 2.46×, P95 ổn định (<~325~ms).],
      [Nút cảm biến dùng pin, gửi bản tin nhỏ liên tục], [*MQTT QoS 1*], [Giảm \~75.3% byte ứng dụng (ước tính lý thuyết) và rút ngắn thời lượng phiên 1.87× (suy luận gián tiếp, chưa đo mJ/gói; cần xét thêm RRC/Keep-Alive [3], [4]).],
      [Thiết bị trong nhà (NLOS), trạm eNodeB đông tải], [*MQTT QoS 1*], [0 lần retry AT, $J = 9.07$ ms và 0 gói >~0.5~s tại Phòng trọ (lưu ý hiệu ứng warm-up đầu phiên của HTTP ở Bảng IV).],
      [Gửi rất thưa (1–2 lần/ngày), cập nhật firmware (FOTA)], [*HTTP POST*], [Không cần duy trì phiên Keep-Alive dài hạn; thích hợp truyền tệp lớn hoặc xem xét CoAP/UDP [8] nếu gói rất nhỏ.],
      [Tích hợp nhanh REST API / Serverless có sẵn], [*HTTP POST*], [Đạt 100.0% PDR nếu ứng dụng chấp nhận trung vị \~0.6~s và phần đuôi P95 \~0.65–0.87~s.],
      table.hline(stroke: 1.0pt + black)
    )
    #v(2pt)
    #align(left)[#text(6.9pt)[#super[\*]Gợi ý dựa trên phép đo bản rõ (không TLS) tới hai máy chủ công cộng độc lập với thứ tự đo cố định; khi triển khai thương mại cần đánh giá thêm chi phí mã hóa TLS 1.3 [12], [16] và chế độ HTTP/1.1 keep-alive hoặc HTTP/2 [9].]]
    #v(4pt)
  ]
]

// ======================================================================================
= IV. KẾT LUẬN
// ======================================================================================

Nhóm đã xây dựng hệ đo trên phần cứng thật gồm ESP-WROOM-32 và modem 4G LTE Cat-1 SIMCom A7680C-LANS, thu thập 6,000 gói tin thực địa tại ba địa điểm đô thị ở Hà Nội (Tòa nhà E3, Circle K, Phòng trọ). Trong cấu hình đo tới hai máy chủ công cộng hiện tại với bản tin cảm biến nhỏ (\~62 B), cả HTTP/1.1 POST và MQTT QoS 1 đều đạt 100.0% PDR (HTTP có 1 lần thử lại tại `seq = 56`, MQTT 0 lần). MQTT đạt RTT trung bình 278.49 ms (trung vị 274.53 ms) so với 616.61 ms (597.42 ms) của HTTP (Cliff's $delta = 1.000$, hai phân bố tách biệt hoàn toàn), giảm 5.78 lần độ lệch chuẩn tổng thể (31.09 so với 179.59 ms) và 2.46 lần Jitter liên tiếp $J$ (17.90 so với 44.04 ms), nâng Goodput giao thức lên 1.78 kbps so với 0.80 kbps (Goodput phiên 1.12 so với 0.60 kbps) và giảm khoảng 75.3% số byte tầng ứng dụng theo ước tính lý thuyết. Phân tích độ nhạy chứng minh sau khi loại 100 gói warm-up đầu phiên tại Phòng trọ, đuôi trễ HTTP giảm mạnh (P95 từ 873.80 xuống 625.26 ms) nhưng trung vị vẫn cao gấp 2.44 lần MQTT. Trong từng trạm gốc với $"CSQ" >= 13$ ($"RSSI" >= -87$ dBm), tương quan Spearman trên mẫu đọc CSQ trực tiếp giữa CSQ và RTT MQTT không có ý nghĩa thống kê ($abs(rho) <= 0.072$, $p > 0.47$), cho thấy chênh lệch \~50 ms giữa các địa điểm bắt nguồn từ tải trạm/khung giờ hơn là suy hao sóng tức thời.

_Hạn chế và hướng phát triển:_ Phép đo hiện sử dụng hai máy chủ công cộng tách biệt (`httpbin.org:80` và `broker.emqx.io:1883`), thứ tự đo cố định, ba khung giờ khác nhau, chạy bản rõ (không TLS), chưa bắt gói Wireshark và chưa đo trực tiếp công suất tiêu thụ. Hướng tiếp theo là dựng một máy chủ tự chủ dùng chung cho cả hai giao thức để tách tuyệt đối độ trễ định tuyến, hoán vị ngẫu nhiên thứ tự đo kèm loại bỏ warm-up, thay vòng quét 10 ms bằng đọc cổng nối tiếp hướng sự kiện, bắt gói Wireshark đo số byte thực và hành vi giữ kết nối TCP, trích xuất đầy đủ RSRP/RSRQ/SINR từ `AT+CPSI?`, đo năng lượng thực tế (mJ/gói) [3], [4] và mở rộng so sánh sang HTTP/1.1 keep-alive, HTTP/2 [9], CoAP/UDP [8] cùng kết nối mã hóa TLS 1.3 [12], [16].

// ======================================================================================
= LỜI CẢM ƠN
// ======================================================================================

Nhóm tác giả trân trọng cảm ơn *PGS.TS. Lâm Sinh Công*, giảng viên học phần Mạng không dây, Bộ môn Hệ thống Viễn thông, Khoa Điện tử – Viễn thông, Trường Đại học Công nghệ – ĐHQGHN, đã hướng dẫn phương pháp luận và góp ý hoàn thiện quy trình đo kiểm thực nghiệm.

// ======================================================================================
= TÀI LIỆU THAM KHẢO
// ======================================================================================

#[
  #set par(first-line-indent: 0mm, hanging-indent: 4.8mm, leading: 0.33em, spacing: 0.24em)
  #set text(7.8pt)

  [1] A. Al-Fuqaha, M. Guizani, M. Mohammadi, M. Aledhari, and M. Ayyash, "Internet of Things: A Survey on Enabling Technologies, Protocols, and Applications," _IEEE Commun. Surveys Tuts._, vol. 17, no. 4, pp. 2347–2376, 4th Quart. 2015, doi: 10.1109/COMST.2015.2444095.

  [2] R. Fielding, M. Nottingham, and J. Reschke, Eds., _HTTP/1.1_, IETF RFC 9112, June 2022.

  [3] A. Sørensen, H. Wang, M. J. Remy, N. Kjettrup, R. B. Sørensen, J. J. Nielsen, P. Popovski, and G. C. Madueño, "Modeling and Experimental Validation for Battery Lifetime Estimation in NB-IoT and LTE-M," _IEEE Internet Things J._, vol. 9, no. 12, pp. 9804–9819, June 2022, doi: 10.1109/JIOT.2022.3152173.

  [4] W. Law, S. Li, and K. M. G. Chavez, "Empirical Comparison of the Energy Consumption of Cellular Internet of Things Technologies," _IEEE Access_, vol. 11, pp. 106374–106386, 2023, doi: 10.1109/ACCESS.2023.3320070.

  [5] 3GPP, _Evolved Universal Terrestrial Radio Access (E-UTRA); Further Advancements for E-UTRA Physical Layer Aspects_, 3GPP TR 36.814, v9.0.0, Release 9, Mar. 2010.

  [6] A. Banks and R. Gupta, Eds., _MQTT Version 3.1.1_, OASIS Standard, Oct. 2014.

  [7] B. Mishra and A. Kertész, "The Use of MQTT in M2M and IoT Systems: A Survey," _IEEE Access_, vol. 8, pp. 201071–201086, 2020, doi: 10.1109/ACCESS.2020.3035849.

  [8] Z. Shelby, K. Hartke, and C. Bormann, _The Constrained Application Protocol (CoAP)_, IETF RFC 7252, June 2014.

  [9] M. Thomson and C. Benfield, Eds., _HTTP/2_, IETF RFC 9113, June 2022.

  [10] Y. Chen and T. Kunz, "Performance Evaluation of IoT Protocols Under a Constrained Wireless Access Network," in _Proc. Int. Conf. Sel. Topics Mobile Wireless Netw. (MoWNeT)_, Cairo, Egypt, Apr. 2016, pp. 1–7, doi: 10.1109/MoWNeT.2016.7496622.

  [11] P. Ferrari, A. Flammini, E. Sisinni, S. Rinaldi, D. Brandão, and M. S. Rocha, "Delay Estimation of Industrial IoT Applications Based on Messaging Protocols," _IEEE Trans. Instrum. Meas._, vol. 67, no. 9, pp. 2188–2199, Sept. 2018, doi: 10.1109/TIM.2018.2813798.

  [12] A. R. Alkhafajee, A. M. A. Al-Muqarm, A. H. Alwan, and Z. R. Mohammed, "Security and Performance Analysis of MQTT Protocol with TLS in IoT Networks," in _Proc. 4th Int. Iraqi Conf. Eng. Technol. Appl. (IICETA)_, Najaf, Iraq, Sept. 2021, pp. 206–211, doi: 10.1109/IICETA51758.2021.9717495.

  [13] SIMCom Wireless Solutions, _A76XX Series AT Command Manual_, Version 1.06, Nov. 2021.

  [14] EMQ Technologies Inc., _Free Public MQTT Broker (broker.emqx.io)_, 2026. [Online]. Available: https://www.emqx.com/en/mqtt/public-mqtt-broker (accessed Nov. 2026).

  [15] 3GPP, _AT Command Set for User Equipment (UE)_, 3GPP TS 27.007, v17.7.0, Release 17, Oct. 2022.

  [16] E. Rescorla, _The Transport Layer Security (TLS) Protocol Version 1.3_, IETF RFC 8446, Aug. 2018.

]
