-- =============================================
-- HỆ THỐNG QUẢN LÝ KHO HÀNG
-- FUNCTIONS (6.5)
-- Created at: 26/01/2026
-- Created by: Nhom2_{NguyenVanQuoc, DaoNgocTinh, DoThiToTrinh, KieuVietHung, NguyenMinhThuan}
-- Updated at: 30/01/2026
-- Updated by: NguyenVanQuoc
-- =============================================
/**
    Phân công công việc:
    - Nguyễn Văn Quốc: Thực hiện toàn bộ các trigger và function
    - Đào Ngọc Tình: Viết các stored procedure liên quan đến tồn kho
    - Đỗ Thị Tố Trinh: Viết các stored procedure liên quan đến chuyển kho
    - Kiều Việt Hưng: Viết các stored procedure liên quan đến kiểm kê kho
    - Nguyễn Minh Thuận: Viết các stored procedure liên quan đến chuyển và kiểm kê kho
**/

-- =============================================
-- 6.5.1. Nhóm hàm tính toán và truy vấn tồn kho (F04.01)
-- =============================================

/**
Function Name: dbo.fn_TinhTonKhoHienTai
Description: Tính tồn kho khả dụng hiện tại theo lô cụ thể (F04.01)
Created at: 26/01/2026
Created by: Nhom2_NguyenVanQuoc
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Trả về số lượng khả dụng (không bao gồm số lượng đặt cọc)
- Hỗ trợ lọc theo: @MaSKU, @MaLo, @MaKho (tùy chọn), @MaViTri (tùy chọn)
- Trả về 0 nếu không tìm thấy tồn kho
- Tính tổng SoLuongKhaDung từ bảng TonKho
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Tính tồn kho theo SKU, lô, kho cụ thể
SELECT dbo.fn_TinhTonKhoHienTai('SKU001', 'LO20260115001', 'KHO001', NULL) AS TonKho;

-- Test case 2: Tính tồn kho theo SKU và lô (tất cả kho)
SELECT dbo.fn_TinhTonKhoHienTai('SKU001', 'LO20260115001', NULL, NULL) AS TonKho;

-- Test case 3: Tính tồn kho theo vị trí cụ thể
SELECT dbo.fn_TinhTonKhoHienTai('SKU002', 'LO20260116001', 'KHO001', 'VT-A01') AS TonKho;

-- Test case 4: SKU/lô không tồn tại (trả về 0)
SELECT dbo.fn_TinhTonKhoHienTai('SKU999', 'LO99999999', NULL, NULL) AS TonKho;
GO
*/
CREATE OR ALTER FUNCTION fn_TinhTonKhoHienTai
(
    @MaSKU NVARCHAR(50),
    @MaLo NVARCHAR(50),
    @MaKho NVARCHAR(20) = NULL,
    @MaViTri NVARCHAR(50) = NULL
)
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @SoLuongTon DECIMAL(18,2);
    
    SELECT @SoLuongTon = SUM(SoLuongKhaDung)
    FROM TonKho
    WHERE MaSKU = @MaSKU
      AND MaLo = @MaLo
      AND (@MaKho IS NULL OR MaKho = @MaKho)
      AND (@MaViTri IS NULL OR MaViTri = @MaViTri);
    
    RETURN ISNULL(@SoLuongTon, 0);
END
GO

/**
Function Name: dbo.fn_TinhTonKhoTheoSKU
Description: Tính tổng tồn kho khả dụng theo SKU (tất cả lô) (F04.01)
Created at: 26/01/2026
Created by: Nhom2_NguyenVanQuoc
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Tính tổng SoLuongKhaDung của tất cả các lô thuộc SKU
- Hỗ trợ lọc theo @MaKho (tùy chọn)
- Trả về 0 nếu không tìm thấy tồn kho
- Hữu ích cho báo cáo tồn kho tổng hợp
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Tính tổng tồn kho của SKU (tất cả kho)
SELECT dbo.fn_TinhTonKhoTheoSKU('SKU001', NULL) AS TongTonKho;

-- Test case 2: Tính tổng tồn kho của SKU tại kho cụ thể
SELECT dbo.fn_TinhTonKhoTheoSKU('SKU001', 'KHO001') AS TongTonKho;

-- Test case 3: SKU không tồn tại (trả về 0)
SELECT dbo.fn_TinhTonKhoTheoSKU('SKU999', NULL) AS TongTonKho;

-- Test case 4: Sử dụng trong query lớn
SELECT 
    sp.MaSKU, 
    sp.TenSanPham, 
    dbo.fn_TinhTonKhoTheoSKU(sp.MaSKU, NULL) AS TongTon
FROM SanPham sp
WHERE sp.TrangThai = N'Đang kinh doanh';
GO
*/
CREATE OR ALTER FUNCTION fn_TinhTonKhoTheoSKU
(
    @MaSKU NVARCHAR(50),
    @MaKho NVARCHAR(20) = NULL
)
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @TongTon DECIMAL(18,2);
    
    SELECT @TongTon = SUM(SoLuongKhaDung)
    FROM TonKho
    WHERE MaSKU = @MaSKU
      AND (@MaKho IS NULL OR MaKho = @MaKho);
    
    RETURN ISNULL(@TongTon, 0);
END
GO

-- =============================================
-- 6.5.2. Nhóm hàm xử lý hạn sử dụng và cảnh báo (F04.02)
-- =============================================

/**
Function Name: dbo.fn_SoNgayConLaiDenHetHan
Description: Tính số ngày còn lại đến hạn sử dụng của lô hàng (F04.02)
Created at: 26/01/2026
Created by: Nhom2_NguyenVanQuoc
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Trả về số ngày từ hôm nay đến HanSuDung
- Số âm: đã hết hạn
- Số dương: còn hạn
- Trả về -999: không tìm thấy lô
- Hữu ích cho cảnh báo hết hạn
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Lô còn hạn
SELECT dbo.fn_SoNgayConLaiDenHetHan('LO20260115001') AS SoNgayConLai;

-- Test case 2: Lô sắp hết hạn
SELECT dbo.fn_SoNgayConLaiDenHetHan('LO20260201001') AS SoNgayConLai;

-- Test case 3: Lô không tồn tại (trả về -999)
SELECT dbo.fn_SoNgayConLaiDenHetHan('LO99999999') AS SoNgayConLai;

-- Test case 4: Sử dụng trong query để lọc lô sắp hết hạn
SELECT 
    lh.MaLo, 
    lh.MaSKU, 
    lh.HanSuDung,
    dbo.fn_SoNgayConLaiDenHetHan(lh.MaLo) AS SoNgayConLai
FROM LoHang lh
WHERE dbo.fn_SoNgayConLaiDenHetHan(lh.MaLo) BETWEEN 0 AND 30
ORDER BY dbo.fn_SoNgayConLaiDenHetHan(lh.MaLo);
GO
*/
CREATE OR ALTER FUNCTION fn_SoNgayConLaiDenHetHan
(
    @MaLo NVARCHAR(50)
)
RETURNS INT
AS
BEGIN
    DECLARE @SoNgay INT;
    
    SELECT @SoNgay = DATEDIFF(DAY, GETDATE(), HanSuDung)
    FROM LoHang
    WHERE MaLo = @MaLo;
    
    RETURN ISNULL(@SoNgay, -999);  -- -999 nghĩa là không tìm thấy lô
END
GO

/**
Function Name: dbo.fn_KiemTraLoHetHan
Description: Kiểm tra lô hàng đã hết hạn hay chưa (F04.02)
Created at: 26/01/2026
Created by: Nhom2_NguyenVanQuoc
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Trả về 1 (BIT): lô đã hết hạn (HanSuDung < GETDATE())
- Trả về 0 (BIT): lô chưa hết hạn hoặc không tìm thấy
- Sử dụng cho kiểm tra trước khi xuất kho
- Kết hợp với trigger để chặn xuất lô hết hạn
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Lô còn hạn (trả về 0)
SELECT dbo.fn_KiemTraLoHetHan('LO20260115001') AS DaHetHan;

-- Test case 2: Lô đã hết hạn (trả về 1)
SELECT dbo.fn_KiemTraLoHetHan('LO20250101001') AS DaHetHan;

-- Test case 3: Lọc các lô đã hết hạn
SELECT 
    lh.MaLo, 
    lh.MaSKU, 
    lh.HanSuDung,
    CASE dbo.fn_KiemTraLoHetHan(lh.MaLo)
        WHEN 1 THEN N'Đã hết hạn'
        ELSE N'Còn hạn'
    END AS TrangThai
FROM LoHang lh
WHERE dbo.fn_KiemTraLoHetHan(lh.MaLo) = 1;

-- Test case 4: Sử dụng trong điều kiện WHERE
SELECT * FROM TonKho tk
WHERE dbo.fn_KiemTraLoHetHan(tk.MaLo) = 0  -- Chỉ lấy lô chưa hết hạn
  AND tk.SoLuongTon > 0;
GO
*/
CREATE OR ALTER FUNCTION fn_KiemTraLoHetHan
(
    @MaLo NVARCHAR(50)
)
RETURNS BIT
AS
BEGIN
    DECLARE @HetHan BIT = 0;
    
    IF EXISTS (
        SELECT 1 
        FROM LoHang 
        WHERE MaLo = @MaLo 
          AND HanSuDung < GETDATE()
    )
    BEGIN
        SET @HetHan = 1;
    END
    
    RETURN @HetHan;
END
GO

-- =============================================
-- 6.5.3. Nhóm hàm sinh mã tự động
-- =============================================

/**
Function Name: dbo.fn_SinhMaPhieuNhap
Description: Tự động sinh mã phiếu nhập hàng theo format NH{yyyyMM}{0001-9999}
Created at: 26/01/2026
Created by: Nhom2_NguyenVanQuoc
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Format: NH{yyyyMM}{0001-9999}
- Ví dụ: NH2026010001, NH2026010002, ...
- Tự động tăng số thứ tự dựa trên tháng hiện tại
- Reset về 0001 mỗi tháng mới
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Sinh mã phiếu nhập mới
SELECT dbo.fn_SinhMaPhieuNhap() AS MaPhieuNhapMoi;

-- Test case 2: Sử dụng trong INSERT
DECLARE @MaNhapHang NVARCHAR(20) = dbo.fn_SinhMaPhieuNhap();
PRINT 'Mã phiếu nhập: ' + @MaNhapHang;

-- Test case 3: Kiểm tra tính duy nhất
SELECT dbo.fn_SinhMaPhieuNhap() AS Ma1;
SELECT dbo.fn_SinhMaPhieuNhap() AS Ma2;
GO
*/
CREATE OR ALTER FUNCTION fn_SinhMaPhieuNhap()
RETURNS NVARCHAR(20)
AS
BEGIN
    DECLARE @MaPhieu NVARCHAR(20);
    DECLARE @SoThuTu INT;
    DECLARE @Prefix NVARCHAR(10) = 'NH' + FORMAT(GETDATE(), 'yyyyMM');
    
    SELECT @SoThuTu = ISNULL(MAX(CAST(RIGHT(MaNhapHang, 4) AS INT)), 0) + 1
    FROM NhapHang
    WHERE MaNhapHang LIKE @Prefix + '%';
    
    SET @MaPhieu = @Prefix + RIGHT('0000' + CAST(@SoThuTu AS NVARCHAR(4)), 4);
    
    RETURN @MaPhieu;
END
GO

/**
Function Name: dbo.fn_SinhMaPhieuXuat
Description: Tự động sinh mã phiếu xuất hàng theo format XH{yyyyMM}{0001-9999}
Created at: 26/01/2026
Created by: Nhom2_NguyenVanQuoc
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Format: XH{yyyyMM}{0001-9999}
- Ví dụ: XH2026010001, XH2026010002, ...
- Tự động tăng số thứ tự dựa trên tháng hiện tại
- Reset về 0001 mỗi tháng mới
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Sinh mã phiếu xuất mới
SELECT dbo.fn_SinhMaPhieuXuat() AS MaPhieuXuatMoi;

-- Test case 2: Sử dụng trong stored procedure
DECLARE @MaXuatHang NVARCHAR(20) = dbo.fn_SinhMaPhieuXuat();
PRINT 'Mã phiếu xuất: ' + @MaXuatHang;
GO
*/
CREATE OR ALTER FUNCTION fn_SinhMaPhieuXuat()
RETURNS NVARCHAR(20)
AS
BEGIN
    DECLARE @MaPhieu NVARCHAR(20);
    DECLARE @SoThuTu INT;
    DECLARE @Prefix NVARCHAR(10) = 'XH' + FORMAT(GETDATE(), 'yyyyMM');
    
    SELECT @SoThuTu = ISNULL(MAX(CAST(RIGHT(MaXuatHang, 4) AS INT)), 0) + 1
    FROM XuatHang
    WHERE MaXuatHang LIKE @Prefix + '%';
    
    SET @MaPhieu = @Prefix + RIGHT('0000' + CAST(@SoThuTu AS NVARCHAR(4)), 4);
    
    RETURN @MaPhieu;
END
GO

/**
Function Name: dbo.fn_SinhMaPhieuChuyen
Description: Tự động sinh mã phiếu chuyển kho theo format CK{yyyyMM}{0001-9999}
Created at: 26/01/2026
Created by: Nhom2_NguyenVanQuoc
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Format: CK{yyyyMM}{0001-9999}
- Ví dụ: CK2026010001, CK2026010002, ...
- Tự động tăng số thứ tự dựa trên tháng hiện tại
- Reset về 0001 mỗi tháng mới
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Sinh mã phiếu chuyển mới
SELECT dbo.fn_SinhMaPhieuChuyen() AS MaPhieuChuyenMoi;

-- Test case 2: Sử dụng trong stored procedure
DECLARE @MaChuyenKho NVARCHAR(20) = dbo.fn_SinhMaPhieuChuyen();
PRINT 'Mã phiếu chuyển: ' + @MaChuyenKho;
GO
*/
CREATE OR ALTER FUNCTION fn_SinhMaPhieuChuyen()
RETURNS NVARCHAR(20)
AS
BEGIN
    DECLARE @MaPhieu NVARCHAR(20);
    DECLARE @SoThuTu INT;
    DECLARE @Prefix NVARCHAR(10) = 'CK' + FORMAT(GETDATE(), 'yyyyMM');
    
    SELECT @SoThuTu = ISNULL(MAX(CAST(RIGHT(MaChuyenKho, 4) AS INT)), 0) + 1
    FROM ChuyenKho
    WHERE MaChuyenKho LIKE @Prefix + '%';
    
    SET @MaPhieu = @Prefix + RIGHT('0000' + CAST(@SoThuTu AS NVARCHAR(4)), 4);
    
    RETURN @MaPhieu;
END
GO

/**
Function Name: dbo.fn_SinhMaPhieuKiemKe
Description: Tự động sinh mã phiếu kiểm kê theo format KK{yyyyMM}{0001-9999}
Created at: 26/01/2026
Created by: Nhom2_NguyenVanQuoc
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Format: KK{yyyyMM}{0001-9999}
- Ví dụ: KK2026010001, KK2026010002, ...
- Tự động tăng số thứ tự dựa trên tháng hiện tại
- Reset về 0001 mỗi tháng mới
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Sinh mã phiếu kiểm kê mới
SELECT dbo.fn_SinhMaPhieuKiemKe() AS MaPhieuKiemKeMoi;

-- Test case 2: Sử dụng trong stored procedure
DECLARE @MaKiemKe NVARCHAR(20) = dbo.fn_SinhMaPhieuKiemKe();
PRINT 'Mã phiếu kiểm kê: ' + @MaKiemKe;
GO
*/
CREATE OR ALTER FUNCTION fn_SinhMaPhieuKiemKe()
RETURNS NVARCHAR(20)
AS
BEGIN
    DECLARE @MaPhieu NVARCHAR(20);
    DECLARE @SoThuTu INT;
    DECLARE @Prefix NVARCHAR(10) = 'KK' + FORMAT(GETDATE(), 'yyyyMM');
    
    SELECT @SoThuTu = ISNULL(MAX(CAST(RIGHT(MaKiemKe, 4) AS INT)), 0) + 1
    FROM KiemKe
    WHERE MaKiemKe LIKE @Prefix + '%';
    
    SET @MaPhieu = @Prefix + RIGHT('0000' + CAST(@SoThuTu AS NVARCHAR(4)), 4);
    
    RETURN @MaPhieu;
END
GO

-- =============================================
-- 6.5.4. Nhóm hàm hỗ trợ quét QR/Barcode và kiểm kê
-- =============================================

/**
Function Name: dbo.fn_LayThongTinSanPhamTuMaQR
Description: Lấy thông tin chi tiết sản phẩm từ mã QR/Barcode (Table-valued Function)
Created at: 26/01/2026
Created by: Nhom2_NguyenVanQuoc
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Trả về 1 dòng thông tin sản phẩm từ mã vạch
- Bao gồm: thông tin cơ bản, lô gần nhất (FEFO), tổng tồn kho
- Lô gần nhất: lô có HanSuDung sớm nhất và còn hạn
- Hữu ích cho quét QR khi nhập/xuất/kiểm kê
- Sử dụng: SELECT * FROM dbo.fn_LayThongTinSanPhamTuMaQR('8934680052917')
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Lấy thông tin từ mã vạch hợp lệ
SELECT * FROM dbo.fn_LayThongTinSanPhamTuMaQR('8934680052917');

-- Test case 2: Mã vạch không tồn tại (trả về empty set)
SELECT * FROM dbo.fn_LayThongTinSanPhamTuMaQR('9999999999999');

-- Test case 3: Sử dụng trong JOIN
SELECT 
    sp.*,
    tk.MaKho,
    tk.SoLuongTon
FROM dbo.fn_LayThongTinSanPhamTuMaQR('8934680052917') sp
LEFT JOIN TonKho tk ON sp.MaSKU = tk.MaSKU;

-- Test case 4: Kiểm tra nhiều mã vạch
SELECT * FROM dbo.fn_LayThongTinSanPhamTuMaQR('8934680052917')
UNION ALL
SELECT * FROM dbo.fn_LayThongTinSanPhamTuMaQR('8934680052924');
GO
*/
CREATE OR ALTER FUNCTION fn_LayThongTinSanPhamTuMaQR
(
    @MaVach NVARCHAR(100)
)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        sp.MaSKU,
        sp.TenSanPham,
        sp.MaVach,
        sp.MaDonViTinh,
        dvt.TenDonVi,
        sp.MaNhomHang,
        nh.TenNhom,
        sp.GiaBan,
        sp.TrangThai,
        -- Lấy thông tin lô có hạn sử dụng gần nhất (FEFO)
        (SELECT TOP 1 lh.MaLo 
         FROM LoHang lh 
         WHERE lh.MaSKU = sp.MaSKU 
           AND lh.TrangThai = N'Còn hạn'
         ORDER BY lh.HanSuDung ASC) AS MaLoGanNhat,
        (SELECT TOP 1 lh.HanSuDung 
         FROM LoHang lh 
         WHERE lh.MaSKU = sp.MaSKU 
           AND lh.TrangThai = N'Còn hạn'
         ORDER BY lh.HanSuDung ASC) AS HanSuDungGanNhat,
        -- Tổng tồn kho
        (SELECT SUM(tk.SoLuongKhaDung) 
         FROM TonKho tk 
         WHERE tk.MaSKU = sp.MaSKU) AS TongTonKho
    FROM SanPham sp
    LEFT JOIN DonViTinh dvt ON sp.MaDonViTinh = dvt.MaDonViTinh
    LEFT JOIN NhomHang nh ON sp.MaNhomHang = nh.MaNhomHang
    WHERE sp.MaVach = @MaVach
);
GO

-- =============================================
-- 6.5.5. Nhóm hàm hỗ trợ kiểm soát và báo cáo
-- =============================================

/**
Function Name: dbo.fn_TinhChenhLechKiemKe
Description: Tính chênh lệch giữa số lượng thực tế và hệ thống trong kiểm kê
Created at: 26/01/2026
Created by: Nhom2_NguyenVanQuoc
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Chênh lệch = SL_ThucTe - SL_HeThong
- Số dương: thừa
- Số âm: thiếu
- Số 0: đúng
- Trả về 0 nếu không tìm thấy chi tiết kiểm kê
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Tính chênh lệch chi tiết kiểm kê
SELECT dbo.fn_TinhChenhLechKiemKe('KK2026010001_1') AS ChenhLech;

-- Test case 2: Sử dụng trong SELECT để xem tất cả chênh lệch
SELECT 
    ct.MaCTKK,
    ct.MaSKU,
    ct.SL_HeThong,
    ct.SL_ThucTe,
    dbo.fn_TinhChenhLechKiemKe(ct.MaCTKK) AS ChenhLech,
    CASE 
        WHEN dbo.fn_TinhChenhLechKiemKe(ct.MaCTKK) > 0 THEN N'Thừa'
        WHEN dbo.fn_TinhChenhLechKiemKe(ct.MaCTKK) < 0 THEN N'Thiếu'
        ELSE N'Đúng'
    END AS LoaiChenhLech
FROM CT_KiemKe ct
WHERE ct.MaKiemKe = 'KK2026010001';

-- Test case 3: Lọc các dòng có chênh lệch
SELECT * FROM CT_KiemKe ct
WHERE dbo.fn_TinhChenhLechKiemKe(ct.MaCTKK) <> 0;
GO
*/
CREATE OR ALTER FUNCTION fn_TinhChenhLechKiemKe
(
    @MaCTKK NVARCHAR(30)
)
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @ChenhLech DECIMAL(18,2);
    
    SELECT @ChenhLech = SL_ThucTe - SL_HeThong
    FROM CT_KiemKe
    WHERE MaCTKK = @MaCTKK;
    
    RETURN ISNULL(@ChenhLech, 0);
END
GO

-- =============================================
-- CÁC HÀM BỔ SUNG HỮU ÍCH
-- =============================================

/**
Function Name: dbo.fn_LayTenTrangThaiTonKho
Description: Xác định trạng thái tồn kho (Hết hàng, Tồn thấp, Bình thường)
Created at: 26/01/2026
Created by: Nhom2_NguyenVanQuoc
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- 'Hết hàng': tồn kho = 0 hoặc NULL
- 'Tồn thấp': tồn kho < tồn tối thiểu
- 'Bình thường': các trường hợp còn lại
- So sánh với SanPham.TonToiThieu
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Kiểm tra trạng thái tồn kho
SELECT dbo.fn_LayTenTrangThaiTonKho('SKU001', 'KHO001') AS TrangThaiTon;

-- Test case 2: Sử dụng trong báo cáo
SELECT 
    sp.MaSKU,
    sp.TenSanPham,
    k.TenKho,
    dbo.fn_TinhTonKhoTheoSKU(sp.MaSKU, k.MaKho) AS TonKho,
    sp.TonToiThieu,
    dbo.fn_LayTenTrangThaiTonKho(sp.MaSKU, k.MaKho) AS TrangThai
FROM SanPham sp
CROSS JOIN Kho k
WHERE sp.TrangThai = N'Đang kinh doanh';

-- Test case 3: Lọc sản phẩm tồn thấp
SELECT 
    sp.MaSKU,
    sp.TenSanPham
FROM SanPham sp
WHERE dbo.fn_LayTenTrangThaiTonKho(sp.MaSKU, 'KHO001') = N'Tồn thấp';
GO
*/
CREATE OR ALTER FUNCTION fn_LayTenTrangThaiTonKho
(
    @MaSKU NVARCHAR(50),
    @MaKho NVARCHAR(20)
)
RETURNS NVARCHAR(50)
AS
BEGIN
    DECLARE @TenTrangThai NVARCHAR(50);
    DECLARE @TonKho DECIMAL(18,2);
    DECLARE @TonToiThieu DECIMAL(18,2);
    
    SELECT 
        @TonKho = SUM(tk.SoLuongKhaDung),
        @TonToiThieu = sp.TonToiThieu
    FROM TonKho tk
    INNER JOIN SanPham sp ON tk.MaSKU = sp.MaSKU
    WHERE tk.MaSKU = @MaSKU
      AND tk.MaKho = @MaKho
    GROUP BY sp.TonToiThieu;
    
    SET @TenTrangThai = CASE
        WHEN @TonKho IS NULL OR @TonKho = 0 THEN N'Hết hàng'
        WHEN @TonToiThieu IS NOT NULL AND @TonKho < @TonToiThieu THEN N'Tồn thấp'
        ELSE N'Bình thường'
    END;
    
    RETURN @TenTrangThai;
END
GO

/**
Function Name: dbo.fn_TinhGiaTriTonKhoFIFO
Description: Tính giá trị tồn kho theo phương pháp FIFO (giá nhập bình quân)
Created at: 26/01/2026
Created by: Nhom2_NguyenVanQuoc
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Tính theo giá nhập bình quân của từng lô
- Giá trị = SUM(SoLuongTon * DonGiaNhapTrungBinh)
- Hỗ trợ lọc theo @MaKho (tùy chọn)
- Trả về 0 nếu không có tồn kho
- Hữu ích cho báo cáo tài chính
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Tính giá trị tồn kho của SKU (tất cả kho)
SELECT dbo.fn_TinhGiaTriTonKhoFIFO('SKU001', NULL) AS GiaTriTonKho;

-- Test case 2: Tính giá trị tồn kho tại kho cụ thể
SELECT dbo.fn_TinhGiaTriTonKhoFIFO('SKU001', 'KHO001') AS GiaTriTonKho;

-- Test case 3: Báo cáo tổng giá trị tồn kho
SELECT 
    sp.MaSKU,
    sp.TenSanPham,
    dbo.fn_TinhTonKhoTheoSKU(sp.MaSKU, NULL) AS SoLuongTon,
    dbo.fn_TinhGiaTriTonKhoFIFO(sp.MaSKU, NULL) AS GiaTriTon
FROM SanPham sp
WHERE dbo.fn_TinhTonKhoTheoSKU(sp.MaSKU, NULL) > 0;

-- Test case 4: Tổng giá trị tồn kho toàn hệ thống
SELECT 
    SUM(dbo.fn_TinhGiaTriTonKhoFIFO(sp.MaSKU, NULL)) AS TongGiaTriTonKho
FROM SanPham sp;
GO
*/
CREATE OR ALTER FUNCTION fn_TinhGiaTriTonKhoFIFO
(
    @MaSKU NVARCHAR(50),
    @MaKho NVARCHAR(20) = NULL
)
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @GiaTriTon DECIMAL(18,2);
    
    -- Tính theo giá nhập bình quân của từng lô
    SELECT @GiaTriTon = SUM(ThanhTien)
    FROM (
        SELECT 
            tk.MaSKU,
            tk.MaLo,
            tk.SoLuongTon,
            ISNULL((
                SELECT AVG(cn.DonGiaNhap) 
                FROM CT_NhapHang cn 
                WHERE cn.MaSKU = tk.MaSKU 
                  AND cn.MaLo = tk.MaLo
            ), 0) AS DonGiaTrungBinh,
            tk.SoLuongTon * ISNULL((
                SELECT AVG(cn.DonGiaNhap) 
                FROM CT_NhapHang cn 
                WHERE cn.MaSKU = tk.MaSKU 
                  AND cn.MaLo = tk.MaLo
            ), 0) AS ThanhTien
        FROM TonKho tk
        WHERE tk.MaSKU = @MaSKU
          AND (@MaKho IS NULL OR tk.MaKho = @MaKho)
    ) AS TonKhoGia;
    
    RETURN ISNULL(@GiaTriTon, 0);
END
GO

/**
Function Name: dbo.fn_LayDanhSachLoTheoFEFO
Description: Lấy danh sách các lô theo nguyên tắc FEFO (First Expired, First Out) - Table-valued Function
Created at: 26/01/2026
Created by: Nhom2_NguyenVanQuoc
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- FEFO: ưu tiên xuất lô có hạn sử dụng sớm nhất
- Chỉ lấy các lô còn hạn và có tồn kho khả dụng > 0
- Sắp xếp theo HanSuDung ASC
- Hỗ trợ lọc theo @MaKho (tùy chọn)
- Sử dụng: SELECT * FROM dbo.fn_LayDanhSachLoTheoFEFO('SKU001', NULL)
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Lấy danh sách lô theo FEFO (tất cả kho)
SELECT * FROM dbo.fn_LayDanhSachLoTheoFEFO('SKU001', NULL)
ORDER BY HanSuDung ASC;

-- Test case 2: Lấy danh sách lô tại kho cụ thể
SELECT * FROM dbo.fn_LayDanhSachLoTheoFEFO('SKU001', 'KHO001')
ORDER BY HanSuDung ASC;

-- Test case 3: Lấy lô đầu tiên để xuất (FEFO)
SELECT TOP 1 * 
FROM dbo.fn_LayDanhSachLoTheoFEFO('SKU002', 'KHO001')
ORDER BY HanSuDung ASC;

-- Test case 4: Kiểm tra lô sắp hết hạn (< 30 ngày)
SELECT * 
FROM dbo.fn_LayDanhSachLoTheoFEFO('SKU001', NULL)
WHERE SoNgayConLai <= 30
ORDER BY SoNgayConLai ASC;
GO
*/
CREATE OR ALTER FUNCTION fn_LayDanhSachLoTheoFEFO
(
    @MaSKU NVARCHAR(50),
    @MaKho NVARCHAR(20) = NULL
)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        lh.MaLo,
        lh.MaSKU,
        lh.NgaySanXuat,
        lh.HanSuDung,
        lh.TrangThai,
        DATEDIFF(DAY, GETDATE(), lh.HanSuDung) AS SoNgayConLai,
        tk.MaKho,
        k.TenKho,
        SUM(tk.SoLuongKhaDung) AS TongTonKhaDung
    FROM LoHang lh
    INNER JOIN TonKho tk ON lh.MaLo = tk.MaLo AND lh.MaSKU = tk.MaSKU
    LEFT JOIN Kho k ON tk.MaKho = k.MaKho
    WHERE lh.MaSKU = @MaSKU
      AND (@MaKho IS NULL OR tk.MaKho = @MaKho)
      AND tk.SoLuongKhaDung > 0
      AND lh.TrangThai = N'Còn hạn'
    GROUP BY 
        lh.MaLo, lh.MaSKU, lh.NgaySanXuat, lh.HanSuDung, 
        lh.TrangThai, tk.MaKho, k.TenKho
);
GO

/**
Function Name: dbo.fn_KiemTraCoTheXuat
Description: Kiểm tra có đủ điều kiện xuất hàng hay không
Created at: 26/01/2026
Created by: Nhom2_NguyenVanQuoc
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Kiểm tra 3 điều kiện:
  1. Lô chưa hết hạn
  2. Đủ số lượng tồn kho
  3. Tồn kho khả dụng >= số lượng cần xuất
- Trả về 1 (BIT): có thể xuất
- Trả về 0 (BIT): không thể xuất
- Hỗ trợ lọc theo @MaKho (tùy chọn)
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Kiểm tra có thể xuất (đủ điều kiện)
SELECT dbo.fn_KiemTraCoTheXuat('SKU001', 'LO20260115001', 10.00, 'KHO001') AS CoTheXuat;

-- Test case 2: Không thể xuất (không đủ số lượng)
SELECT dbo.fn_KiemTraCoTheXuat('SKU001', 'LO20260115001', 1000.00, 'KHO001') AS CoTheXuat;

-- Test case 3: Không thể xuất (lô hết hạn)
SELECT dbo.fn_KiemTraCoTheXuat('SKU001', 'LO20250101001', 10.00, 'KHO001') AS CoTheXuat;

-- Test case 4: Sử dụng trong trigger/stored procedure
IF dbo.fn_KiemTraCoTheXuat('SKU001', 'LO20260115001', 50.00, 'KHO001') = 1
BEGIN
    PRINT N'Có thể xuất hàng';
END
ELSE
BEGIN
    PRINT N'Không thể xuất hàng';
END
GO
*/
CREATE OR ALTER FUNCTION fn_KiemTraCoTheXuat
(
    @MaSKU NVARCHAR(50),
    @MaLo NVARCHAR(50),
    @SoLuong DECIMAL(18,2),
    @MaKho NVARCHAR(20) = NULL
)
RETURNS BIT
AS
BEGIN
    DECLARE @CoTheXuat BIT = 0;
    DECLARE @TonKho DECIMAL(18,2);
    
    -- Kiểm tra tồn kho
    SELECT @TonKho = SUM(SoLuongKhaDung)
    FROM TonKho
    WHERE MaSKU = @MaSKU
      AND MaLo = @MaLo
      AND (@MaKho IS NULL OR MaKho = @MaKho);
    
    -- Kiểm tra hết hạn
    IF EXISTS (
        SELECT 1 FROM LoHang 
        WHERE MaLo = @MaLo 
          AND HanSuDung < GETDATE()
    )
    BEGIN
        RETURN 0;  -- Lô đã hết hạn
    END
    
    -- Kiểm tra đủ số lượng
    IF ISNULL(@TonKho, 0) >= @SoLuong
    BEGIN
        SET @CoTheXuat = 1;
    END
    
    RETURN @CoTheXuat;
END
GO

/**
Function Name: dbo.fn_TinhTyLeLuanChuyenKho
Description: Tính tỷ lệ luân chuyển kho (%) của sản phẩm trong khoảng thời gian
Created at: 26/01/2026
Created by: Nhom2_NguyenVanQuoc
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Tỷ lệ luân chuyển = (Tổng xuất / Tồn trung bình) * 100
- Đơn giản hóa: Tồn trung bình = Tồn hiện tại
- Chỉ tính phiếu xuất đã xuất
- Trả về 0 nếu không có tồn kho
- Tỷ lệ cao: hàng luân chuyển nhanh
- Tỷ lệ thấp: hàng ứ đọng
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Tính tỷ lệ luân chuyển trong tháng
SELECT dbo.fn_TinhTyLeLuanChuyenKho('SKU001', '2026-01-01', '2026-01-31') AS TyLeLuanChuyen;

-- Test case 2: Tính tỷ lệ luân chuyển trong quý
SELECT dbo.fn_TinhTyLeLuanChuyenKho('SKU002', '2026-01-01', '2026-03-31') AS TyLeLuanChuyen;

-- Test case 3: Báo cáo tỷ lệ luân chuyển nhiều sản phẩm
SELECT 
    sp.MaSKU,
    sp.TenSanPham,
    dbo.fn_TinhTyLeLuanChuyenKho(sp.MaSKU, '2026-01-01', '2026-01-31') AS TyLeLuanChuyen,
    CASE 
        WHEN dbo.fn_TinhTyLeLuanChuyenKho(sp.MaSKU, '2026-01-01', '2026-01-31') >= 100 THEN N'Luân chuyển nhanh'
        WHEN dbo.fn_TinhTyLeLuanChuyenKho(sp.MaSKU, '2026-01-01', '2026-01-31') >= 50 THEN N'Luân chuyển trung bình'
        ELSE N'Luân chuyển chậm/Ứ đọng'
    END AS DanhGia
FROM SanPham sp
WHERE sp.TrangThai = N'Đang kinh doanh'
ORDER BY TyLeLuanChuyen DESC;
GO
*/
CREATE OR ALTER FUNCTION fn_TinhTyLeLuanChuyenKho
(
    @MaSKU NVARCHAR(50),
    @TuNgay DATE,
    @DenNgay DATE
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @TyLe DECIMAL(10,2);
    DECLARE @TongXuat DECIMAL(18,2);
    DECLARE @TonTrungBinh DECIMAL(18,2);
    
    -- Tổng xuất trong kỳ
    SELECT @TongXuat = SUM(ct.SoLuong)
    FROM CT_XuatHang ct
    INNER JOIN XuatHang xh ON ct.MaXuatHang = xh.MaXuatHang
    WHERE ct.MaSKU = @MaSKU
      AND xh.NgayXuat >= @TuNgay
      AND xh.NgayXuat <= @DenNgay
      AND xh.TrangThai = N'Đã xuất';
    
    -- Tồn trung bình (đơn giản hóa = tồn hiện tại)
    SELECT @TonTrungBinh = SUM(SoLuongTon)
    FROM TonKho
    WHERE MaSKU = @MaSKU;
    
    -- Tính tỷ lệ
    IF @TonTrungBinh > 0
    BEGIN
        SET @TyLe = (@TongXuat / @TonTrungBinh) * 100;
    END
    ELSE
    BEGIN
        SET @TyLe = 0;
    END
    
    RETURN ISNULL(@TyLe, 0);
END
GO