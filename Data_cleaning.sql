-- Xóa bảng cleaned cũ nếu đã tồn tại
DROP TABLE IF EXISTS dbo.Laptop_Cleaned;
GO

--------------------------------------------------------


SELECT
    -- 1. Giữ chỉ mục nguồn
    TRY_CONVERT(
        INT,
        NULLIF(TRIM(Unnamed_0), '')
    ) AS Unnamed_0,

    -- 2. Chuẩn hóa văn bản cơ bản
    NULLIF(TRIM(Model), '') AS Model,
    NULLIF(TRIM(Generation), '') AS Generation,

    -- Core: chỉ giữ giá trị có chứa "Core"
    CASE
        WHEN UPPER(TRIM(Core)) LIKE '%CORE%'
        THEN UPPER(TRIM(Core))
        ELSE NULL
    END AS Core,

    -- Cột RAM: chỉ giữ dung lượng 8GB, 16GB, 32GB, 64GB
CASE
    WHEN UPPER(TRIM(Ram)) LIKE '8%GB%'
        THEN '8 GB'
    WHEN UPPER(TRIM(Ram)) LIKE '16%GB%'
        THEN '16 GB'
    WHEN UPPER(TRIM(Ram)) LIKE '32%GB%'
        THEN '32 GB'
    WHEN UPPER(TRIM(Ram)) LIKE '64%GB%'
        THEN '64 GB'
    ELSE NULL
END AS RAM,

-- Cột RAM Type: tách DDR4 và DDR5
CASE
    WHEN UPPER(TRIM(Ram)) LIKE '%DDR4%'
        THEN 'DDR4'
    WHEN UPPER(TRIM(Ram)) LIKE '%DDR5%'
        THEN 'DDR5'
    ELSE NULL
END AS RAM_Type,


    -- SSD_GB: chỉ giữ dung lượng hợp lệ và quy đổi sang GB
CASE
    WHEN UPPER(TRIM(SSD)) LIKE '128%GB%' THEN '128 GB'
    WHEN UPPER(TRIM(SSD)) LIKE '256%GB%' THEN '256 GB'
    WHEN UPPER(TRIM(SSD)) LIKE '512%GB%' THEN '512 GB'
    WHEN UPPER(TRIM(SSD)) LIKE '1%TB%'   THEN '1024 GB'
    WHEN UPPER(TRIM(SSD)) LIKE '2%TB%'   THEN '2048 GB'
    WHEN UPPER(TRIM(SSD)) LIKE '4%TB%'   THEN '4096 GB'

    ELSE NULL
END AS SSD_GB,

    -- Display: phải có cả inch và pixel
    CASE
        WHEN UPPER(TRIM([Display])) LIKE '%INCH%'
         AND UPPER(TRIM([Display])) LIKE '%PIXEL%'
        THEN UPPER(TRIM([Display]))
        ELSE NULL
    END AS [Display],

    -- Graphics: chỉ giữ các giá trị hợp lệ
    CASE
        -- Chỉ loại giá trị lệch cột kiểu "512 GB SSD"; giữ "4 GB NVIDIA GeForce RTX 2050"
        WHEN UPPER(TRIM(Graphics)) LIKE '[0-9]%GB%SSD%'
        THEN NULL

        WHEN UPPER(TRIM(Graphics)) LIKE '%RTX%'
          OR UPPER(TRIM(Graphics)) LIKE '%AMD%'
          OR UPPER(TRIM(Graphics)) LIKE '%NVIDIA%'
          OR UPPER(TRIM(Graphics)) LIKE '%INTEL%'
          OR UPPER(TRIM(Graphics)) LIKE '%GPU%'
          OR UPPER(TRIM(Graphics)) LIKE '%MALI%'
          OR UPPER(TRIM(Graphics)) LIKE '%IRIS%'
          OR UPPER(TRIM(Graphics)) LIKE '%APPLE%'
        THEN UPPER(TRIM(Graphics))
        ELSE NULL
    END AS Graphics,

    -- OS: chỉ giữ giá trị chứa OS
    CASE
        WHEN UPPER(TRIM(OS)) LIKE '%OS%'
        THEN UPPER(TRIM(OS))
        ELSE NULL
    END AS OS,

    -- Warranty: chỉ giữ Year Warranty
    CASE
        WHEN UPPER(TRIM(Warranty)) LIKE '%YEAR WARRANTY%'
        THEN UPPER(TRIM(Warranty))
        ELSE NULL
    END AS Warranty,

    -- Price: bỏ ký hiệu ₹ và dấu phẩy, chuyển thành số
    TRY_CONVERT(
        DECIMAL(18, 2),
        REPLACE(
            REPLACE(TRIM(Price), N'₹', ''),
            ',', ''
        )
    ) AS Price_INR,

    -- Rating: chuyển sang số
    TRY_CONVERT(
        DECIMAL(5, 2),
        NULLIF(TRIM(Rating), '')
    ) AS Rating

INTO dbo.Laptop_Cleaned
FROM dbo.Laptop_Raw;
GO

------------------------------------------
-- BỔ SUNG SAU CLEANING
-- (Các lệnh UPDATE dưới đây chỉnh thêm trên bảng dbo.Laptop_Cleaned vừa tạo)
------------------------------------------

-- B1. Chuẩn hóa ký tự đặc biệt
--     NCHAR(8201) = khoảng trắng mỏng (thin space), NCHAR(160) = khoảng trắng không ngắt
--     NCHAR(8206) = ký tự ẩn trong tên Model 
UPDATE dbo.Laptop_Cleaned
SET
    Model      = TRIM(REPLACE(REPLACE(REPLACE(Model,      NCHAR(8201), ' '), NCHAR(160), ' '), NCHAR(8206), '')),
    Generation = TRIM(REPLACE(REPLACE(REPLACE(Generation, NCHAR(8201), ' '), NCHAR(160), ' '), NCHAR(8206), '')),
    Core       = TRIM(REPLACE(REPLACE(REPLACE(Core,       NCHAR(8201), ' '), NCHAR(160), ' '), NCHAR(8206), '')),
    RAM        = TRIM(REPLACE(REPLACE(REPLACE(RAM,        NCHAR(8201), ' '), NCHAR(160), ' '), NCHAR(8206), '')),
    SSD_GB     = TRIM(REPLACE(REPLACE(REPLACE(SSD_GB,     NCHAR(8201), ' '), NCHAR(160), ' '), NCHAR(8206), '')),
    [Display]  = TRIM(REPLACE(REPLACE(REPLACE([Display],  NCHAR(8201), ' '), NCHAR(160), ' '), NCHAR(8206), '')),
    Graphics   = TRIM(REPLACE(REPLACE(REPLACE(Graphics,   NCHAR(8201), ' '), NCHAR(160), ' '), NCHAR(8206), '')),
    OS         = TRIM(REPLACE(REPLACE(REPLACE(OS,         NCHAR(8201), ' '), NCHAR(160), ' '), NCHAR(8206), '')),
    Warranty   = TRIM(REPLACE(REPLACE(REPLACE(Warranty,   NCHAR(8201), ' '), NCHAR(160), ' '), NCHAR(8206), ''));
GO


------------------------------------------

-- So sánh số dòng trước và sau
SELECT COUNT(*) AS Raw_Rows
FROM dbo.Laptop_Raw;

SELECT COUNT(*) AS Cleaned_Rows
FROM dbo.Laptop_Cleaned;

-- Xem dữ liệu sau cleaning
SELECT TOP 20 *
FROM dbo.Laptop_Cleaned
ORDER BY Unnamed_0;

-- Đếm giá trị NULL theo từng cột
SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN Model IS NULL THEN 1 ELSE 0 END) AS Missing_Model,
    SUM(CASE WHEN RAM IS NULL THEN 1 ELSE 0 END) AS Missing_RAM,
    SUM(CASE WHEN SSD_GB IS NULL THEN 1 ELSE 0 END) AS Missing_SSD,
    SUM(CASE WHEN [Display] IS NULL THEN 1 ELSE 0 END) AS Missing_Display,
    SUM(CASE WHEN Graphics IS NULL THEN 1 ELSE 0 END) AS Missing_Graphics,
    SUM(CASE WHEN OS IS NULL THEN 1 ELSE 0 END) AS Missing_OS,
    SUM(CASE WHEN Warranty IS NULL THEN 1 ELSE 0 END) AS Missing_Warranty,
    SUM(CASE WHEN Price_INR IS NULL THEN 1 ELSE 0 END) AS Missing_Price,
    SUM(CASE WHEN Rating IS NULL THEN 1 ELSE 0 END) AS Missing_Rating
FROM dbo.Laptop_Cleaned;
GO


------------------------------------------

-- Xuất file CSV
-- Chạy câu SELECT này, chuột phải vào bảng kết quả > Save Results As... > đặt tên laptop_cleaned.csv
SELECT *
FROM dbo.Laptop_Cleaned
ORDER BY Unnamed_0;
