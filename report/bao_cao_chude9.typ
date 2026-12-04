// ======================================================================================
// BÁO CÁO KHOA HỌC CUỐI KỲ - HỌC PHẦN MẠNG KHÔNG DÂY (2627I_ELT3295_1)
// Định dạng chính thức theo mẫu khóa học (bao-cao-template.pdf) & chuẩn IEEE Conference A4 2 cột
// Chủ đề 9: So sánh truyền dữ liệu 4G bằng HTTP và MQTT
// ======================================================================================

#set document(
  title: "So sánh Thực nghiệm Hiệu năng Truyền Dữ liệu IoT qua Mạng 4G LTE: HTTP/1.1 POST và MQTT QoS 1 tại Ba Địa điểm Đô thị",
  author: ("Nguyễn Thanh Thế", "Phạm Quốc Hưng", "Phùng Khắc Tâm")
)

// Khổ giấy A4 (210x297mm), lề chuẩn IEEE Conference (Top 18mm, Bottom 18.5mm, Left/Right 14mm),
// 2 cột cân xứng với khoảng cách cột (gutter) 4.6mm, không đánh số trang theo chuẩn IEEE.
#set page(
  paper: "a4",
  margin: (top: 18mm, bottom: 18.5mm, left: 14mm, right: 14mm),
  columns: 2,
  header: none,
  footer: none,
)
#set columns(gutter: 4.6mm)

// Cấu hình Typography theo chuẩn IEEE (Table I): Times New Roman 10pt, căn đều hai bên
#set text(
  font: "Times New Roman",
  size: 10pt,
  lang: "vi"
)

#set par(
  justify: true,
  leading: 0.36em,
  spacing: 0.34em,
  first-line-indent: 3.5mm
)
#set math.equation(numbering: "(1)")
#show raw: set text(font: "Consolas", size: 8.3pt)
#show table: it => {
  show raw: set text(font: "Consolas", size: 6.7pt)
  it
}

#show heading: set block(sticky: true)

// Section Headings (Level 1): 10pt Small Caps, căn giữa, đánh số La Mã (I., II., III., IV.)
#show heading.where(level: 1): it => block(width: 100%, above: 5.5pt, below: 2.2pt, sticky: true)[
  #set align(center)
  #set par(first-line-indent: 0mm, justify: false, leading: 0.42em)
  #set text(10pt, weight: "regular")
  #smallcaps(it.body)
]

// Subsection Headings (Level 2): 10pt Italic, căn trái, đánh số chữ cái (A., B., C.)
#show heading.where(level: 2): it => block(width: 100%, above: 5.0pt, below: 2.0pt, sticky: true)[
  #set align(left)
  #set par(first-line-indent: 0mm, justify: false, leading: 0.42em)
  #set text(10pt, style: "italic", weight: "regular")
  #it.body
]

// Style cho chú thích Hình (8pt) và Bảng (8pt Small Caps)
#let ieee-fig-1col(img_path, width: 100%, caption) = {
  block(breakable: false, width: 100%)[
    #v(1.5pt)
    #align(center)[#image(img_path, width: width)]
    #v(1.5pt)
    #set par(first-line-indent: 0mm, justify: true, leading: 0.38em)
    #text(8pt)[#caption]
    #v(2pt)
  ]
}

#let ieee-fig-2col(img_path, width: 100%, caption) = {
  place(top, scope: "parent", float: true, clearance: 1.5pt)[
    #block(breakable: false, width: 100%)[
      #align(center)[#image(img_path, width: width)]
      #v(1.0pt)
      #set par(first-line-indent: 0mm, justify: true, leading: 0.36em)
      #align(center)[#box(width: 96%)[#align(left)[#text(8pt)[#caption]]]]
      #v(1.0pt)
    ]
  ]
}

// --------------------------------------------------------------------------------------
// KHỐI TIÊU ĐỀ (22pt Regular) VÀ TÁC GIẢ 3 CỘT (Thành viên, MSSV, Tỉ lệ đóng góp)
// --------------------------------------------------------------------------------------
#place(top, scope: "parent", float: true, clearance: 6pt)[
  #align(center)[
    #set par(first-line-indent: 0mm, justify: false, leading: 0.40em)
    #text(21.5pt, weight: "regular")[So sánh Thực nghiệm Hiệu năng Truyền Dữ liệu IoT qua Mạng 4G LTE: HTTP/1.1 POST và MQTT QoS 1 tại Ba Địa điểm Đô thị#super[\*]]
    #v(5.5pt)
    #grid(
      columns: (1fr, 1fr, 1fr),
      column-gutter: 8pt,
      align: center,
      [
        #set par(leading: 0.40em)
        #text(11pt)[Nguyễn Thanh Thế]\
        #text(9.5pt, style: "italic")[MSSV: 24022911 — Đóng góp: 33.3%]\
        #text(9pt, style: "italic")[Khoa Điện tử Viễn thông]\
        #text(9pt, style: "italic")[Trường ĐH Công nghệ, ĐHQGHN]\
        #text(8.5pt)[24022911\@vnu.edu.vn]
      ],
      [
        #set par(leading: 0.40em)
        #text(11pt)[Phạm Quốc Hưng]\
        #text(9.5pt, style: "italic")[MSSV: 24022877 — Đóng góp: 33.3%]\
        #text(9pt, style: "italic")[Khoa Điện tử Viễn thông]\
        #text(9pt, style: "italic")[Trường ĐH Công nghệ, ĐHQGHN]\
        #text(8.5pt)[24022877\@vnu.edu.vn]
      ],
      [
        #set par(leading: 0.40em)
        #text(11pt)[Phùng Khắc Tâm]\
        #text(9.5pt, style: "italic")[MSSV: 23020871 — Đóng góp: 33.3%]\
        #text(9pt, style: "italic")[Khoa Điện tử Viễn thông]\
        #text(9pt, style: "italic")[Trường ĐH Công nghệ, ĐHQGHN]\
        #text(8.5pt)[23020871\@vnu.edu.vn]
      ]
    )
    #v(2pt)
  ]
]

// --------------------------------------------------------------------------------------
// TÓM TẮT (100 - 200 từ theo quy chuẩn bao-cao-template.pdf) & TỪ KHÓA (9pt Bold)
// --------------------------------------------------------------------------------------
#[
  #set par(first-line-indent: 0mm, leading: 0.44em, spacing: 0.38em)
  #text(9pt)[
    #strong(emph[Tóm tắt---])#strong[Báo cáo so sánh thực nghiệm HTTP/1.1 POST và MQTT v3.1.1 QoS 1 khi truyền bản tin cảm biến nhỏ (\~62 B) qua mạng 4G LTE. Nút đo gồm ESP-WROOM-32 làm cầu nối UART và modem LTE Cat-1 SIMCom A7680C-LANS dùng SIM VinaPhone, gửi dữ liệu tới hai máy chủ công cộng là httpbin.org và broker.emqx.io. Nhóm thu thập tuần tự 1,000 gói mỗi giao thức tại ba địa điểm ở Hà Nội (Tòa nhà E3, cửa hàng Circle K và phòng trọ khu dân cư), tổng cộng 6,000 gói. Cả hai giao thức đạt 100.0% PDR (HTTP gửi lại một lần; MQTT 0 lần). Trong cấu hình hai máy chủ công cộng này, MQTT đạt RTT trung bình 278.49 ms (trung vị 274.53 ms) so với 616.61 ms (trung vị 597.42 ms) của HTTP, độ lệch chuẩn thấp hơn 5.78 lần (31.09 ms so với 179.59 ms), Goodput đạt 1.80 kbps so với 0.82 kbps và giảm khoảng 75.3% số byte tầng ứng dụng theo ước tính lý thuyết. Trong cùng một trạm phát, RTT của MQTT gần như không đổi theo CSQ. Báo cáo phân tích nguyên nhân theo kiến trúc 4G, cách dùng TCP và các giới hạn thực nghiệm, rồi đề xuất giao thức phù hợp cho từng lớp ứng dụng IoT.]
  ]

  #v(2pt)
  #text(9pt)[
    #strong(emph[Từ khóa---])#strong[4G LTE, Cellular IoT, ESP32, SIMCom A7680C, HTTP POST, MQTT QoS 1, RTT, Jitter, Goodput, PDR.]
  ]
]

#place(bottom, scope: "column", float: true, clearance: 4pt)[
  #line(length: 36%, stroke: 0.5pt + black)
  #v(2pt)
  #set par(first-line-indent: 0mm, justify: true, leading: 0.36em)
  #text(7.6pt)[#super[\*]Báo cáo cuối kỳ học phần Mạng không dây (2627I\_ELT3295\_1) – Chủ đề 9. Giảng viên hướng dẫn: ThS./TS. Lâm Sinh Công, Khoa Điện tử Viễn thông, Trường Đại học Công nghệ, ĐHQGHN.]
]

// ======================================================================================
= I. GIỚI THIỆU
// ======================================================================================

Mạng di động thế hệ thứ tư (4G LTE) đang trở thành hạ tầng truyền dẫn chủ lực cho các hệ thống Internet vạn vật diện rộng (Cellular IoT) tại Việt Nam sau lộ trình dừng công nghệ 2G và 3G. Các ứng dụng như quan trắc môi trường, giám sát lưới điện và nông nghiệp thông minh đều có chung đặc trưng lưu lượng: nhiều nút cảm biến gửi bản tin kích thước nhỏ, đều đặn và cần tới đích đầy đủ [1].

Khác với mạng cục bộ không dây (Wi-Fi) hay mạng diện rộng công suất thấp không cấp phép (LPWAN), nút cảm biến IoT chạy trên mạng 4G LTE chịu đồng thời ba ràng buộc vận hành:
1. _Chi phí mào đầu đóng gói (Framing Overhead):_ Cước dữ liệu di động tính theo dung lượng truyền nhận, do đó tiêu đề giao thức lớn làm giảm tỷ suất dữ liệu hữu ích và tăng chi phí vận hành [1], [2].
2. _Thời gian tích cực của khối phát sóng RF:_ Trên các nút dùng pin, thời gian chờ phản hồi kéo dài buộc bộ khuếch đại công suất RF và modem LTE duy trì trạng thái tiêu thụ dòng cao lâu hơn trước khi chuyển về chế độ nghỉ.
3. _Biến động kênh vô tuyến và tải trạm gốc (eNodeB):_ Kênh 4G LTE đô thị chịu suy hao xuyên tường trong môi trường không tầm nhìn thẳng (NLOS) [3] lẫn trễ hàng đợi khi nhiều thuê bao chia sẻ tài nguyên vô tuyến tại các khu vực đông người.

Trên thực tế triển khai, hai giao thức tầng ứng dụng phổ biến nhất là HTTP/1.1 (mô hình Request–Response) [2] và MQTT v3.1.1 (mô hình Publish–Subscribe ở mức QoS 1) [4], [5]. Nhiều nghiên cứu trước đây đã so sánh hai giao thức, nhưng phần lớn thực hiện trong mạng giả lập suy hao [6] hoặc mạng công nghiệp băng thông rộng [7]; số liệu đo trên modem LTE Cat-1 thương mại và mạng di động thực tế tại Việt Nam còn hạn chế.

Báo cáo này đo trực tiếp hai giao thức trên nút phần cứng gồm ESP-WROOM-32 và modem SIMCom A7680C-LANS [8] chạy mạng 4G LTE VinaPhone. Đóng góp chính gồm:
- Thiết kế hệ đo kiểm đồng bộ phần cứng – phần mềm ghi nhận độ trễ khứ hồi (RTT), chỉ số tín hiệu `CSQ`, số lần thử lại (`retry_count`) và định danh trạm phát (`Cell ID`).
- Thu thập 6,000 gói tin thực địa (1,000 gói mỗi giao thức tại mỗi điểm) qua ba môi trường đô thị ở Hà Nội: Tòa nhà E3, cửa hàng Circle K và phòng trọ khu dân cư.
- Đánh giá định lượng bốn nhóm chỉ số của môn học (RTT, Jitter, Goodput, PDR), phân tích tương quan `CSQ` nội trạm so với chênh lệch giữa các trạm eNodeB, từ đó gợi ý lựa chọn giao thức theo lớp ứng dụng.

// ======================================================================================
= II. MÔ HÌNH HỆ THỐNG
// ======================================================================================

== A. Kiến trúc Phần cứng, Luồng Dữ liệu và Phạm vi So sánh

Hệ thống đo kiểm được thiết kế theo mô hình đầu cuối – đám mây (End-to-Cloud) qua mạng viễn thông công cộng như trên Hình 1, gồm ba phần chính:
1. _Nút cảm biến IoT:_ Vi điều khiển ESP-WROOM-32 (USB-C) đóng vai trò cầu nối UART trong suốt (`115,200 bps` qua `UART2`, `GPIO16`/`GPIO17`), còn chương trình Python trên máy tính tạo bản tin JSON, phát tập lệnh AT và ghi dấu thời gian phản hồi từ modem SIMCom A7680C-LANS kèm anten LTE [8]. Toàn bộ mạch hàn cố định trên bo đục lỗ, lắp tụ hóa 1,000~µF trên đường nguồn `5V–GND` để giảm sụt áp khi modem phát sóng RF (Hình 3(a)).
2. _Mạng truy nhập 4G LTE:_ Modem A7680C-LANS (LTE Cat-1, tối đa 10 Mbps đường xuống và 5 Mbps đường lên) dùng SIM VinaPhone (`PLMN 452-02`, APN `m3-world`). Lệnh `AT+NETOPEN` thiết lập phiên dữ liệu qua mạng lõi EPC (MME xử lý báo hiệu; S-GW và P-GW chuyển tiếp gói dữ liệu), cấp địa chỉ IPv4 nội mạng đi ra Internet qua CGNAT [8].
3. _Hai máy chủ công cộng:_ Tại mỗi địa điểm, luồng HTTP POST gửi tới `httpbin.org` (cổng 80, chờ mã `200 OK`) trước, ngay sau đó luồng MQTT QoS 1 gửi tới `broker.emqx.io` (cổng 1883, topic #box[`uet/mangkhongday/chude9/sensor`], chờ gói `PUBACK`) [4], [9].

#ieee-fig-2col("../plots/fig0_system_architecture.svg", width: 82%)[
  *Hình 1.* Sơ đồ khối kiến trúc hệ thống đo kiểm thực nghiệm 4G LTE giữa nút cảm biến ESP32 + SIMCom A7680C và hai máy chủ HTTP/MQTT qua mạng VinaPhone.
]

Thông số phần cứng được đọc trực tiếp qua giao tiếp nối tiếp: ESP32 có địa chỉ MAC eFuse `c8:8a:7b:8c:27:40`; modem có IMEI `866940078102571`, firmware baseband `V6.9.01`; lệnh `AT+CPSI?` đầu mỗi phiên ghi nhận mạng LTE `452-02`, `TAC 0x490` và ba định danh trạm gốc (`29288501`, `28675340`, `29820940`).

_Giới hạn phạm vi so sánh:_ Phép đo tồn tại ba yếu tố đan xen cần nêu rõ từ đầu. Thứ nhất, hai luồng đi tới hai máy chủ công cộng độc lập, khác cả định tuyến Internet lẫn kích thước phản hồi (`httpbin.org` trả lại toàn bộ bản tin JSON còn `broker.emqx.io` chỉ trả gói `PUBACK` 4 B), và nhóm chưa đo ping cơ sở tới từng máy chủ; vì vậy RTT phản ánh độ trễ đầu cuối của hai cấu hình kết nối thực tế thay vì chỉ riêng chi phí giao thức. Thứ hai, tại mỗi điểm HTTP luôn đo trước MQTT và ba địa điểm đo ở ba khung giờ khác nhau, khiến yếu tố vị trí, tải theo giờ và thứ tự đo đan xen nhau. Thứ ba, vòng lặp quét cổng nối tiếp mỗi `10 ms` tạo sai số lượng tử tối đa `10 ms` trên từng mẫu RTT.

== B. Kiến trúc Giao thức HTTP/1.1 và MQTT v3.1.1

Cả hai giao thức cùng chạy trên TCP/IP qua cùng kết nối dữ liệu LTE, khác biệt ở tầng ứng dụng và cách quản lý kết nối TCP (Bảng I):
- _HTTP/1.1 POST [2]:_ Hoạt động theo cơ chế Hỏi – Đáp với tiêu đề văn bản ASCII (`POST /post HTTP/1.1`, `Host`, `User-Agent`, `Content-Type`, `Content-Length`). Với bản tin cảm biến \~62 B, tổng header yêu cầu và phản hồi ước tính khoảng \~350 B (chưa tính thân phản hồi JSON mà `httpbin.org` gửi trả). Chuẩn HTTP/1.1 (RFC 9112 [2]) hỗ trợ tái sử dụng kết nối (`Connection: keep-alive`), nhưng khi điều khiển qua tập lệnh AT trên modem, hành vi giữ hay đóng TCP sau mỗi `AT+HTTPACTION=1` phụ thuộc vào cài đặt firmware modem và máy chủ.
- _MQTT v3.1.1 QoS 1 [4], [5]:_ Dùng tiêu đề nhị phân trên một kết nối TCP duy nhất giữ suốt phiên (`AT+CMQTTCONNECT`, Keep-Alive 60 s nhằm duy trì ánh xạ cổng qua CGNAT). Khung `PUBLISH` QoS 1 chỉ có 4 B header điều khiển (2 B Fixed Header + 2 B Packet Identifier); tính đủ tên topic (2 B độ dài + 30 B tên) và gói `PUBACK` 4 B, tổng phần điều khiển là 40 B.

#block(breakable: false)[
  #align(center)[
    #v(2pt)
    #set par(first-line-indent: 0mm, justify: false, leading: 0.36em)
    #text(8pt)[BẢNG I]\
    #text(8pt)[#smallcaps[So Sánh Đặc Tính Kỹ Thuật Giữa HTTP/1.1 Và MQTT v3.1.1]]
    #v(2pt)
    #set text(7.3pt)
    #table(
      columns: (1.15fr, 1.05fr, 1.05fr),
      align: (col, row) => if row == 0 { center + horizon } else if col == 0 { left + horizon } else { center + horizon },
      inset: (x: 2.8pt, y: 1.9pt),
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
      [Xác nhận tin cậy], [Mã HTTP `200 OK`], [*Gói `PUBACK` nhị phân*],
      [Lệnh AT gửi tin], [`AT+HTTPACTION=1`], [`AT+CMQTTPUB=0,1,60`],
      table.hline(stroke: 1.0pt + black)
    )
    #v(1.5pt)
    #align(left)[#text(7.1pt)[#super[\*]Chuẩn HTTP/1.1 hỗ trợ keep-alive [2], nhưng hành vi giữ hay đóng TCP phụ thuộc cài đặt AT trên modem và máy chủ; nhóm chưa kiểm chứng bằng bắt gói.]]
    #v(2pt)
  ]
]

== C. Lưu đồ Thuật toán Đo kiểm và Chỉ số Đánh giá

Kịch bản đo đồng nhất cho hai giao thức như trên Hình 2. Sau khi mở mạng (`AT+NETOPEN`), đọc Cell ID (`AT+CPSI?`) và khởi tạo phiên, chương trình lặp `seq` từ 1 đến 1,000 và đọc `AT+CSQ` mỗi 10 gói (`seq mod 10 = 1`). Payload được nạp sẵn vào bộ đệm modem trước khi ghi mốc $t_"send"$ bằng `time.perf_counter()` (dùng `AT+HTTPDATA` cho HTTP; `AT+CMQTTTOPIC` và `AT+CMQTTPAYLOAD` cho MQTT) để tách thời gian truyền UART khỏi RTT.

Ngay sau $t_"send"$, chương trình phát lệnh gửi và quét cổng nối tiếp mỗi `10 ms` chờ bản tin kết quả không đồng bộ (URC: `+HTTPACTION: 1,200,...` hoặc `+CMQTTPUB: 0,0`) để ghi $t_"recv"$. Thời gian chờ tối đa đặt là 10 s cho HTTP và 8 s cho MQTT nhằm dự phòng biên độ rộng hơn cho giao dịch HTTP (có thể kèm thiết lập phiên và phản hồi dài hơn); đây là mức bất đối xứng nhỏ trong cấu hình nhưng không ảnh hưởng tới MQTT vì gói MQTT chậm nhất chỉ đạt 478.26 ms. Khi quá hạn chờ, chương trình khôi phục ngăn giao thức và gửi lại tối đa 1 lần (`attempt < 2`). Do $t_"send"$ được ghi lại ở mỗi lần thử, RTT ghi nhận của gói phải gửi lại chỉ phản ánh lần thử cuối. Giữa hai gói liên tiếp có khoảng nghỉ 0.05 s.

#ieee-fig-1col("../plots/fig_flowchart_benchmark.svg", width: 73%)[
  *Hình 2.* Lưu đồ thuật toán đo kiểm thời gian gửi – nhận ACK, cập nhật `CSQ` và xử lý thử lại (Retry) trên ESP32 – SIMCom A7680C.
]

Từ nhật ký CSV, năm chỉ số chính được tính (với $N = N_"success"$ gói thành công, $t_("send", i)$ và $t_("recv", i)$ tính bằng s, độ dài payload $L_("payload", i)$ tính bằng byte):
1) _Độ trễ khứ hồi (RTT)_ từ lúc phát lệnh gửi đến khi nhận URC xác nhận [7]:
$ "RTT"_i = (t_("recv", i) - t_("send", i)) times 1000 #h(6pt) ("ms"), $

2) _Tỷ lệ phân phát gói thành công (PDR)_ trên tổng số gói phát $N_"total"$:
$ "PDR" = (N_"success" / N_"total") times 100%, $

3) _Độ phân tán trễ (Jitter – độ lệch chuẩn mẫu $sigma$)_ quanh trung bình $overline("RTT")$:
$ sigma = sqrt(1 / (N - 1) sum_(i=1)^N ("RTT"_i - overline("RTT"))^2), $

4) _Thông lượng hữu ích tầng ứng dụng (Application Goodput)_ theo từng giao dịch và theo tổng thời gian thực của phiên $T_"session"$ (s):
$ "Goodput"_i = (L_("payload", i) times 8) / "RTT"_i #h(6pt) ("kbps"), $
$ "Goodput"_"session" = (sum_(i=1)^N L_("payload", i) times 8) / (1000 times T_"session") #h(6pt) ("kbps"), $

5) _Cường độ tín hiệu thu (RSSI)_ quy đổi từ `CSQ` theo 3GPP TS 27.007 [10]:
$ "RSSI" = 2 times "CSQ" - 113 #h(6pt) ("dBm", #h(3pt) 0 <= "CSQ" <= 31). $

// ======================================================================================
= III. KẾT QUẢ THỰC NGHIỆM VÀ THẢO LUẬN
// ======================================================================================

== A. Thông số Thực nghiệm và Căn cứ Lựa chọn

Bộ dữ liệu gồm 6,000 gói hợp lệ (1,000 HTTP POST + 1,000 MQTT QoS 1 mỗi điểm) thu thập ngày 01/11/2026 (16:32–18:56) tại ba địa điểm ở Hà Nội thuộc ba trạm gốc khác nhau:
- _Tòa nhà E3 (ĐH Công nghệ, ĐHQGHN):_ 16:32–16:54, Cell ID `29288501`, `CSQ` 20–27 (TB 23.25, $"RSSI" approx -66.5$ dBm), khu vực giảng đường đông người dùng.
- _Cửa hàng Circle K (ngoài mặt đường):_ 17:25–17:46, Cell ID `28675340`, `CSQ` 30–31 (TB 30.93, $"RSSI" approx -51.1$ dBm), tín hiệu mạnh.
- _Phòng trọ khu dân cư (trong nhà):_ 18:35–18:56, Cell ID `29820940`, `CSQ` 13–21 (TB 16.66, $"RSSI" approx -79.7$ dBm), môi trường NLOS nhiều tường bê tông.

Tại Circle K, `CSQ = 31` là mức trần thang đo (tương ứng $"RSSI" >= -51$ dBm) nên không phân biệt được mức tín hiệu mạnh hơn. Do kịch bản chỉ gọi `AT+CPSI?` một lần đầu phiên để lấy Cell ID và dùng lệnh `AT+CSQ` gọn nhẹ mỗi 10 gói trong vòng lặp, các chỉ số đặc trưng LTE là RSRP, RSRQ và SINR (có trong chuỗi trả về của `AT+CPSI?` [8]) chưa được tách lưu để phân tích. Bảng II tóm tắt cấu hình đo và căn cứ lựa chọn.

#block(breakable: false)[
  #align(center)[
    #v(2pt)
    #set par(first-line-indent: 0mm, justify: false, leading: 0.36em)
    #text(8pt)[BẢNG II]\
    #text(8pt)[#smallcaps[Thông Số Cấu Hình Thực Nghiệm Và Căn Cứ Lựa Chọn]]
    #v(2pt)
    #set text(7.3pt)
    #table(
      columns: (0.90fr, 0.96fr, 1.39fr),
      align: (col, row) => if row == 0 { center + horizon } else { left + horizon },
      inset: (x: 2.3pt, y: 1.9pt),
      stroke: none,
      table.hline(stroke: 1.0pt + black),
      table.header(
        [*Thông số*], [*Giá trị chọn*], [*Căn cứ lựa chọn kỹ thuật*]
      ),
      table.hline(stroke: 0.5pt + black),
      [Số gói / điểm], [1,000 HTTP + 1,000 MQTT], [Đủ lớn để ước lượng phân vị P95/P99 và bắt gói trễ hiếm.],
      [Payload JSON], [60–63~B (TB 61.89~B)], [Bản tin cảm biến thật (`node_id, seq, temp, hum, ts`), nhạy với overhead.],
      [Chu kỳ nghỉ], [0.05~s giữa các gói], [Gửi liên tục tốc độ cao nhưng kịp xả bộ đệm UART/modem.],
      [Tốc độ UART2], [115,200~bps (8N1)], [Tốc độ mặc định ổn định của A7680C, trễ chuỗi AT <~1~ms.],
      [Timeout & Retry], [10~s / 8~s (HTTP / MQTT); tối đa 2 lần thử (`retry` ≤ 1)], [Phát hiện treo kết nối mà không làm dừng kịch bản đo.],
      [MQTT Keep-Alive], [60~s (Clean~Session~=~1)], [Duy trì ánh xạ cổng qua CGNAT của nhà mạng 4G.],
      table.hline(stroke: 1.0pt + black)
    )
    #v(2pt)
  ]
]

== B. Minh chứng Phần cứng và Nhật ký Thực nghiệm

Hình 3 trình bày ảnh mạch hàn thực tế gồm ESP-WROOM-32, SIMCom A7680C-LANS, anten LTE và tụ lọc nguồn 1,000~µF trên bo đục lỗ (Hình 3(a)), cùng trích đoạn nhật ký lệnh AT và các dòng CSV đại diện từ phiên đo (Hình 3(b)). Lệnh `AT+NETOPEN` trả mã `+NETOPEN: 0` với địa chỉ IPv4 nội mạng sau CGNAT, đồng thời nhật ký CSV ghi nhận rõ cả gói bình thường, gói trễ đột biến tại Tòa E3 (`seq` = 419, 4,685.15 ms) và gói phải thử lại tại Phòng trọ (`seq` = 56, `retry_count` = 1).

#ieee-fig-2col("../plots/fig_testbed_evidence.svg", width: 72%)[
  *Hình 3.* Minh chứng triển khai thực tế: (a) Mạch hàn perfboard ghép nối ESP-WROOM-32 (USB-C), SIMCom A7680C-LANS (anten LTE) và tụ lọc nguồn 1,000~µF qua UART2; (b) Tổng hợp lệnh AT kiểm chứng thiết bị và các bản ghi mẫu trích trực tiếp từ 3 tệp CSV hiện trường (trình bày lại dạng terminal).
]

== C. Phân tích Độ trễ RTT, CDF, Jitter và Tỷ lệ Thành công

Kết quả của 6,000 gói được tổng hợp trong Bảng III và minh họa trên Hình 4 và Hình 5.

#block(breakable: false)[
  #align(center)[
    #v(2pt)
    #set par(first-line-indent: 0mm, justify: false, leading: 0.34em)
    #text(8pt)[BẢNG III]\
    #text(8pt)[#smallcaps[Tổng Hợp Hiệu Năng 6,000 Gói Tin Thực Nghiệm Qua 3 Môi Trường]]
    #v(2pt)
    #set text(6.7pt)
    #table(
      columns: (1.14fr, 0.56fr, 0.61fr, 0.59fr, 0.59fr, 0.56fr, 0.44fr, 0.56fr, 0.61fr),
      align: (col, row) => if row == 0 { center + horizon } else if col == 0 { left + horizon } else { center + horizon },
      inset: (x: 1.0pt, y: 1.7pt),
      stroke: none,
      table.hline(stroke: 1.0pt + black),
      table.header(
        [*Địa điểm*], [*Giao thức*], [*Mean*\ *(ms)*], [*Med*\ *(ms)*], [*P95*\ *(ms)*], [*$sigma$*\ *(ms)*], [*Retry*], [*PDR*], [*Goodput*\ *(kbps)*]
      ),
      table.hline(stroke: 0.5pt + black),
      [Tòa nhà E3\ (ID: 29288501)], [HTTP\ MQTT], [626.81\ *294.76*], [605.84\ *285.40*], [674.06\ *324.76*], [208.41\ *21.55*], [0\ 0], [100.0%\ 100.0%], [0.81\ *1.69*],
      table.hline(stroke: 0.3pt + luma(190)),
      [Circle K\ (ID: 28675340)], [HTTP\ MQTT], [597.56\ *295.69*], [595.34\ *305.69*], [653.52\ *324.24*], [31.37\ *25.77*], [0\ 0], [100.0%\ 100.0%], [0.83\ *1.69*],
      table.hline(stroke: 0.3pt + luma(190)),
      [Phòng trọ\ (ID: 29820940)], [HTTP\ MQTT], [625.46\ *245.04*], [592.48\ *241.26*], [873.80\ *260.63*], [227.73\ *9.58*], [1\ 0], [100.0%\ 100.0%], [0.82\ *2.02*],
      table.hline(stroke: 0.6pt + black),
      [*Toàn cục*\ *(6,000 gói)*], [*HTTP*\ *MQTT*], [*616.61*\ *278.49*], [*597.42*\ *274.53*], [*669.21*\ *323.66*], [*179.59*\ *31.09*], [*1*\ *0*], [*100.0%*\ *100.0%*], [*0.82*\ *1.80*],
      table.hline(stroke: 1.0pt + black)
    )
    #v(2pt)
  ]
]

Từ Bảng III, Hình 4 và Hình 5 rút ra ba kết quả chính:
1. _Chênh lệch mức trễ nền và nguyên nhân theo mô hình:_ Trên toàn cục, MQTT QoS 1 đạt RTT trung bình *278.49 ms* (trung vị *274.53 ms*), thấp hơn *2.21 lần* so với HTTP POST đạt *616.61 ms* (trung vị *597.42 ms*). Phân bố CDF trên Hình 4(b) tách biệt hoàn toàn: toàn bộ 3,000 gói MQTT nằm trong khoảng 227.90–478.26 ms (P95 = 323.66 ms), tức gói MQTT chậm nhất vẫn nhanh hơn gói HTTP nhanh nhất (530.29 ms; P95 = 669.21 ms, P99 = 1,032.30 ms). Tỷ lệ 2.21 lần khó giải thích chỉ bằng vài trăm byte header chênh lệch. Nếu modem mở kết nối TCP mới cho từng lệnh `AT+HTTPACTION=1` (thay vì giữ kết nối keep-alive như chuẩn HTTP/1.1 cho phép [2]), mỗi giao dịch HTTP sẽ cần ít nhất hai vòng khứ hồi (bắt tay TCP và hỏi–đáp), khiến RTT xấp xỉ gấp đôi MQTT; phần chênh lệch còn lại có thể đến từ đường đi Internet khác nhau và thân JSON phản hồi dài hơn của `httpbin.org`. Do chưa bắt gói và chưa đo ping cơ sở, kết quả phản ánh chênh lệch của cài đặt HTTP qua lệnh AT tới `httpbin.org` so với phiên MQTT bền vững tới `broker.emqx.io`.

#ieee-fig-2col("../plots/fig1_latency_cdf_combined.svg", width: 73%)[
  *Hình 4.* Phân phối độ trễ khứ hồi RTT gộp từ 3 địa điểm thực nghiệm (1,000 HTTP + 1,000 MQTT mỗi điểm; tổng 3,000 gói/giao thức): (a) Biểu đồ hộp so sánh Mean, Median và khoảng tứ phân vị (IQR); (b) Hàm phân bố tích lũy thực nghiệm (CDF) cùng ngưỡng P95.
]

2. _Độ ổn định Jitter và hai cụm phân bố MQTT:_ Độ lệch chuẩn mẫu $sigma$ toàn cục của MQTT là *31.09 ms*, thấp hơn *5.78 lần* so với HTTP (*179.59 ms*). Hình 5 cho thấy HTTP có 33 gói vượt 1,000 ms, gồm 4 gói ở E3 (đỉnh *4,685.15 ms* tại `seq` = 419, *4,315.05 ms* và *4,008.87 ms*) và 29 gói ở Phòng trọ (28 gói dồn vào 67 gói đầu phiên với đỉnh *5,932.60 ms* tại `seq` = 7, cùng đỉnh *3,384.22 ms* tại `seq` = 386). Khi quan sát chi tiết MQTT tại E3 và Circle K, RTT tách thành hai cụm quanh \~275 ms và \~315 ms (chênh \~40 ms). Tại Circle K, đa số gói (55%) nằm ở cụm cao còn 45% ở cụm thấp, nên trung vị (*305.69 ms*) lớn hơn giá trị trung bình (*295.69 ms*) bị cụm thấp kéo xuống. Tại phòng trọ chỉ có một cụm ($sigma = 9.58$ ms). Khoảng lệch \~40 ms có thể liên quan đến chu kỳ lập lịch hoặc chế độ thu gián đoạn kết nối (C-DRX) của eNodeB [3] tương tác với khoảng nghỉ 50 ms giữa các gói, nhưng dữ liệu hiện có chưa đủ để khẳng định.

#ieee-fig-2col("../plots/fig2_latency_time_series.svg", width: 77%)[
  *Hình 5.* Diễn biến độ trễ khứ hồi RTT theo chuỗi `seq` = 1–1,000 gói/giao thức tại từng địa điểm (trục Y cắt tại 1,600 ms; các đỉnh vượt 3 s được ghi kèm giá trị), cho thấy các đỉnh trễ đột biến của HTTP tại E3 và 67 gói đầu phiên Phòng trọ.
]

3. _Tỷ lệ thành công (PDR) và tác động của gói thử lại (Retry):_ Cả hai giao thức đạt *100.0% PDR* nhờ cơ chế HARQ của LTE, truyền lại ở tầng TCP và vòng khôi phục của chương trình. Tỷ lệ thành công ngay lần gửi đầu của MQTT là 3,000/3,000, còn HTTP là 2,999/3,000 do gói `seq` = 56 tại Phòng trọ (`CSQ` = 21) bị timeout và phải gửi lại (`retry_count` = 1). RTT ghi nhận của gói 56 là 894.50 ms nhưng chưa tính 10 s hết giờ và thời gian khôi phục ngăn giao thức của lần thử đầu. Nếu tính đủ thời gian giao gói đầu cuối, gói 56 vượt quá 10.9 s; khi đó RTT trung bình của HTTP tại phòng trọ tăng thêm ít nhất 10.0 ms (lên trên 635.5 ms) và $sigma$ còn lớn hơn nữa, trong khi trung vị (592.48 ms) hầu như không đổi do chỉ ảnh hưởng 1 trên 1,000 gói.

== D. Đồ thị Throughput theo Thời gian và Chi phí Mào đầu

#ieee-fig-2col("../plots/fig5_throughput_time_series.svg", width: 77%)[
  *Hình 6.* Đồ thị thông lượng hữu ích Goodput theo chuỗi `seq` = 1–1,000 tại từng môi trường đo (đường mảnh là từng gói, đường đậm là trung bình trượt 50 gói độc lập theo từng điểm).
]

Hình 6 biểu diễn Application Goodput theo chuỗi `seq` = 1–1,000 tại từng địa điểm:
- Tính theo từng giao dịch, MQTT đạt Goodput trung bình toàn cục *1.80 kbps* (cao nhất tại Phòng trọ đạt *2.02 kbps*), gấp *2.20 lần* mức *0.82 kbps* của HTTP (0.81–0.83 kbps). Tính theo đồng hồ phiên thực tế $T_"session"$ (gồm cả nạp UART AT, đọc `CSQ` và nghỉ 0.05 s), 1,000 gói MQTT hoàn tất trong 410–461 s (1.07–1.21 kbps) so với 799–841 s của HTTP (0.59–0.62 kbps). Do kích thước mỗi gói gần như cố định (\~61.89 B ≈ 495 bit), thông lượng dừng-và-chờ theo (4) xấp xỉ tỷ lệ nghịch với RTT và phản ánh tốc độ truyền hữu ích của cơ chế dừng-và-chờ ở tầng ứng dụng chứ không phải băng thông trần 5 Mbps của kênh LTE Cat-1.
- Trong 67 gói đầu phiên Phòng trọ (`seq` = 1–67 trên Hình 6(c)), Goodput trung bình trượt 50 gói của HTTP tụt xuống đáy *0.45 kbps* (tại `seq` = 55) do chuỗi 28 gói trễ > 1 s ngay sau `AT+NETOPEN`, có thể bị ảnh hưởng bởi giai đoạn khởi tạo tài nguyên vô tuyến đầu phiên. Vì thứ tự đo luôn cố định (HTTP trước, MQTT sau), chưa thể tách riêng hiệu ứng đầu phiên khỏi khác biệt giữa hai giao thức.

#ieee-fig-1col("../plots/fig4_overhead_comparison.svg", width: 66%)[
  *Hình 7.* Ước tính lý thuyết kích thước Payload hữu ích (61.89 B) và chi phí mào đầu tầng ứng dụng giữa HTTP/1.1 POST (\~350 B header ước tính) và MQTT QoS 1.
]

Hình 7 minh họa ước tính lý thuyết ở tầng ứng dụng (không phải số đo bắt gói): với payload trung bình *61.89 B*, khung HTTP ước tính khoảng 411.9 B (85.0% là header văn bản). Với MQTT QoS 1, header cố định + Packet ID là 4 B (6.1% trên 65.9 B), và khi tính đủ tên topic #box[`uet/mangkhongday/chude9/sensor`] (32 B) cùng gói `PUBACK` (4 B), tổng phần điều khiển là 40 B trên 101.9 B. Như vậy trong phép so sánh công bằng cho một giao dịch hoàn chỉnh có xác nhận, MQTT giảm khoảng *75.3%* số byte tầng ứng dụng so với ước tính HTTP. Thực tế trên đường truyền, `httpbin.org` còn trả lại toàn bộ thân JSON trong phản hồi, cả hai luồng đều cộng thêm 40 B header TCP/IP mỗi đoạn tin và HTTP có thể phát sinh thêm gói bắt tay TCP nếu mở lại kết nối. Cả hai luồng đều chạy bản rõ (không TLS) và nhóm chưa bắt gói Wireshark nên số byte thực trên đường truyền chưa được đo.

== E. Hiệu quả Kết nối 4G: Suy hao Vô tuyến và Tải Trạm

Đối chiếu đa môi trường trên Hình 8 và phân tán theo `CSQ` trên Hình 9 cho thấy hai cơ chế đáng chú ý của mạng 4G LTE:
1. _Cường độ sóng nội trạm vs Tải trạm eNodeB (Nghịch lý Simpson):_ Khi gộp cả 3 địa điểm trên Hình 9(b), RTT MQTT tại Phòng trọ (245.04 ms, $"CSQ" approx 16.6$) thấp hơn khoảng 50 ms so với Circle K (295.69 ms, $"CSQ" approx 30.9$) và Tòa E3 (294.76 ms, $"CSQ" approx 22.6$), tạo hệ số tương quan gộp dương giả tạo ($r = +0.621$). Tuy nhiên khi tách riêng *trong từng trạm phát*, tương quan giữa `CSQ` và RTT MQTT gần như bằng không ($r = -0.025$ ở E3, $+0.021$ ở Circle K và $+0.008$ ở Phòng trọ). Khi tín hiệu còn trên ngưỡng $-87$ dBm ($"CSQ" >= 13$), cơ chế thích nghi điều chế và mã hóa (AMC) của LTE vẫn đưa trọn bản tin vài trăm byte trong một hai khung truyền nên RTT gần như không đổi; chênh lệch \~50 ms giữa các địa điểm nhiều khả năng do tải trạm, định tuyến mạng lõi hoặc khung giờ đo (giờ cao điểm 16:30–17:45 ở E3/Circle K so với 18:50 tại phòng trọ).

#ieee-fig-2col("../plots/fig6_multi_location_combined.svg", width: 78%)[
  *Hình 8.* So sánh đa môi trường qua 3 địa điểm thực nghiệm: (a) Độ trễ Mean, Median và Phân vị P95 (ms); (b) Thông lượng Goodput trung bình (kbps).
]

#ieee-fig-2col("../plots/fig7_rssi_vs_latency.svg", width: 78%)[
  *Hình 9.* Phân tán độ trễ RTT theo chỉ số tín hiệu 3GPP `CSQ` phân nhóm theo từng trạm phát eNodeB (E3, Circle K, Phòng trọ) kèm dấu thoi biểu diễn Trung vị và khoảng tứ phân vị (IQR) nội trạm.
]

2. _Độ nhạy của HTTP trước điều kiện tại chỗ:_ Tại Circle K (sóng mạnh nhất, $"RSSI" approx -51.1$ dBm), HTTP ổn định với $sigma = 31.37$ ms và không có gói nào vượt 1 s. Ở E3 và Phòng trọ, trung vị HTTP vẫn quanh 592–606 ms nhưng phần đuôi kéo dài rõ rệt ($sigma = 208.41$ ms ở E3; P95 = 873.80 ms, P99 = 1,252.92 ms và 29 gói > 1 s ở Phòng trọ). Do mỗi giao dịch HTTP gồm nhiều gói hơn và modem phải nhận đủ phản hồi (gồm cả JSON echo của `httpbin.org`) trước khi phát URC `+HTTPACTION`, các lần truyền lại TCP hoặc chờ lập lịch vô tuyến đều cộng dồn trực tiếp vào RTT.

== F. Đề xuất Lựa chọn Giao thức theo Ứng dụng

Từ các kết quả trên, Bảng IV gợi ý lựa chọn giao thức tầng ứng dụng cho một số lớp ứng dụng IoT chạy trên mạng 4G LTE Cat-1.

#block(breakable: false)[
  #align(center)[
    #v(2pt)
    #set par(first-line-indent: 0mm, justify: false, leading: 0.36em)
    #text(8pt)[BẢNG IV]\
    #text(8pt)[#smallcaps[Gợi Ý Lựa Chọn Giao Thức Cho Hệ Thống IoT 4G LTE Cat-1]]
    #v(2pt)
    #set text(7.2pt)
    #table(
      columns: (1.08fr, 0.68fr, 1.49fr),
      align: (col, row) => if row == 0 { center + horizon } else if col == 1 { center + horizon } else { left + horizon },
      inset: (x: 2.3pt, y: 1.7pt),
      stroke: none,
      table.hline(stroke: 1.0pt + black),
      table.header(
        [*Lớp ứng dụng / Ràng buộc*], [*Gợi ý*], [*Căn cứ từ thực nghiệm#super[\*]*]
      ),
      table.hline(stroke: 0.5pt + black),
      [Quan trắc chu kỳ ngắn #box[(1–60~s)], cảnh báo gần thời gian thực], [*MQTT QoS 1*], [RTT trung vị thấp hơn 2.18×, P95 ổn định (<~325~ms), tránh sụt Goodput.],
      [Nút cảm biến dùng pin, cần tiết kiệm cước 4G], [*MQTT QoS 1*], [Giảm \~75.3% byte tầng ứng dụng (ước tính lý thuyết), thời lượng phiên ngắn hơn \~2× (chưa đo trực tiếp dòng tiêu thụ).],
      [Thiết bị trong nhà (NLOS), trạm eNodeB đông tải], [*MQTT QoS 1*], [0 lần retry AT, $sigma = 9.58$ ms và không có gói >~0.5~s tại phòng trọ khi phiên ổn định (lưu ý hiệu ứng đầu phiên HTTP ở Mục III-C).],
      [Gửi rất thưa (1–2 lần/ngày), cập nhật firmware (FOTA)], [*HTTP POST*], [Không cần giữ kết nối Keep-Alive dài hạn; phù hợp truyền tệp lớn.],
      [Tích hợp nhanh REST API / Serverless có sẵn], [*HTTP POST*], [Đạt 100.0% PDR nếu chấp nhận RTT \~0.6~s và phần đuôi P95 \~0.9~s.],
      table.hline(stroke: 1.0pt + black)
    )
    #v(1.5pt)
    #align(left)[#text(7.0pt)[#super[\*]Gợi ý dựa trên phép đo bản rõ (không TLS) tới hai máy chủ công cộng khác nhau với thứ tự đo cố định; khi triển khai thực tế cần xét thêm chi phí TLS và hành vi keep-alive của máy khách HTTP.]]
    #v(2pt)
  ]
]

// ======================================================================================
= IV. KẾT LUẬN
// ======================================================================================

Nhóm đã dựng hệ đo trên phần cứng thật gồm ESP-WROOM-32 và modem 4G LTE Cat-1 SIMCom A7680C-LANS, thu thập 6,000 gói tại ba địa điểm đô thị ở Hà Nội (Tòa nhà E3, Circle K, Phòng trọ). Với bản tin cảm biến nhỏ (\~62 B) gửi liên tục trong cấu hình đo tới hai máy chủ công cộng hiện tại, cả HTTP và MQTT đều đạt 100.0% PDR (HTTP có 1 lần gửi lại, MQTT 0 lần). MQTT đạt RTT trung bình 278.49 ms (trung vị 274.53 ms) so với 616.61 ms (trung vị 597.42 ms) của HTTP, độ lệch chuẩn thấp hơn 5.78 lần (31.09 ms so với 179.59 ms), Goodput đạt 1.80 kbps so với 0.82 kbps và tiết kiệm khoảng 75.3% số byte tầng ứng dụng theo ước tính lý thuyết. Trong cùng một trạm phát, khi tín hiệu trên $-87$ dBm ($"CSQ" >= 13$), RTT của MQTT gần như không đổi theo cường độ sóng ($abs(r) <= 0.025$).

_Hạn chế và hướng phát triển:_ Phép đo mới dùng hai máy chủ công cộng tách biệt (`httpbin.org:80` và `broker.emqx.io:1883`), thứ tự đo cố định, ba khung giờ khác nhau, chạy bản rõ (không TLS), chưa bắt gói Wireshark và chưa đo trực tiếp công suất tiêu thụ. Hướng tiếp theo là dựng một máy chủ tự chủ dùng chung cho cả hai giao thức, hoán vị ngẫu nhiên thứ tự đo kèm loại bỏ các gói khởi động đầu phiên (warm-up), chuyển sang đọc cổng nối tiếp hướng sự kiện để xóa sai số lượng tử 10 ms, bắt gói Wireshark để đo số byte thực và số lần bắt tay TCP, trích xuất đầy đủ RSRP/RSRQ/SINR từ `AT+CPSI?`, đo năng lượng thực tế (mJ/gói) và mở rộng so sánh sang HTTP/1.1 keep-alive, CoAP/UDP và kết nối mã hóa TLS.

// ======================================================================================
= LỜI CẢM ƠN
// ======================================================================================

Nhóm tác giả trân trọng cảm ơn *ThS./TS. Lâm Sinh Công*, giảng viên học phần Mạng không dây, Khoa Điện tử Viễn thông, Trường Đại học Công nghệ – ĐHQGHN, đã hướng dẫn phương pháp luận và góp ý hoàn thiện quy trình đo kiểm thực nghiệm.

// ======================================================================================
= TÀI LIỆU THAM KHẢO
// ======================================================================================

#[
  #set par(first-line-indent: 0mm, hanging-indent: 4.5mm, leading: 0.38em, spacing: 0.36em)
  #set text(8pt)

  [1] A. Al-Fuqaha, M. Guizani, M. Mohammadi, M. Aledhari, and M. Ayyash, "Internet of Things: A Survey on Enabling Technologies, Protocols, and Applications," _IEEE Commun. Surveys Tuts._, vol. 17, no. 4, pp. 2347–2376, 4th Quart. 2015, doi: 10.1109/COMST.2015.2444095.

  [2] R. Fielding, M. Nottingham, and J. Reschke, Eds., _HTTP/1.1_, IETF RFC 9112, June 2022.

  [3] 3GPP, _Evolved Universal Terrestrial Radio Access (E-UTRA); Further Advancements for E-UTRA Physical Layer Aspects_, 3GPP TR 36.814, v9.0.0, Release 9, Mar. 2010.

  [4] A. Banks and R. Gupta, Eds., _MQTT Version 3.1.1_, OASIS Standard, Oct. 2014.

  [5] B. Mishra and A. Kertész, "The Use of MQTT in M2M and IoT Systems: A Survey," _IEEE Access_, vol. 8, pp. 201071–201086, 2020, doi: 10.1109/ACCESS.2020.3035849.

  [6] Y. Chen and T. Kunz, "Performance Evaluation of IoT Protocols Under a Constrained Wireless Access Network," in _Proc. Int. Conf. Sel. Topics Mobile Wireless Netw. (MoWNeT)_, Cairo, Egypt, Apr. 2016, pp. 1–7, doi: 10.1109/MoWNeT.2016.7496622.

  [7] P. Ferrari, A. Flammini, E. Sisinni, S. Rinaldi, D. Brandão, and M. S. Rocha, "Delay Estimation of Industrial IoT Applications Based on Messaging Protocols," _IEEE Trans. Instrum. Meas._, vol. 67, no. 9, pp. 2188–2199, Sept. 2018, doi: 10.1109/TIM.2018.2813798.

  [8] SIMCom Wireless Solutions, _A76XX Series AT Command Manual_, Version 1.06, Nov. 2021.

  [9] EMQ Technologies Inc., _Free Public MQTT Broker (broker.emqx.io)_, 2026. [Online]. Available: https://www.emqx.com/en/mqtt/public-mqtt-broker (accessed Nov. 2026).

  [10] 3GPP, _AT Command Set for User Equipment (UE)_, 3GPP TS 27.007, v17.7.0, Release 17, Oct. 2022.
]
