# 💻 Laptop Price Analysis — Chọn laptop nào để đáng tiền?

> Dự án Data Analyst · **Python (Pandas) → SQL Server → Power BI**
> Trình bày theo framework tư duy bài toán: **Câu hỏi → Issue Tree (MECE) → Dữ liệu → Làm sạch → Phân tích theo từng nhánh → Insight → Hành động**.
---
![Sales & Profit Performance](https://github.com/HungThanh726/SuperStore_BDA/blob/main/Sales%20%26%20Profit%20Performance.png)
---

## 0. Kết luận trước (tóm tắt 30 giây)

| Câu hỏi của bộ phận mua sắm | Câu trả lời ngắn |
|---|---|
| Thông số nào đi kèm **giá cao**? | **SSD 2 TB (+242%), Core i9 (+206%), RAM 32 GB (+167%), GPU rời (+40%)** so với giá trung bình chung. Trong hồi quy, GPU rời là yếu tố làm giá tăng nhiều nhất (+₹22,900). |
| Thông số nào **phổ biến nhất**? | **Core i5 · 16 GB RAM · 512 GB SSD · 15.6 inch · GPU tích hợp · Windows.** |
| Giá có **đi cùng Rating** không? | **Có, mức vừa–khá** (Pearson r = 0.56, Spearman ρ = 0.68). Nhưng giá cao chưa chắc Rating cao (Apple, Dell). |

---

## 1. Bài toán (Problem Framing)

| Câu hỏi | Trả lời |
|---|---|
| **Ai dùng kết quả?** | Bộ phận mua sắm cần chọn laptop cho nhân viên |
| **Họ đang phân vân gì?** | Chọn cấu hình nào, trả bao nhiêu tiền thì đáng |
| **Quyết định cần đưa ra** | Mua cấu hình nào cho từng nhóm nhân viên và mức ngân sách nào |
| **Thế nào là "xong"?** | Có số liệu và khuyến nghị mua hàng rõ ràng; người không biết kỹ thuật vẫn hiểu |

Ba khó khăn của họ:
1. Hàng trăm mẫu, **không biết cấu hình nào thật sự đắt** và đắt hơn bao nhiêu.
2. **Không rõ cấu hình nào phổ biến** để đặt mua số lượng lớn.
3. **Không biết trả giá cao hơn có đáng không** (giá có đi cùng điểm Rating hay không).

---

## 2. Issue Tree — bẻ bài toán thành các câu hỏi nhỏ

```
Câu hỏi gốc: "Nên mua laptop cấu hình nào để đáng tiền?"
│
├─ A. Thị trường giá như thế nào?
│     ├─ A1. Giá tổng thể và phân bố giá?             → SQL Q1, Q5
│     └─ A2. Thông số nào làm giá tăng?               → SQL Q4, Q9 + hồi quy (notebook)
│
├─ B. Cấu hình nào phổ biến, dễ mua?
│     ├─ B1. Brand nào nhiều mẫu nhất?                → SQL Q2
│     └─ B2. RAM, SSD, màn hình, CPU... phổ biến?     → SQL Q3
│
├─ C. Chất lượng (Rating) thế nào?
│     ├─ C1. Giá cao có Rating cao không?             → SQL Q6a + tương quan (notebook)
│     └─ C2. Brand / cấu hình nào Rating cao?         → SQL Q6b-d, Q7
│
└─ D. Gợi ý cụ thể theo ngân sách?                    → SQL Q8
```

**Kiểm tra MECE:** 4 nhánh (giá, phổ biến, chất lượng, gợi ý) bao phủ câu hỏi mua hàng. Có một chỗ chồng lấn có chủ đích: C1 vừa nói về giá vừa nói về Rating, đóng vai trò cầu nối giữa nhánh A và C.

Các phép chia nhóm trong dữ liệu cũng kiểm tra MECE bằng cách cộng lại đúng 920 laptop:

| Cách chia | Các nhóm | Tổng |
|---|---|---|
| Phân khúc giá | 184 + 335 + 251 + 150 | 920 ✅ |
| Loại GPU | 570 (tích hợp) + 337 (rời) + 13 (không rõ) | 920 ✅ |

---

## 3. Hiểu dữ liệu (Inspect)

- **Nguồn:** `data/raw/laptop.csv` — 920 dòng × 12 cột, mỗi dòng là một mẫu laptop, không có dòng trùng lặp.
- **Tiền tệ:** INR (₹). Dự án **không quy đổi** sang VND.
- Phân phối giá lệch phải: trung bình **₹85,053**, trung vị **₹64,990**, từ ₹8,000 đến ₹599,990.

| Cột | Ý nghĩa | Vấn đề phát hiện (`laptop_process.ipynb`) |
|---|---|---|
| `Unnamed: 0` | Số thứ tự dòng | Chỉ là chỉ mục |
| `Model` | Tên laptop kèm cấu hình tóm tắt | 920 giá trị duy nhất |
| `Price` | Giá dạng văn bản (`₹1,02,990`) | Chưa tính toán được, cần bỏ `₹` và dấu phẩy |
| `Rating` | Điểm đánh giá | Thiếu **152** giá trị (16.52%); trung bình 61.76, từ 50 đến 79 |
| `Generation`, `Core` | CPU và số nhân | 176 và 40 giá trị khác nhau |
| `Ram` | RAM kèm loại | 56 giá trị khác nhau (`16 GB DDR4 RAM`, `16 GB LPDDR5 RAM`...) |
| `SSD` | Ổ lưu trữ | Có dòng chứa `Hard Disk`, tên card đồ họa hoặc hệ điều hành (lệch cột) |
| `Display` | Màn hình | 1 giá trị thiếu; có dòng chứa `Windows 11 OS` (lệch cột) |
| `Graphics` | Card đồ họa | 145 giá trị khác nhau; một số dòng chứa dung lượng ổ cứng hoặc kích thước màn hình |
| `OS` | Hệ điều hành | 1 giá trị thiếu; có dòng chứa `Backlit Keyboard`, `2 Year Warranty` |
| `Warranty` | Bảo hành | 5 giá trị thiếu; có dòng chứa `Backlit Keyboard`, `USB 3.0 Ports` |

---

## 4. Làm sạch (Clean) và bài học 5 Whys

### 4.1 Quy tắc làm sạch (`sql/Data_cleaning.sql`)

| Cột | Hành động | Cách xử lý |
|---|---|---|
| `Price` → `Price_INR` | Chuyển đổi | Bỏ `₹` và dấu phẩy, chuyển sang số |
| `Rating` | Giữ NULL | Chuyển sang số; thiếu thì để NULL, không điền số trung bình |
| `Ram` → `RAM`, `RAM_Type` | Cắt gọn | Chỉ giữ 8 / 16 / 32 / 64 GB; tách riêng DDR4 / DDR5 |
| `SSD` → `SSD_GB` | Cắt gọn | Chỉ giữ 128 / 256 / 512 GB và 1 / 2 / 4 TB (quy ra GB) |
| `Display` | Đặt NULL nếu sai loại | Phải có cả inch và pixel |
| `Graphics` | Đặt NULL nếu sai loại | Giữ giá trị chứa RTX / AMD / NVIDIA / Intel / GPU / Mali / Iris / Apple; loại dòng lệch cột dạng `512 GB SSD` |
| `Core`, `OS`, `Warranty` | Đặt NULL nếu sai loại | Chỉ giữ giá trị đúng loại (chứa `Core`, `OS`, `Year Warranty`) |
| Ký tự đặc biệt | Chuẩn hóa | Đổi khoảng trắng mỏng / không ngắt thành khoảng trắng thường, xóa ký tự ẩn |

**Nguyên tắc:** không bịa dữ liệu (thiếu thì NULL), mỗi quy tắc lọc phải có lý do, làm trên bản sao (`Laptop_Raw` giữ nguyên, kết quả ghi vào `Laptop_Cleaned`).

### 4.2 Kiểm tra sau khi clean

| Kiểm tra | Kết quả |
|---|---|
| Số dòng trước và sau | 920 = 920 |
| Số NULL (RAM / SSD / Display / Graphics / OS / Warranty / Rating) | 33 / 14 / 14 / 13 / 17 / 24 / 152 |

### 4.3 Bài học 5 Whys: Graphics bị mất nhầm

**Hiện tượng:** quy tắc `Graphics LIKE '[0-9]%GB%' → NULL` làm 340 dòng mất Graphics, trong đó **335 là card rời thật** (ví dụ `4 GB NVIDIA GeForce RTX 2050`), chỉ 5 dòng là dữ liệu lệch cột (`512 GB SSD`).

| # | Tại sao? | Bằng chứng |
|---|---|---|
| 1 | Vì sao laptop RTX mất Graphics? | Quy tắc "số + GB → NULL" đã bắt chúng |
| 2 | Vì sao bắt nhầm? | `4 GB NVIDIA...` và `512 GB SSD` cùng bắt đầu bằng "số + GB" |
| 3 | Vì sao điều kiện quá rộng? | Chưa phân biệt "GB của ổ SSD" với "GB của card" |
| 4 | Vì sao không phát hiện sớm? | Chưa đếm lại số dòng bị loại sau khi clean |
| 5 | Vì sao thiếu bước đó? | Quy trình chưa có bước "kiểm tra sau clean" |

**Nguyên nhân gốc:** thiếu bước kiểm tra sau clean.
**Hành động:** sửa điều kiện thành `LIKE '[0-9]%GB%SSD%'` (chỉ loại đúng 5 dòng lệch cột) và luôn đếm NULL, xem `value_counts()` sau mỗi lần clean.

### 4.4 Giới hạn dữ liệu sau khi clean
- Dataset là một lần chụp (snapshot), **không có cột thời gian** → không phân tích xu hướng theo thời gian.
- Rating không có mô tả thang điểm → chỉ so sánh tương đối giữa các laptop.
- RAM chỉ giữ 8 / 16 / 32 / 64 GB: **33 laptop** có RAM = NULL, trong đó 27 laptop có RAM thật nhưng ngoài danh sách (4, 12, 18, 36, 48 GB…) và 6 dòng lệch cột.
- SSD chỉ giữ 128 / 256 / 512 GB và 1 / 2 / 4 TB: **14 laptop** có SSD = NULL (7 laptop SSD/ổ cứng 32–64 GB và 7 dòng lệch cột). **11 laptop dùng ổ cứng HDD** (128 GB và 1 TB) vẫn được tính là SSD vì dữ liệu chỉ giữ phần dung lượng.
- Phân tích RAM, SSD, màn hình chỉ dùng các laptop có giá trị đó (dòng NULL bị bỏ khỏi phép tính, không điền thay thế).

---

## 5. Phân tích theo từng nhánh của Issue Tree

> Số liệu tính trên 920 laptop. Rating chỉ tính trên 768 laptop có Rating.

### Nhánh A — Thị trường giá

#### A1. Giá tổng thể và phân bố giá (SQL Q1, Q5)
- **920 laptop, 30 thương hiệu.** Giá trung bình ₹85,053, trung vị ₹64,990 → giá **lệch phải**.
- Có **24 laptop** giá cao bất thường (lớn hơn trung bình + 3 độ lệch chuẩn, tức hơn ~₹294K), đắt nhất là MSI Titan 18 HX (₹599,990).

**Metric Tree: giá trung bình = Σ (tỷ trọng phân khúc × giá trung bình của phân khúc)**

| Phân khúc | Số laptop | Tỷ trọng | Giá TB | Đóng góp vào giá TB chung | % đóng góp | Rating TB | RAM TB | % GPU rời |
|---|---|---|---|---|---|---|---|---|
| Budget (< ₹40K) | 184 | 20.0% | ₹30,314 | 6,063 | 7.1% | 53.9 | 9.3 GB | 0.0% |
| Mid-range (₹40–70K) | 335 | 36.4% | ₹55,762 | 20,305 | 23.9% | 59.5 | 12.9 GB | 33.4% |
| Premium (₹70–120K) | 251 | 27.3% | ₹90,259 | 24,625 | 29.0% | 65.2 | 15.6 GB | 49.4% |
| Flagship (≥ ₹120K) | 150 | 16.3% | ₹208,904 | 34,060 | **40.0%** | 69.3 | 23.5 GB | 67.3% |
| **Tổng** | 920 | 100% | | **85,053** | 100% | | | |

→ **Flagship chỉ chiếm 16.3% số laptop nhưng tạo ra 40% giá trung bình**, đó là lý do giá trung bình cao hơn trung vị. Mid-range là phân khúc đông nhất (36.4%).
→ Flagship chỉ có **95/150** laptop có Rating, cỡ mẫu nhỏ hơn các nhóm khác.

#### A2. Thông số nào làm giá tăng? (SQL Q4, Q9 + hồi quy)

Chỉ xét nhóm ≥ 10 laptop. Chênh lệch tính so với giá trung bình chung ₹85,053.

| Thông số | Giá trung bình | Chênh so với giá chung |
|---|---|---|
| SSD **2 TB** | ₹290,709 | **+241.8%** |
| CPU **Core i9** | ₹260,391 | **+206.2%** |
| RAM **32 GB** | ₹226,941 | **+166.8%** |
| CPU **Apple M-series** | ₹189,581 | +122.9% |
| CPU **Core Ultra** | ₹146,211 | +71.9% |
| SSD 1 TB | ₹135,997 | +59.9% |
| RAM **DDR5** | ₹119,484 | +40.5% |
| GPU **rời** | ₹118,626 | +39.5% |
| Laptop **Gaming** | ₹111,526 | +31.1% |
| GPU **tích hợp** | ₹64,316 | −24.4% |
| RAM 8 GB | ₹47,487 | −44.2% |
| CPU Core i3 | ₹37,354 | −56.1% |

- Giá tăng rất mạnh ở **SSD ≥ 1 TB, RAM 32 GB, Core i9** và **GPU rời**.
- RAM DDR5 đắt hơn DDR4 (₹55,233) nhiều, nhưng một phần vì DDR5 thường đi cùng CPU và GPU đời mới, nên không thể kết luận riêng loại RAM làm giá tăng.
- Laptop Gaming có **94.7%** là GPU rời (laptop thường: 13.3%), đắt hơn laptop thường khoảng **₹37,000** (₹111,526 so với ₹74,399).
- Màn hình lớn đắt hơn rõ rệt (16 inch: ₹145,238; 17.3 inch: ₹148,811), một phần vì thường đi kèm cấu hình mạnh.

**Cây yếu tố tác động (hồi quy tuyến tính đơn giản, giá gốc, không log, 885 laptop có đủ RAM và SSD)** — chi tiết trong `notebooks/laptop_statistics.ipynb`:

```
Giá laptop (nghìn ₹) = số bù (-32.8)
                     + RAM     × 4.8    (mỗi 1 GB)
                     + SSD     × 5.9    (mỗi 100 GB)
                     + GPU rời × 22.9   (có = 1)            → R² = 0.66
```

| Yếu tố | Hệ số (nghìn INR) | Ý nghĩa |
|---|---|---|
| RAM | **+4.8** | Thêm 1 GB RAM, giá tăng khoảng ₹4,800 |
| SSD | **+5.9** | Thêm 100 GB SSD, giá tăng khoảng ₹5,900 |
| GPU rời | **+22.9** | Có GPU rời, giá tăng khoảng ₹22,900 |

- Cả 3 hệ số đều có p-value < 0.001. **R² = 0.66**: ba yếu tố này giải thích khoảng 2/3 sự khác biệt về giá.
- **Giới hạn:** mô hình giả định mỗi GB RAM luôn thêm cùng một số tiền; chưa có CPU và thương hiệu; RAM và SSD tăng cùng nhau (tương quan 0.65) nên từng hệ số chỉ mang tính tham khảo; mô hình dự đoán kém ở nhóm laptop rẻ. Đây là mối liên hệ, không chứng minh nhân quả.

**5 Whys cho câu hỏi "Vì sao giá trung bình (₹85,053) cao hơn trung vị (₹64,990)?"**

| # | Tại sao? | Bằng chứng |
|---|---|---|
| 1 | Vì sao trung bình cao hơn trung vị? | Có nhóm laptop giá rất cao: 24 laptop vượt ~₹294K (Q10) |
| 2 | Vì sao nhóm này ảnh hưởng nhiều? | Flagship chiếm 16.3% số laptop nhưng 40% giá trung bình (Metric Tree ở A1) |
| 3 | Vì sao Flagship đắt như vậy? | RAM trung bình 23.5 GB và 67.3% có GPU rời (Q5) |
| 4 | Vì sao cấu hình đó làm giá tăng? | Hồi quy: GPU rời +22.9, SSD +5.9 mỗi 100 GB, RAM +4.8 mỗi GB |

**Kết luận:** phân phối giá lệch phải vì nhóm cấu hình cao cấp → báo cáo giá bằng trung vị hoặc theo từng phân khúc.

### Nhánh B — Cấu hình phổ biến

#### B1. Thương hiệu (SQL Q2)
**Lenovo (23.6%), HP (19.2%), ASUS (14.3%), Dell (10.5%), MSI (10.4%)** chiếm khoảng 78% số laptop.

#### B2. Thông số phổ biến (SQL Q3)

| Thông số | Phổ biến nhất | Tỷ trọng |
|---|---|---|
| RAM | 16 GB (kế tiếp 8 GB: 34.7%) | **57.7%** |
| SSD | 512 GB (kế tiếp 1 TB: 24.4%) | **68.3%** |
| Màn hình | 15.6 inch (kế tiếp 14 inch: 23.1%) | **48.3%** |
| CPU | Intel Core i5 (kế tiếp Core i7: 17.0%) | **30.7%** |
| GPU | Tích hợp (GPU rời: 36.6%) | **62.0%** |
| Hệ điều hành | Windows | **93.2%** |

→ "Laptop điển hình": **Core i5 · 16 GB RAM · 512 GB SSD · 15.6 inch · GPU tích hợp · Windows**. Về loại RAM, DDR4 chiếm 56.7% và DDR5 chiếm 43.3%.

### Nhánh C — Chất lượng (Rating)

#### C1. Giá có đi cùng Rating không? (SQL Q6a + notebook)
- **Có, mức vừa–khá:** Pearson **r = 0.56**, Spearman **ρ = 0.68** (n = 768, tính trong `notebooks/laptop_statistics.ipynb`). Với Pearson, giá chỉ giải thích khoảng **32%** sự khác biệt về Rating (r² ≈ 0.32).
- Rating trung bình tăng theo phân khúc giá: **53.9 → 59.5 → 65.2 → 69.3**.

#### C2. Brand và cấu hình nào Rating cao? (SQL Q6b-d, Q7)
- **Apple**: giá trung bình ₹189,581 nhưng Rating chỉ **56.8** (14 laptop có Rating).
- **Dell**: ₹98,144 với Rating **59.6**, thấp hơn ASUS (62.4) dù ASUS rẻ hơn (₹69,737).
- **MSI** có Rating cao nhất (**66.6**) ở mức giá ₹129,318.
- **ASUS** đạt Rating 62.4 (cao hơn trung bình chung 61.76) ở mức giá thấp hơn giá chung; **Acer** là brand rẻ nhất trong nhóm brand lớn (₹58,092) với Rating 59.9.
- Rating cao hơn ở laptop cấu hình mạnh: RAM 32 GB **72.3** (RAM 8 GB: 56.7), SSD 1 TB **66.7** (SSD 256 GB: 53.3), GPU rời **67.5** (GPU tích hợp: 58.3), laptop Gaming **67.6** (laptop thường: 59.3).

**Điểm dừng của 5 Whys:** Rating thấp đi cùng cấu hình yếu, nhưng dataset không cho biết Rating đo điều gì nên **không kết luận được nguyên nhân**. Đây là giả thuyết cần kiểm chứng với nguồn dữ liệu.

### Nhánh D — Gợi ý theo ngân sách (SQL Q8)
Câu Q8 lấy top 5 laptop có Rating cao nhất trong một phân khúc; đổi số phân khúc trong `WHERE` (1 = Budget, 2 = Mid-range, 3 = Premium, 4 = Flagship) để xem nhóm khác.

---

## 6. Từ insight đến hành động (Quan sát → So sánh → Ý nghĩa → Hành động)

| # | Quan sát | So sánh | Ý nghĩa | Hành động |
|---|---|---|---|---|
| 1 | Core i5, 16 GB RAM, 512 GB SSD, 15.6 inch là cấu hình phổ biến nhất (30.7% / 57.7% / 68.3% / 48.3%) | Giá trung bình Core i5 là ₹63,919 và Ryzen 5 là ₹54,642, thấp hơn mức chung ₹85,053 | Nhiều lựa chọn, giá dưới mức chung | **Mua số lượng lớn cho văn phòng** theo cấu hình Core i5 / Ryzen 5 · 16 GB · 512 GB · 15.6 inch |
| 2 | Mid-range (₹40–70K) có 335 mẫu, Rating trung bình 59.5 | Premium có Rating 65.2, Budget có 53.9 | Mid-range đông lựa chọn nhất; nâng lên Premium thì Rating tăng rõ | **Ưu tiên Mid-range khi ngân sách có hạn**; muốn Rating cao hơn thì nâng lên Premium thay vì chọn Budget |
| 3 | SSD 2 TB +242%, Core i9 +206%, RAM 32 GB +167%, GPU rời +40% so với giá chung | Hồi quy: GPU rời +₹22,900 là yếu tố làm giá tăng nhiều nhất | Các cấu hình này đắt gấp 1.4 đến hơn 3 lần giá chung | **Chỉ trả giá premium khi công việc cần** (đồ họa, dựng phim, gaming); văn phòng chọn GPU tích hợp |
| 4 | Pearson r = 0.56; Apple giá ₹189,581 nhưng Rating 56.8; Dell ₹98,144 nhưng Rating 59.6 | Giá chỉ giải thích khoảng 32% sự khác biệt về Rating | Còn nhiều laptop giá cao nhưng Rating không cao | **Không dùng giá làm thước đo chất lượng duy nhất**; so Rating giữa các mẫu cùng phân khúc (Q8) |
| 5 | 24 laptop giá cao bất thường; Flagship tạo 40% giá trung bình | Giá trung bình ₹85,053 so với trung vị ₹64,990 | Giá trung bình bị kéo lệch bởi nhóm siêu cao cấp | **Báo cáo giá bằng trung vị hoặc theo từng phân khúc**; xem riêng nhóm outlier |
| 6 | 152 laptop thiếu Rating; RAM/SSD bị loại 33 và 14 dòng; 11 laptop HDD tính là SSD | Rating thiếu 16.5% | Kết luận về Rating chỉ dựa trên 768 laptop | **Cải thiện dữ liệu:** bổ sung Rating, ghi rõ thang điểm, sửa dòng lệch cột, giữ RAM 4 / 12 / 18 / 36 / 48 GB, tách riêng SSD / HDD |

---

## 7. Framework không áp dụng

| Framework | Lý do không dùng cho dataset này |
|---|---|
| **AARRR** | Cần dữ liệu hành vi người dùng theo thời gian; dataset laptop chỉ là danh sách sản phẩm |
| **RFM** | Cần mã khách hàng, ngày mua và số tiền; dataset laptop không có giao dịch |

Chi tiết cách áp dụng 5 framework (MECE, Issue Tree & Metric Tree, 5 Whys, AARRR, RFM) nằm trong `docs/Analysis_Framework.md`.

---

## 8. Công cụ và cấu trúc project

| Công cụ | Dùng để |
|---|---|
| **Python (Pandas, SciPy, statsmodels, Jupyter)** | Inspect & profiling dữ liệu thô; kiểm tra thống kê (tương quan, hồi quy tuyến tính đơn giản) |
| **SQL Server / SSMS (T-SQL)** | Cleaning (`SELECT INTO`, `TRY_CONVERT`, `CASE`), view phân tích, câu hỏi kinh doanh (`GROUP BY`, `HAVING`, `TOP`, subquery) |
| **Power BI Desktop** | Dashboard 2 trang, DAX measures |
| **Git / GitHub** | Quản lý và công bố project |

```
Laptop-price-analysis/
├── README.md
├── data/
│   ├── raw/
│   │   └── laptop.csv                    # dữ liệu gốc (920 dòng)
│   └── processed/
│       ├── laptop_cleaned.csv            # xuất từ dbo.Laptop_Cleaned  (Data_cleaning.sql)
│       └── laptop_analysis.csv           # xuất từ vw_Laptop_Analysis (nguồn cho Power BI và notebook thống kê)
├── notebooks/
│   ├── laptop_process.ipynb              # BƯỚC 1: inspect & profiling
│   └── laptop_statistics.ipynb           # BƯỚC 4: tương quan + hồi quy tuyến tính
├── sql/
│   ├── Data_cleaning.sql                 # BƯỚC 2: cleaning + xuất CSV
│   └── Business_Questions.sql            # BƯỚC 3: 1 view + 10 câu hỏi kinh doanh
├── docs/
│   ├── Analysis_Framework.md             # framework tư duy: MECE, Issue/Metric Tree, 5 Whys, AARRR, RFM
│   └── BI_Visual_Guide.md                # BƯỚC 5: hướng dẫn dựng dashboard Power BI
└── images/                               # ảnh chụp dashboard (thêm sau khi dựng xong)
```

| Bước | Việc làm | File |
|---|---|---|
| 1 | Inspect: cấu trúc, thiếu dữ liệu, trùng lặp, giá trị lệch cột | `notebooks/laptop_process.ipynb` |
| 2 | Clean bằng SQL, xuất CSV | `sql/Data_cleaning.sql` |
| 3 | Trả lời câu hỏi kinh doanh bằng SQL | `sql/Business_Questions.sql` |
| 4 | Kiểm tra thống kê | `notebooks/laptop_statistics.ipynb` |
| 5 | Dashboard Power BI | `docs/BI_Visual_Guide.md` |

---

## 9. How to Run

**Yêu cầu:** SQL Server 2017 trở lên + SSMS (script cleaning dùng `TRIM`), Python 3.9+ (pandas, scipy, statsmodels, matplotlib, jupyter), Power BI Desktop.

1. **Inspect (Python):** mở `notebooks/laptop_process.ipynb`, sửa đường dẫn `pd.read_csv(...)` trỏ tới `data/raw/laptop.csv`, chạy toàn bộ.
2. **Nạp dữ liệu thô vào SQL Server** — tạo bảng `dbo.Laptop_Raw` với **mọi cột là NVARCHAR** và đúng tên cột `Unnamed_0, Model, Price, Rating, Generation, Core, Ram, SSD, Display, Graphics, OS, Warranty`:
   ```sql
   CREATE TABLE dbo.Laptop_Raw (
       Unnamed_0 NVARCHAR(20),  Model NVARCHAR(300),   Price NVARCHAR(50),
       Rating NVARCHAR(20),     Generation NVARCHAR(200), Core NVARCHAR(200),
       Ram NVARCHAR(200),       SSD NVARCHAR(200),     [Display] NVARCHAR(300),
       Graphics NVARCHAR(300),  OS NVARCHAR(200),      Warranty NVARCHAR(200)
   );

   BULK INSERT dbo.Laptop_Raw
   FROM 'D:\Laptop-price-analysis\data\raw\laptop.csv'      -- đổi lại đường dẫn
   WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIRSTROW = 2,
         CODEPAGE = '65001', ROWTERMINATOR = '0x0a');
   ```
   (Hoặc dùng SSMS: *Tasks → Import Flat File*, đặt tên cột như trên và kiểu NVARCHAR.)
3. **Cleaning + xuất CSV:** chạy `sql/Data_cleaning.sql`, rồi xuất `laptop_cleaned.csv` bằng câu `SELECT` ở cuối file (*Save Results As…*).
4. **Business questions:** chạy `sql/Business_Questions.sql` — chạy **Phần 0** (tạo view) trước, rồi lần lượt Q1 → Q10. Cuối file có câu `SELECT` để xuất `laptop_analysis.csv` vào `data/processed/`.
5. **Thống kê:** mở `notebooks/laptop_statistics.ipynb` và chạy toàn bộ (đọc `data/processed/laptop_analysis.csv`).
6. **Dashboard:** làm theo `docs/BI_Visual_Guide.md`. Lưu ảnh chụp vào `images/`.

**Đối chiếu kết quả sau khi chạy (để biết chạy đúng):**

| Kiểm tra | Kết quả đúng |
|---|---|
| `Raw_Rows` = `Cleaned_Rows` | 920 = 920 |
| Missing sau cleaning (RAM / SSD / Display / Graphics / OS / Warranty / Rating) | 33 / 14 / 14 / 13 / 17 / 24 / 152 |
| Q1: Total_Laptops / Brands / Avg price / Min / Max | 920 / 30 / ₹85,053 / ₹8,000 / ₹599,990 |
| Q1: Avg Rating / Rated / % thiếu | 61.76 / 768 / 16.52% |
| Q3e: GPU tích hợp / rời / không rõ | 570 / 337 / 13 |
| Q5: số laptop Budget / Mid / Premium / Flagship | 184 / 335 / 251 / 150 |
| Q10a: số laptop giá cao bất thường | 24 |
| Notebook thống kê: Pearson r / Spearman ρ | 0.563 / 0.680 |
| Notebook thống kê: hồi quy 3 biến (n = 885) | R² = 0.663 |

---

## Tác giả
**Nguyễn Hùng Thanh** — Business Data Analyst · Portfolio project
