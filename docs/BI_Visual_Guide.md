# Power BI Visual Guide — Laptop Price Analysis

> Hướng dẫn dựng dashboard Power BI cho project Laptop Price Analysis. Nội dung bám theo dữ liệu, câu hỏi kinh doanh và các kết quả đã ghi trong README/Business_Questions.sql của repository này.

## 1. Mục tiêu dashboard

**Câu hỏi chính:** “Nên mua laptop cấu hình nào để đáng tiền?”

**Người dùng báo cáo:** bộ phận mua sắm cần so sánh giá, cấu hình phổ biến, mức Rating và lựa chọn laptop theo ngân sách.

Dashboard cần giúp người xem trả lời bốn nhóm câu hỏi:

1. **Thị trường giá:** giá laptop phân bố ra sao và phân khúc nào có nhiều lựa chọn?
2. **Thương hiệu/cấu hình phổ biến:** brand, CPU, RAM, SSD, màn hình và GPU nào xuất hiện nhiều?
3. **Giá và cấu hình:** thông số nào thường đi kèm mức giá cao?
4. **Giá và Rating:** giá cao có thường đi cùng Rating cao không, và nên xem những mẫu nào trong một phân khúc?

Không biến dashboard thành báo cáo bán hàng: dataset là danh sách sản phẩm, không có giao dịch, khách hàng hay thời gian.

## 2. Cấu trúc báo cáo đề xuất

Tạo **2 trang 16:9**. Mỗi trang có một mục tiêu riêng, không nhồi tất cả biểu đồ vào một màn hình.

| Trang | Tên | Mục tiêu |
|---|---|---|
| 1 | Market Overview | Tổng quan số lượng, giá, phân khúc và thương hiệu |
| 2 | Configuration & Value | So sánh cấu hình, GPU, Rating và gợi ý theo ngân sách |

Giữ cùng header, màu sắc, font, khoảng cách, cách đặt slicer và định dạng tiền tệ ở cả hai trang.

## 3. Nạp dữ liệu và chuẩn bị model

### 3.1 Nguồn dữ liệu nên dùng

Dùng dữ liệu đã làm sạch và bổ sung các cột phân tích từ view **`dbo.vw_Laptop_Analysis`**, không dùng file raw để dựng visual.

Trong SQL Server:
1. Chạy phần tạo view ở đầu `Business_Questions.sql`.
2. Chạy câu SELECT xuất dữ liệu ở cuối file.
3. Lưu kết quả thành `laptop_analysis.csv` trong thư mục `data/processed/` theo cấu trúc project.

Trong Power BI Desktop:
1. Chọn **Home → Get data → Text/CSV**.
2. Chọn `laptop_analysis.csv`.
3. Chọn **Transform Data** để kiểm tra kiểu dữ liệu.
4. Đổi tên query/table thành **Laptop** rồi **Close & Apply**.

Nếu kết nối trực tiếp SQL Server thay vì CSV, chọn view `dbo.vw_Laptop_Analysis` và giữ cùng tên bảng trong Power BI là `Laptop`.

### 3.2 Kiểu dữ liệu

| Cột | Kiểu dữ liệu Power BI | Thiết lập |
|---|---|---|
| `Model`, `Brand`, `CPU_Family`, `RAM_Type`, `GPU_Type`, `OS_Group`, `Price_Segment` | Text | Không summarize |
| `Price_INR` | Whole number hoặc Decimal number | Định dạng tiền INR, không đổi sang VND |
| `RAM_GB`, `SSD_Size_GB`, `Warranty_Years`, `Price_Segment_No`, `Is_Gaming` | Whole number | Không summarize khi dùng làm slicer/axis |
| `Screen_Inch`, `Rating` | Decimal number | Rating để trống nếu nguồn là NULL |
| `Unnamed_0` | Whole number | Chỉ mục nguồn; không cần đưa lên dashboard |

### 3.3 Sắp xếp phân khúc giá đúng thứ tự

Power BI có thể sắp xếp tên phân khúc theo alphabet. Để giữ thứ tự Budget → Mid-range → Premium → Flagship:

1. Chọn cột `Price_Segment` trong Data view.
2. Chọn **Column tools → Sort by column → Price_Segment_No**.
3. Trên visual, chọn sắp xếp tăng dần theo `Price_Segment_No` nếu cần.

### 3.4 Những kiểm tra phải đạt trước khi thiết kế

| Chỉ số kiểm tra | Kết quả tham chiếu |
|---|---:|
| Total laptops | 920 |
| Total brands | 30 |
| Average price | ₹85,053 |
| Median price | ₹64,990 |
| Min / Max price | ₹8,000 / ₹599,990 |
| Rated laptops | 768 |
| Missing Rating | 152 (16.52%) |
| Average Rating | 61.76 |
| Budget / Mid-range / Premium / Flagship | 184 / 335 / 251 / 150 |
| Integrated / Dedicated / Unknown GPU | 570 / 337 / 13 |

Nếu kết quả không khớp, kiểm tra lại nguồn dữ liệu, bộ lọc đang bật, kiểu dữ liệu và việc import đúng file phân tích hay chưa.

## 4. Design system — thiết kế nhất quán

Repository tham khảo nhấn mạnh ba điểm hữu ích: bố cục dashboard hoàn chỉnh, visual native có tương tác, và theme JSON để chuẩn hóa màu sắc. Áp dụng các nguyên tắc đó cho project này theo một phong cách gọn, hiện đại và dễ đọc.

### 4.1 Canvas và khoảng cách

- Canvas: **16:9**, có thể dùng kích thước 1280 × 720 làm khung thiết kế tham chiếu.
- Page background: `#F4F7FA`; visual/card background: trắng `#FFFFFF`.
- Lề ngoài: khoảng 24 px; khoảng cách giữa visual: 12–16 px.
- Dùng lưới thẳng hàng; các KPI card có cùng chiều cao và khoảng đệm.
- Chừa khoảng trắng giữa các nhóm; không đặt quá nhiều đường viền hoặc bóng đổ.

### 4.2 Bảng màu đề xuất

| Vai trò | Màu | Dùng cho |
|---|---|---|
| Navy | `#17324D` | Header, tiêu đề, chữ chính |
| Teal | `#0F8B8D` | Màu nhấn chính, KPI quan trọng |
| Blue | `#4D7EA8` | Chuỗi dữ liệu thứ hai, biểu đồ so sánh |
| Light blue | `#93B7D1` | Dữ liệu phụ |
| Orange | `#F4A261` | Nhấn Flagship, outlier hoặc điểm cần chú ý |
| Red | `#D96C5F` | Chỉ dùng cho cảnh báo |
| Slate | `#64748B` | Nhãn, chú thích, trục |
| Background | `#F4F7FA` | Nền trang |

Không dùng tất cả màu cùng lúc. Mỗi biểu đồ nên có một màu chính; chỉ dùng màu nhấn khi có ý nghĩa. Ví dụ, màu cam dùng để nhận diện nhóm Flagship, không dùng màu ngẫu nhiên cho từng brand.

### 4.3 Typography

- Font đề xuất: **Segoe UI**.
- Tiêu đề trang: 24–28 pt, đậm.
- Tiêu đề visual: 12–14 pt, đậm vừa.
- Giá trị KPI: 22–28 pt.
- Nhãn trục/chú thích: 9–11 pt; tránh nhỏ hơn mức có thể đọc khi trình chiếu.
- Dùng cùng kiểu viết cho tiêu đề và cùng quy tắc dấu phân cách số.

### 4.4 Theme

Import file theme đi kèm repository:

**View → Themes → Browse for themes → chọn `powerbi/Laptop_Price_Theme.json`.**

Sau khi apply theme, kiểm tra lại màu từng visual. Theme đặt bảng màu nền; một số biểu đồ (đặc biệt Price Segment) vẫn nên được format thủ công theo ý nghĩa nghiệp vụ.

## 5. Trang 1 — Market Overview

**Câu hỏi trang:** Thị trường trong dataset có bao nhiêu mẫu, giá nằm ở đâu và thương hiệu nào chiếm nhiều lựa chọn?

### 5.1 Bố cục

| Vị trí | Thành phần | Nội dung |
|---|---|---|
| Trên cùng | Header | `Laptop Price Analysis` + phụ đề “Market Overview” |
| Dưới header | Slicer | `Price_Segment`, `Brand` |
| Hàng KPI | 4–5 Card | Total Laptops, Total Brands, Average Price, Median Price, Rating Coverage |
| Hàng biểu đồ | Clustered column | Số laptop theo `Price_Segment` |
| Hàng biểu đồ | Horizontal bar | Top 10 `Brand` theo số laptop |
| Hàng biểu đồ | Horizontal bar | Average Price theo `CPU_Family` |
| Góc dưới/phần ghi chú | Text/shape | Cấu hình phổ biến nhất |

### 5.2 Visual và field mapping

**A. KPI cards**
- Total Laptops → measure `Total Laptops`.
- Total Brands → `Total Brands`.
- Average Price → `Average Price (INR)`.
- Median Price → `Median Price (INR)`.
- Rating Coverage → `Rating Coverage %`.

Nên dùng Median Price vì phân phối giá lệch phải: giá trung bình ₹85,053 cao hơn trung vị ₹64,990. Có thể dùng 4 card nếu trang bị chật.

**B. Số laptop theo phân khúc giá**
- Visual: Clustered column chart.
- X-axis: `Price_Segment`.
- Y-axis: `Total Laptops`.
- Sort: `Price_Segment_No` tăng dần.
- Bật data labels; không cần legend vì chỉ có một measure.

**C. Top 10 brand theo số mẫu**
- Visual: Clustered bar chart.
- Y-axis: `Brand`.
- X-axis: `Total Laptops`.
- Visual-level filter: Top N = 10 theo `Total Laptops`.
- Sort giảm dần; data labels bật.

**D. Average Price theo CPU Family**
- Visual: Clustered bar chart.
- Y-axis: `CPU_Family`.
- X-axis: `Average Price (INR)`.
- Sort giảm dần theo giá trung bình.
- Chỉ diễn giải nhóm có ít nhất 10 laptop; không đưa ra kết luận mạnh từ nhóm có mẫu quá nhỏ.

**E. Popular configuration — callout**
Dùng text box nhỏ thay vì thêm sáu biểu đồ mini:

> **Cấu hình phổ biến:** Intel Core i5 · 16 GB RAM · 512 GB SSD · 15.6 inch · Integrated GPU · Windows.

Đây là cấu hình phổ biến trong dataset, không phải khuyến nghị phù hợp cho mọi nhu cầu.

## 6. Trang 2 — Configuration & Value

**Câu hỏi trang:** Cấu hình nào thường đi cùng mức giá cao, giá có đi cùng Rating không và nên xem mẫu nào trong ngân sách đã chọn?

### 6.1 Bố cục

| Vị trí | Thành phần | Nội dung |
|---|---|---|
| Trên cùng | Header | `Configuration & Value` |
| Dưới header | Slicer | `Price_Segment`, `CPU_Family`, `GPU_Type`, `Brand` |
| Trái trên | Matrix/Heatmap | Average Price theo RAM × SSD |
| Phải trên | Bar chart | Average Price theo GPU Type |
| Trái dưới | Scatter chart | Price vs Rating theo từng Model |
| Phải dưới | Table | Top 5 laptop theo Rating trong filter hiện tại |
| Footer | Note | Rating có 152 giá trị thiếu; kết quả Rating chỉ dựa trên mẫu có Rating |

### 6.2 Visual và field mapping

**A. Heatmap — Average Price theo RAM và SSD**
- Visual: Matrix.
- Rows: `RAM_GB`.
- Columns: `SSD_Size_GB`.
- Values: `Average Price (INR)`.
- Conditional formatting → Background color để làm nổi bật ô có giá cao.
- Giữ hàng/cột ở thứ tự số tăng dần.
- Các ô không có mẫu để trống, không điền 0.

**B. Average Price theo GPU Type**
- Visual: Clustered bar chart.
- Y-axis: `GPU_Type`.
- X-axis: `Average Price (INR)`.
- Giữ riêng nhóm `Unknown`; không gộp vào Integrated.
- Tooltip nên có `Total Laptops` và `Average Rating` để người xem biết cỡ mẫu.

**C. Scatter — Price vs Rating**
- Visual: Scatter chart.
- X-axis: `Price_INR` (Don’t summarize/giá theo từng Model).
- Y-axis: `Rating`.
- Details: `Model`.
- Legend: `GPU_Type`.
- Tooltips: `Brand`, `Price_INR`, `Rating`, `CPU_Family`, `RAM_GB`, `SSD_Size_GB`.
- Lọc bỏ Rating blank trên visual; ghi rõ chỉ có 768/920 laptop có Rating.
- Dùng trend line nếu phiên bản visual hỗ trợ và người xem cần xem xu hướng tổng quát. Không diễn giải tương quan thành quan hệ nhân quả.

**D. Top 5 laptop theo Rating**
- Visual: Table.
- Columns: `Model`, `Brand`, `Price_INR`, `Rating`, `CPU_Family`, `RAM_GB`, `SSD_Size_GB`, `GPU_Type`.
- Visual-level filter: `Rating` is not blank; dùng **Top N = 5** theo `Rating`.
- Sort `Rating` giảm dần; nếu Rating bằng nhau, ưu tiên `Price_INR` tăng dần.
- Slicer `Price_Segment` giúp xem các lựa chọn ở từng khoảng ngân sách.
- Gọi đây là “Top-rated models in selected segment”, không gọi là “best laptop” tuyệt đối vì Rating không có mô tả thang đo và không đại diện toàn bộ trải nghiệm mua hàng.

### 6.3 Decomposition Tree (nâng cao, tùy chọn)

Có thể thêm Decomposition Tree ở trang 2 hoặc thay một biểu đồ nếu muốn tăng khả năng khám phá:
- Analyze: `Average Price (INR)`.
- Explain by: `CPU_Family`, `RAM_GB`, `SSD_Size_GB`, `GPU_Type`, `Brand`, `RAM_Type`.
- Không dùng `Price_Segment` làm nhánh giải thích giá trung bình vì chính cột này được tạo từ `Price_INR`; điều đó làm kết quả trở nên hiển nhiên và dễ gây hiểu nhầm.
- Đọc kết quả là nhóm cấu hình **đi kèm** giá cao/thấp trong dataset, không phải bằng chứng nhân quả.

## 7. DAX measures

Các measure dùng tên bảng **`Laptop`**. Copy từng measure trong file `powerbi/Laptop_Price_Measures.dax` vào **Modeling → New measure**.

Các measure chính:
- `Total Laptops`
- `Total Brands`
- `Average Price (INR)`
- `Median Price (INR)`
- `Average Rating`
- `Rated Laptops`
- `Missing Ratings`
- `Rating Coverage %`
- `GPU Type Share %`

### Định dạng measure

- `Average Price (INR)`, `Median Price (INR)`, `Min Price (INR)`, `Max Price (INR)`: định dạng `₹#,##0`.
- Measure tỷ lệ: Percentage, 1 decimal place.
- `Average Rating`: 1 hoặc 2 decimal places.
- Count: whole number, thousand separator.

## 8. Tương tác và trải nghiệm người dùng

1. **Slicers:** dùng dropdown cho Brand/CPU nếu danh sách dài; dùng horizontal tile cho Price Segment nếu đủ không gian.
2. **Sync slicers:** nếu người xem chọn Price Segment ở trang 1, cân nhắc đồng bộ sang trang 2 bằng **View → Sync slicers**.
3. **Edit interactions:** kiểm tra biểu đồ nào nên filter/highlight visual khác; tránh để một chart làm mất dữ liệu nền không chủ ý.
4. **Reset filters:** thêm nút Reset bằng Bookmark nếu dùng nhiều slicer.
5. **Page navigation:** dùng nút điều hướng rõ ràng “Overview” và “Configuration & Value”; không dùng quá nhiều icon trang trí.
6. **Tooltips:** hiển thị Model, Brand, giá, cấu hình và Rating; tooltip phải bổ sung thông tin, không lặp lại toàn bộ tiêu đề.

## 9. Những lỗi diễn giải cần tránh

- **Không tạo line chart theo thời gian:** dataset là một snapshot, không có cột ngày/tháng.
- **Không đổi INR thành VND nếu chưa có tỷ giá và mục tiêu quy đổi:** giữ nguyên đơn vị ₹ trong toàn bộ report.
- **Không thay Rating NULL bằng 0 hoặc Rating trung bình:** 152 dòng thiếu Rating phải tiếp tục là blank.
- **Không gọi giá là nguyên nhân làm Rating tăng:** README ghi nhận Pearson r = 0.563 và Spearman ρ = 0.680; đây là mức liên hệ, không chứng minh nhân quả.
- **Không kết luận từ nhóm có rất ít mẫu:** khi so sánh giá theo cấu hình, dùng ngưỡng tối thiểu 10 laptop như logic trong SQL Q4.
- **Không dùng AARRR/RFM, doanh thu hoặc lợi nhuận:** dataset không có event, customer, transaction hay sales amount.

## 10. Checklist trước khi hoàn thành

- [ ] Đúng nguồn `vw_Laptop_Analysis` / `laptop_analysis.csv`.
- [ ] Row count = 920, Brand count = 30.
- [ ] Giá hiển thị INR (₹), không đổi đơn vị.
- [ ] Price Segment đúng thứ tự Budget → Mid-range → Premium → Flagship.
- [ ] Rating blank được giữ nguyên; Rating Coverage phản ánh 768/920.
- [ ] Có đủ hai trang và mục tiêu mỗi trang rõ ràng.
- [ ] Slicer và cross-filter hoạt động có chủ đích.
- [ ] Không có chart xu hướng theo thời gian.
- [ ] Tiêu đề chart nêu câu hỏi/ý nghĩa, không chỉ ghi tên cột.
- [ ] Kiểm tra dashboard ở chế độ Reading view và chụp ảnh vào thư mục `images/`.

## 11. Tài nguyên thiết kế tham khảo

Các link dưới đây dùng để học bố cục và kỹ thuật; hãy tùy biến theo câu hỏi và dataset Laptop, không bê nguyên dashboard của người khác.

- [Power BI Design Files — Full Dashboards](https://github.com/Dashboard-Design/Power-BI-Design-Files/tree/main/Full%20Dashboards): tham khảo cấu trúc trang và cách sắp xếp tổng thể.
- [Native Visuals — Decomposition Tree](https://github.com/Dashboard-Design/Power-BI-Design-Files/tree/main/Native%20Visuals/Decomposition%20Tree%20-%20Root-Cause%20Top-Bottom%20Visual): tham khảo phân tích phân rã theo nhiều chiều.
- [Native Visuals — TopN/BottomN Table](https://github.com/Dashboard-Design/Power-BI-Design-Files/tree/main/Native%20Visuals/Table%20-%20Dynamic%20TopN%20and%20BottomN%20Visual%20with%20Separator%20between%20two%20parts): tham khảo bảng xếp hạng.
- [Theme JSON Files](https://github.com/Dashboard-Design/Power-BI-Design-Files/tree/main/Theme%20.JSON%20Files): tham khảo cách chuẩn hóa màu sắc bằng theme.
- [Figma Dashboard Design Resources](https://github.com/Dashboard-Design/Power-BI-Design-Files/blob/main/Figma/README.md): workflow gợi ý là **Idea → Figma/Mockup → Power BI → Final Dashboard**.

**Nguồn thiết kế:** [Dashboard-Design/Power-BI-Design-Files](https://github.com/Dashboard-Design/Power-BI-Design-Files). Các màu trong theme đi kèm project này là palette riêng được tạo cho Laptop Price Analysis, không phải bản sao theme từ repository tham khảo.
