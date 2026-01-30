-- =============================================
-- HỆ THỐNG QUẢN LÝ KHO HÀNG
-- STORED PROCEDURES VÀ FUNCTIONS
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

USE QuanLyKho;
GO

-- =============================================
-- 6.4.1.1. QUẢN LÝ SẢN PHẨM
-- =============================================

/**
SP Name: dbo.sp_ThemSanPham
Description: Thêm mới sản phẩm vào hệ thống
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Stored procedure thêm sản phẩm mới với các ràng buộc:
    - Kiểm tra trùng mã SKU
    - Kiểm tra đơn vị tính có tồn tại
    - Tự động set trạng thái mặc định là 'Đang kinh doanh'
    - Trả về thông tin sản phẩm vừa thêm
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_ThemSanPham 
    @MaSKU = 'SP_TEST_001',
    @TenSanPham = N'Sản phẩm test 001',
    @MaDonViTinh = 'CAI',
    @MaNhomHang = 'TP',
    @TonToiThieu = 50,
    @MaVach = '8888888888888',
    @GiaBan = 100000,
    @PhuongPhapTinhGia = 'FIFO';
GO
**/
CREATE OR ALTER PROCEDURE sp_ThemSanPham
    @MaSKU NVARCHAR(50),
    @TenSanPham NVARCHAR(300),
    @MaDonViTinh NVARCHAR(20),
    @MaNhomHang NVARCHAR(20) = NULL,
    @TonToiThieu DECIMAL(18,2) = NULL,
    @MaVach NVARCHAR(100) = NULL,
    @TrongLuong DECIMAL(18,3) = NULL,
    @TheTich DECIMAL(18,3) = NULL,
    @GiaBan DECIMAL(18,2) = NULL,
    @PhuongPhapTinhGia NVARCHAR(50) = 'FIFO',
    @AnhSanPham NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        -- Kiểm tra mã SKU đã tồn tại chưa
        IF EXISTS (SELECT 1 FROM SanPham WHERE MaSKU = @MaSKU)
        BEGIN
            RAISERROR(N'Mã SKU đã tồn tại trong hệ thống.', 16, 1);
            RETURN;
        END

        -- Kiểm tra đơn vị tính có tồn tại
        IF NOT EXISTS (SELECT 1 FROM DonViTinh WHERE MaDonViTinh = @MaDonViTinh)
        BEGIN
            RAISERROR(N'Đơn vị tính không tồn tại.', 16, 1);
            RETURN;
        END

        -- Thêm sản phẩm mới
        INSERT INTO SanPham (MaSKU, TenSanPham, MaDonViTinh, MaNhomHang, TonToiThieu, 
                           MaVach, TrongLuong, TheTich, GiaBan, PhuongPhapTinhGia, AnhSanPham)
        VALUES (@MaSKU, @TenSanPham, @MaDonViTinh, @MaNhomHang, @TonToiThieu,
               @MaVach, @TrongLuong, @TheTich, @GiaBan, @PhuongPhapTinhGia, @AnhSanPham);

        -- Trả về thông tin sản phẩm vừa thêm
        SELECT * FROM SanPham WHERE MaSKU = @MaSKU;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_SuaSanPham
Description: Cập nhật thông tin sản phẩm
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Stored procedure sửa thông tin sản phẩm:
    - Không cho phép sửa mã SKU (khóa chính)
    - Kiểm tra sản phẩm có tồn tại trước khi sửa
    - Trả về số dòng bị ảnh hưởng qua OUTPUT parameter
**/
/** TestCase 
USE QuanLyKho;
GO
DECLARE @RowsAffected INT;
EXEC sp_SuaSanPham 
    @MaSKU = 'SP_TEST_001',
    @TenSanPham = N'Sản phẩm test 001 - Đã sửa',
    @MaDonViTinh = 'CAI',
    @GiaBan = 120000,
    @RowsAffected = @RowsAffected OUTPUT;
SELECT @RowsAffected AS RowsAffected;
GO
**/
CREATE OR ALTER PROCEDURE sp_SuaSanPham
    @MaSKU NVARCHAR(50),
    @TenSanPham NVARCHAR(300),
    @MaDonViTinh NVARCHAR(20),
    @MaNhomHang NVARCHAR(20) = NULL,
    @TonToiThieu DECIMAL(18,2) = NULL,
    @MaVach NVARCHAR(100) = NULL,
    @TrongLuong DECIMAL(18,3) = NULL,
    @TheTich DECIMAL(18,3) = NULL,
    @GiaBan DECIMAL(18,2) = NULL,
    @PhuongPhapTinhGia NVARCHAR(50) = 'FIFO',
    @AnhSanPham NVARCHAR(500) = NULL,
    @TrangThai NVARCHAR(50) = NULL,
    @RowsAffected INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        -- Kiểm tra sản phẩm có tồn tại
        IF NOT EXISTS (SELECT 1 FROM SanPham WHERE MaSKU = @MaSKU)
        BEGIN
            RAISERROR(N'Sản phẩm không tồn tại.', 16, 1);
            RETURN;
        END

        -- Cập nhật thông tin (không cho sửa MaSKU)
        UPDATE SanPham
        SET TenSanPham = @TenSanPham,
            MaDonViTinh = @MaDonViTinh,
            MaNhomHang = @MaNhomHang,
            TonToiThieu = @TonToiThieu,
            MaVach = @MaVach,
            TrongLuong = @TrongLuong,
            TheTich = @TheTich,
            GiaBan = @GiaBan,
            PhuongPhapTinhGia = @PhuongPhapTinhGia,
            AnhSanPham = @AnhSanPham,
            TrangThai = ISNULL(@TrangThai, TrangThai)
        WHERE MaSKU = @MaSKU;

        SET @RowsAffected = @@ROWCOUNT;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_XoaSanPham
Description: Xóa sản phẩm (xóa mềm nếu có giao dịch)
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Stored procedure xóa sản phẩm an toàn:
    - Nếu sản phẩm đã có giao dịch: xóa mềm (chuyển trạng thái 'Ngừng kinh doanh')
    - Nếu sản phẩm chưa có giao dịch: xóa thật khỏi database
    - Trả về kết quả qua OUTPUT parameter
**/
/** TestCase 
USE QuanLyKho;
GO
DECLARE @KetQua NVARCHAR(500);
EXEC sp_XoaSanPham 
    @MaSKU = 'SP_TEST_001',
    @KetQua = @KetQua OUTPUT;
SELECT @KetQua AS KetQua;
GO
**/
CREATE OR ALTER PROCEDURE sp_XoaSanPham
    @MaSKU NVARCHAR(50),
    @KetQua NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        -- Kiểm tra sản phẩm có tồn tại
        IF NOT EXISTS (SELECT 1 FROM SanPham WHERE MaSKU = @MaSKU)
        BEGIN
            SET @KetQua = N'Sản phẩm không tồn tại.';
            RETURN;
        END

        -- Kiểm tra có giao dịch liên quan không
        IF EXISTS (SELECT 1 FROM LoHang WHERE MaSKU = @MaSKU)
           OR EXISTS (SELECT 1 FROM TonKho WHERE MaSKU = @MaSKU)
           OR EXISTS (SELECT 1 FROM CT_NhapHang WHERE MaSKU = @MaSKU)
           OR EXISTS (SELECT 1 FROM CT_XuatHang WHERE MaSKU = @MaSKU)
        BEGIN
            -- Xóa mềm: chuyển trạng thái
            UPDATE SanPham SET TrangThai = N'Ngừng kinh doanh' WHERE MaSKU = @MaSKU;
            SET @KetQua = N'Đã chuyển sản phẩm sang trạng thái Ngừng kinh doanh.';
        END
        ELSE
        BEGIN
            -- Xóa thật nếu không có giao dịch
            DELETE FROM SanPham WHERE MaSKU = @MaSKU;
            SET @KetQua = N'Đã xóa sản phẩm thành công.';
        END
    END TRY
    BEGIN CATCH
        SET @KetQua = N'Lỗi: ' + ERROR_MESSAGE();
    END CATCH
END
GO

/**
SP Name: dbo.sp_TimKiemSanPham
Description: Tìm kiếm sản phẩm theo nhiều tiêu chí với phân trang
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Tìm kiếm sản phẩm theo:
    - Từ khóa (tìm trong tên, mã SKU, mã vạch)
    - Nhóm hàng
    - Trạng thái
    - Hỗ trợ phân trang
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_TimKiemSanPham 
    @TuKhoa = N'sữa',
    @PageNumber = 1,
    @PageSize = 10;
GO
**/
CREATE OR ALTER PROCEDURE sp_TimKiemSanPham
    @TuKhoa NVARCHAR(300) = NULL,
    @MaNhomHang NVARCHAR(20) = NULL,
    @TrangThai NVARCHAR(50) = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT sp.*, dvt.TenDonVi, nh.TenNhom,
           ROW_NUMBER() OVER (ORDER BY sp.ThoiGianTao DESC) AS RowNum
    FROM SanPham sp
    LEFT JOIN DonViTinh dvt ON sp.MaDonViTinh = dvt.MaDonViTinh
    LEFT JOIN NhomHang nh ON sp.MaNhomHang = nh.MaNhomHang
    WHERE (@TuKhoa IS NULL OR sp.TenSanPham LIKE '%' + @TuKhoa + '%' OR sp.MaSKU LIKE '%' + @TuKhoa + '%' OR sp.MaVach LIKE '%' + @TuKhoa + '%')
      AND (@MaNhomHang IS NULL OR sp.MaNhomHang = @MaNhomHang)
      AND (@TrangThai IS NULL OR sp.TrangThai = @TrangThai)
    ORDER BY sp.ThoiGianTao DESC
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

/**
SP Name: dbo.sp_LayDanhSachSanPham
Description: Lấy danh sách sản phẩm có phân trang và tổng số bản ghi
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Lấy danh sách sản phẩm với:
    - Lọc theo nhóm hàng và trạng thái
    - Phân trang
    - Trả về cả tổng số bản ghi để tính số trang
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_LayDanhSachSanPham 
    @MaNhomHang = 'TP-SUA',
    @TrangThai = N'Đang kinh doanh',
    @PageNumber = 1,
    @PageSize = 5;
GO
**/
CREATE OR ALTER PROCEDURE sp_LayDanhSachSanPham
    @MaNhomHang NVARCHAR(20) = NULL,
    @TrangThai NVARCHAR(50) = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Tổng số bản ghi
    DECLARE @TotalRecords INT;
    SELECT @TotalRecords = COUNT(*)
    FROM SanPham
    WHERE (@MaNhomHang IS NULL OR MaNhomHang = @MaNhomHang)
      AND (@TrangThai IS NULL OR TrangThai = @TrangThai);

    -- Dữ liệu phân trang
    SELECT sp.*, dvt.TenDonVi, nh.TenNhom, @TotalRecords AS TotalRecords
    FROM SanPham sp
    LEFT JOIN DonViTinh dvt ON sp.MaDonViTinh = dvt.MaDonViTinh
    LEFT JOIN NhomHang nh ON sp.MaNhomHang = nh.MaNhomHang
    WHERE (@MaNhomHang IS NULL OR sp.MaNhomHang = @MaNhomHang)
      AND (@TrangThai IS NULL OR sp.TrangThai = @TrangThai)
    ORDER BY sp.ThoiGianTao DESC
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

/**
SP Name: dbo.sp_LayChiTietSanPham
Description: Lấy thông tin chi tiết của một sản phẩm
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Lấy thông tin chi tiết sản phẩm kèm:
    - Tên đơn vị tính
    - Tên nhóm hàng
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_LayChiTietSanPham @MaSKU = 'SP001';
GO
**/
CREATE OR ALTER PROCEDURE sp_LayChiTietSanPham
    @MaSKU NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT sp.*, dvt.TenDonVi, nh.TenNhom
    FROM SanPham sp
    LEFT JOIN DonViTinh dvt ON sp.MaDonViTinh = dvt.MaDonViTinh
    LEFT JOIN NhomHang nh ON sp.MaNhomHang = nh.MaNhomHang
    WHERE sp.MaSKU = @MaSKU;
END
GO

-- =============================================
-- 6.4.1.2. QUẢN LÝ NHÀ CUNG CẤP
-- =============================================

/**
SP Name: dbo.sp_ThemNhaCungCap
Description: Thêm mới nhà cung cấp
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Thêm nhà cung cấp mới:
    - Kiểm tra trùng mã nhà cung cấp
    - Tự động set trạng thái 'Hoạt động'
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_ThemNhaCungCap
    @MaNhaCungCap = 'NCC_TEST',
    @TenNhaCungCap = N'Nhà cung cấp Test',
    @DiaChi = N'123 Test Street',
    @DienThoai = '0901234567',
    @Email = 'test@ncc.com',
    @MaSoThue = '1234567890';
GO
**/
CREATE OR ALTER PROCEDURE sp_ThemNhaCungCap
    @MaNhaCungCap NVARCHAR(20),
    @TenNhaCungCap NVARCHAR(300),
    @DiaChi NVARCHAR(500) = NULL,
    @DienThoai NVARCHAR(20) = NULL,
    @Email NVARCHAR(100) = NULL,
    @MaSoThue NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM NhaCungCap WHERE MaNhaCungCap = @MaNhaCungCap)
        BEGIN
            RAISERROR(N'Mã nhà cung cấp đã tồn tại.', 16, 1);
            RETURN;
        END

        INSERT INTO NhaCungCap (MaNhaCungCap, TenNhaCungCap, DiaChi, DienThoai, Email, MaSoThue)
        VALUES (@MaNhaCungCap, @TenNhaCungCap, @DiaChi, @DienThoai, @Email, @MaSoThue);

        SELECT * FROM NhaCungCap WHERE MaNhaCungCap = @MaNhaCungCap;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_SuaNhaCungCap
Description: Cập nhật thông tin nhà cung cấp
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Sửa thông tin nhà cung cấp:
    - Không cho sửa mã nhà cung cấp
    - Kiểm tra nhà cung cấp có tồn tại
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_SuaNhaCungCap
    @MaNhaCungCap = 'NCC_TEST',
    @TenNhaCungCap = N'Nhà cung cấp Test - Đã sửa',
    @DiaChi = N'456 New Address',
    @DienThoai = '0909999999';
GO
**/
CREATE OR ALTER PROCEDURE sp_SuaNhaCungCap
    @MaNhaCungCap NVARCHAR(20),
    @TenNhaCungCap NVARCHAR(300),
    @DiaChi NVARCHAR(500) = NULL,
    @DienThoai NVARCHAR(20) = NULL,
    @Email NVARCHAR(100) = NULL,
    @MaSoThue NVARCHAR(20) = NULL,
    @TrangThai NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM NhaCungCap WHERE MaNhaCungCap = @MaNhaCungCap)
        BEGIN
            RAISERROR(N'Nhà cung cấp không tồn tại.', 16, 1);
            RETURN;
        END

        UPDATE NhaCungCap
        SET TenNhaCungCap = @TenNhaCungCap,
            DiaChi = @DiaChi,
            DienThoai = @DienThoai,
            Email = @Email,
            MaSoThue = @MaSoThue,
            TrangThai = ISNULL(@TrangThai, TrangThai)
        WHERE MaNhaCungCap = @MaNhaCungCap;

        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_XoaNhaCungCap
Description: Xóa nhà cung cấp (xóa mềm nếu có phiếu nhập)
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Xóa nhà cung cấp an toàn:
    - Nếu đã có phiếu nhập: xóa mềm (chuyển 'Ngừng hợp tác')
    - Nếu chưa có phiếu nhập: xóa thật
**/
/** TestCase 
USE QuanLyKho;
GO
DECLARE @KetQua NVARCHAR(500);
EXEC sp_XoaNhaCungCap
    @MaNhaCungCap = 'NCC_TEST',
    @KetQua = @KetQua OUTPUT;
SELECT @KetQua AS KetQua;
GO
**/
CREATE OR ALTER PROCEDURE sp_XoaNhaCungCap
    @MaNhaCungCap NVARCHAR(20),
    @KetQua NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM NhaCungCap WHERE MaNhaCungCap = @MaNhaCungCap)
        BEGIN
            SET @KetQua = N'Nhà cung cấp không tồn tại.';
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM NhapHang WHERE MaNhaCungCap = @MaNhaCungCap)
        BEGIN
            UPDATE NhaCungCap SET TrangThai = N'Ngừng hợp tác' WHERE MaNhaCungCap = @MaNhaCungCap;
            SET @KetQua = N'Đã chuyển nhà cung cấp sang trạng thái Ngừng hợp tác.';
        END
        ELSE
        BEGIN
            DELETE FROM NhaCungCap WHERE MaNhaCungCap = @MaNhaCungCap;
            SET @KetQua = N'Đã xóa nhà cung cấp thành công.';
        END
    END TRY
    BEGIN CATCH
        SET @KetQua = N'Lỗi: ' + ERROR_MESSAGE();
    END CATCH
END
GO

/**
SP Name: dbo.sp_TimKiemNhaCungCap
Description: Tìm kiếm nhà cung cấp theo từ khóa
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Tìm kiếm nhà cung cấp theo:
    - Tên nhà cung cấp
    - Mã nhà cung cấp
    - Mã số thuế
    - Trạng thái
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_TimKiemNhaCungCap 
    @TuKhoa = N'Vinamilk',
    @TrangThai = N'Hoạt động';
GO
**/
CREATE OR ALTER PROCEDURE sp_TimKiemNhaCungCap
    @TuKhoa NVARCHAR(300) = NULL,
    @TrangThai NVARCHAR(50) = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT *
    FROM NhaCungCap
    WHERE (@TuKhoa IS NULL OR TenNhaCungCap LIKE '%' + @TuKhoa + '%' OR MaNhaCungCap LIKE '%' + @TuKhoa + '%' OR MaSoThue LIKE '%' + @TuKhoa + '%')
      AND (@TrangThai IS NULL OR TrangThai = @TrangThai)
    ORDER BY ThoiGianTao DESC
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

/**
SP Name: dbo.sp_LayDanhSachNhaCungCap
Description: Lấy danh sách tất cả nhà cung cấp
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Lấy danh sách nhà cung cấp:
    - Lọc theo trạng thái (tùy chọn)
    - Sắp xếp theo tên
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_LayDanhSachNhaCungCap @TrangThai = N'Hoạt động';
GO
**/
CREATE OR ALTER PROCEDURE sp_LayDanhSachNhaCungCap
    @TrangThai NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT *
    FROM NhaCungCap
    WHERE (@TrangThai IS NULL OR TrangThai = @TrangThai)
    ORDER BY TenNhaCungCap;
END
GO

-- =============================================
-- 6.4.1.3. QUẢN LÝ KHO
-- =============================================

/**
SP Name: dbo.sp_ThemKho
Description: Thêm kho mới vào hệ thống
Created at: 26/01/2026
Created by: Nhom2_DoThiToTrinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Thêm kho mới:
    - Kiểm tra trùng mã kho
    - Lưu thông tin địa chỉ và loại kho
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_ThemKho
    @MaKho = 'KHO_TEST',
    @TenKho = N'Kho Test',
    @DiaChi = N'Địa chỉ test',
    @LoaiKho = N'Chi nhánh';
GO
**/
CREATE OR ALTER PROCEDURE sp_ThemKho
    @MaKho NVARCHAR(20),
    @TenKho NVARCHAR(200),
    @DiaChi NVARCHAR(500),
    @LoaiKho NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM Kho WHERE MaKho = @MaKho)
        BEGIN
            RAISERROR(N'Mã kho đã tồn tại.', 16, 1);
            RETURN;
        END

        INSERT INTO Kho (MaKho, TenKho, DiaChi, LoaiKho)
        VALUES (@MaKho, @TenKho, @DiaChi, @LoaiKho);

        SELECT * FROM Kho WHERE MaKho = @MaKho;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_SuaKho
Description: Cập nhật thông tin kho
Created at: 26/01/2026
Created by: Nhom2_DoThiToTrinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Sửa thông tin kho:
    - Không cho sửa mã kho
    - Kiểm tra kho có tồn tại
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_SuaKho
    @MaKho = 'KHO_TEST',
    @TenKho = N'Kho Test - Đã sửa',
    @DiaChi = N'Địa chỉ mới',
    @LoaiKho = N'Chi nhánh';
GO
**/
CREATE OR ALTER PROCEDURE sp_SuaKho
    @MaKho NVARCHAR(20),
    @TenKho NVARCHAR(200),
    @DiaChi NVARCHAR(500),
    @LoaiKho NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Kho WHERE MaKho = @MaKho)
        BEGIN
            RAISERROR(N'Kho không tồn tại.', 16, 1);
            RETURN;
        END

        UPDATE Kho
        SET TenKho = @TenKho,
            DiaChi = @DiaChi,
            LoaiKho = @LoaiKho
        WHERE MaKho = @MaKho;

        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_XoaKho
Description: Xóa kho (kiểm tra ràng buộc trước khi xóa)
Created at: 26/01/2026
Created by: Nhom2_DoThiToTrinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Xóa kho với kiểm tra:
    - Không xóa nếu còn tồn kho
    - Không xóa nếu còn vị trí lưu trữ
    - Không xóa nếu có phiếu chuyển kho liên quan
**/
/** TestCase 
USE QuanLyKho;
GO
DECLARE @KetQua NVARCHAR(500);
EXEC sp_XoaKho
    @MaKho = 'KHO_TEST',
    @KetQua = @KetQua OUTPUT;
SELECT @KetQua AS KetQua;
GO
**/
CREATE OR ALTER PROCEDURE sp_XoaKho
    @MaKho NVARCHAR(20),
    @KetQua NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Kho WHERE MaKho = @MaKho)
        BEGIN
            SET @KetQua = N'Kho không tồn tại.';
            RETURN;
        END

        -- Kiểm tra ràng buộc
        IF EXISTS (SELECT 1 FROM TonKho WHERE MaKho = @MaKho)
           OR EXISTS (SELECT 1 FROM ViTriKho WHERE MaKho = @MaKho)
           OR EXISTS (SELECT 1 FROM ChuyenKho WHERE KhoDi = @MaKho OR KhoDen = @MaKho)
        BEGIN
            SET @KetQua = N'Không thể xóa kho vì đang có dữ liệu liên quan.';
            RETURN;
        END

        DELETE FROM Kho WHERE MaKho = @MaKho;
        SET @KetQua = N'Đã xóa kho thành công.';
    END TRY
    BEGIN CATCH
        SET @KetQua = N'Lỗi: ' + ERROR_MESSAGE();
    END CATCH
END
GO

/**
SP Name: dbo.sp_LayDanhSachKho
Description: Lấy danh sách tất cả kho
Created at: 26/01/2026
Created by: Nhom2_DoThiToTrinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Lấy danh sách tất cả kho sắp xếp theo tên
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_LayDanhSachKho;
GO
**/
CREATE OR ALTER PROCEDURE sp_LayDanhSachKho
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM Kho ORDER BY TenKho;
END
GO

-- =============================================
-- 6.4.1.4. QUẢN LÝ NGƯỜI DÙNG
-- =============================================

/**
SP Name: dbo.sp_ThemNguoiDung
Description: Thêm người dùng mới vào hệ thống
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Thêm người dùng mới:
    - Kiểm tra trùng mã người dùng
    - Lưu mật khẩu đã được hash và salt
    - Tự động set trạng thái 'Hoạt động'
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_ThemNguoiDung
    @MaND = 'NV_TEST',
    @Ten = N'Nguyễn Văn Test',
    @VaiTro = N'Nhân viên kho',
    @MatKhau = 'hashedpassword123',
    @Salt = 'salt123';
GO
**/
CREATE OR ALTER PROCEDURE sp_ThemNguoiDung
    @MaND NVARCHAR(20),
    @Ten NVARCHAR(200),
    @VaiTro NVARCHAR(50),
    @MatKhau NVARCHAR(500),
    @Salt NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM NguoiDung WHERE MaND = @MaND)
        BEGIN
            RAISERROR(N'Mã người dùng đã tồn tại.', 16, 1);
            RETURN;
        END

        INSERT INTO NguoiDung (MaND, Ten, VaiTro, MatKhauHash, Salt)
        VALUES (@MaND, @Ten, @VaiTro, @MatKhau, @Salt);

        SELECT MaND FROM NguoiDung WHERE MaND = @MaND;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_SuaNguoiDung
Description: Cập nhật thông tin người dùng
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Sửa thông tin người dùng:
    - Không sửa được mật khẩu (dùng sp riêng sp_DoiMatKhau)
    - Có thể thay đổi vai trò và trạng thái
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_SuaNguoiDung
    @MaND = 'NV_TEST',
    @Ten = N'Nguyễn Văn Test - Updated',
    @VaiTro = N'Quản lý kho',
    @TrangThai = N'Hoạt động';
GO
**/
CREATE OR ALTER PROCEDURE sp_SuaNguoiDung
    @MaND NVARCHAR(20),
    @Ten NVARCHAR(200),
    @VaiTro NVARCHAR(50),
    @TrangThai NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        UPDATE NguoiDung
        SET Ten = @Ten, VaiTro = @VaiTro, TrangThai = @TrangThai
        WHERE MaND = @MaND;

        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_KhoaNguoiDung
Description: Khóa tài khoản người dùng
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Khóa tài khoản người dùng:
    - Chuyển trạng thái sang 'Khóa tài khoản'
    - Người dùng bị khóa không thể đăng nhập
**/
/** TestCase 
USE QuanLyKho;
GO
DECLARE @KetQua NVARCHAR(500);
EXEC sp_KhoaNguoiDung
    @MaND = 'NV_TEST',
    @KetQua = @KetQua OUTPUT;
SELECT @KetQua AS KetQua;
GO
**/
CREATE OR ALTER PROCEDURE sp_KhoaNguoiDung
    @MaND NVARCHAR(20),
    @KetQua NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        UPDATE NguoiDung SET TrangThai = N'Khóa tài khoản' WHERE MaND = @MaND;
        SET @KetQua = N'Đã khóa tài khoản thành công.';
    END TRY
    BEGIN CATCH
        SET @KetQua = N'Lỗi: ' + ERROR_MESSAGE();
    END CATCH
END
GO

/**
SP Name: dbo.sp_DoiMatKhau
Description: Đổi mật khẩu người dùng
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Đổi mật khẩu người dùng:
    - Kiểm tra mật khẩu cũ đúng
    - Cập nhật mật khẩu mới và salt mới
**/
/** TestCase 
USE QuanLyKho;
GO
DECLARE @KetQua NVARCHAR(500);
EXEC sp_DoiMatKhau
    @MaND = 'NV_TEST',
    @MatKhauCu = 'hashedpassword123',
    @MatKhauMoi = 'newhashedpassword456',
    @SaltMoi = 'newsalt456',
    @KetQua = @KetQua OUTPUT;
SELECT @KetQua AS KetQua;
GO
**/
CREATE OR ALTER PROCEDURE sp_DoiMatKhau
    @MaND NVARCHAR(20),
    @MatKhauCu NVARCHAR(500),
    @MatKhauMoi NVARCHAR(500),
    @SaltMoi NVARCHAR(100),
    @KetQua NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        -- Kiểm tra mật khẩu cũ
        IF NOT EXISTS (SELECT 1 FROM NguoiDung WHERE MaND = @MaND AND MatKhauHash = @MatKhauCu)
        BEGIN
            SET @KetQua = N'Mật khẩu cũ không đúng.';
            RETURN;
        END

        UPDATE NguoiDung
        SET MatKhauHash = @MatKhauMoi, Salt = @SaltMoi
        WHERE MaND = @MaND;

        SET @KetQua = N'Đổi mật khẩu thành công.';
    END TRY
    BEGIN CATCH
        SET @KetQua = N'Lỗi: ' + ERROR_MESSAGE();
    END CATCH
END
GO

/**
SP Name: dbo.sp_LayDanhSachNguoiDung
Description: Lấy danh sách người dùng với bộ lọc
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Lấy danh sách người dùng:
    - Lọc theo vai trò
    - Lọc theo trạng thái
    - Sắp xếp theo thời gian tạo mới nhất
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_LayDanhSachNguoiDung 
    @VaiTro = NULL,
    @TrangThai = N'Hoạt động';
GO
**/
CREATE OR ALTER PROCEDURE sp_LayDanhSachNguoiDung
    @VaiTro NVARCHAR(50) = NULL,
    @TrangThai NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT MaND, Ten, VaiTro, TrangThai, ThoiGianTao
    FROM NguoiDung
    WHERE (@VaiTro IS NULL OR VaiTro = @VaiTro)
      AND (@TrangThai IS NULL OR TrangThai = @TrangThai)
    ORDER BY ThoiGianTao DESC;
END
GO

-- =============================================
-- 6.4.2. XỬ LÝ LÔ HÀNG
-- =============================================

/**
SP Name: dbo.sp_ThemLoHang
Description: Thêm lô hàng mới vào hệ thống
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Thêm lô hàng mới với các kiểm tra:
    - Kiểm tra sản phẩm có tồn tại
    - Kiểm tra mã lô chưa tồn tại cho sản phẩm
    - Kiểm tra hạn sử dụng >= ngày sản xuất
    - Tự động set trạng thái 'Còn hạn'
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_ThemLoHang
    @MaLo = 'LO_TEST_001',
    @MaSKU = 'SP001',
    @NgaySanXuat = '2025-01-15',
    @HanSuDung = '2025-07-15',
    @SoLuongNhapBanDau = 500;
GO
**/
CREATE OR ALTER PROCEDURE sp_ThemLoHang
    @MaLo NVARCHAR(50),
    @MaSKU NVARCHAR(50),
    @NgaySanXuat DATE,
    @HanSuDung DATE,
    @SoLuongNhapBanDau DECIMAL(18,2) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        -- Kiểm tra sản phẩm tồn tại
        IF NOT EXISTS (SELECT 1 FROM SanPham WHERE MaSKU = @MaSKU)
        BEGIN
            RAISERROR(N'Sản phẩm không tồn tại trong hệ thống.', 16, 1);
            RETURN;
        END

        -- Kiểm tra mã lô đã tồn tại
        IF EXISTS (SELECT 1 FROM LoHang WHERE MaLo = @MaLo AND MaSKU = @MaSKU)
        BEGIN
            RAISERROR(N'Mã lô đã tồn tại cho sản phẩm này.', 16, 1);
            RETURN;
        END

        -- Kiểm tra hạn sử dụng hợp lệ
        IF @HanSuDung < @NgaySanXuat
        BEGIN
            RAISERROR(N'Hạn sử dụng phải lớn hơn hoặc bằng ngày sản xuất.', 16, 1);
            RETURN;
        END

        -- Thêm lô hàng mới
        INSERT INTO LoHang (MaLo, MaSKU, NgaySanXuat, HanSuDung, SoLuongNhapBanDau)
        VALUES (@MaLo, @MaSKU, @NgaySanXuat, @HanSuDung, @SoLuongNhapBanDau);

        -- Trả về thông tin lô vừa thêm
        SELECT * FROM LoHang WHERE MaLo = @MaLo;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_SuaLoHang
Description: Sửa thông tin lô hàng (chỉ cho phép sửa trước khi có giao dịch)
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Sửa thông tin lô hàng:
    - Chỉ cho phép sửa nếu lô chưa có giao dịch xuất/chuyển
    - Có thể sửa hạn sử dụng và trạng thái
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_SuaLoHang
    @MaLo = 'LO_TEST_001',
    @HanSuDung = '2025-08-15',
    @TrangThai = N'Còn hạn';
GO
**/
CREATE OR ALTER PROCEDURE sp_SuaLoHang
    @MaLo NVARCHAR(50),
    @HanSuDung DATE = NULL,
    @TrangThai NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        -- Kiểm tra lô tồn tại
        IF NOT EXISTS (SELECT 1 FROM LoHang WHERE MaLo = @MaLo)
        BEGIN
            RAISERROR(N'Lô hàng không tồn tại.', 16, 1);
            RETURN;
        END

        -- Kiểm tra lô đã có giao dịch chưa
        IF EXISTS (SELECT 1 FROM CT_XuatHang WHERE MaLo = @MaLo)
           OR EXISTS (SELECT 1 FROM CT_ChuyenKho WHERE MaLo = @MaLo)
        BEGIN
            RAISERROR(N'Không thể sửa lô đã có giao dịch xuất/chuyển.', 16, 1);
            RETURN;
        END

        -- Cập nhật thông tin lô
        UPDATE LoHang
        SET HanSuDung = ISNULL(@HanSuDung, HanSuDung),
            TrangThai = ISNULL(@TrangThai, TrangThai)
        WHERE MaLo = @MaLo;

        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_TimKiemLoHang
Description: Tìm kiếm lô hàng theo nhiều tiêu chí với phân trang
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Tìm kiếm lô hàng theo:
    - Sản phẩm (MaSKU)
    - Kho (MaKho)
    - Trạng thái
    - Khoảng thời gian (ngày sản xuất, hạn sử dụng)
    - Sắp xếp theo hạn sử dụng (FEFO)
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_TimKiemLoHang
    @MaSKU = 'SP001',
    @MaKho = 'KHO01',
    @TrangThai = N'Còn hạn',
    @PageNumber = 1,
    @PageSize = 10;
GO
**/
CREATE OR ALTER PROCEDURE sp_TimKiemLoHang
    @MaSKU NVARCHAR(50) = NULL,
    @MaKho NVARCHAR(20) = NULL,
    @TrangThai NVARCHAR(50) = NULL,
    @TuNgay DATE = NULL,
    @DenNgay DATE = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT DISTINCT l.*, sp.TenSanPham, sp.MaDonViTinh
    FROM LoHang l
    INNER JOIN SanPham sp ON l.MaSKU = sp.MaSKU
    LEFT JOIN TonKho tk ON l.MaLo = tk.MaLo
    WHERE (@MaSKU IS NULL OR l.MaSKU = @MaSKU)
      AND (@MaKho IS NULL OR tk.MaKho = @MaKho)
      AND (@TrangThai IS NULL OR l.TrangThai = @TrangThai)
      AND (@TuNgay IS NULL OR l.NgaySanXuat >= @TuNgay)
      AND (@DenNgay IS NULL OR l.HanSuDung <= @DenNgay)
    ORDER BY l.HanSuDung ASC
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

/**
SP Name: dbo.sp_LayDanhSachLoHang
Description: Lấy danh sách lô hàng (có/không có tồn kho)
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Lấy danh sách lô hàng:
    - Nếu @CoTonKho = 1: chỉ lấy lô còn tồn kho khả dụng
    - Nếu @CoTonKho = 0: lấy tất cả lô
    - Sắp xếp theo FEFO (hạn sử dụng sớm nhất trước)
**/
/** TestCase 
USE QuanLyKho;
GO
-- Lấy lô còn tồn kho
EXEC sp_LayDanhSachLoHang
    @MaSKU = 'SP001',
    @CoTonKho = 1;
GO
-- Lấy tất cả lô
EXEC sp_LayDanhSachLoHang
    @MaSKU = 'SP001',
    @CoTonKho = 0;
GO
**/
CREATE OR ALTER PROCEDURE sp_LayDanhSachLoHang
    @MaSKU NVARCHAR(50) = NULL,
    @CoTonKho BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    
    IF @CoTonKho = 1
    BEGIN
        -- Chỉ lấy lô còn tồn kho
        SELECT DISTINCT l.*, sp.TenSanPham, SUM(tk.SoLuongKhaDung) AS TongTonKhaDung
        FROM LoHang l
        INNER JOIN SanPham sp ON l.MaSKU = sp.MaSKU
        INNER JOIN TonKho tk ON l.MaLo = tk.MaLo
        WHERE (@MaSKU IS NULL OR l.MaSKU = @MaSKU)
          AND tk.SoLuongKhaDung > 0
          AND l.TrangThai = N'Còn hạn'
        GROUP BY l.MaLo, l.MaSKU, l.NgaySanXuat, l.HanSuDung, l.TrangThai, l.SoLuongNhapBanDau, sp.TenSanPham
        ORDER BY l.HanSuDung ASC; -- FEFO
    END
    ELSE
    BEGIN
        -- Lấy tất cả lô
        SELECT l.*, sp.TenSanPham
        FROM LoHang l
        INNER JOIN SanPham sp ON l.MaSKU = sp.MaSKU
        WHERE (@MaSKU IS NULL OR l.MaSKU = @MaSKU)
        ORDER BY l.HanSuDung ASC;
    END
END
GO

-- =============================================
-- 6.4.3. XỬ LÝ PHIẾU NHẬP KHO
-- =============================================

/**
SP Name: dbo.sp_TaoPhieuNhapKho
Description: Tạo phiếu nhập kho mới
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Tạo phiếu nhập kho:
    - Tự động sinh mã phiếu nhập theo format: NHyyyyMM####
    - Kiểm tra người dùng và nhà cung cấp tồn tại
    - Trạng thái mặc định: 'Chờ duyệt'
**/
/** TestCase 
USE QuanLyKho;
GO
DECLARE @MaNhap NVARCHAR(20);
EXEC sp_TaoPhieuNhapKho
    @MaNhapHang = @MaNhap OUTPUT,
    @NgayNhap = '2025-01-29',
    @MaNguoiDung = 'NV001',
    @MaNhaCungCap = 'NCC001',
    @GhiChu = N'Phiếu nhập test';
SELECT @MaNhap AS MaNhapHang;
GO
**/
CREATE OR ALTER PROCEDURE sp_TaoPhieuNhapKho
    @MaNhapHang NVARCHAR(20) OUTPUT,
    @NgayNhap DATE,
    @MaNguoiDung NVARCHAR(20),
    @MaNhaCungCap NVARCHAR(20),
    @GhiChu NVARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        -- Kiểm tra người dùng tồn tại
        IF NOT EXISTS (SELECT 1 FROM NguoiDung WHERE MaND = @MaNguoiDung)
        BEGIN
            RAISERROR(N'Người dùng không tồn tại.', 16, 1);
            RETURN;
        END

        -- Kiểm tra nhà cung cấp tồn tại
        IF NOT EXISTS (SELECT 1 FROM NhaCungCap WHERE MaNhaCungCap = @MaNhaCungCap)
        BEGIN
            RAISERROR(N'Nhà cung cấp không tồn tại.', 16, 1);
            RETURN;
        END

        -- Sinh mã phiếu nhập tự động nếu chưa có
        IF @MaNhapHang IS NULL OR @MaNhapHang = ''
        BEGIN
            DECLARE @STT INT;
            SELECT @STT = ISNULL(MAX(CAST(RIGHT(MaNhapHang, 4) AS INT)), 0) + 1
            FROM NhapHang
            WHERE MaNhapHang LIKE 'NH' + FORMAT(GETDATE(), 'yyyyMM') + '%';

            SET @MaNhapHang = 'NH' + FORMAT(GETDATE(), 'yyyyMM') + RIGHT('0000' + CAST(@STT AS NVARCHAR(4)), 4);
        END

        -- Tạo phiếu nhập mới
        INSERT INTO NhapHang (MaNhapHang, NgayNhap, MaNguoiDung, MaNhaCungCap, GhiChu, TrangThai)
        VALUES (@MaNhapHang, @NgayNhap, @MaNguoiDung, @MaNhaCungCap, @GhiChu, N'Chờ duyệt');

        -- Trả về thông tin phiếu vừa tạo
        SELECT * FROM NhapHang WHERE MaNhapHang = @MaNhapHang;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_ThemChiTietPhieuNhap
Description: Thêm chi tiết vào phiếu nhập kho
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Thêm chi tiết phiếu nhập:
    - Chỉ thêm được khi phiếu ở trạng thái 'Chờ duyệt'
    - Kiểm tra sản phẩm, lô hàng tồn tại
    - Tự động sinh mã chi tiết: MaNhapHang_###
**/
/** TestCase 
USE QuanLyKho;
GO
DECLARE @MaCTNhap NVARCHAR(30);
EXEC sp_ThemChiTietPhieuNhap
    @MaCTNhap = @MaCTNhap OUTPUT,
    @MaNhapHang = 'NH2025010001',
    @MaSKU = 'SP001',
    @MaLo = 'LO001',
    @SoLuong = 100,
    @DonGiaNhap = 25000,
    @MaViTri = 'KHO01-K01-P01';
SELECT @MaCTNhap AS MaChiTiet;
GO
**/
CREATE OR ALTER PROCEDURE sp_ThemChiTietPhieuNhap
    @MaCTNhap NVARCHAR(30) OUTPUT,
    @MaNhapHang NVARCHAR(20),
    @MaSKU NVARCHAR(50),
    @MaLo NVARCHAR(50),
    @SoLuong DECIMAL(18,2),
    @DonGiaNhap DECIMAL(18,2),
    @MaViTri NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        -- Kiểm tra phiếu nhập tồn tại và chưa duyệt
        IF NOT EXISTS (SELECT 1 FROM NhapHang WHERE MaNhapHang = @MaNhapHang AND TrangThai = N'Chờ duyệt')
        BEGIN
            RAISERROR(N'Phiếu nhập không tồn tại hoặc đã được duyệt.', 16, 1);
            RETURN;
        END

        -- Kiểm tra sản phẩm tồn tại
        IF NOT EXISTS (SELECT 1 FROM SanPham WHERE MaSKU = @MaSKU)
        BEGIN
            RAISERROR(N'Sản phẩm không tồn tại.', 16, 1);
            RETURN;
        END

        -- Kiểm tra lô hàng tồn tại
        IF NOT EXISTS (SELECT 1 FROM LoHang WHERE MaLo = @MaLo AND MaSKU = @MaSKU)
        BEGIN
            RAISERROR(N'Lô hàng không tồn tại hoặc không khớp với sản phẩm.', 16, 1);
            RETURN;
        END

        -- Sinh mã chi tiết tự động
        IF @MaCTNhap IS NULL OR @MaCTNhap = ''
        BEGIN
            DECLARE @STT INT;
            SELECT @STT = ISNULL(MAX(CAST(RIGHT(MaCTNhap, 3) AS INT)), 0) + 1
            FROM CT_NhapHang
            WHERE MaNhapHang = @MaNhapHang;

            SET @MaCTNhap = @MaNhapHang + '_' + RIGHT('000' + CAST(@STT AS NVARCHAR(3)), 3);
        END

        -- Thêm chi tiết phiếu nhập
        INSERT INTO CT_NhapHang (MaCTNhap, MaNhapHang, MaSKU, MaLo, SoLuong, DonGiaNhap, MaViTri)
        VALUES (@MaCTNhap, @MaNhapHang, @MaSKU, @MaLo, @SoLuong, @DonGiaNhap, @MaViTri);

        -- Trả về thông tin chi tiết vừa thêm
        SELECT * FROM CT_NhapHang WHERE MaCTNhap = @MaCTNhap;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_SuaChiTietPhieuNhap
Description: Sửa chi tiết phiếu nhập kho
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Sửa chi tiết phiếu nhập:
    - Chỉ sửa được khi phiếu ở trạng thái 'Chờ duyệt'
    - Có thể sửa số lượng, đơn giá, vị trí
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_SuaChiTietPhieuNhap
    @MaCTNhap = 'NH2025010001_001',
    @SoLuong = 120,
    @DonGiaNhap = 26000;
GO
**/
CREATE OR ALTER PROCEDURE sp_SuaChiTietPhieuNhap
    @MaCTNhap NVARCHAR(30),
    @SoLuong DECIMAL(18,2) = NULL,
    @DonGiaNhap DECIMAL(18,2) = NULL,
    @MaViTri NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        -- Kiểm tra chi tiết tồn tại
        IF NOT EXISTS (SELECT 1 FROM CT_NhapHang WHERE MaCTNhap = @MaCTNhap)
        BEGIN
            RAISERROR(N'Chi tiết phiếu nhập không tồn tại.', 16, 1);
            RETURN;
        END

        -- Kiểm tra phiếu nhập chưa duyệt
        IF EXISTS (
            SELECT 1 FROM CT_NhapHang ct
            INNER JOIN NhapHang nh ON ct.MaNhapHang = nh.MaNhapHang
            WHERE ct.MaCTNhap = @MaCTNhap AND nh.TrangThai <> N'Chờ duyệt'
        )
        BEGIN
            RAISERROR(N'Không thể sửa chi tiết phiếu đã duyệt.', 16, 1);
            RETURN;
        END

        -- Cập nhật chi tiết
        UPDATE CT_NhapHang
        SET SoLuong = ISNULL(@SoLuong, SoLuong),
            DonGiaNhap = ISNULL(@DonGiaNhap, DonGiaNhap),
            MaViTri = ISNULL(@MaViTri, MaViTri)
        WHERE MaCTNhap = @MaCTNhap;

        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_XoaChiTietPhieuNhap
Description: Xóa chi tiết phiếu nhập kho
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Xóa chi tiết phiếu nhập:
    - Chỉ xóa được khi phiếu ở trạng thái 'Chờ duyệt'
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_XoaChiTietPhieuNhap
    @MaCTNhap = 'NH2025010001_001';
GO
**/
CREATE OR ALTER PROCEDURE sp_XoaChiTietPhieuNhap
    @MaCTNhap NVARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        -- Kiểm tra phiếu chưa duyệt
        IF EXISTS (
            SELECT 1 FROM CT_NhapHang ct
            INNER JOIN NhapHang nh ON ct.MaNhapHang = nh.MaNhapHang
            WHERE ct.MaCTNhap = @MaCTNhap AND nh.TrangThai <> N'Chờ duyệt'
        )
        BEGIN
            RAISERROR(N'Không thể xóa chi tiết phiếu đã duyệt.', 16, 1);
            RETURN;
        END

        -- Xóa chi tiết
        DELETE FROM CT_NhapHang WHERE MaCTNhap = @MaCTNhap;

        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_DuyetPhieuNhapKho
Description: Duyệt phiếu nhập kho và cập nhật tồn kho
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Duyệt phiếu nhập kho:
    - Kiểm tra phiếu ở trạng thái 'Chờ duyệt'
    - Kiểm tra có chi tiết phiếu nhập
    - Cập nhật trạng thái phiếu thành 'Đã nhập'
    - Tự động cập nhật tồn kho (tạo mới hoặc cộng thêm)
    - Ghi nhận người duyệt và thời gian duyệt
**/
/** TestCase 
USE QuanLyKho;
GO
DECLARE @KetQua NVARCHAR(500);
EXEC sp_DuyetPhieuNhapKho
    @MaNhapHang = 'NH2025010001',
    @MaNguoiDuyet = 'QL001',
    @GhiChuDuyet = N'Đã kiểm tra và duyệt',
    @KetQua = @KetQua OUTPUT;
SELECT @KetQua AS KetQua;
GO
**/
CREATE OR ALTER PROCEDURE sp_DuyetPhieuNhapKho
    @MaNhapHang NVARCHAR(20),
    @MaNguoiDuyet NVARCHAR(20),
    @GhiChuDuyet NVARCHAR(1000) = NULL,
    @KetQua NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Kiểm tra phiếu tồn tại và đang chờ duyệt
        IF NOT EXISTS (SELECT 1 FROM NhapHang WHERE MaNhapHang = @MaNhapHang AND TrangThai = N'Chờ duyệt')
        BEGIN
            SET @KetQua = N'Phiếu nhập không tồn tại hoặc đã được duyệt.';
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Kiểm tra có chi tiết không
        IF NOT EXISTS (SELECT 1 FROM CT_NhapHang WHERE MaNhapHang = @MaNhapHang)
        BEGIN
            SET @KetQua = N'Phiếu nhập chưa có chi tiết.';
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Cập nhật trạng thái phiếu nhập
        UPDATE NhapHang
        SET TrangThai = N'Đã nhập',
            NguoiDuyet = @MaNguoiDuyet,
            ThoiGianDuyet = GETDATE(),
            GhiChu = ISNULL(@GhiChuDuyet, GhiChu)
        WHERE MaNhapHang = @MaNhapHang;

        -- Cập nhật hoặc thêm mới tồn kho
        -- Thêm mới nếu chưa có
        INSERT INTO TonKho (MaTonKho, MaKho, MaSKU, MaLo, MaViTri, MaDonViTinh, SoLuongTon, SoLuongDatCoc)
        SELECT 
            'TK_' + @MaNhapHang + '_' + ct.MaCTNhap,
            vt.MaKho,
            ct.MaSKU,
            ct.MaLo,
            ct.MaViTri,
            sp.MaDonViTinh,
            0, -- Trigger sẽ cập nhật
            0
        FROM CT_NhapHang ct
        INNER JOIN SanPham sp ON ct.MaSKU = sp.MaSKU
        INNER JOIN ViTriKho vt ON ct.MaViTri = vt.MaViTri
        WHERE ct.MaNhapHang = @MaNhapHang
          AND NOT EXISTS (
              SELECT 1 FROM TonKho tk 
              WHERE tk.MaSKU = ct.MaSKU 
                AND tk.MaLo = ct.MaLo 
                AND tk.MaViTri = ct.MaViTri
          );

        -- Cập nhật số lượng tồn
        UPDATE tk
        SET tk.SoLuongTon = tk.SoLuongTon + ct.SoLuong,
            tk.NgayCapNhatCuoi = GETDATE()
        FROM TonKho tk
        INNER JOIN CT_NhapHang ct ON tk.MaSKU = ct.MaSKU 
                                  AND tk.MaLo = ct.MaLo 
                                  AND tk.MaViTri = ct.MaViTri
        WHERE ct.MaNhapHang = @MaNhapHang;

        SET @KetQua = N'Duyệt phiếu nhập thành công.';
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @KetQua = N'Lỗi: ' + ERROR_MESSAGE();
    END CATCH
END
GO

/**
SP Name: dbo.sp_LayChiTietPhieuNhap
Description: Lấy thông tin chi tiết phiếu nhập kho
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Lấy chi tiết phiếu nhập bao gồm:
    - Thông tin header phiếu nhập
    - Danh sách chi tiết sản phẩm
    - Thông tin nhà cung cấp, người tạo, người duyệt
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_LayChiTietPhieuNhap @MaNhapHang = 'NH2025010001';
GO
**/
CREATE OR ALTER PROCEDURE sp_LayChiTietPhieuNhap
    @MaNhapHang NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Header
    SELECT nh.*, ncc.TenNhaCungCap, nd.Ten AS TenNguoiTao, nd2.Ten AS TenNguoiDuyet
    FROM NhapHang nh
    INNER JOIN NhaCungCap ncc ON nh.MaNhaCungCap = ncc.MaNhaCungCap
    INNER JOIN NguoiDung nd ON nh.MaNguoiDung = nd.MaND
    LEFT JOIN NguoiDung nd2 ON nh.NguoiDuyet = nd2.MaND
    WHERE nh.MaNhapHang = @MaNhapHang;

    -- Chi tiết
    SELECT ct.*, sp.TenSanPham, sp.MaDonViTinh, dvt.TenDonVi, l.HanSuDung, vt.MaKho
    FROM CT_NhapHang ct
    INNER JOIN SanPham sp ON ct.MaSKU = sp.MaSKU
    INNER JOIN DonViTinh dvt ON sp.MaDonViTinh = dvt.MaDonViTinh
    INNER JOIN LoHang l ON ct.MaLo = l.MaLo
    LEFT JOIN ViTriKho vt ON ct.MaViTri = vt.MaViTri
    WHERE ct.MaNhapHang = @MaNhapHang;
END
GO

-- =============================================
-- 6.4.4. XỬ LÝ PHIẾU XUẤT KHO (F06.01, F06.02)
-- =============================================

/**
SP Name: dbo.sp_TaoPhieuXuatKho
Description: Tạo phiếu xuất kho mới
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Tạo phiếu xuất kho:
    - Tự động sinh mã phiếu xuất theo format: XHyyyyMM####
    - Kiểm tra người dùng tồn tại
    - Trạng thái mặc định: 'Chờ duyệt'
**/
/** TestCase 
USE QuanLyKho;
GO
DECLARE @MaXuat NVARCHAR(20);
EXEC sp_TaoPhieuXuatKho
    @MaXuatHang = @MaXuat OUTPUT,
    @NgayXuat = '2025-01-29',
    @MaNguoiDung = 'NV001',
    @GhiChu = N'Phiếu xuất test';
SELECT @MaXuat AS MaXuatHang;
GO
**/
CREATE OR ALTER PROCEDURE sp_TaoPhieuXuatKho
    @MaXuatHang NVARCHAR(20) OUTPUT,
    @NgayXuat DATE,
    @MaNguoiDung NVARCHAR(20),
    @GhiChu NVARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Sinh mã phiếu xuất tự động nếu không truyền vào
        IF @MaXuatHang IS NULL OR @MaXuatHang = ''
        BEGIN
            DECLARE @SoThuTu INT;
            SELECT @SoThuTu = ISNULL(MAX(CAST(RIGHT(MaXuatHang, 4) AS INT)), 0) + 1
            FROM XuatHang
            WHERE MaXuatHang LIKE 'XH' + FORMAT(@NgayXuat, 'yyyyMM') + '%';
            
            SET @MaXuatHang = 'XH' + FORMAT(@NgayXuat, 'yyyyMM') + RIGHT('0000' + CAST(@SoThuTu AS NVARCHAR(4)), 4);
        END

        -- Kiểm tra người dùng tồn tại
        IF NOT EXISTS (SELECT 1 FROM NguoiDung WHERE MaND = @MaNguoiDung)
        BEGIN
            RAISERROR(N'Người dùng không tồn tại.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Tạo phiếu xuất
        INSERT INTO XuatHang (MaXuatHang, NgayXuat, MaNguoiDung, TrangThai, GhiChu)
        VALUES (@MaXuatHang, @NgayXuat, @MaNguoiDung, N'Chờ duyệt', @GhiChu);

        COMMIT TRANSACTION;

        -- Trả về thông tin phiếu vừa tạo
        SELECT * FROM XuatHang WHERE MaXuatHang = @MaXuatHang;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_ThemChiTietPhieuXuat
Description: Thêm chi tiết vào phiếu xuất kho (hỗ trợ quét QR - F06.01)
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Thêm chi tiết phiếu xuất:
    - Chỉ thêm được khi phiếu ở trạng thái 'Chờ duyệt'
    - Kiểm tra lô hàng tồn tại và chưa hết hạn
    - Kiểm tra tồn kho đủ để xuất
    - Tự động chọn vị trí có tồn lớn nhất nếu không chỉ định
    - Tự động sinh mã chi tiết: MaXuatHang_###
**/
/** TestCase 
USE QuanLyKho;
GO
DECLARE @MaCTXuat NVARCHAR(30);
EXEC sp_ThemChiTietPhieuXuat
    @MaCTXuat = @MaCTXuat OUTPUT,
    @MaXuatHang = 'XH2025010001',
    @MaSKU = 'SP001',
    @MaLo = 'LO001',
    @SoLuong = 50,
    @DonGiaXuat = 28000,
    @MaViTri = 'KHO01-K01-P01';
SELECT @MaCTXuat AS MaChiTiet;
GO
**/
CREATE OR ALTER PROCEDURE sp_ThemChiTietPhieuXuat
    @MaCTXuat NVARCHAR(30) OUTPUT,
    @MaXuatHang NVARCHAR(20),
    @MaSKU NVARCHAR(50),
    @MaLo NVARCHAR(50),
    @SoLuong DECIMAL(18,2),
    @DonGiaXuat DECIMAL(18,2),
    @MaViTri NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Kiểm tra phiếu xuất tồn tại và chưa duyệt
        IF NOT EXISTS (SELECT 1 FROM XuatHang WHERE MaXuatHang = @MaXuatHang AND TrangThai = N'Chờ duyệt')
        BEGIN
            RAISERROR(N'Phiếu xuất không tồn tại hoặc đã được duyệt.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Kiểm tra lô hàng tồn tại và chưa hết hạn
        IF NOT EXISTS (SELECT 1 FROM LoHang WHERE MaLo = @MaLo AND MaSKU = @MaSKU)
        BEGIN
            RAISERROR(N'Lô hàng không tồn tại hoặc không thuộc sản phẩm này.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM LoHang WHERE MaLo = @MaLo AND HanSuDung < GETDATE())
        BEGIN
            RAISERROR(N'Không thể xuất lô hàng đã hết hạn sử dụng.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Kiểm tra tồn kho đủ để xuất
        IF NOT EXISTS (
            SELECT 1 FROM TonKho 
            WHERE MaSKU = @MaSKU 
              AND MaLo = @MaLo 
              AND (@MaViTri IS NULL OR MaViTri = @MaViTri)
              AND SoLuongKhaDung >= @SoLuong
        )
        BEGIN
            RAISERROR(N'Tồn kho không đủ để xuất số lượng yêu cầu.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Sinh mã chi tiết tự động
        IF @MaCTXuat IS NULL OR @MaCTXuat = ''
        BEGIN
            DECLARE @SoThuTuCT INT;
            SELECT @SoThuTuCT = ISNULL(MAX(CAST(RIGHT(MaCTXuat, 3) AS INT)), 0) + 1
            FROM CT_XuatHang
            WHERE MaXuatHang = @MaXuatHang;
            
            SET @MaCTXuat = @MaXuatHang + '_' + RIGHT('000' + CAST(@SoThuTuCT AS NVARCHAR(3)), 3);
        END

        -- Nếu không chỉ định vị trí, lấy vị trí có tồn lớn nhất (FEFO)
        IF @MaViTri IS NULL
        BEGIN
            SELECT TOP 1 @MaViTri = MaViTri
            FROM TonKho
            WHERE MaSKU = @MaSKU AND MaLo = @MaLo AND SoLuongKhaDung >= @SoLuong
            ORDER BY SoLuongKhaDung DESC;
        END

        -- Thêm chi tiết phiếu xuất
        INSERT INTO CT_XuatHang (MaCTXuat, MaXuatHang, MaSKU, MaLo, SoLuong, DonGiaXuat, MaViTri)
        VALUES (@MaCTXuat, @MaXuatHang, @MaSKU, @MaLo, @SoLuong, @DonGiaXuat, @MaViTri);

        COMMIT TRANSACTION;

        -- Trả về chi tiết vừa thêm
        SELECT * FROM CT_XuatHang WHERE MaCTXuat = @MaCTXuat;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_SuaChiTietPhieuXuat
Description: Sửa chi tiết phiếu xuất kho
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Sửa chi tiết phiếu xuất:
    - Chỉ sửa được khi phiếu ở trạng thái 'Chờ duyệt'
    - Có thể sửa số lượng, đơn giá, vị trí
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_SuaChiTietPhieuXuat
    @MaCTXuat = 'XH2025010001_001',
    @SoLuong = 40,
    @DonGiaXuat = 29000;
GO
**/
CREATE OR ALTER PROCEDURE sp_SuaChiTietPhieuXuat
    @MaCTXuat NVARCHAR(30),
    @SoLuong DECIMAL(18,2) = NULL,
    @DonGiaXuat DECIMAL(18,2) = NULL,
    @MaViTri NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Kiểm tra chi tiết tồn tại
        IF NOT EXISTS (SELECT 1 FROM CT_XuatHang WHERE MaCTXuat = @MaCTXuat)
        BEGIN
            RAISERROR(N'Chi tiết phiếu xuất không tồn tại.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Kiểm tra phiếu chưa duyệt
        IF EXISTS (
            SELECT 1 FROM CT_XuatHang ct
            INNER JOIN XuatHang xh ON xh.MaXuatHang = ct.MaXuatHang
            WHERE ct.MaCTXuat = @MaCTXuat AND xh.TrangThai != N'Chờ duyệt'
        )
        BEGIN
            RAISERROR(N'Không thể sửa chi tiết của phiếu đã duyệt.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Cập nhật thông tin
        UPDATE CT_XuatHang
        SET SoLuong = ISNULL(@SoLuong, SoLuong),
            DonGiaXuat = ISNULL(@DonGiaXuat, DonGiaXuat),
            MaViTri = ISNULL(@MaViTri, MaViTri)
        WHERE MaCTXuat = @MaCTXuat;

        COMMIT TRANSACTION;

        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_DuyetPhieuXuatKho
Description: Duyệt phiếu xuất kho và cập nhật tồn kho (F06.02)
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Duyệt phiếu xuất kho:
    - Kiểm tra phiếu ở trạng thái 'Chờ duyệt'
    - Kiểm tra có chi tiết phiếu xuất
    - Kiểm tra tồn kho đủ cho tất cả dòng
    - Cập nhật trạng thái phiếu thành 'Đã xuất'
    - Tự động giảm tồn kho
    - Ghi nhận người duyệt và thời gian duyệt
**/
/** TestCase 
USE QuanLyKho;
GO
DECLARE @KetQua NVARCHAR(500);
EXEC sp_DuyetPhieuXuatKho
    @MaXuatHang = 'XH2025010001',
    @MaNguoiDuyet = 'QL001',
    @GhiChuDuyet = N'Đã kiểm tra và duyệt xuất',
    @KetQua = @KetQua OUTPUT;
SELECT @KetQua AS KetQua;
GO
**/
CREATE OR ALTER PROCEDURE sp_DuyetPhieuXuatKho
    @MaXuatHang NVARCHAR(20),
    @MaNguoiDuyet NVARCHAR(20),
    @GhiChuDuyet NVARCHAR(1000) = NULL,
    @KetQua NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Kiểm tra phiếu tồn tại
        IF NOT EXISTS (SELECT 1 FROM XuatHang WHERE MaXuatHang = @MaXuatHang)
        BEGIN
            SET @KetQua = N'Phiếu xuất không tồn tại.';
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Kiểm tra trạng thái
        IF EXISTS (SELECT 1 FROM XuatHang WHERE MaXuatHang = @MaXuatHang AND TrangThai != N'Chờ duyệt')
        BEGIN
            SET @KetQua = N'Phiếu xuất đã được duyệt hoặc đã hủy.';
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Kiểm tra có chi tiết không
        IF NOT EXISTS (SELECT 1 FROM CT_XuatHang WHERE MaXuatHang = @MaXuatHang)
        BEGIN
            SET @KetQua = N'Phiếu xuất chưa có chi tiết.';
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Kiểm tra tồn kho đủ cho tất cả dòng
        IF EXISTS (
            SELECT 1 FROM CT_XuatHang ct
            LEFT JOIN TonKho t ON t.MaSKU = ct.MaSKU 
                              AND t.MaLo = ct.MaLo 
                              AND t.MaViTri = ct.MaViTri
            WHERE ct.MaXuatHang = @MaXuatHang 
              AND (t.MaTonKho IS NULL OR t.SoLuongKhaDung < ct.SoLuong)
        )
        BEGIN
            SET @KetQua = N'Tồn kho không đủ để xuất. Vui lòng kiểm tra lại.';
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Cập nhật trạng thái phiếu xuất
        UPDATE XuatHang
        SET TrangThai = N'Đã xuất',
            NguoiDuyet = @MaNguoiDuyet,
            ThoiGianDuyet = GETDATE(),
            GhiChu = ISNULL(@GhiChuDuyet, GhiChu)
        WHERE MaXuatHang = @MaXuatHang;

        -- Cập nhật tồn kho trực tiếp
        UPDATE t
        SET t.SoLuongTon = t.SoLuongTon - ct.SoLuong,
            t.NgayCapNhatCuoi = GETDATE()
        FROM TonKho t
        INNER JOIN CT_XuatHang ct ON ct.MaSKU = t.MaSKU 
                                  AND ct.MaLo = t.MaLo 
                                  AND ct.MaViTri = t.MaViTri
        WHERE ct.MaXuatHang = @MaXuatHang;

        COMMIT TRANSACTION;

        SET @KetQua = N'Duyệt phiếu xuất thành công. Tồn kho đã được cập nhật.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @KetQua = N'Lỗi: ' + ERROR_MESSAGE();
    END CATCH
END
GO

/**
SP Name: dbo.sp_LayChiTietPhieuXuat
Description: Lấy thông tin chi tiết phiếu xuất kho
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Lấy chi tiết phiếu xuất bao gồm:
    - Thông tin header phiếu xuất
    - Danh sách chi tiết sản phẩm
    - Thông tin người tạo, người duyệt, vị trí kho
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_LayChiTietPhieuXuat @MaXuatHang = 'XH2025010001';
GO
**/
CREATE OR ALTER PROCEDURE sp_LayChiTietPhieuXuat
    @MaXuatHang NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    -- Lấy header
    SELECT xh.*, nd.Ten AS NguoiLapPhieu, nd2.Ten AS NguoiDuyetPhieu
    FROM XuatHang xh
    LEFT JOIN NguoiDung nd ON nd.MaND = xh.MaNguoiDung
    LEFT JOIN NguoiDung nd2 ON nd2.MaND = xh.NguoiDuyet
    WHERE xh.MaXuatHang = @MaXuatHang;

    -- Lấy chi tiết
    SELECT ct.*, sp.TenSanPham, sp.MaVach, lh.HanSuDung, 
           vt.Ke, vt.Day, vt.Hang, vt.Tang
    FROM CT_XuatHang ct
    INNER JOIN SanPham sp ON sp.MaSKU = ct.MaSKU
    INNER JOIN LoHang lh ON lh.MaLo = ct.MaLo
    LEFT JOIN ViTriKho vt ON vt.MaViTri = ct.MaViTri
    WHERE ct.MaXuatHang = @MaXuatHang
    ORDER BY ct.MaCTXuat;
END
GO

-- =============================================
-- 6.4.5. XỬ LÝ PHIẾU CHUYỂN KHO (F07.01 - F07.05)
-- =============================================

/**
SP Name: dbo.sp_TaoPhieuChuyenKho
Description: Tạo phiếu chuyển kho mới (F07.01)
Created at: 26/01/2026
Created by: Nhom2_DoThiToTrinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Tạo phiếu chuyển kho:
    - Tự động sinh mã phiếu chuyển theo format: CKyyyyMM####
    - Kiểm tra kho đi và kho đến không trùng nhau
    - Kiểm tra kho đi và kho đến tồn tại
    - Kiểm tra người dùng tồn tại
    - Trạng thái mặc định: 'Chờ duyệt'
**/
/** TestCase 
USE QuanLyKho;
GO
DECLARE @MaChuyen NVARCHAR(20);
EXEC sp_TaoPhieuChuyenKho
    @MaChuyenKho = @MaChuyen OUTPUT,
    @KhoDi = 'KHO01',
    @KhoDen = 'KHO02',
    @MaNguoiDung = 'QL001',
    @GhiChu = N'Phiếu chuyển test';
SELECT @MaChuyen AS MaChuyenKho;
GO
**/
CREATE OR ALTER PROCEDURE sp_TaoPhieuChuyenKho
    @MaChuyenKho NVARCHAR(20) OUTPUT,
    @KhoDi NVARCHAR(20),
    @KhoDen NVARCHAR(20),
    @MaNguoiDung NVARCHAR(20),
    @GhiChu NVARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Kiểm tra kho đi và kho đến không trùng nhau
        IF @KhoDi = @KhoDen
        BEGIN
            RAISERROR(N'Kho đi và kho đến không được trùng nhau.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Kiểm tra kho tồn tại
        IF NOT EXISTS (SELECT 1 FROM Kho WHERE MaKho = @KhoDi)
        BEGIN
            RAISERROR(N'Kho đi không tồn tại trong hệ thống.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM Kho WHERE MaKho = @KhoDen)
        BEGIN
            RAISERROR(N'Kho đến không tồn tại trong hệ thống.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Kiểm tra người dùng tồn tại
        IF NOT EXISTS (SELECT 1 FROM NguoiDung WHERE MaND = @MaNguoiDung)
        BEGIN
            RAISERROR(N'Người dùng không tồn tại.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Sinh mã phiếu chuyển tự động nếu không truyền vào
        IF @MaChuyenKho IS NULL OR @MaChuyenKho = ''
        BEGIN
            DECLARE @SoThuTu INT;
            SELECT @SoThuTu = ISNULL(MAX(CAST(RIGHT(MaChuyenKho, 4) AS INT)), 0) + 1
            FROM ChuyenKho
            WHERE MaChuyenKho LIKE 'CK' + FORMAT(GETDATE(), 'yyyyMM') + '%';
            
            SET @MaChuyenKho = 'CK' + FORMAT(GETDATE(), 'yyyyMM') + RIGHT('0000' + CAST(@SoThuTu AS NVARCHAR(4)), 4);
        END

        -- Tạo phiếu chuyển kho
        INSERT INTO ChuyenKho (MaChuyenKho, KhoDi, KhoDen, TrangThai, MaNguoiDung, GhiChu)
        VALUES (@MaChuyenKho, @KhoDi, @KhoDen, N'Chờ duyệt', @MaNguoiDung, @GhiChu);

        COMMIT TRANSACTION;

        -- Trả về thông tin phiếu vừa tạo
        SELECT * FROM ChuyenKho WHERE MaChuyenKho = @MaChuyenKho;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_ThemChiTietChuyenKho
Description: Thêm chi tiết vào phiếu chuyển kho (F07.02 - Hỗ trợ quét QR)
Created at: 26/01/2026
Created by: Nhom2_DoThiToTrinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Thêm chi tiết phiếu chuyển:
    - Chỉ thêm được khi phiếu ở trạng thái 'Chờ duyệt' hoặc 'Đang vận chuyển'
    - Kiểm tra sản phẩm và lô hàng tồn tại
    - Tự động chọn vị trí đi có tồn lớn nhất nếu không chỉ định
    - Kiểm tra tồn kho đủ để chuyển
    - Tự động sinh mã chi tiết: MaChuyenKho_###
**/
/** TestCase 
USE QuanLyKho;
GO
DECLARE @MaCTChuyen NVARCHAR(30);
EXEC sp_ThemChiTietChuyenKho
    @MaCTChuyen = @MaCTChuyen OUTPUT,
    @MaChuyenKho = 'CK2025010001',
    @MaSKU = 'SP001',
    @MaLo = 'LO001',
    @SoLuong = 30,
    @MaViTriDi = 'KHO01-K01-P01',
    @MaViTriDen = 'KHO02-K01-P01';
SELECT @MaCTChuyen AS MaChiTiet;
GO
**/
CREATE OR ALTER PROCEDURE sp_ThemChiTietChuyenKho
    @MaCTChuyen NVARCHAR(30) OUTPUT,
    @MaChuyenKho NVARCHAR(20),
    @MaSKU NVARCHAR(50),
    @MaLo NVARCHAR(50),
    @SoLuong DECIMAL(18,2),
    @MaViTriDi NVARCHAR(50) = NULL,
    @MaViTriDen NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Kiểm tra phiếu chuyển tồn tại và chưa hoàn thành
        DECLARE @KhoDi NVARCHAR(20), @KhoDen NVARCHAR(20), @TrangThai NVARCHAR(50);
        
        SELECT @KhoDi = KhoDi, @KhoDen = KhoDen, @TrangThai = TrangThai
        FROM ChuyenKho 
        WHERE MaChuyenKho = @MaChuyenKho;

        IF @KhoDi IS NULL
        BEGIN
            RAISERROR(N'Phiếu chuyển kho không tồn tại.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        IF @TrangThai NOT IN (N'Chờ duyệt', N'Đang vận chuyển')
        BEGIN
            RAISERROR(N'Không thể thêm chi tiết cho phiếu đã hoàn thành hoặc đã hủy.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Kiểm tra sản phẩm và lô hàng tồn tại
        IF NOT EXISTS (SELECT 1 FROM SanPham WHERE MaSKU = @MaSKU)
        BEGIN
            RAISERROR(N'Sản phẩm không tồn tại.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM LoHang WHERE MaLo = @MaLo AND MaSKU = @MaSKU)
        BEGIN
            RAISERROR(N'Lô hàng không tồn tại hoặc không thuộc sản phẩm này.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Nếu không chỉ định vị trí đi, lấy vị trí có tồn lớn nhất tại kho đi
        IF @MaViTriDi IS NULL
        BEGIN
            SELECT TOP 1 @MaViTriDi = MaViTri
            FROM TonKho
            WHERE MaSKU = @MaSKU 
              AND MaLo = @MaLo 
              AND MaKho = @KhoDi
              AND SoLuongKhaDung >= @SoLuong
            ORDER BY SoLuongKhaDung DESC;

            IF @MaViTriDi IS NULL
            BEGIN
                RAISERROR(N'Không tìm thấy vị trí có đủ tồn kho tại kho đi.', 16, 1);
                ROLLBACK TRANSACTION;
                RETURN;
            END
        END

        -- Kiểm tra tồn kho đủ để chuyển
        IF NOT EXISTS (
            SELECT 1 FROM TonKho
            WHERE MaSKU = @MaSKU
              AND MaLo = @MaLo
              AND MaViTri = @MaViTriDi
              AND MaKho = @KhoDi
              AND SoLuongKhaDung >= @SoLuong
        )
        BEGIN
            RAISERROR(N'Tồn kho tại vị trí đi không đủ để chuyển số lượng yêu cầu.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Sinh mã chi tiết tự động
        IF @MaCTChuyen IS NULL OR @MaCTChuyen = ''
        BEGIN
            DECLARE @SoThuTuCT INT;
            SELECT @SoThuTuCT = ISNULL(MAX(CAST(RIGHT(MaCTChuyen, 3) AS INT)), 0) + 1
            FROM CT_ChuyenKho
            WHERE MaChuyenKho = @MaChuyenKho;
            
            SET @MaCTChuyen = @MaChuyenKho + '_' + RIGHT('000' + CAST(@SoThuTuCT AS NVARCHAR(3)), 3);
        END

        -- Thêm chi tiết phiếu chuyển
        INSERT INTO CT_ChuyenKho (MaCTChuyen, MaChuyenKho, MaSKU, MaLo, SoLuong, MaViTriDi, MaViTriDen)
        VALUES (@MaCTChuyen, @MaChuyenKho, @MaSKU, @MaLo, @SoLuong, @MaViTriDi, @MaViTriDen);

        COMMIT TRANSACTION;

        -- Trả về chi tiết vừa thêm
        SELECT * FROM CT_ChuyenKho WHERE MaCTChuyen = @MaCTChuyen;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_CapNhatTrangThaiChuyenKho
Description: Cập nhật trạng thái phiếu chuyển kho (F07.03, F07.04)
Created at: 26/01/2026
Created by: Nhom2_NguyenMinhThuan
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Cập nhật trạng thái phiếu chuyển:
    - Kiểm tra phiếu có chi tiết
    - Nếu chuyển sang 'Đã nhận': tự động gán thời gian nhận, yêu cầu người xác nhận
    - Trigger sẽ tự động xử lý cập nhật tồn kho khi trạng thái = 'Đã nhận'
**/
/** TestCase 
USE QuanLyKho;
GO
-- Chuyển sang "Đang vận chuyển"
DECLARE @KetQua1 NVARCHAR(500);
EXEC sp_CapNhatTrangThaiChuyenKho
    @MaChuyenKho = 'CK2025010001',
    @TrangThai = N'Đang vận chuyển',
    @KetQua = @KetQua1 OUTPUT;
SELECT @KetQua1 AS KetQua;
GO

-- Xác nhận "Đã nhận"
DECLARE @KetQua2 NVARCHAR(500);
EXEC sp_CapNhatTrangThaiChuyenKho
    @MaChuyenKho = 'CK2025010001',
    @TrangThai = N'Đã nhận',
    @MaNguoiXacNhan = 'QL002',
    @KetQua = @KetQua2 OUTPUT;
SELECT @KetQua2 AS KetQua;
GO
**/
CREATE OR ALTER PROCEDURE sp_CapNhatTrangThaiChuyenKho
    @MaChuyenKho NVARCHAR(20),
    @TrangThai NVARCHAR(50),
    @MaNguoiXacNhan NVARCHAR(20) = NULL,
    @ThoiGianNhan DATETIME = NULL,
    @GhiChu NVARCHAR(1000) = NULL,
    @KetQua NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Kiểm tra phiếu tồn tại
        IF NOT EXISTS (SELECT 1 FROM ChuyenKho WHERE MaChuyenKho = @MaChuyenKho)
        BEGIN
            SET @KetQua = N'Phiếu chuyển kho không tồn tại.';
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Kiểm tra có chi tiết không
        IF NOT EXISTS (SELECT 1 FROM CT_ChuyenKho WHERE MaChuyenKho = @MaChuyenKho)
        BEGIN
            SET @KetQua = N'Phiếu chuyển chưa có chi tiết.';
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Nếu chuyển sang trạng thái "Đã nhận", tự động gán thời gian nhận
        IF @TrangThai = N'Đã nhận'
        BEGIN
            SET @ThoiGianNhan = ISNULL(@ThoiGianNhan, GETDATE());
            
            -- Kiểm tra người xác nhận
            IF @MaNguoiXacNhan IS NULL
            BEGIN
                SET @KetQua = N'Cần có người xác nhận khi chuyển sang trạng thái Đã nhận.';
                ROLLBACK TRANSACTION;
                RETURN;
            END
        END

        -- Cập nhật trạng thái phiếu chuyển
        UPDATE ChuyenKho
        SET TrangThai = @TrangThai,
            NguoiXacNhan = ISNULL(@MaNguoiXacNhan, NguoiXacNhan),
            ThoiGianNhan = ISNULL(@ThoiGianNhan, ThoiGianNhan),
            GhiChu = ISNULL(@GhiChu, GhiChu)
        WHERE MaChuyenKho = @MaChuyenKho;

        -- Trigger trig_AfterUpdate_PhieuChuyenKho_TrangThai sẽ tự động xử lý cập nhật tồn kho
        -- khi TrangThai = 'Đã nhận'

        COMMIT TRANSACTION;

        SET @KetQua = N'Cập nhật trạng thái phiếu chuyển thành công.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @KetQua = N'Lỗi: ' + ERROR_MESSAGE();
    END CATCH
END
GO

/**
SP Name: dbo.sp_LayChiTietPhieuChuyenKho
Description: Lấy thông tin chi tiết phiếu chuyển kho (F07.05)
Created at: 26/01/2026
Created by: Nhom2_DoThiToTrinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
    Note: Lấy chi tiết phiếu chuyển bao gồm:
    - Thông tin header phiếu chuyển
    - Thông tin kho đi, kho đến
    - Danh sách chi tiết sản phẩm với vị trí đi và vị trí đến
    - Thông tin người tạo, người xác nhận
**/
/** TestCase 
USE QuanLyKho;
GO
EXEC sp_LayChiTietPhieuChuyenKho @MaChuyenKho = 'CK2025010001';
GO
**/
CREATE OR ALTER PROCEDURE sp_LayChiTietPhieuChuyenKho
    @MaChuyenKho NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    -- Lấy header
    SELECT ck.*, 
           k1.TenKho AS TenKhoDi, k2.TenKho AS TenKhoDen,
           nd1.Ten AS NguoiLapPhieu, nd2.Ten AS NguoiXacNhanPhieu
    FROM ChuyenKho ck
    LEFT JOIN Kho k1 ON k1.MaKho = ck.KhoDi
    LEFT JOIN Kho k2 ON k2.MaKho = ck.KhoDen
    LEFT JOIN NguoiDung nd1 ON nd1.MaND = ck.MaNguoiDung
    LEFT JOIN NguoiDung nd2 ON nd2.MaND = ck.NguoiXacNhan
    WHERE ck.MaChuyenKho = @MaChuyenKho;

    -- Lấy chi tiết
    SELECT ct.*, 
           sp.TenSanPham, sp.MaVach, 
           lh.HanSuDung,
           vt1.Ke AS KeDi, vt1.Day AS DayDi, vt1.Hang AS HangDi,
           vt2.Ke AS KeDen, vt2.Day AS DayDen, vt2.Hang AS HangDen
    FROM CT_ChuyenKho ct
    INNER JOIN SanPham sp ON sp.MaSKU = ct.MaSKU
    INNER JOIN LoHang lh ON lh.MaLo = ct.MaLo
    LEFT JOIN ViTriKho vt1 ON vt1.MaViTri = ct.MaViTriDi
    LEFT JOIN ViTriKho vt2 ON vt2.MaViTri = ct.MaViTriDen
    WHERE ct.MaChuyenKho = @MaChuyenKho
    ORDER BY ct.MaCTChuyen;
END
GO

-- =============================================
-- 6.4.6. XỬ LÝ KIỂM KÊ KHO (F08.01 - F08.03)
-- =============================================

/**
SP Name: dbo.sp_TaoPhieuKiemKe
Description: Tạo phiếu kiểm kê mới và tự động sinh chi tiết kiểm kê từ tồn kho hiện tại
Created at: 26/01/2026
Created by: Nhom2_KieuVietHung
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Tự động sinh mã phiếu kiểm kê theo format: KK{yyyyMM}{0001-9999}
- Tự động tạo chi tiết kiểm kê từ tất cả các sản phẩm tồn kho > 0
- Trạng thái mặc định: 'Đang kiểm kê'
- SL_ThucTe ban đầu = 0, sẽ được cập nhật khi quét QR
*/
/**
TestCase:
USE [WMS_Database];
GO
DECLARE 
    @MaKiemKe NVARCHAR(20) = NULL;

EXEC dbo.sp_TaoPhieuKiemKe
    @MaKiemKe = @MaKiemKe OUTPUT,
    @MaKho = 'KHO001',
    @NgayKiemKe = '2026-01-30',
    @MaNguoiDung = 'ND001',
    @GhiChu = N'Kiểm kê định kỳ cuối tháng 01/2026';

SELECT @MaKiemKe AS MaKiemKeVuaTao;
GO
*/
CREATE OR ALTER PROCEDURE sp_TaoPhieuKiemKe
    @MaKiemKe NVARCHAR(20) OUTPUT,
    @MaKho NVARCHAR(20),
    @NgayKiemKe DATE,
    @MaNguoiDung NVARCHAR(20),
    @GhiChu NVARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Kiểm tra kho tồn tại
        IF NOT EXISTS (SELECT 1 FROM Kho WHERE MaKho = @MaKho)
        BEGIN
            RAISERROR(N'Kho không tồn tại trong hệ thống.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Kiểm tra người dùng tồn tại
        IF NOT EXISTS (SELECT 1 FROM NguoiDung WHERE MaND = @MaNguoiDung)
        BEGIN
            RAISERROR(N'Người dùng không tồn tại.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Sinh mã phiếu kiểm kê tự động
        IF @MaKiemKe IS NULL OR @MaKiemKe = ''
        BEGIN
            DECLARE @SoThuTu INT;
            SELECT @SoThuTu = ISNULL(MAX(CAST(RIGHT(MaKiemKe, 4) AS INT)), 0) + 1
            FROM KiemKe
            WHERE MaKiemKe LIKE 'KK' + FORMAT(@NgayKiemKe, 'yyyyMM') + '%';
            
            SET @MaKiemKe = 'KK' + FORMAT(@NgayKiemKe, 'yyyyMM') + RIGHT('0000' + CAST(@SoThuTu AS NVARCHAR(4)), 4);
        END

        -- Tạo phiếu kiểm kê
        INSERT INTO KiemKe (MaKiemKe, MaKho, NgayKiemKe, MaNguoiDung, TrangThai, GhiChu)
        VALUES (@MaKiemKe, @MaKho, @NgayKiemKe, @MaNguoiDung, N'Đang kiểm kê', @GhiChu);

        -- Tự động tạo chi tiết kiểm kê từ tồn kho hiện tại
        INSERT INTO CT_KiemKe (MaCTKK, MaKiemKe, MaSKU, MaLo, SL_HeThong, SL_ThucTe)
        SELECT 
            @MaKiemKe + '_' + CAST(ROW_NUMBER() OVER (ORDER BY tk.MaTonKho) AS NVARCHAR(10)),
            @MaKiemKe,
            tk.MaSKU,
            tk.MaLo,
            tk.SoLuongTon,
            0  -- Số lượng thực tế sẽ được cập nhật khi quét QR
        FROM TonKho tk
        WHERE tk.MaKho = @MaKho
          AND tk.SoLuongTon > 0;

        COMMIT TRANSACTION;

        -- Trả về thông tin phiếu vừa tạo
        SELECT * FROM KiemKe WHERE MaKiemKe = @MaKiemKe;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_QuetKiemKeQR
Description: Quét mã QR để ghi nhận số lượng thực tế khi kiểm kê (F08.01)
Created at: 26/01/2026
Created by: Nhom2_KieuVietHung
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Chỉ áp dụng cho phiếu kiểm kê có trạng thái 'Đang kiểm kê'
- Nếu chi tiết đã tồn tại: cập nhật SL_ThucTe
- Nếu chi tiết chưa tồn tại: thêm mới (trường hợp phát hiện hàng không có trong hệ thống)
- Hỗ trợ ghi nhận vị trí (tùy chọn)
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Cập nhật số lượng thực tế cho chi tiết đã tồn tại
EXEC dbo.sp_QuetKiemKeQR
    @MaKiemKe = 'KK2026010001',
    @MaSKU = 'SKU001',
    @MaLo = 'LO20260115001',
    @SL_ThucTe = 95.00,
    @MaViTri = 'VT-A01';

-- Test case 2: Thêm chi tiết mới (phát hiện hàng không có trong hệ thống)
EXEC dbo.sp_QuetKiemKeQR
    @MaKiemKe = 'KK2026010001',
    @MaSKU = 'SKU999',
    @MaLo = 'LO20260120999',
    @SL_ThucTe = 10.00,
    @MaViTri = NULL;

-- Test case 3: Lỗi - Phiếu kiểm kê không tồn tại
EXEC dbo.sp_QuetKiemKeQR
    @MaKiemKe = 'KK9999999999',
    @MaSKU = 'SKU001',
    @MaLo = 'LO20260115001',
    @SL_ThucTe = 95.00,
    @MaViTri = NULL;
GO
*/
CREATE OR ALTER PROCEDURE sp_QuetKiemKeQR
    @MaKiemKe NVARCHAR(20),
    @MaSKU NVARCHAR(50),
    @MaLo NVARCHAR(50),
    @SL_ThucTe DECIMAL(18,2),
    @MaViTri NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Kiểm tra phiếu kiểm kê tồn tại và đang kiểm kê
        IF NOT EXISTS (
            SELECT 1 FROM KiemKe 
            WHERE MaKiemKe = @MaKiemKe 
              AND TrangThai = N'Đang kiểm kê'
        )
        BEGIN
            RAISERROR(N'Phiếu kiểm kê không tồn tại hoặc đã hoàn thành.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Kiểm tra chi tiết đã tồn tại chưa
        IF EXISTS (
            SELECT 1 FROM CT_KiemKe 
            WHERE MaKiemKe = @MaKiemKe 
              AND MaSKU = @MaSKU 
              AND MaLo = @MaLo
        )
        BEGIN
            -- Cập nhật số lượng thực tế
            UPDATE CT_KiemKe
            SET SL_ThucTe = @SL_ThucTe
            WHERE MaKiemKe = @MaKiemKe 
              AND MaSKU = @MaSKU 
              AND MaLo = @MaLo;
        END
        ELSE
        BEGIN
            -- Thêm mới dòng kiểm kê (trường hợp phát hiện hàng không có trong hệ thống)
            DECLARE @MaCTKK NVARCHAR(30);
            DECLARE @SoThuTuCT INT;
            
            SELECT @SoThuTuCT = ISNULL(MAX(CAST(RIGHT(MaCTKK, 3) AS INT)), 0) + 1
            FROM CT_KiemKe
            WHERE MaKiemKe = @MaKiemKe;
            
            SET @MaCTKK = @MaKiemKe + '_' + RIGHT('000' + CAST(@SoThuTuCT AS NVARCHAR(3)), 3);

            INSERT INTO CT_KiemKe (MaCTKK, MaKiemKe, MaSKU, MaLo, SL_HeThong, SL_ThucTe)
            VALUES (@MaCTKK, @MaKiemKe, @MaSKU, @MaLo, 0, @SL_ThucTe);
        END

        COMMIT TRANSACTION;

        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_HoanThanhKiemKe
Description: Hoàn thành kiểm kê và tự động điều chỉnh tồn kho theo kết quả thực tế (F08.02)
Created at: 26/01/2026
Created by: Nhom2_NguyenMinhThuan
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Chỉ cập nhật các bản ghi có chênh lệch khác 0
- Cập nhật SoLuongTon = SL_ThucTe từ chi tiết kiểm kê
- Cập nhật trạng thái phiếu kiểm kê thành 'Hoàn thành'
- Ghi nhận thời gian cập nhật cuối trong bảng TonKho
*/
/**
TestCase:
USE [WMS_Database];
GO
DECLARE 
    @KetQua NVARCHAR(500);

-- Test case 1: Hoàn thành kiểm kê thành công
EXEC dbo.sp_HoanThanhKiemKe
    @MaKiemKe = 'KK2026010001',
    @GhiChuHoanThanh = N'Đã xác nhận và điều chỉnh tồn kho theo kết quả kiểm kê',
    @KetQua = @KetQua OUTPUT;

SELECT @KetQua AS KetQua;

-- Test case 2: Lỗi - Phiếu kiểm kê không tồn tại
EXEC dbo.sp_HoanThanhKiemKe
    @MaKiemKe = 'KK9999999999',
    @GhiChuHoanThanh = NULL,
    @KetQua = @KetQua OUTPUT;

SELECT @KetQua AS KetQua;

-- Test case 3: Lỗi - Phiếu đã hoàn thành trước đó
EXEC dbo.sp_HoanThanhKiemKe
    @MaKiemKe = 'KK2026010001',
    @GhiChuHoanThanh = N'Thử hoàn thành lại',
    @KetQua = @KetQua OUTPUT;

SELECT @KetQua AS KetQua;
GO
*/
CREATE OR ALTER PROCEDURE sp_HoanThanhKiemKe
    @MaKiemKe NVARCHAR(20),
    @GhiChuHoanThanh NVARCHAR(1000) = NULL,
    @KetQua NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Kiểm tra phiếu kiểm kê tồn tại
        DECLARE @MaKho NVARCHAR(20);
        SELECT @MaKho = MaKho 
        FROM KiemKe 
        WHERE MaKiemKe = @MaKiemKe 
          AND TrangThai = N'Đang kiểm kê';

        IF @MaKho IS NULL
        BEGIN
            SET @KetQua = N'Phiếu kiểm kê không tồn tại hoặc đã hoàn thành.';
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Điều chỉnh tồn kho theo kết quả kiểm kê
        -- Cập nhật tồn kho dựa trên chênh lệch
        UPDATE tk
        SET tk.SoLuongTon = ct.SL_ThucTe,
            tk.NgayCapNhatCuoi = GETDATE()
        FROM TonKho tk
        INNER JOIN CT_KiemKe ct ON ct.MaSKU = tk.MaSKU 
                                AND ct.MaLo = tk.MaLo
        WHERE ct.MaKiemKe = @MaKiemKe
          AND tk.MaKho = @MaKho
          AND ct.ChenhLech <> 0;  -- Chỉ cập nhật nếu có chênh lệch

        -- Cập nhật trạng thái phiếu kiểm kê
        UPDATE KiemKe
        SET TrangThai = N'Hoàn thành',
            GhiChu = ISNULL(@GhiChuHoanThanh, GhiChu)
        WHERE MaKiemKe = @MaKiemKe;

        COMMIT TRANSACTION;

        SET @KetQua = N'Hoàn thành kiểm kê và điều chỉnh tồn kho thành công.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @KetQua = N'Lỗi: ' + ERROR_MESSAGE();
    END CATCH
END
GO

/**
SP Name: dbo.sp_LayChiTietPhieuKiemKe
Description: Lấy thông tin đầy đủ của phiếu kiểm kê bao gồm header và chi tiết (F08.03)
Created at: 26/01/2026
Created by: Nhom2_NguyenMinhThuan
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Trả về 2 result set: header (thông tin phiếu) và chi tiết (danh sách sản phẩm)
- Chi tiết sắp xếp theo chênh lệch lớn nhất (giá trị tuyệt đối)
- Hiển thị thông tin: tên sản phẩm, mã vạch, hạn sử dụng, đơn vị tính
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Lấy chi tiết phiếu kiểm kê tồn tại
EXEC dbo.sp_LayChiTietPhieuKiemKe
    @MaKiemKe = 'KK2026010001';

-- Test case 2: Lấy chi tiết phiếu không tồn tại (trả về rỗng)
EXEC dbo.sp_LayChiTietPhieuKiemKe
    @MaKiemKe = 'KK9999999999';

-- Test case 3: Lấy chi tiết phiếu đã hoàn thành
EXEC dbo.sp_LayChiTietPhieuKiemKe
    @MaKiemKe = 'KK2026010002';
GO
*/
CREATE OR ALTER PROCEDURE sp_LayChiTietPhieuKiemKe
    @MaKiemKe NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    -- Lấy header
    SELECT kk.*, k.TenKho, nd.Ten AS NguoiKiemKe
    FROM KiemKe kk
    LEFT JOIN Kho k ON k.MaKho = kk.MaKho
    LEFT JOIN NguoiDung nd ON nd.MaND = kk.MaNguoiDung
    WHERE kk.MaKiemKe = @MaKiemKe;

    -- Lấy chi tiết với chênh lệch
    SELECT ct.*, 
           sp.TenSanPham, sp.MaVach,
           lh.HanSuDung,
           dvt.TenDonVi
    FROM CT_KiemKe ct
    INNER JOIN SanPham sp ON sp.MaSKU = ct.MaSKU
    INNER JOIN LoHang lh ON lh.MaLo = ct.MaLo
    LEFT JOIN DonViTinh dvt ON dvt.MaDonViTinh = sp.MaDonViTinh
    WHERE ct.MaKiemKe = @MaKiemKe
    ORDER BY ABS(ct.ChenhLech) DESC;  -- Sắp xếp theo chênh lệch lớn nhất
END
GO

-- =============================================
-- 6.4.7. CÁC THỦ TỤC QUẢN LÝ TỒN KHO VÀ CẢNH BÁO (F04.01, F04.02)
-- =============================================

/**
SP Name: dbo.sp_CapNhatTonKhoThuCong
Description: Cập nhật số lượng tồn kho thủ công sau kiểm kê hoặc điều chỉnh (F04.01)
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Sử dụng khi cần điều chỉnh tồn kho thủ công (không thông qua phiếu kiểm kê)
- Tự động ghi log vào bảng AuditLog để truy xuất lịch sử thay đổi
- Yêu cầu cung cấp lý do điều chỉnh
- Kiểm tra tồn tại của MaTonKho và MaNguoiDung
*/
/**
TestCase:
USE [WMS_Database];
GO
DECLARE 
    @KetQua NVARCHAR(500);

-- Test case 1: Cập nhật tồn kho thành công
EXEC dbo.sp_CapNhatTonKhoThuCong
    @MaTonKho = 'TK001',
    @SoLuongTonMoi = 150.00,
    @LyDo = N'Điều chỉnh sau kiểm tra thực tế',
    @MaNguoiDung = 'ND001',
    @KetQua = @KetQua OUTPUT;

SELECT @KetQua AS KetQua;

-- Test case 2: Lỗi - Tồn kho không tồn tại
EXEC dbo.sp_CapNhatTonKhoThuCong
    @MaTonKho = 'TK999999',
    @SoLuongTonMoi = 150.00,
    @LyDo = N'Test',
    @MaNguoiDung = 'ND001',
    @KetQua = @KetQua OUTPUT;

SELECT @KetQua AS KetQua;

-- Test case 3: Lỗi - Người dùng không tồn tại
EXEC dbo.sp_CapNhatTonKhoThuCong
    @MaTonKho = 'TK001',
    @SoLuongTonMoi = 150.00,
    @LyDo = N'Test',
    @MaNguoiDung = 'ND999999',
    @KetQua = @KetQua OUTPUT;

SELECT @KetQua AS KetQua;

-- Kiểm tra log trong AuditLog
SELECT * FROM AuditLog 
WHERE BangTacDong = 'TonKho' 
  AND BanGhiID = 'TK001' 
ORDER BY ThoiGian DESC;
GO
*/
CREATE OR ALTER PROCEDURE sp_CapNhatTonKhoThuCong
    @MaTonKho NVARCHAR(50),
    @SoLuongTonMoi DECIMAL(18,2),
    @LyDo NVARCHAR(500),
    @MaNguoiDung NVARCHAR(20),
    @KetQua NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Kiểm tra tồn kho tồn tại
        IF NOT EXISTS (SELECT 1 FROM TonKho WHERE MaTonKho = @MaTonKho)
        BEGIN
            SET @KetQua = N'Bản ghi tồn kho không tồn tại.';
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Kiểm tra người dùng tồn tại
        IF NOT EXISTS (SELECT 1 FROM NguoiDung WHERE MaND = @MaNguoiDung)
        BEGIN
            SET @KetQua = N'Người dùng không tồn tại.';
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Lưu giá trị cũ để ghi log
        DECLARE @SoLuongCu DECIMAL(18,2);
        SELECT @SoLuongCu = SoLuongTon FROM TonKho WHERE MaTonKho = @MaTonKho;

        -- Cập nhật số lượng tồn mới
        UPDATE TonKho
        SET SoLuongTon = @SoLuongTonMoi,
            NgayCapNhatCuoi = GETDATE()
        WHERE MaTonKho = @MaTonKho;

        -- Ghi log vào AuditLog
        INSERT INTO AuditLog (NguoiDungID, BangTacDong, BanGhiID, HanhDong, NoiDungCu, NoiDungMoi, ThoiGian)
        VALUES (
            @MaNguoiDung,
            'TonKho',
            @MaTonKho,
            'UPDATE',
            N'Số lượng cũ: ' + CAST(@SoLuongCu AS NVARCHAR(50)) + N'. Lý do: ' + @LyDo,
            N'Số lượng mới: ' + CAST(@SoLuongTonMoi AS NVARCHAR(50)),
            GETDATE()
        );

        COMMIT TRANSACTION;
        SET @KetQua = N'Cập nhật tồn kho thành công. Thay đổi: ' + 
                      CAST((@SoLuongTonMoi - @SoLuongCu) AS NVARCHAR(50));
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @KetQua = N'Lỗi: ' + ERROR_MESSAGE();
    END CATCH
END
GO

/**
SP Name: dbo.sp_KiemTraVaGhiCanhBaoTonKhoThap
Description: Kiểm tra và tự động tạo cảnh báo cho các sản phẩm có tồn kho thấp hơn ngưỡng (F04.02)
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Tự động sinh mã cảnh báo: CB_TON_{yyyyMMdd}_{MaKho}_{MaSKU}_{GUID}
- Chỉ tạo cảnh báo khi SoLuongKhaDung < TonToiThieu
- Không tạo cảnh báo trùng trong vòng 24 giờ
- Nếu @MaKho = NULL, kiểm tra toàn bộ hệ thống
- Tổng hợp tồn kho theo SKU (SUM các lô)
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Kiểm tra tất cả các kho
EXEC dbo.sp_KiemTraVaGhiCanhBaoTonKhoThap
    @MaKho = NULL;

-- Test case 2: Kiểm tra một kho cụ thể
EXEC dbo.sp_KiemTraVaGhiCanhBaoTonKhoThap
    @MaKho = 'KHO001';

-- Test case 3: Chạy lại trong vòng 24h (không tạo cảnh báo mới)
EXEC dbo.sp_KiemTraVaGhiCanhBaoTonKhoThap
    @MaKho = 'KHO001';

-- Kiểm tra các cảnh báo vừa tạo
SELECT * FROM CanhBao 
WHERE LoaiCanhBao = 'TON_THAP' 
  AND DaXuLy = 0
ORDER BY ThoiGianTao DESC;
GO
*/
CREATE OR ALTER PROCEDURE sp_KiemTraVaGhiCanhBaoTonKhoThap
    @MaKho NVARCHAR(20) = NULL  -- NULL = kiểm tra toàn hệ thống
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @SoCanhBaoMoi INT = 0;

        -- Tạo cảnh báo cho các sản phẩm có tồn kho thấp
        INSERT INTO CanhBao (MaCanhBao, MaSKU, MaLo, MaKho, LoaiCanhBao, ThoiGianTao, DaXuLy, NoiDungCanhBao)
        SELECT 
            'CB_TON_' + CONVERT(NVARCHAR(20), GETDATE(), 112) + '_' + 
            tk.MaKho + '_' + tk.MaSKU + '_' + CAST(NEWID() AS NVARCHAR(36)),
            tk.MaSKU,
            NULL, -- Không gắn với lô cụ thể
            tk.MaKho,
            'TON_THAP',
            GETDATE(),
            0,
            N'Cảnh báo: Tồn kho sản phẩm ' + sp.TenSanPham + 
            N' tại kho ' + k.TenKho + 
            N' đang thấp (' + CAST(SUM(tk.SoLuongKhaDung) AS NVARCHAR(50)) + 
            N' ' + dvt.TenDonVi + N'). Tồn tối thiểu: ' + 
            CAST(sp.TonToiThieu AS NVARCHAR(50)) + N' ' + dvt.TenDonVi + N'.'
        FROM TonKho tk
        INNER JOIN SanPham sp ON tk.MaSKU = sp.MaSKU
        INNER JOIN Kho k ON tk.MaKho = k.MaKho
        INNER JOIN DonViTinh dvt ON sp.MaDonViTinh = dvt.MaDonViTinh
        WHERE (@MaKho IS NULL OR tk.MaKho = @MaKho)
          AND sp.TonToiThieu IS NOT NULL
          AND NOT EXISTS (
              -- Không tạo cảnh báo trùng trong 24h
              SELECT 1 FROM CanhBao cb
              WHERE cb.MaSKU = tk.MaSKU
                AND cb.MaKho = tk.MaKho
                AND cb.LoaiCanhBao = 'TON_THAP'
                AND cb.DaXuLy = 0
                AND cb.ThoiGianTao >= DATEADD(HOUR, -24, GETDATE())
          )
        GROUP BY tk.MaKho, tk.MaSKU, sp.TenSanPham, sp.TonToiThieu, k.TenKho, dvt.TenDonVi
        HAVING SUM(tk.SoLuongKhaDung) < sp.TonToiThieu;

        SET @SoCanhBaoMoi = @@ROWCOUNT;

        -- Trả về số lượng cảnh báo mới tạo
        SELECT @SoCanhBaoMoi AS SoCanhBaoMoi;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/**
SP Name: dbo.sp_KiemTraVaGhiCanhBaoHetHan
Description: Kiểm tra và tự động tạo cảnh báo cho các lô hàng sắp hết hạn hoặc đã hết hạn (F04.02)
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Tự động sinh mã cảnh báo: CB_HH_{yyyyMMdd}_{MaLo}_{GUID}
- Cảnh báo trước X ngày (@SoNgayCanhBao, mặc định = 30 ngày)
- Phân biệt 2 loại: ĐÃ HẾT HẠN (KHẨN CẤP) và SẮP HẾT HẠN
- Không tạo cảnh báo trùng trong vòng 7 ngày
- Tự động cập nhật trạng thái lô hàng: 'Hết hạn' hoặc 'Sắp hết hạn'
- Chỉ cảnh báo các lô còn tồn kho > 0
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Cảnh báo trước 30 ngày (mặc định)
EXEC dbo.sp_KiemTraVaGhiCanhBaoHetHan
    @SoNgayCanhBao = 30;

-- Test case 2: Cảnh báo trước 60 ngày
EXEC dbo.sp_KiemTraVaGhiCanhBaoHetHan
    @SoNgayCanhBao = 60;

-- Test case 3: Cảnh báo trước 7 ngày (cảnh báo gấp)
EXEC dbo.sp_KiemTraVaGhiCanhBaoHetHan
    @SoNgayCanhBao = 7;

-- Kiểm tra các cảnh báo vừa tạo
SELECT * FROM CanhBao 
WHERE LoaiCanhBao = 'HET_HAN' 
  AND DaXuLy = 0
ORDER BY ThoiGianTao DESC;

-- Kiểm tra trạng thái lô hàng đã được cập nhật
SELECT MaLo, MaSKU, HanSuDung, TrangThai 
FROM LoHang 
WHERE TrangThai IN (N'Hết hạn', N'Sắp hết hạn')
ORDER BY HanSuDung;
GO
*/
CREATE OR ALTER PROCEDURE sp_KiemTraVaGhiCanhBaoHetHan
    @SoNgayCanhBao INT = 30  -- Cảnh báo trước X ngày
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @SoCanhBaoMoi INT = 0;

        -- Tạo cảnh báo cho các lô sắp hết hạn hoặc đã hết hạn
        INSERT INTO CanhBao (MaCanhBao, MaSKU, MaLo, MaKho, LoaiCanhBao, ThoiGianTao, DaXuLy, NoiDungCanhBao)
        SELECT DISTINCT
            'CB_HH_' + CONVERT(NVARCHAR(20), GETDATE(), 112) + '_' + 
            lh.MaLo + '_' + CAST(NEWID() AS NVARCHAR(36)),
            lh.MaSKU,
            lh.MaLo,
            tk.MaKho,
            'HET_HAN',
            GETDATE(),
            0,
            CASE 
                WHEN lh.HanSuDung < GETDATE() THEN
                    N'KHẨN CẤP: Lô ' + lh.MaLo + N' của sản phẩm ' + sp.TenSanPham + 
                    N' tại kho ' + k.TenKho + N' ĐÃ HẾT HẠN từ ngày ' + 
                    FORMAT(lh.HanSuDung, 'dd/MM/yyyy') + 
                    N'. Còn tồn: ' + CAST(tk.SoLuongTon AS NVARCHAR(50)) + N' ' + dvt.TenDonVi + N'.'
                ELSE
                    N'Cảnh báo: Lô ' + lh.MaLo + N' của sản phẩm ' + sp.TenSanPham + 
                    N' tại kho ' + k.TenKho + N' sắp hết hạn (còn ' + 
                    CAST(DATEDIFF(DAY, GETDATE(), lh.HanSuDung) AS NVARCHAR(10)) + 
                    N' ngày, đến ' + FORMAT(lh.HanSuDung, 'dd/MM/yyyy') + 
                    N'). Còn tồn: ' + CAST(tk.SoLuongTon AS NVARCHAR(50)) + N' ' + dvt.TenDonVi + N'.'
            END
        FROM LoHang lh
        INNER JOIN SanPham sp ON lh.MaSKU = sp.MaSKU
        INNER JOIN DonViTinh dvt ON sp.MaDonViTinh = dvt.MaDonViTinh
        INNER JOIN TonKho tk ON lh.MaLo = tk.MaLo AND lh.MaSKU = tk.MaSKU
        INNER JOIN Kho k ON tk.MaKho = k.MaKho
        WHERE lh.HanSuDung <= DATEADD(DAY, @SoNgayCanhBao, GETDATE())
          AND lh.TrangThai IN (N'Còn hạn', N'Sắp hết hạn')
          AND tk.SoLuongTon > 0
          AND NOT EXISTS (
              -- Không tạo cảnh báo trùng trong 7 ngày
              SELECT 1 FROM CanhBao cb
              WHERE cb.MaLo = lh.MaLo
                AND cb.LoaiCanhBao = 'HET_HAN'
                AND cb.DaXuLy = 0
                AND cb.ThoiGianTao >= DATEADD(DAY, -7, GETDATE())
          );

        SET @SoCanhBaoMoi = @@ROWCOUNT;

        -- Cập nhật trạng thái lô hàng
        UPDATE LoHang
        SET TrangThai = CASE 
            WHEN HanSuDung < GETDATE() THEN N'Hết hạn'
            WHEN HanSuDung <= DATEADD(DAY, @SoNgayCanhBao, GETDATE()) THEN N'Sắp hết hạn'
            ELSE TrangThai
        END
        WHERE HanSuDung <= DATEADD(DAY, @SoNgayCanhBao, GETDATE())
          AND TrangThai IN (N'Còn hạn', N'Sắp hết hạn');

        -- Trả về số lượng cảnh báo mới tạo
        SELECT @SoCanhBaoMoi AS SoCanhBaoMoi;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

-- =============================================
-- 6.4.8. CÁC THỦ TỤC BÁO CÁO VÀ THỐNG KÊ
-- =============================================

-- =============================================
-- 6.4.8.1. Báo cáo tồn kho hiện tại (F04.01)
-- =============================================

/**
SP Name: dbo.sp_BaoCaoTonKhoHienTai
Description: Báo cáo tồn kho chi tiết hiện tại theo sản phẩm, kho, lô hàng (F04.01)
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Hiển thị thông tin chi tiết: SKU, tên sản phẩm, mã vạch, lô hàng, vị trí kho
- Tính toán số ngày còn lại đến hạn sử dụng
- Phân loại trạng thái tồn: 'Tồn thấp', 'Bình thường'
- Phân loại trạng thái hạn: 'Đã hết hạn', 'Sắp hết hạn', 'Còn hạn'
- Hỗ trợ lọc theo: @MaSKU, @MaKho, @MaLo
- @CoTonThap = 1: chỉ hiển thị các sản phẩm tồn thấp
- Sắp xếp theo FEFO (First Expired, First Out)
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Báo cáo tất cả tồn kho
EXEC dbo.sp_BaoCaoTonKhoHienTai
    @MaSKU = NULL,
    @MaKho = NULL,
    @MaLo = NULL,
    @CoTonThap = 0;

-- Test case 2: Báo cáo tồn kho của một kho cụ thể
EXEC dbo.sp_BaoCaoTonKhoHienTai
    @MaSKU = NULL,
    @MaKho = 'KHO001',
    @MaLo = NULL,
    @CoTonThap = 0;

-- Test case 3: Chỉ hiển thị các sản phẩm tồn thấp
EXEC dbo.sp_BaoCaoTonKhoHienTai
    @MaSKU = NULL,
    @MaKho = NULL,
    @MaLo = NULL,
    @CoTonThap = 1;

-- Test case 4: Báo cáo tồn kho của một sản phẩm cụ thể
EXEC dbo.sp_BaoCaoTonKhoHienTai
    @MaSKU = 'SKU001',
    @MaKho = NULL,
    @MaLo = NULL,
    @CoTonThap = 0;

-- Test case 5: Báo cáo tồn kho của một lô cụ thể
EXEC dbo.sp_BaoCaoTonKhoHienTai
    @MaSKU = NULL,
    @MaKho = NULL,
    @MaLo = 'LO20260115001',
    @CoTonThap = 0;
GO
*/
CREATE OR ALTER PROCEDURE sp_BaoCaoTonKhoHienTai
    @MaSKU NVARCHAR(50) = NULL,
    @MaKho NVARCHAR(20) = NULL,
    @MaLo NVARCHAR(50) = NULL,
    @CoTonThap BIT = 0  -- 1 = chỉ hiển thị tồn thấp
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Báo cáo tồn kho chi tiết
    SELECT 
        tk.MaTonKho,
        tk.MaKho,
        k.TenKho,
        tk.MaSKU,
        sp.TenSanPham,
        sp.MaVach,
        tk.MaLo,
        lh.NgaySanXuat,
        lh.HanSuDung,
        lh.TrangThai AS TrangThaiLo,
        DATEDIFF(DAY, GETDATE(), lh.HanSuDung) AS SoNgayConLai,
        tk.MaViTri,
        vt.Ke,
        vt.Day,
        vt.Hang,
        vt.Tang,
        tk.MaDonViTinh,
        dvt.TenDonVi,
        tk.SoLuongTon,
        tk.SoLuongDatCoc,
        tk.SoLuongKhaDung,
        sp.TonToiThieu,
        -- Cảnh báo tồn thấp
        CASE 
            WHEN sp.TonToiThieu IS NOT NULL AND tk.SoLuongKhaDung < sp.TonToiThieu 
            THEN N'Tồn thấp'
            ELSE N'Bình thường'
        END AS TrangThaiTon,
        -- Cảnh báo hết hạn
        CASE 
            WHEN lh.HanSuDung < GETDATE() THEN N'Đã hết hạn'
            WHEN lh.HanSuDung <= DATEADD(DAY, 30, GETDATE()) THEN N'Sắp hết hạn'
            ELSE N'Còn hạn'
        END AS TrangThaiHan,
        tk.NgayCapNhatCuoi
    FROM TonKho tk
    INNER JOIN SanPham sp ON tk.MaSKU = sp.MaSKU
    INNER JOIN Kho k ON tk.MaKho = k.MaKho
    INNER JOIN LoHang lh ON tk.MaLo = lh.MaLo
    INNER JOIN DonViTinh dvt ON tk.MaDonViTinh = dvt.MaDonViTinh
    LEFT JOIN ViTriKho vt ON tk.MaViTri = vt.MaViTri
    WHERE (@MaSKU IS NULL OR tk.MaSKU = @MaSKU)
      AND (@MaKho IS NULL OR tk.MaKho = @MaKho)
      AND (@MaLo IS NULL OR tk.MaLo = @MaLo)
      AND (@CoTonThap = 0 OR (sp.TonToiThieu IS NOT NULL AND tk.SoLuongKhaDung < sp.TonToiThieu))
    ORDER BY 
        tk.MaKho,
        sp.TenSanPham,
        lh.HanSuDung ASC;  -- FEFO
END
GO

-- =============================================
-- 6.4.8.2. Báo cáo cảnh báo tồn kho và hết hạn (F04.02)
-- =============================================

/**
SP Name: dbo.sp_BaoCaoCanhBaoTonKhoVaHetHan
Description: Báo cáo tổng hợp các cảnh báo về tồn kho thấp và hết hạn (F04.02)
Created at: 26/01/2026
Created by: Nhom2_DaoNgocTinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Loại cảnh báo: 'TON_THAP', 'HET_HAN', 'TON_QUA_NHIEU'
- Tính toán mức độ ưu tiên: 1 (Khẩn cấp), 2 (Cao), 3 (Trung bình)
- Hiển thị số ngày còn lại đến hạn sử dụng
- @DaXuLy: 0 = chưa xử lý, 1 = đã xử lý, NULL = tất cả
- Sắp xếp: chưa xử lý lên đầu, ưu tiên cao trước
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Xem tất cả cảnh báo chưa xử lý
EXEC dbo.sp_BaoCaoCanhBaoTonKhoVaHetHan
    @LoaiCanhBao = NULL,
    @DaXuLy = 0;

-- Test case 2: Chỉ xem cảnh báo tồn thấp
EXEC dbo.sp_BaoCaoCanhBaoTonKhoVaHetHan
    @LoaiCanhBao = 'TON_THAP',
    @DaXuLy = NULL;

-- Test case 3: Chỉ xem cảnh báo hết hạn chưa xử lý
EXEC dbo.sp_BaoCaoCanhBaoTonKhoVaHetHan
    @LoaiCanhBao = 'HET_HAN',
    @DaXuLy = 0;

-- Test case 4: Xem tất cả cảnh báo (cả đã xử lý và chưa xử lý)
EXEC dbo.sp_BaoCaoCanhBaoTonKhoVaHetHan
    @LoaiCanhBao = NULL,
    @DaXuLy = NULL;

-- Test case 5: Xem các cảnh báo đã xử lý
EXEC dbo.sp_BaoCaoCanhBaoTonKhoVaHetHan
    @LoaiCanhBao = NULL,
    @DaXuLy = 1;
GO
*/
CREATE OR ALTER PROCEDURE sp_BaoCaoCanhBaoTonKhoVaHetHan
    @LoaiCanhBao NVARCHAR(50) = NULL,  -- 'TON_THAP', 'HET_HAN', 'TON_QUA_NHIEU'
    @DaXuLy BIT = 0  -- 0 = chưa xử lý, 1 = đã xử lý, NULL = tất cả
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        cb.MaCanhBao,
        cb.LoaiCanhBao,
        CASE cb.LoaiCanhBao
            WHEN 'TON_THAP' THEN N'Tồn kho thấp'
            WHEN 'HET_HAN' THEN N'Hết hạn / Sắp hết hạn'
            WHEN 'TON_QUA_NHIEU' THEN N'Tồn kho quá nhiều'
            ELSE cb.LoaiCanhBao
        END AS TenLoaiCanhBao,
        cb.MaSKU,
        sp.TenSanPham,
        sp.MaVach,
        cb.MaLo,
        lh.HanSuDung,
        CASE 
            WHEN lh.HanSuDung IS NOT NULL 
            THEN DATEDIFF(DAY, GETDATE(), lh.HanSuDung)
            ELSE NULL
        END AS SoNgayConLai,
        cb.MaKho,
        k.TenKho,
        cb.NoiDungCanhBao,
        cb.ThoiGianTao,
        cb.DaXuLy,
        CASE cb.DaXuLy
            WHEN 0 THEN N'Chưa xử lý'
            WHEN 1 THEN N'Đã xử lý'
        END AS TrangThaiXuLy,
        -- Mức độ ưu tiên
        CASE 
            WHEN cb.LoaiCanhBao = 'HET_HAN' AND lh.HanSuDung < GETDATE() THEN 1  -- Khẩn cấp
            WHEN cb.LoaiCanhBao = 'HET_HAN' AND lh.HanSuDung <= DATEADD(DAY, 7, GETDATE()) THEN 2  -- Cao
            WHEN cb.LoaiCanhBao = 'TON_THAP' THEN 2  -- Cao
            ELSE 3  -- Trung bình
        END AS MucDoUuTien
    FROM CanhBao cb
    INNER JOIN SanPham sp ON cb.MaSKU = sp.MaSKU
    LEFT JOIN LoHang lh ON cb.MaLo = lh.MaLo
    LEFT JOIN Kho k ON cb.MaKho = k.MaKho
    WHERE (@LoaiCanhBao IS NULL OR cb.LoaiCanhBao = @LoaiCanhBao)
      AND (@DaXuLy IS NULL OR cb.DaXuLy = @DaXuLy)
    ORDER BY 
        cb.DaXuLy ASC,  -- Chưa xử lý lên đầu
        MucDoUuTien ASC,  -- Ưu tiên cao lên đầu
        cb.ThoiGianTao DESC;
END
GO

-- =============================================
-- 6.4.8.3. Báo cáo lịch sử chuyển kho (F07.05)
-- =============================================

/**
SP Name: dbo.sp_BaoCaoLichSuChuyenKho
Description: Báo cáo lịch sử các phiếu chuyển kho và chi tiết trong khoảng thời gian (F07.05)
Created at: 26/01/2026
Created by: Nhom2_DoThiToTrinh
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Trả về 2 result set: danh sách phiếu chuyển kho và chi tiết từng dòng
- Hiển thị thông tin: kho đi, kho đến, người lập phiếu, người nhận hàng
- Tính tổng số lượng và số dòng chi tiết cho mỗi phiếu
- Lọc theo: @TuNgay, @DenNgay, @MaNguoiDung, @KhoDi, @KhoDen
- Chi tiết bao gồm: vị trí đi, vị trí đến (kệ, dãy, hàng)
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Báo cáo tất cả phiếu chuyển kho trong tháng
EXEC dbo.sp_BaoCaoLichSuChuyenKho
    @TuNgay = '2026-01-01',
    @DenNgay = '2026-01-31',
    @MaNguoiDung = NULL,
    @KhoDi = NULL,
    @KhoDen = NULL;

-- Test case 2: Báo cáo theo người dùng cụ thể
EXEC dbo.sp_BaoCaoLichSuChuyenKho
    @TuNgay = '2026-01-01',
    @DenNgay = '2026-01-31',
    @MaNguoiDung = 'ND001',
    @KhoDi = NULL,
    @KhoDen = NULL;

-- Test case 3: Báo cáo chuyển kho từ kho cụ thể
EXEC dbo.sp_BaoCaoLichSuChuyenKho
    @TuNgay = '2026-01-01',
    @DenNgay = '2026-01-31',
    @MaNguoiDung = NULL,
    @KhoDi = 'KHO001',
    @KhoDen = NULL;

-- Test case 4: Báo cáo chuyển kho giữa 2 kho cụ thể
EXEC dbo.sp_BaoCaoLichSuChuyenKho
    @TuNgay = '2026-01-01',
    @DenNgay = '2026-01-31',
    @MaNguoiDung = NULL,
    @KhoDi = 'KHO001',
    @KhoDen = 'KHO002';

-- Test case 5: Báo cáo trong khoảng thời gian ngắn (1 tuần)
EXEC dbo.sp_BaoCaoLichSuChuyenKho
    @TuNgay = '2026-01-24',
    @DenNgay = '2026-01-30',
    @MaNguoiDung = NULL,
    @KhoDi = NULL,
    @KhoDen = NULL;
GO
*/
CREATE OR ALTER PROCEDURE sp_BaoCaoLichSuChuyenKho
    @TuNgay DATE,
    @DenNgay DATE,
    @MaNguoiDung NVARCHAR(20) = NULL,
    @KhoDi NVARCHAR(20) = NULL,
    @KhoDen NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Lấy danh sách phiếu chuyển kho
    SELECT 
        ck.MaChuyenKho,
        ck.KhoDi,
        k1.TenKho AS TenKhoDi,
        ck.KhoDen,
        k2.TenKho AS TenKhoDen,
        ck.TrangThai,
        ck.MaNguoiDung,
        nd1.Ten AS NguoiLapPhieu,
        ck.NguoiXacNhan,
        nd2.Ten AS NguoiNhanHang,
        ck.ThoiGianNhan,
        ck.GhiChu,
        -- Tổng số lượng
        (SELECT SUM(ct.SoLuong) FROM CT_ChuyenKho ct WHERE ct.MaChuyenKho = ck.MaChuyenKho) AS TongSoLuong,
        -- Số dòng chi tiết
        (SELECT COUNT(*) FROM CT_ChuyenKho ct WHERE ct.MaChuyenKho = ck.MaChuyenKho) AS SoDongChiTiet
    FROM ChuyenKho ck
    LEFT JOIN Kho k1 ON ck.KhoDi = k1.MaKho
    LEFT JOIN Kho k2 ON ck.KhoDen = k2.MaKho
    LEFT JOIN NguoiDung nd1 ON ck.MaNguoiDung = nd1.MaND
    LEFT JOIN NguoiDung nd2 ON ck.NguoiXacNhan = nd2.MaND
    WHERE (@MaNguoiDung IS NULL OR ck.MaNguoiDung = @MaNguoiDung)
      AND (@KhoDi IS NULL OR ck.KhoDi = @KhoDi)
      AND (@KhoDen IS NULL OR ck.KhoDen = @KhoDen)
      AND (ck.ThoiGianNhan IS NULL OR 
           (ck.ThoiGianNhan >= @TuNgay AND ck.ThoiGianNhan <= DATEADD(DAY, 1, @DenNgay)))
    ORDER BY ck.ThoiGianNhan DESC, ck.MaChuyenKho DESC;
    
    -- Chi tiết các dòng chuyển kho
    SELECT 
        ct.MaCTChuyen,
        ct.MaChuyenKho,
        ct.MaSKU,
        sp.TenSanPham,
        sp.MaVach,
        ct.MaLo,
        lh.HanSuDung,
        ct.SoLuong,
        dvt.TenDonVi,
        ct.MaViTriDi,
        vt1.Ke AS KeDi,
        vt1.Day AS DayDi,
        vt1.Hang AS HangDi,
        ct.MaViTriDen,
        vt2.Ke AS KeDen,
        vt2.Day AS DayDen,
        vt2.Hang AS HangDen
    FROM CT_ChuyenKho ct
    INNER JOIN ChuyenKho ck ON ct.MaChuyenKho = ck.MaChuyenKho
    INNER JOIN SanPham sp ON ct.MaSKU = sp.MaSKU
    INNER JOIN DonViTinh dvt ON sp.MaDonViTinh = dvt.MaDonViTinh
    INNER JOIN LoHang lh ON ct.MaLo = lh.MaLo
    LEFT JOIN ViTriKho vt1 ON ct.MaViTriDi = vt1.MaViTri
    LEFT JOIN ViTriKho vt2 ON ct.MaViTriDen = vt2.MaViTri
    WHERE (@MaNguoiDung IS NULL OR ck.MaNguoiDung = @MaNguoiDung)
      AND (@KhoDi IS NULL OR ck.KhoDi = @KhoDi)
      AND (@KhoDen IS NULL OR ck.KhoDen = @KhoDen)
      AND (ck.ThoiGianNhan IS NULL OR 
           (ck.ThoiGianNhan >= @TuNgay AND ck.ThoiGianNhan <= DATEADD(DAY, 1, @DenNgay)))
    ORDER BY ct.MaChuyenKho, ct.MaCTChuyen;
END
GO

-- =============================================
-- 6.4.8.4. Báo cáo kiểm kê và chênh lệch (F08.03)
-- =============================================

/**
SP Name: dbo.sp_BaoCaoKiemKeVaChenhLech
Description: Báo cáo chi tiết phiếu kiểm kê và chênh lệch giữa hệ thống và thực tế (F08.03)
Created at: 26/01/2026
Created by: Nhom2_KieuVietHung
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Trả về 2 result set: header (thông tin phiếu) và chi tiết (chênh lệch)
- Tính toán: tổng số dòng, số dòng chênh lệch, tổng thiếu, tổng thừa
- Phân loại chênh lệch: 'Thừa' (>0), 'Thiếu' (<0), 'Đúng' (=0)
- Lọc theo: @MaKiemKe, @MaKho, @TuNgay, @DenNgay
- Sắp xếp theo chênh lệch lớn nhất (giá trị tuyệt đối)
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Báo cáo một phiếu kiểm kê cụ thể
EXEC dbo.sp_BaoCaoKiemKeVaChenhLech
    @MaKiemKe = 'KK2026010001',
    @MaKho = NULL,
    @TuNgay = NULL,
    @DenNgay = NULL;

-- Test case 2: Báo cáo tất cả phiếu kiểm kê của một kho
EXEC dbo.sp_BaoCaoKiemKeVaChenhLech
    @MaKiemKe = NULL,
    @MaKho = 'KHO001',
    @TuNgay = NULL,
    @DenNgay = NULL;

-- Test case 3: Báo cáo phiếu kiểm kê trong khoảng thời gian
EXEC dbo.sp_BaoCaoKiemKeVaChenhLech
    @MaKiemKe = NULL,
    @MaKho = NULL,
    @TuNgay = '2026-01-01',
    @DenNgay = '2026-01-31';

-- Test case 4: Báo cáo kết hợp nhiều điều kiện
EXEC dbo.sp_BaoCaoKiemKeVaChenhLech
    @MaKiemKe = NULL,
    @MaKho = 'KHO001',
    @TuNgay = '2026-01-15',
    @DenNgay = '2026-01-30';

-- Test case 5: Báo cáo tất cả phiếu kiểm kê
EXEC dbo.sp_BaoCaoKiemKeVaChenhLech
    @MaKiemKe = NULL,
    @MaKho = NULL,
    @TuNgay = NULL,
    @DenNgay = NULL;
GO
*/
CREATE OR ALTER PROCEDURE sp_BaoCaoKiemKeVaChenhLech
    @MaKiemKe NVARCHAR(20) = NULL,
    @MaKho NVARCHAR(20) = NULL,
    @TuNgay DATE = NULL,
    @DenNgay DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Lấy danh sách phiếu kiểm kê
    SELECT 
        kk.MaKiemKe,
        kk.MaKho,
        k.TenKho,
        kk.NgayKiemKe,
        kk.MaNguoiDung,
        nd.Ten AS NguoiKiemKe,
        kk.TrangThai,
        kk.GhiChu,
        -- Tổng số dòng
        (SELECT COUNT(*) FROM CT_KiemKe ct WHERE ct.MaKiemKe = kk.MaKiemKe) AS TongSoDong,
        -- Số dòng có chênh lệch
        (SELECT COUNT(*) FROM CT_KiemKe ct WHERE ct.MaKiemKe = kk.MaKiemKe AND ct.ChenhLech <> 0) AS SoDongChenhLech,
        -- Tổng chênh lệch dương
        (SELECT SUM(ct.ChenhLech) FROM CT_KiemKe ct WHERE ct.MaKiemKe = kk.MaKiemKe AND ct.ChenhLech > 0) AS TongThieu,
        -- Tổng chênh lệch âm
        (SELECT SUM(ABS(ct.ChenhLech)) FROM CT_KiemKe ct WHERE ct.MaKiemKe = kk.MaKiemKe AND ct.ChenhLech < 0) AS TongThua
    FROM KiemKe kk
    LEFT JOIN Kho k ON kk.MaKho = k.MaKho
    LEFT JOIN NguoiDung nd ON kk.MaNguoiDung = nd.MaND
    WHERE (@MaKiemKe IS NULL OR kk.MaKiemKe = @MaKiemKe)
      AND (@MaKho IS NULL OR kk.MaKho = @MaKho)
      AND (@TuNgay IS NULL OR kk.NgayKiemKe >= @TuNgay)
      AND (@DenNgay IS NULL OR kk.NgayKiemKe <= @DenNgay)
    ORDER BY kk.NgayKiemKe DESC;
    
    -- Chi tiết chênh lệch kiểm kê
    SELECT 
        ct.MaCTKK,
        ct.MaKiemKe,
        kk.NgayKiemKe,
        ct.MaSKU,
        sp.TenSanPham,
        sp.MaVach,
        ct.MaLo,
        lh.HanSuDung,
        dvt.TenDonVi,
        ct.SL_HeThong,
        ct.SL_ThucTe,
        ct.ChenhLech,
        CASE 
            WHEN ct.ChenhLech > 0 THEN N'Thừa'
            WHEN ct.ChenhLech < 0 THEN N'Thiếu'
            ELSE N'Đúng'
        END AS LoaiChenhLech,
        ABS(ct.ChenhLech) AS GiaTriChenhLech,
        ct.LyDoChenhLech
    FROM CT_KiemKe ct
    INNER JOIN KiemKe kk ON ct.MaKiemKe = kk.MaKiemKe
    INNER JOIN SanPham sp ON ct.MaSKU = sp.MaSKU
    INNER JOIN DonViTinh dvt ON sp.MaDonViTinh = dvt.MaDonViTinh
    INNER JOIN LoHang lh ON ct.MaLo = lh.MaLo
    WHERE (@MaKiemKe IS NULL OR kk.MaKiemKe = @MaKiemKe)
      AND (@MaKho IS NULL OR kk.MaKho = @MaKho)
      AND (@TuNgay IS NULL OR kk.NgayKiemKe >= @TuNgay)
      AND (@DenNgay IS NULL OR kk.NgayKiemKe <= @DenNgay)
      -- Chỉ hiển thị dòng có chênh lệch (nếu cần tất cả thì bỏ dòng dưới)
      -- AND ct.ChenhLech <> 0
    ORDER BY 
        kk.NgayKiemKe DESC,
        ABS(ct.ChenhLech) DESC;  -- Sắp xếp theo chênh lệch lớn nhất
END
GO

-- =============================================
-- 6.4.8.5. Báo cáo nhập-xuất-tồn theo sản phẩm
-- =============================================

/**
SP Name: dbo.sp_BaoCaoNhapXuatTonTheoSanPham
Description: Báo cáo chi tiết nhập-xuất-tồn của một sản phẩm trong khoảng thời gian
Created at: 26/01/2026
Created by: Nhom2_NguyenMinhThuan
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Trả về 5 result set: thông tin SP, tồn đầu kỳ, nhập trong kỳ, xuất trong kỳ, tồn cuối kỳ, tổng hợp
- Tính toán: tồn đầu kỳ (trước @TuNgay), nhập/xuất trong kỳ, tồn cuối kỳ
- Hiển thị chi tiết: lô hàng, hạn sử dụng, đơn giá, thành tiền
- Chỉ tính phiếu nhập đã duyệt và phiếu xuất đã xuất
- Tổng hợp cuối cùng: TonDauKy + TongNhap - TongXuat = TonCuoiKy
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Báo cáo nhập-xuất-tồn sản phẩm trong tháng
EXEC dbo.sp_BaoCaoNhapXuatTonTheoSanPham
    @MaSKU = 'SKU001',
    @TuNgay = '2026-01-01',
    @DenNgay = '2026-01-31';

-- Test case 2: Báo cáo trong khoảng thời gian ngắn (1 tuần)
EXEC dbo.sp_BaoCaoNhapXuatTonTheoSanPham
    @MaSKU = 'SKU002',
    @TuNgay = '2026-01-24',
    @DenNgay = '2026-01-30';

-- Test case 3: Báo cáo trong quý
EXEC dbo.sp_BaoCaoNhapXuatTonTheoSanPham
    @MaSKU = 'SKU003',
    @TuNgay = '2026-01-01',
    @DenNgay = '2026-03-31';

-- Test case 4: Báo cáo sản phẩm không có giao dịch
EXEC dbo.sp_BaoCaoNhapXuatTonTheoSanPham
    @MaSKU = 'SKU999',
    @TuNgay = '2026-01-01',
    @DenNgay = '2026-01-31';
GO
*/
CREATE OR ALTER PROCEDURE sp_BaoCaoNhapXuatTonTheoSanPham
    @MaSKU NVARCHAR(50),
    @TuNgay DATE,
    @DenNgay DATE
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Thông tin sản phẩm
    SELECT 
        sp.MaSKU,
        sp.TenSanPham,
        sp.MaVach,
        sp.MaDonViTinh,
        dvt.TenDonVi,
        nh.TenNhom
    FROM SanPham sp
    LEFT JOIN DonViTinh dvt ON sp.MaDonViTinh = dvt.MaDonViTinh
    LEFT JOIN NhomHang nh ON sp.MaNhomHang = nh.MaNhomHang
    WHERE sp.MaSKU = @MaSKU;
    
    -- Tồn đầu kỳ (trước @TuNgay)
    DECLARE @TonDauKy DECIMAL(18,2);
    
    SELECT @TonDauKy = ISNULL(SUM(tk.SoLuongTon), 0)
    FROM TonKho tk
    WHERE tk.MaSKU = @MaSKU
      AND tk.NgayCapNhatCuoi < @TuNgay;
    
    -- Nhập trong kỳ
    SELECT 
        nh.MaNhapHang,
        nh.NgayNhap,
        ct.MaLo,
        lh.HanSuDung,
        ct.SoLuong,
        ct.DonGiaNhap,
        ct.ThanhTien,
        ncc.TenNhaCungCap,
        nd.Ten AS NguoiNhap
    FROM CT_NhapHang ct
    INNER JOIN NhapHang nh ON ct.MaNhapHang = nh.MaNhapHang
    INNER JOIN LoHang lh ON ct.MaLo = lh.MaLo
    INNER JOIN NhaCungCap ncc ON nh.MaNhaCungCap = ncc.MaNhaCungCap
    LEFT JOIN NguoiDung nd ON nh.MaNguoiDung = nd.MaND
    WHERE ct.MaSKU = @MaSKU
      AND nh.NgayNhap >= @TuNgay 
      AND nh.NgayNhap <= @DenNgay
      AND nh.TrangThai IN (N'Đã duyệt', N'Đã nhập')
    ORDER BY nh.NgayNhap;
    
    -- Xuất trong kỳ
    SELECT 
        xh.MaXuatHang,
        xh.NgayXuat,
        ct.MaLo,
        lh.HanSuDung,
        ct.SoLuong,
        ct.DonGiaXuat,
        ct.ThanhTien,
        nd.Ten AS NguoiXuat
    FROM CT_XuatHang ct
    INNER JOIN XuatHang xh ON ct.MaXuatHang = xh.MaXuatHang
    INNER JOIN LoHang lh ON ct.MaLo = lh.MaLo
    LEFT JOIN NguoiDung nd ON xh.MaNguoiDung = nd.MaND
    WHERE ct.MaSKU = @MaSKU
      AND xh.NgayXuat >= @TuNgay 
      AND xh.NgayXuat <= @DenNgay
      AND xh.TrangThai = N'Đã xuất'
    ORDER BY xh.NgayXuat;
    
    -- Tồn cuối kỳ
    SELECT 
        tk.MaKho,
        k.TenKho,
        tk.MaLo,
        lh.HanSuDung,
        tk.SoLuongTon,
        tk.SoLuongDatCoc,
        tk.SoLuongKhaDung,
        tk.MaViTri
    FROM TonKho tk
    INNER JOIN Kho k ON tk.MaKho = k.MaKho
    INNER JOIN LoHang lh ON tk.MaLo = lh.MaLo
    WHERE tk.MaSKU = @MaSKU
      AND tk.SoLuongTon > 0
    ORDER BY k.TenKho, lh.HanSuDung;
    
    -- Tổng hợp
    SELECT 
        @TonDauKy AS TonDauKy,
        ISNULL((SELECT SUM(ct.SoLuong) FROM CT_NhapHang ct 
                INNER JOIN NhapHang nh ON ct.MaNhapHang = nh.MaNhapHang
                WHERE ct.MaSKU = @MaSKU 
                  AND nh.NgayNhap >= @TuNgay AND nh.NgayNhap <= @DenNgay
                  AND nh.TrangThai IN (N'Đã duyệt', N'Đã nhập')), 0) AS TongNhap,
        ISNULL((SELECT SUM(ct.SoLuong) FROM CT_XuatHang ct 
                INNER JOIN XuatHang xh ON ct.MaXuatHang = xh.MaXuatHang
                WHERE ct.MaSKU = @MaSKU 
                  AND xh.NgayXuat >= @TuNgay AND xh.NgayXuat <= @DenNgay
                  AND xh.TrangThai = N'Đã xuất'), 0) AS TongXuat,
        ISNULL((SELECT SUM(tk.SoLuongTon) FROM TonKho tk WHERE tk.MaSKU = @MaSKU), 0) AS TonCuoiKy;
END
GO

-- =============================================
-- 6.4.8.6. Báo cáo tổng hợp tồn kho theo kho
-- =============================================

/**
SP Name: dbo.sp_BaoCaoTongHopTonKhoTheoKho
Description: Báo cáo tổng hợp nhập-xuất-tồn và giao dịch theo từng kho
Created at: 26/01/2026
Created by: Nhom2_NguyenMinhThuan
Updated at: 30/01/2026
Updated by: NguyenVanQuoc
*/
/**
Note: 
- Trả về 2 result set: tổng hợp theo kho và chi tiết theo nhóm hàng
- Tính toán: tồn hiện tại, tổng nhập/xuất, chuyển đi/đến trong kỳ
- Hiển thị số cảnh báo chưa xử lý cho từng kho
- Lọc theo: @MaKho (NULL = tất cả kho), @TuNgay, @DenNgay
- Chi tiết phân loại theo nhóm hàng: số SKU, tổng tồn, tổng khả dụng
*/
/**
TestCase:
USE [WMS_Database];
GO

-- Test case 1: Báo cáo tất cả kho trong tháng
EXEC dbo.sp_BaoCaoTongHopTonKhoTheoKho
    @MaKho = NULL,
    @TuNgay = '2026-01-01',
    @DenNgay = '2026-01-31';

-- Test case 2: Báo cáo một kho cụ thể
EXEC dbo.sp_BaoCaoTongHopTonKhoTheoKho
    @MaKho = 'KHO001',
    @TuNgay = '2026-01-01',
    @DenNgay = '2026-01-31';

-- Test case 3: Báo cáo trong quý
EXEC dbo.sp_BaoCaoTongHopTonKhoTheoKho
    @MaKho = NULL,
    @TuNgay = '2026-01-01',
    @DenNgay = '2026-03-31';

-- Test case 4: Báo cáo trong 1 tuần
EXEC dbo.sp_BaoCaoTongHopTonKhoTheoKho
    @MaKho = 'KHO002',
    @TuNgay = '2026-01-24',
    @DenNgay = '2026-01-30';
GO
*/
CREATE OR ALTER PROCEDURE sp_BaoCaoTongHopTonKhoTheoKho
    @MaKho NVARCHAR(20) = NULL,
    @TuNgay DATE,
    @DenNgay DATE
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Báo cáo tổng hợp theo kho
    SELECT 
        k.MaKho,
        k.TenKho,
        k.LoaiKho,
        -- Tổng số SKU đang tồn
        COUNT(DISTINCT tk.MaSKU) AS TongSoSKU,
        -- Tổng số lô đang tồn
        COUNT(DISTINCT tk.MaLo) AS TongSoLo,
        -- Tồn đầu kỳ (ước tính từ tồn hiện tại - nhập + xuất)
        ISNULL((SELECT SUM(tk2.SoLuongTon) FROM TonKho tk2 WHERE tk2.MaKho = k.MaKho), 0) AS TonHienTai,
        -- Nhập trong kỳ
        ISNULL((SELECT SUM(ct.SoLuong) 
                FROM CT_NhapHang ct 
                INNER JOIN NhapHang nh ON ct.MaNhapHang = nh.MaNhapHang
                INNER JOIN ViTriKho vt ON ct.MaViTri = vt.MaViTri
                WHERE vt.MaKho = k.MaKho
                  AND nh.NgayNhap >= @TuNgay 
                  AND nh.NgayNhap <= @DenNgay
                  AND nh.TrangThai IN (N'Đã duyệt', N'Đã nhập')), 0) AS TongNhap,
        -- Xuất trong kỳ
        ISNULL((SELECT SUM(ct.SoLuong) 
                FROM CT_XuatHang ct 
                INNER JOIN XuatHang xh ON ct.MaXuatHang = xh.MaXuatHang
                INNER JOIN ViTriKho vt ON ct.MaViTri = vt.MaViTri
                WHERE vt.MaKho = k.MaKho
                  AND xh.NgayXuat >= @TuNgay 
                  AND xh.NgayXuat <= @DenNgay
                  AND xh.TrangThai = N'Đã xuất'), 0) AS TongXuat,
        -- Chuyển đi
        ISNULL((SELECT SUM(ct.SoLuong) 
                FROM CT_ChuyenKho ct 
                INNER JOIN ChuyenKho ck ON ct.MaChuyenKho = ck.MaChuyenKho
                WHERE ck.KhoDi = k.MaKho
                  AND ck.ThoiGianNhan >= @TuNgay 
                  AND ck.ThoiGianNhan <= @DenNgay
                  AND ck.TrangThai = N'Đã nhận'), 0) AS TongChuyenDi,
        -- Chuyển đến
        ISNULL((SELECT SUM(ct.SoLuong) 
                FROM CT_ChuyenKho ct 
                INNER JOIN ChuyenKho ck ON ct.MaChuyenKho = ck.MaChuyenKho
                WHERE ck.KhoDen = k.MaKho
                  AND ck.ThoiGianNhan >= @TuNgay 
                  AND ck.ThoiGianNhan <= @DenNgay
                  AND ck.TrangThai = N'Đã nhận'), 0) AS TongChuyenDen,
        -- Số cảnh báo chưa xử lý
        ISNULL((SELECT COUNT(*) 
                FROM CanhBao cb 
                WHERE cb.MaKho = k.MaKho 
                  AND cb.DaXuLy = 0), 0) AS SoCanhBao
    FROM Kho k
    LEFT JOIN TonKho tk ON k.MaKho = tk.MaKho
    WHERE (@MaKho IS NULL OR k.MaKho = @MaKho)
    GROUP BY k.MaKho, k.TenKho, k.LoaiKho
    ORDER BY k.TenKho;
    
    -- Chi tiết tồn kho theo nhóm sản phẩm
    SELECT 
        k.MaKho,
        k.TenKho,
        nh.MaNhomHang,
        nh.TenNhom,
        COUNT(DISTINCT tk.MaSKU) AS SoLuongSKU,
        SUM(tk.SoLuongTon) AS TongSoLuongTon,
        SUM(tk.SoLuongKhaDung) AS TongSoLuongKhaDung
    FROM Kho k
    LEFT JOIN TonKho tk ON k.MaKho = tk.MaKho
    LEFT JOIN SanPham sp ON tk.MaSKU = sp.MaSKU
    LEFT JOIN NhomHang nh ON sp.MaNhomHang = nh.MaNhomHang
    WHERE (@MaKho IS NULL OR k.MaKho = @MaKho)
      AND tk.SoLuongTon > 0
    GROUP BY k.MaKho, k.TenKho, nh.MaNhomHang, nh.TenNhom
    ORDER BY k.TenKho, nh.TenNhom;
END
GO

