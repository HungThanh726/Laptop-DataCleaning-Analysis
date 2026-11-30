-- =====================================================================
-- Project : Laptop Price Analysis
-- File    : Business_Questions.sql  (BƯỚC 3 - SQL trả lời câu hỏi kinh doanh, mức Junior)
-- Input   : dbo.Laptop_Cleaned  (tạo bởi Data_cleaning.sql)
-- Cách chạy: 1) Chọn đúng database:  USE <TenDatabase>;
--            2) Chạy PHẦN 0 (tạo view) trước
--            3) Chạy từng câu Q1 -> Q10
-- Kỹ thuật dùng: SELECT, WHERE, GROUP BY, HAVING, ORDER BY, TOP, CASE WHEN,
--                COUNT / AVG / SUM, subquery đơn giản
-- Lưu ý   : Rating là điểm theo thang của nguồn dữ liệu (trong data: 50 -> 79),
--           dataset không mô tả thang điểm nên chỉ so sánh tương đối giữa các laptop.
--           Tiền tệ: INR (₹). Không quy đổi sang VND.
-- =====================================================================

-- USE <TenDatabase>;
-- GO


-- =====================================================================
-- PHẦN 0. VIEW vw_Laptop_Analysis
-- Mục tiêu: tạo thêm các cột số / nhóm (Brand, RAM_GB, phân khúc giá...)
--           từ bảng Laptop_Cleaned để dễ GROUP BY. Không sửa bảng gốc.
-- =====================================================================
CREATE OR ALTER VIEW dbo.vw_Laptop_Analysis
AS
SELECT
    Unnamed_0,
    Model,

    -- Brand: từ đầu tiên của tên Model (ví dụ "Lenovo V15 G4..." -> LENOVO)
    UPPER(LEFT(Model, CHARINDEX(' ', Model + ' ') - 1)) AS Brand,

    -- Gaming: tên model có chữ "Gaming"
    CASE WHEN UPPER(Model) LIKE '%GAMING%' THEN 1 ELSE 0 END AS Is_Gaming,

    -- Dòng CPU lấy từ cột Generation (CPU khác như Celeron, Pentium, ARM... gom vào Other)
    CASE
        WHEN UPPER(Generation) LIKE '%CORE ULTRA%' THEN 'Intel Core Ultra'
        WHEN UPPER(Generation) LIKE '%CORE I9%'    THEN 'Intel Core i9'
        WHEN UPPER(Generation) LIKE '%CORE I7%'    THEN 'Intel Core i7'
        WHEN UPPER(Generation) LIKE '%CORE I5%'    THEN 'Intel Core i5'
        WHEN UPPER(Generation) LIKE '%CORE I3%'    THEN 'Intel Core i3'
        WHEN UPPER(Generation) LIKE '%RYZEN 9%'    THEN 'AMD Ryzen 9'
        WHEN UPPER(Generation) LIKE '%RYZEN 7%'    THEN 'AMD Ryzen 7'
        WHEN UPPER(Generation) LIKE '%RYZEN 5%'    THEN 'AMD Ryzen 5'
        WHEN UPPER(Generation) LIKE '%RYZEN 3%'    THEN 'AMD Ryzen 3'
        WHEN UPPER(Generation) LIKE '%APPLE%'      THEN 'Apple M-series'
        ELSE 'Other'
    END AS CPU_Family,

    -- RAM_GB: "16 GB" -> 16
    TRY_CONVERT(INT, REPLACE(RAM, ' GB', '')) AS RAM_GB,
    RAM_Type,

    -- SSD_Size_GB: "512 GB" -> 512 ; "1024 GB" -> 1024
    TRY_CONVERT(INT, REPLACE(SSD_GB, ' GB', '')) AS SSD_Size_GB,

    -- Screen_Inch: "15.6 INCHES, 1920 X 1080 PIXELS" -> 15.6
    TRY_CONVERT(DECIMAL(4,1), LEFT([Display], CHARINDEX(' ', [Display] + ' ') - 1)) AS Screen_Inch,

    -- GPU rời (Dedicated): có RTX / GTX / NVIDIA / Radeon RX, hoặc bắt đầu bằng dung lượng VRAM ("4 GB ...")
    CASE
        WHEN Graphics IS NULL THEN 'Unknown'
        WHEN Graphics LIKE '[0-9]%GB%'
          OR Graphics LIKE '%RTX%'
          OR Graphics LIKE '%GTX%'
          OR Graphics LIKE '%NVIDIA%'
          OR Graphics LIKE '%RADEON RX%' THEN 'Dedicated'
        ELSE 'Integrated'
    END AS GPU_Type,

    CASE
        WHEN OS IS NULL         THEN 'Unknown'
        WHEN OS LIKE 'WINDOWS%' THEN 'Windows'
        WHEN OS LIKE 'MAC%'     THEN 'macOS'
        WHEN OS LIKE 'CHROME%'  THEN 'Chrome OS'
        WHEN OS LIKE 'DOS%'     THEN 'DOS'
        ELSE 'Other'
    END AS OS_Group,

    -- Warranty_Years: "1 YEAR WARRANTY" -> 1
    TRY_CONVERT(INT, LEFT(Warranty, 1)) AS Warranty_Years,

    Price_INR,
    Rating,

    -- Phân khúc giá (ngưỡng cố định, dễ giải thích)
    CASE
        WHEN Price_INR <  40000 THEN 'Budget (<40K)'
        WHEN Price_INR <  70000 THEN 'Mid-range (40-70K)'
        WHEN Price_INR < 120000 THEN 'Premium (70-120K)'
        ELSE 'Flagship (>=120K)'
    END AS Price_Segment,
    CASE
        WHEN Price_INR <  40000 THEN 1
        WHEN Price_INR <  70000 THEN 2
        WHEN Price_INR < 120000 THEN 3
        ELSE 4
    END AS Price_Segment_No

FROM dbo.Laptop_Cleaned;
GO


-- =====================================================================
-- Q1. Tổng quan thị trường laptop trong dataset
-- Câu hỏi : Có bao nhiêu laptop, giá trung bình là bao nhiêu, bao nhiêu laptop thiếu Rating?
-- Dùng cho: các thẻ KPI đầu trang dashboard
-- =====================================================================
SELECT
    COUNT(*)                   AS Total_Laptops,
    COUNT(DISTINCT Brand)      AS Total_Brands,
    ROUND(AVG(Price_INR), 0)   AS Avg_Price_INR,
    MIN(Price_INR)             AS Min_Price_INR,
    MAX(Price_INR)             AS Max_Price_INR,
    ROUND(AVG(Rating), 2)      AS Avg_Rating,
    COUNT(Rating)              AS Rated_Laptops,          -- COUNT(cột) chỉ đếm dòng không NULL
    CAST(100.0 * (COUNT(*) - COUNT(Rating)) / COUNT(*) AS DECIMAL(5,2)) AS Pct_Missing_Rating
FROM dbo.vw_Laptop_Analysis;


-- =====================================================================
-- Q2. Thương hiệu nào có nhiều laptop nhất và giá / Rating của họ ra sao?
-- Dùng cho: biểu đồ cột Top brand
-- Cách đọc: Share_Pct = tỷ trọng số laptop của brand trên tổng số laptop
-- =====================================================================
SELECT TOP 10
    Brand,
    COUNT(*)                 AS Laptops,
    CAST(100.0 * COUNT(*) / (SELECT COUNT(*) FROM dbo.vw_Laptop_Analysis) AS DECIMAL(5,1)) AS Share_Pct,
    ROUND(AVG(Price_INR), 0) AS Avg_Price_INR,
    COUNT(Rating)            AS Rated_Laptops,
    ROUND(AVG(Rating), 1)    AS Avg_Rating
FROM dbo.vw_Laptop_Analysis
GROUP BY Brand
ORDER BY Laptops DESC;


-- =====================================================================
-- Q3. Thông số nào PHỔ BIẾN nhất?   (câu hỏi insight số 2)
-- Mỗi thông số 1 câu: đếm số laptop theo từng giá trị, xếp từ nhiều đến ít
-- Share_Pct = tỷ trọng trên số laptop có thông tin đó (COUNT(cột) bỏ qua NULL)
-- =====================================================================

-- Q3a. RAM
SELECT
    RAM_GB,
    COUNT(*) AS Laptops,
    CAST(100.0 * COUNT(*) / (SELECT COUNT(RAM_GB) FROM dbo.vw_Laptop_Analysis) AS DECIMAL(5,1)) AS Share_Pct
FROM dbo.vw_Laptop_Analysis
WHERE RAM_GB IS NOT NULL
GROUP BY RAM_GB
ORDER BY Laptops DESC;

-- Q3b. SSD (GB)
SELECT
    SSD_Size_GB,
    COUNT(*) AS Laptops,
    CAST(100.0 * COUNT(*) / (SELECT COUNT(SSD_Size_GB) FROM dbo.vw_Laptop_Analysis) AS DECIMAL(5,1)) AS Share_Pct
FROM dbo.vw_Laptop_Analysis
WHERE SSD_Size_GB IS NOT NULL
GROUP BY SSD_Size_GB
ORDER BY Laptops DESC;

-- Q3c. Kích thước màn hình (inch)
SELECT
    Screen_Inch,
    COUNT(*) AS Laptops,
    CAST(100.0 * COUNT(*) / (SELECT COUNT(Screen_Inch) FROM dbo.vw_Laptop_Analysis) AS DECIMAL(5,1)) AS Share_Pct
FROM dbo.vw_Laptop_Analysis
WHERE Screen_Inch IS NOT NULL
GROUP BY Screen_Inch
ORDER BY Laptops DESC;

-- Q3d. Dòng CPU
SELECT
    CPU_Family,
    COUNT(*) AS Laptops,
    CAST(100.0 * COUNT(*) / (SELECT COUNT(*) FROM dbo.vw_Laptop_Analysis) AS DECIMAL(5,1)) AS Share_Pct
FROM dbo.vw_Laptop_Analysis
GROUP BY CPU_Family
ORDER BY Laptops DESC;

-- Q3e. GPU rời hay tích hợp
SELECT
    GPU_Type,
    COUNT(*) AS Laptops,
    CAST(100.0 * COUNT(*) / (SELECT COUNT(*) FROM dbo.vw_Laptop_Analysis) AS DECIMAL(5,1)) AS Share_Pct
FROM dbo.vw_Laptop_Analysis
GROUP BY GPU_Type
ORDER BY Laptops DESC;

-- Q3f. Hệ điều hành
SELECT
    OS_Group,
    COUNT(*) AS Laptops,
    CAST(100.0 * COUNT(*) / (SELECT COUNT(*) FROM dbo.vw_Laptop_Analysis) AS DECIMAL(5,1)) AS Share_Pct
FROM dbo.vw_Laptop_Analysis
GROUP BY OS_Group
ORDER BY Laptops DESC;


-- =====================================================================
-- Q4. Thông số nào đi kèm GIÁ CAO?   (câu hỏi insight số 1)
-- Mỗi thông số 1 câu: giá trung bình theo từng giá trị, xếp từ đắt đến rẻ
-- Chỉ giữ nhóm có >= 10 laptop để không kết luận từ mẫu quá nhỏ (HAVING)
-- Cách đọc: so Avg_Price_INR với giá trung bình chung ở Q1.
--           Chênh lệch % = Avg_Price_INR / giá trung bình chung - 1
-- =====================================================================

-- Q4a. Theo RAM
SELECT RAM_GB, COUNT(*) AS Laptops, ROUND(AVG(Price_INR), 0) AS Avg_Price_INR
FROM dbo.vw_Laptop_Analysis
WHERE RAM_GB IS NOT NULL
GROUP BY RAM_GB
HAVING COUNT(*) >= 10
ORDER BY Avg_Price_INR DESC;

-- Q4b. Theo loại RAM (DDR4 / DDR5)
SELECT RAM_Type, COUNT(*) AS Laptops, ROUND(AVG(Price_INR), 0) AS Avg_Price_INR
FROM dbo.vw_Laptop_Analysis
WHERE RAM_Type IS NOT NULL
GROUP BY RAM_Type
HAVING COUNT(*) >= 10
ORDER BY Avg_Price_INR DESC;

-- Q4c. Theo SSD (GB)
SELECT SSD_Size_GB, COUNT(*) AS Laptops, ROUND(AVG(Price_INR), 0) AS Avg_Price_INR
FROM dbo.vw_Laptop_Analysis
WHERE SSD_Size_GB IS NOT NULL
GROUP BY SSD_Size_GB
HAVING COUNT(*) >= 10
ORDER BY Avg_Price_INR DESC;

-- Q4d. Theo dòng CPU
SELECT CPU_Family, COUNT(*) AS Laptops, ROUND(AVG(Price_INR), 0) AS Avg_Price_INR
FROM dbo.vw_Laptop_Analysis
GROUP BY CPU_Family
HAVING COUNT(*) >= 10
ORDER BY Avg_Price_INR DESC;

-- Q4e. Theo loại GPU
SELECT GPU_Type, COUNT(*) AS Laptops, ROUND(AVG(Price_INR), 0) AS Avg_Price_INR
FROM dbo.vw_Laptop_Analysis
GROUP BY GPU_Type
HAVING COUNT(*) >= 10
ORDER BY Avg_Price_INR DESC;

-- Q4f. Theo kích thước màn hình
SELECT Screen_Inch, COUNT(*) AS Laptops, ROUND(AVG(Price_INR), 0) AS Avg_Price_INR
FROM dbo.vw_Laptop_Analysis
WHERE Screen_Inch IS NOT NULL
GROUP BY Screen_Inch
HAVING COUNT(*) >= 10
ORDER BY Avg_Price_INR DESC;


-- =====================================================================
-- Q5. Các phân khúc giá khác nhau như thế nào?
-- Câu hỏi : Mỗi phân khúc có bao nhiêu laptop, RAM - SSD trung bình,
--           tỷ lệ có GPU rời và điểm Rating trung bình là bao nhiêu?
-- Dùng cho: bảng phân khúc + biểu đồ donut tỷ trọng phân khúc
-- (RAM_GB * 1.0 để AVG ra số thập phân, nếu không SQL Server làm tròn xuống số nguyên)
-- =====================================================================
SELECT
    Price_Segment_No,
    Price_Segment,
    COUNT(*)                    AS Laptops,
    CAST(100.0 * COUNT(*) / (SELECT COUNT(*) FROM dbo.vw_Laptop_Analysis) AS DECIMAL(5,1)) AS Share_Pct,
    ROUND(AVG(Price_INR), 0)    AS Avg_Price_INR,
    COUNT(Rating)               AS Rated_Laptops,
    ROUND(AVG(Rating), 1)       AS Avg_Rating,
    ROUND(AVG(RAM_GB * 1.0), 1) AS Avg_RAM_GB,
    ROUND(AVG(SSD_Size_GB * 1.0), 0) AS Avg_SSD_GB,
    CAST(100.0 * SUM(CASE WHEN GPU_Type = 'Dedicated' THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,1)) AS Pct_Dedicated_GPU
FROM dbo.vw_Laptop_Analysis
GROUP BY Price_Segment_No, Price_Segment
ORDER BY Price_Segment_No;


-- =====================================================================
-- Q6. Giá có liên quan đến điểm Rating không?   (câu hỏi insight số 3)
-- AVG(Rating) tự bỏ qua laptop thiếu Rating (NULL).
-- Hệ số tương quan được tính trong notebooks/laptop_statistics.ipynb
-- =====================================================================

-- Q6a. Rating trung bình theo phân khúc giá
-- Cách đọc: nếu Avg_Rating tăng dần từ Budget đến Flagship thì giá cao thường đi cùng Rating cao
SELECT
    Price_Segment_No,
    Price_Segment,
    COUNT(Rating)         AS Rated_Laptops,
    ROUND(AVG(Rating), 1) AS Avg_Rating
FROM dbo.vw_Laptop_Analysis
GROUP BY Price_Segment_No, Price_Segment
ORDER BY Price_Segment_No;

-- Q6b. Rating trung bình theo RAM (nhóm có >= 10 laptop có Rating)
SELECT RAM_GB, COUNT(Rating) AS Rated_Laptops, ROUND(AVG(Rating), 1) AS Avg_Rating
FROM dbo.vw_Laptop_Analysis
WHERE RAM_GB IS NOT NULL
GROUP BY RAM_GB
HAVING COUNT(Rating) >= 10
ORDER BY Avg_Rating DESC;

-- Q6c. Rating trung bình theo SSD (nhóm có >= 10 laptop có Rating)
SELECT SSD_Size_GB, COUNT(Rating) AS Rated_Laptops, ROUND(AVG(Rating), 1) AS Avg_Rating
FROM dbo.vw_Laptop_Analysis
WHERE SSD_Size_GB IS NOT NULL
GROUP BY SSD_Size_GB
HAVING COUNT(Rating) >= 10
ORDER BY Avg_Rating DESC;

-- Q6d. Rating trung bình theo loại GPU (nhóm có >= 10 laptop có Rating)
SELECT GPU_Type, COUNT(Rating) AS Rated_Laptops, ROUND(AVG(Rating), 1) AS Avg_Rating
FROM dbo.vw_Laptop_Analysis
GROUP BY GPU_Type
HAVING COUNT(Rating) >= 10
ORDER BY Avg_Rating DESC;


-- =====================================================================
-- Q7. Brand nào có Rating cao, brand nào đắt nhưng Rating thấp?
-- Chỉ xét brand có >= 10 laptop có Rating để kết quả đáng tin
-- Cách đọc: so Avg_Price_INR với Avg_Rating giữa các brand
-- =====================================================================
SELECT
    Brand,
    COUNT(*)                 AS Laptops,
    COUNT(Rating)            AS Rated_Laptops,
    ROUND(AVG(Price_INR), 0) AS Avg_Price_INR,
    ROUND(AVG(Rating), 1)    AS Avg_Rating
FROM dbo.vw_Laptop_Analysis
GROUP BY Brand
HAVING COUNT(Rating) >= 10
ORDER BY Avg_Rating DESC;


-- =====================================================================
-- Q8. Top 5 laptop có Rating cao nhất trong một phân khúc giá
-- Dùng cho: bảng "gợi ý laptop nên chọn"
-- Đổi số trong WHERE:  1 = Budget, 2 = Mid-range, 3 = Premium, 4 = Flagship
-- Rating cao hơn xếp trước; bằng điểm thì laptop rẻ hơn xếp trước
-- =====================================================================
SELECT TOP 5
    Price_Segment,
    Brand,
    Model,
    Price_INR,
    Rating
FROM dbo.vw_Laptop_Analysis
WHERE Rating IS NOT NULL
  AND Price_Segment_No = 2
ORDER BY Rating DESC, Price_INR ASC;


-- =====================================================================
-- Q9. Laptop Gaming khác laptop thường thế nào?
-- Cách đọc: so giá, Rating và tỷ lệ có GPU rời giữa 2 nhóm
-- =====================================================================
SELECT
    CASE WHEN Is_Gaming = 1 THEN 'Gaming' ELSE 'Non-gaming' END AS Laptop_Type,
    COUNT(*)                 AS Laptops,
    ROUND(AVG(Price_INR), 0) AS Avg_Price_INR,
    COUNT(Rating)            AS Rated_Laptops,
    ROUND(AVG(Rating), 1)    AS Avg_Rating,
    CAST(100.0 * SUM(CASE WHEN GPU_Type = 'Dedicated' THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,1)) AS Pct_Dedicated_GPU
FROM dbo.vw_Laptop_Analysis
GROUP BY Is_Gaming
ORDER BY Is_Gaming DESC;


-- =====================================================================
-- Q10. Laptop nào có giá cao bất thường?
-- Quy tắc: giá lớn hơn (giá trung bình + 3 lần độ lệch chuẩn) coi là bất thường
-- Cách đọc: đây là nhóm siêu cao cấp, nên xem riêng khi so sánh giá giữa các brand
-- =====================================================================

-- Q10a. Có bao nhiêu laptop như vậy?
SELECT COUNT(*) AS Total_Outliers
FROM dbo.vw_Laptop_Analysis
WHERE Price_INR > (SELECT AVG(Price_INR) + 3 * STDEV(Price_INR) FROM dbo.vw_Laptop_Analysis);

-- Q10b. 10 laptop đắt nhất trong nhóm đó
SELECT TOP 10 Brand, Model, Price_INR
FROM dbo.vw_Laptop_Analysis
WHERE Price_INR > (SELECT AVG(Price_INR) + 3 * STDEV(Price_INR) FROM dbo.vw_Laptop_Analysis)
ORDER BY Price_INR DESC;


-- =====================================================================
-- KIỂM TRA CHẤT LƯỢNG DỮ LIỆU: bao nhiêu dòng bị thiếu ở từng cột phân tích
-- =====================================================================
SELECT
    COUNT(*)                                                   AS Total_Laptops,
    SUM(CASE WHEN RAM_GB IS NULL         THEN 1 ELSE 0 END)  AS RAM_Missing,
    SUM(CASE WHEN SSD_Size_GB IS NULL    THEN 1 ELSE 0 END)  AS SSD_Missing,
    SUM(CASE WHEN Screen_Inch IS NULL    THEN 1 ELSE 0 END)  AS Display_Missing,
    SUM(CASE WHEN GPU_Type = 'Unknown'   THEN 1 ELSE 0 END)  AS Graphics_Missing,
    SUM(CASE WHEN Warranty_Years IS NULL THEN 1 ELSE 0 END)  AS Warranty_Missing,
    SUM(CASE WHEN Rating IS NULL         THEN 1 ELSE 0 END)  AS Rating_Missing
FROM dbo.vw_Laptop_Analysis;


-- =====================================================================
-- XUẤT FILE CHO POWER BI:  vw_Laptop_Analysis  ->  laptop_analysis.csv
-- Chạy câu dưới, chuột phải vào kết quả > "Save Results As..." > data/processed/laptop_analysis.csv
-- =====================================================================
SELECT
    Unnamed_0, Model, Brand, Is_Gaming, CPU_Family, RAM_GB, RAM_Type, SSD_Size_GB,
    Screen_Inch, GPU_Type, OS_Group, Warranty_Years, Price_INR, Rating,
    Price_Segment, Price_Segment_No
FROM dbo.vw_Laptop_Analysis
ORDER BY Unnamed_0;
