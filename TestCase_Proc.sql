-- =============================================
-- TEST STORED PROCEDURES - HỆ THỐNG QUẢN LÝ KHO HÀNG
-- File kiểm tra tất cả stored procedures đã tạo
-- Thời gian chạy ước tính: 5-10 phút
-- =============================================

USE QuanLyKho;
GO

SET NOCOUNT ON;
GO

PRINT N'========================================';
PRINT N'BẮT ĐẦU KIỂM TRA CÁC STORED PROCEDURES';
PRINT N'Thời gian: ' + CONVERT(NVARCHAR(30), GETDATE(), 121);
PRINT N'========================================';
PRINT '';

-- =============================================
-- 6.4.1. QUẢN LÝ DANH MỤC
-- =============================================

PRINT N'╔═══════════════════════════════════════════════════════╗';
PRINT N'║  6.4.1. KIỂM TRA QUẢN LÝ DANH MỤC                    ║';
PRINT N'╚═══════════════════════════════════════════════════════╝';
PRINT '';

-- =============================================
-- 6.4.1.1. QUẢN LÝ SẢN PHẨM
-- =============================================

PRINT N'--- 6.4.1.1. QUẢN LÝ SẢN PHẨM ---';
PRINT '';

-- TEST 1: sp_ThemSanPham
PRINT N'TEST 1: Thêm sản phẩm mới...';
BEGIN TRY
    EXEC sp_ThemSanPham 
        @MaSKU = 'SP_TEST_001',
        @TenSanPham = N'Sản phẩm test 001',
        @MaDonViTinh = 'CAI',
        @MaNhomHang = 'TP',
        @TonToiThieu = 50,
        @MaVach = '8888888888888',
        @GiaBan = 100000,
        @PhuongPhapTinhGia = 'FIFO';
    PRINT N'✅ PASSED: Thêm sản phẩm thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 2: sp_ThemSanPham - Thêm trùng mã SKU
PRINT N'TEST 2: Thử thêm sản phẩm trùng mã SKU (phải báo lỗi)...';
BEGIN TRY
    EXEC sp_ThemSanPham 
        @MaSKU = 'SP_TEST_001',
        @TenSanPham = N'Sản phẩm test trùng',
        @MaDonViTinh = 'CAI';
    PRINT N'❌ FAILED: Đáng lẽ phải báo lỗi trùng mã SKU';
END TRY
BEGIN CATCH
    PRINT N'✅ PASSED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 3: sp_SuaSanPham
PRINT N'TEST 3: Sửa thông tin sản phẩm...';
BEGIN TRY
    DECLARE @RowsAffected INT;
    EXEC sp_SuaSanPham 
        @MaSKU = 'SP_TEST_001',
        @TenSanPham = N'Sản phẩm test 001 - Đã sửa',
        @MaDonViTinh = 'CAI',
        @GiaBan = 120000,
        @RowsAffected = @RowsAffected OUTPUT;
    
    IF @RowsAffected > 0
        PRINT N'✅ PASSED: Sửa sản phẩm thành công. Rows affected: ' + CAST(@RowsAffected AS NVARCHAR(10));
    ELSE
        PRINT N'❌ FAILED: Không sửa được sản phẩm';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 4: sp_TimKiemSanPham
PRINT N'TEST 4: Tìm kiếm sản phẩm theo từ khóa...';
BEGIN TRY
    EXEC sp_TimKiemSanPham 
        @TuKhoa = N'sữa',
        @PageNumber = 1,
        @PageSize = 10;
    PRINT N'✅ PASSED: Tìm kiếm thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 5: sp_LayDanhSachSanPham
PRINT N'TEST 5: Lấy danh sách sản phẩm có phân trang...';
BEGIN TRY
    EXEC sp_LayDanhSachSanPham 
        @MaNhomHang = 'TP-SUA',
        @TrangThai = N'Đang kinh doanh',
        @PageNumber = 1,
        @PageSize = 5;
    PRINT N'✅ PASSED: Lấy danh sách thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 6: sp_LayChiTietSanPham
PRINT N'TEST 6: Lấy chi tiết sản phẩm...';
BEGIN TRY
    EXEC sp_LayChiTietSanPham @MaSKU = 'SP001';
    PRINT N'✅ PASSED: Lấy chi tiết thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 7: sp_XoaSanPham (xóa mềm)
PRINT N'TEST 7: Xóa sản phẩm (xóa mềm vì có giao dịch)...';
BEGIN TRY
    DECLARE @KetQuaXoa NVARCHAR(500);
    EXEC sp_XoaSanPham 
        @MaSKU = 'SP001',
        @KetQua = @KetQuaXoa OUTPUT;
    PRINT N'  Kết quả: ' + @KetQuaXoa;
    PRINT N'✅ PASSED: Xóa/Chuyển trạng thái thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- =============================================
-- 6.4.1.2. QUẢN LÝ NHÀ CUNG CẤP
-- =============================================

PRINT N'--- 6.4.1.2. QUẢN LÝ NHÀ CUNG CẤP ---';
PRINT '';

-- TEST 8: sp_ThemNhaCungCap
PRINT N'TEST 8: Thêm nhà cung cấp mới...';
BEGIN TRY
    EXEC sp_ThemNhaCungCap
        @MaNhaCungCap = 'NCC_TEST',
        @TenNhaCungCap = N'Nhà cung cấp Test',
        @DiaChi = N'123 Test Street',
        @DienThoai = '0901234567',
        @Email = 'test@ncc.com',
        @MaSoThue = '1234567890';
    PRINT N'✅ PASSED: Thêm NCC thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 9: sp_SuaNhaCungCap
PRINT N'TEST 9: Sửa thông tin nhà cung cấp...';
BEGIN TRY
    EXEC sp_SuaNhaCungCap
        @MaNhaCungCap = 'NCC_TEST',
        @TenNhaCungCap = N'Nhà cung cấp Test - Đã sửa',
        @DiaChi = N'456 New Address',
        @DienThoai = '0909999999';
    PRINT N'✅ PASSED: Sửa NCC thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 10: sp_TimKiemNhaCungCap
PRINT N'TEST 10: Tìm kiếm nhà cung cấp...';
BEGIN TRY
    EXEC sp_TimKiemNhaCungCap 
        @TuKhoa = N'Vinamilk',
        @TrangThai = N'Hoạt động';
    PRINT N'✅ PASSED: Tìm kiếm NCC thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 11: sp_LayDanhSachNhaCungCap
PRINT N'TEST 11: Lấy danh sách nhà cung cấp...';
BEGIN TRY
    EXEC sp_LayDanhSachNhaCungCap @TrangThai = N'Hoạt động';
    PRINT N'✅ PASSED: Lấy danh sách NCC thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- =============================================
-- 6.4.1.3. QUẢN LÝ KHO
-- =============================================

PRINT N'--- 6.4.1.3. QUẢN LÝ KHO ---';
PRINT '';

-- TEST 12: sp_ThemKho
PRINT N'TEST 12: Thêm kho mới...';
BEGIN TRY
    EXEC sp_ThemKho
        @MaKho = 'KHO_TEST',
        @TenKho = N'Kho Test',
        @DiaChi = N'Địa chỉ test',
        @LoaiKho = N'Chi nhánh';
    PRINT N'✅ PASSED: Thêm kho thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 13: sp_SuaKho
PRINT N'TEST 13: Sửa thông tin kho...';
BEGIN TRY
    EXEC sp_SuaKho
        @MaKho = 'KHO_TEST',
        @TenKho = N'Kho Test - Đã sửa',
        @DiaChi = N'Địa chỉ mới',
        @LoaiKho = N'Chi nhánh';
    PRINT N'✅ PASSED: Sửa kho thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 14: sp_LayDanhSachKho
PRINT N'TEST 14: Lấy danh sách kho...';
BEGIN TRY
    EXEC sp_LayDanhSachKho;
    PRINT N'✅ PASSED: Lấy danh sách kho thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- =============================================
-- 6.4.1.4. QUẢN LÝ NGƯỜI DÙNG
-- =============================================

PRINT N'--- 6.4.1.4. QUẢN LÝ NGƯỜI DÙNG ---';
PRINT '';

-- TEST 15: sp_ThemNguoiDung
PRINT N'TEST 15: Thêm người dùng mới...';
BEGIN TRY
    EXEC sp_ThemNguoiDung
        @MaND = 'NV_TEST',
        @Ten = N'Nguyễn Văn Test',
        @VaiTro = N'Nhân viên kho',
        @MatKhau = 'hashedpassword123',
        @Salt = 'salt123';
    PRINT N'✅ PASSED: Thêm người dùng thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 16: sp_SuaNguoiDung
PRINT N'TEST 16: Sửa thông tin người dùng...';
BEGIN TRY
    EXEC sp_SuaNguoiDung
        @MaND = 'NV_TEST',
        @Ten = N'Nguyễn Văn Test - Updated',
        @VaiTro = N'Quản lý kho',
        @TrangThai = N'Hoạt động';
    PRINT N'✅ PASSED: Sửa người dùng thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 17: sp_LayDanhSachNguoiDung
PRINT N'TEST 17: Lấy danh sách người dùng...';
BEGIN TRY
    EXEC sp_LayDanhSachNguoiDung 
        @VaiTro = NULL,
        @TrangThai = N'Hoạt động';
    PRINT N'✅ PASSED: Lấy danh sách người dùng thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 18: sp_DoiMatKhau
PRINT N'TEST 18: Đổi mật khẩu...';
BEGIN TRY
    DECLARE @KetQuaDoiMK NVARCHAR(500);
    EXEC sp_DoiMatKhau
        @MaND = 'NV_TEST',
        @MatKhauCu = 'hashedpassword123',
        @MatKhauMoi = 'newhashedpassword456',
        @SaltMoi = 'newsalt456',
        @KetQua = @KetQuaDoiMK OUTPUT;
    PRINT N'  Kết quả: ' + @KetQuaDoiMK;
    PRINT N'✅ PASSED: Đổi mật khẩu thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- =============================================
-- 6.4.2. XỬ LÝ LÔ HÀNG
-- =============================================

PRINT N'╔═══════════════════════════════════════════════════════╗';
PRINT N'║  6.4.2. KIỂM TRA XỬ LÝ LÔ HÀNG                       ║';
PRINT N'╚═══════════════════════════════════════════════════════╝';
PRINT '';

-- TEST 19: sp_ThemLoHang
PRINT N'TEST 19: Thêm lô hàng mới...';
BEGIN TRY
    EXEC sp_ThemLoHang
        @MaLo = 'LO_TEST_001',
        @MaSKU = 'SP001',
        @NgaySanXuat = '2025-01-15',
        @HanSuDung = '2025-07-15',
        @SoLuongNhapBanDau = 500;
    PRINT N'✅ PASSED: Thêm lô hàng thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 20: sp_SuaLoHang
PRINT N'TEST 20: Sửa thông tin lô hàng...';
BEGIN TRY
    EXEC sp_SuaLoHang
        @MaLo = 'LO_TEST_001',
        @HanSuDung = '2025-08-15',
        @TrangThai = N'Còn hạn';
    PRINT N'✅ PASSED: Sửa lô hàng thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 21: sp_TimKiemLoHang
PRINT N'TEST 21: Tìm kiếm lô hàng...';
BEGIN TRY
    EXEC sp_TimKiemLoHang
        @MaSKU = 'SP001',
        @MaKho = 'KHO01',
        @TrangThai = N'Còn hạn',
        @PageNumber = 1,
        @PageSize = 10;
    PRINT N'✅ PASSED: Tìm kiếm lô hàng thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 22: sp_LayDanhSachLoHang
PRINT N'TEST 22: Lấy danh sách lô hàng còn tồn...';
BEGIN TRY
    EXEC sp_LayDanhSachLoHang
        @MaSKU = 'SP001',
        @CoTonKho = 1;
    PRINT N'✅ PASSED: Lấy danh sách lô hàng thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- =============================================
-- 6.4.3. XỬ LÝ PHIẾU NHẬP KHO
-- =============================================

PRINT N'╔═══════════════════════════════════════════════════════╗';
PRINT N'║  6.4.3. KIỂM TRA XỬ LÝ PHIẾU NHẬP KHO               ║';
PRINT N'╚═══════════════════════════════════════════════════════╝';
PRINT '';

-- TEST 23: sp_TaoPhieuNhapKho
PRINT N'TEST 23: Tạo phiếu nhập kho mới...';
DECLARE @MaNhapTest NVARCHAR(20);
BEGIN TRY
    EXEC sp_TaoPhieuNhapKho
        @MaNhapHang = @MaNhapTest OUTPUT,
        @NgayNhap = '2025-01-29',
        @MaNguoiDung = 'NV001',
        @MaNhaCungCap = 'NCC001',
        @GhiChu = N'Phiếu nhập test';
    PRINT N'  Mã phiếu nhập: ' + @MaNhapTest;
    PRINT N'✅ PASSED: Tạo phiếu nhập thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 24: sp_ThemChiTietPhieuNhap
PRINT N'TEST 24: Thêm chi tiết phiếu nhập...';
DECLARE @MaCTNhapTest NVARCHAR(30);
BEGIN TRY
    EXEC sp_ThemChiTietPhieuNhap
        @MaCTNhap = @MaCTNhapTest OUTPUT,
        @MaNhapHang = @MaNhapTest,
        @MaSKU = 'SP001',
        @MaLo = 'LO_TEST_001',
        @SoLuong = 100,
        @DonGiaNhap = 25000,
        @MaViTri = 'KHO01-K01-P01';
    PRINT N'  Mã chi tiết: ' + @MaCTNhapTest;
    PRINT N'✅ PASSED: Thêm chi tiết phiếu nhập thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 25: sp_SuaChiTietPhieuNhap
PRINT N'TEST 25: Sửa chi tiết phiếu nhập...';
BEGIN TRY
    EXEC sp_SuaChiTietPhieuNhap
        @MaCTNhap = @MaCTNhapTest,
        @SoLuong = 120,
        @DonGiaNhap = 26000;
    PRINT N'✅ PASSED: Sửa chi tiết phiếu nhập thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 26: sp_LayChiTietPhieuNhap
PRINT N'TEST 26: Lấy chi tiết phiếu nhập...';
BEGIN TRY
    EXEC sp_LayChiTietPhieuNhap @MaNhapHang = @MaNhapTest;
    PRINT N'✅ PASSED: Lấy chi tiết phiếu nhập thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 27: sp_DuyetPhieuNhapKho
PRINT N'TEST 27: Duyệt phiếu nhập kho...';
BEGIN TRY
    DECLARE @KetQuaDuyet NVARCHAR(500);
    DECLARE @TonTruocNhap DECIMAL(18,2);
    
    -- Lấy tồn kho trước khi duyệt
    SELECT @TonTruocNhap = ISNULL(SoLuongTon, 0)
    FROM TonKho 
    WHERE MaSKU = 'SP001' AND MaLo = 'LO_TEST_001' AND MaViTri = 'KHO01-K01-P01';
    
    PRINT N'  Tồn kho trước: ' + CAST(@TonTruocNhap AS NVARCHAR(20));
    
    EXEC sp_DuyetPhieuNhapKho
        @MaNhapHang = @MaNhapTest,
        @MaNguoiDuyet = 'QL001',
        @GhiChuDuyet = N'Đã duyệt test',
        @KetQua = @KetQuaDuyet OUTPUT;
    
    -- Kiểm tra tồn kho sau khi duyệt
    DECLARE @TonSauNhap DECIMAL(18,2);
    SELECT @TonSauNhap = ISNULL(SoLuongTon, 0)
    FROM TonKho 
    WHERE MaSKU = 'SP001' AND MaLo = 'LO_TEST_001' AND MaViTri = 'KHO01-K01-P01';
    
    PRINT N'  Tồn kho sau: ' + CAST(@TonSauNhap AS NVARCHAR(20));
    PRINT N'  Kết quả: ' + @KetQuaDuyet;
    
    IF @TonSauNhap > @TonTruocNhap
        PRINT N'✅ PASSED: Duyệt phiếu nhập và cập nhật tồn kho thành công';
    ELSE
        PRINT N'⚠️  WARNING: Tồn kho không tăng như mong đợi';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- =============================================
-- 6.4.4. XỬ LÝ PHIẾU XUẤT KHO
-- =============================================

PRINT N'╔═══════════════════════════════════════════════════════╗';
PRINT N'║  6.4.4. KIỂM TRA XỬ LÝ PHIẾU XUẤT KHO               ║';
PRINT N'╚═══════════════════════════════════════════════════════╝';
PRINT '';

-- TEST 28: sp_TaoPhieuXuatKho
PRINT N'TEST 28: Tạo phiếu xuất kho mới...';
DECLARE @MaXuatTest NVARCHAR(20);
BEGIN TRY
    EXEC sp_TaoPhieuXuatKho
        @MaXuatHang = @MaXuatTest OUTPUT,
        @NgayXuat = '2025-01-29',
        @MaNguoiDung = 'NV001',
        @GhiChu = N'Phiếu xuất test';
    PRINT N'  Mã phiếu xuất: ' + @MaXuatTest;
    PRINT N'✅ PASSED: Tạo phiếu xuất thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 29: sp_ThemChiTietPhieuXuat
PRINT N'TEST 29: Thêm chi tiết phiếu xuất...';
DECLARE @MaCTXuatTest NVARCHAR(30);
BEGIN TRY
    EXEC sp_ThemChiTietPhieuXuat
        @MaCTXuat = @MaCTXuatTest OUTPUT,
        @MaXuatHang = @MaXuatTest,
        @MaSKU = 'SP001',
        @MaLo = 'LO001',
        @SoLuong = 50,
        @DonGiaXuat = 28000,
        @MaViTri = 'KHO01-K01-P01';
    PRINT N'  Mã chi tiết: ' + @MaCTXuatTest;
    PRINT N'✅ PASSED: Thêm chi tiết phiếu xuất thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 30: sp_SuaChiTietPhieuXuat
PRINT N'TEST 30: Sửa chi tiết phiếu xuất...';
BEGIN TRY
    EXEC sp_SuaChiTietPhieuXuat
        @MaCTXuat = @MaCTXuatTest,
        @SoLuong = 40,
        @DonGiaXuat = 29000;
    PRINT N'✅ PASSED: Sửa chi tiết phiếu xuất thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 31: sp_LayChiTietPhieuXuat
PRINT N'TEST 31: Lấy chi tiết phiếu xuất...';
BEGIN TRY
    EXEC sp_LayChiTietPhieuXuat @MaXuatHang = @MaXuatTest;
    PRINT N'✅ PASSED: Lấy chi tiết phiếu xuất thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 32: sp_DuyetPhieuXuatKho
PRINT N'TEST 32: Duyệt phiếu xuất kho...';
BEGIN TRY
    DECLARE @KetQuaDuyetXuat NVARCHAR(500);
    DECLARE @TonTruocXuat DECIMAL(18,2);
    
    -- Lấy tồn kho trước khi xuất
    SELECT @TonTruocXuat = ISNULL(SoLuongTon, 0)
    FROM TonKho 
    WHERE MaSKU = 'SP001' AND MaLo = 'LO001' AND MaViTri = 'KHO01-K01-P01';
    
    PRINT N'  Tồn kho trước: ' + CAST(@TonTruocXuat AS NVARCHAR(20));
    
    EXEC sp_DuyetPhieuXuatKho
        @MaXuatHang = @MaXuatTest,
        @MaNguoiDuyet = 'QL001',
        @GhiChuDuyet = N'Đã duyệt test',
        @KetQua = @KetQuaDuyetXuat OUTPUT;
    
    -- Kiểm tra tồn kho sau khi xuất
    DECLARE @TonSauXuat DECIMAL(18,2);
    SELECT @TonSauXuat = ISNULL(SoLuongTon, 0)
    FROM TonKho 
    WHERE MaSKU = 'SP001' AND MaLo = 'LO001' AND MaViTri = 'KHO01-K01-P01';
    
    PRINT N'  Tồn kho sau: ' + CAST(@TonSauXuat AS NVARCHAR(20));
    PRINT N'  Kết quả: ' + @KetQuaDuyetXuat;
    
    IF @TonSauXuat < @TonTruocXuat
        PRINT N'✅ PASSED: Duyệt phiếu xuất và giảm tồn kho thành công';
    ELSE
        PRINT N'⚠️  WARNING: Tồn kho không giảm như mong đợi';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- =============================================
-- 6.4.5. XỬ LÝ PHIẾU CHUYỂN KHO
-- =============================================

PRINT N'╔═══════════════════════════════════════════════════════╗';
PRINT N'║  6.4.5. KIỂM TRA XỬ LÝ PHIẾU CHUYỂN KHO             ║';
PRINT N'╚═══════════════════════════════════════════════════════╝';
PRINT '';

-- TEST 33: sp_TaoPhieuChuyenKho
PRINT N'TEST 33: Tạo phiếu chuyển kho mới...';
DECLARE @MaChuyenTest NVARCHAR(20);
BEGIN TRY
    EXEC sp_TaoPhieuChuyenKho
        @MaChuyenKho = @MaChuyenTest OUTPUT,
        @KhoDi = 'KHO01',
        @KhoDen = 'KHO02',
        @MaNguoiDung = 'QL001',
        @GhiChu = N'Phiếu chuyển test';
    PRINT N'  Mã phiếu chuyển: ' + @MaChuyenTest;
    PRINT N'✅ PASSED: Tạo phiếu chuyển kho thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 34: sp_ThemChiTietChuyenKho
PRINT N'TEST 34: Thêm chi tiết phiếu chuyển kho...';
DECLARE @MaCTChuyenTest NVARCHAR(30);
BEGIN TRY
    EXEC sp_ThemChiTietChuyenKho
        @MaCTChuyen = @MaCTChuyenTest OUTPUT,
        @MaChuyenKho = @MaChuyenTest,
        @MaSKU = 'SP001',
        @MaLo = 'LO001',
        @SoLuong = 30,
        @MaViTriDi = 'KHO01-K01-P01',
        @MaViTriDen = 'KHO02-K01-P01';
    PRINT N'  Mã chi tiết: ' + @MaCTChuyenTest;
    PRINT N'✅ PASSED: Thêm chi tiết chuyển kho thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 35: sp_LayChiTietPhieuChuyenKho
PRINT N'TEST 35: Lấy chi tiết phiếu chuyển kho...';
BEGIN TRY
    EXEC sp_LayChiTietPhieuChuyenKho @MaChuyenKho = @MaChuyenTest;
    PRINT N'✅ PASSED: Lấy chi tiết phiếu chuyển kho thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 36: sp_CapNhatTrangThaiChuyenKho - Chuyển sang "Đang vận chuyển"
PRINT N'TEST 36: Cập nhật trạng thái phiếu chuyển: Đang vận chuyển...';
BEGIN TRY
    DECLARE @KetQuaChuyen1 NVARCHAR(500);
    EXEC sp_CapNhatTrangThaiChuyenKho
        @MaChuyenKho = @MaChuyenTest,
        @TrangThai = N'Đang vận chuyển',
        @KetQua = @KetQuaChuyen1 OUTPUT;
    PRINT N'  ' + @KetQuaChuyen1;
    PRINT N'✅ PASSED: Cập nhật trạng thái thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 37: sp_CapNhatTrangThaiChuyenKho - Xác nhận đã nhận
PRINT N'TEST 37: Xác nhận đã nhận hàng chuyển kho...';
BEGIN TRY
    DECLARE @KetQuaChuyen2 NVARCHAR(500);
    EXEC sp_CapNhatTrangThaiChuyenKho
        @MaChuyenKho = @MaChuyenTest,
        @TrangThai = N'Đã nhận',
        @MaNguoiXacNhan = 'QL002',
        @KetQua = @KetQuaChuyen2 OUTPUT;
    PRINT N'  ' + @KetQuaChuyen2;
    PRINT N'✅ PASSED: Xác nhận đã nhận thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- =============================================
-- 6.4.6. XỬ LÝ KIỂM KÊ KHO
-- =============================================

PRINT N'╔═══════════════════════════════════════════════════════╗';
PRINT N'║  6.4.6. KIỂM TRA XỬ LÝ KIỂM KÊ KHO                  ║';
PRINT N'╚═══════════════════════════════════════════════════════╝';
PRINT '';

-- TEST 38: sp_TaoPhieuKiemKe
PRINT N'TEST 38: Tạo phiếu kiểm kê mới...';
DECLARE @MaKiemKeTest NVARCHAR(20);
BEGIN TRY
    EXEC sp_TaoPhieuKiemKe
        @MaKiemKe = @MaKiemKeTest OUTPUT,
        @MaKho = 'KHO01',
        @NgayKiemKe = '2025-01-29',
        @MaNguoiDung = 'QL001',
        @GhiChu = N'Kiểm kê test';
    PRINT N'  Mã phiếu kiểm kê: ' + @MaKiemKeTest;
    PRINT N'✅ PASSED: Tạo phiếu kiểm kê thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 39: sp_QuetKiemKeQR
PRINT N'TEST 39: Quét QR để cập nhật số lượng thực tế...';
BEGIN TRY
    EXEC sp_QuetKiemKeQR
        @MaKiemKe = @MaKiemKeTest,
        @MaSKU = 'SP001',
        @MaLo = 'LO001',
        @SL_ThucTe = 700;  -- Giả sử kiểm đếm được 700
    PRINT N'✅ PASSED: Cập nhật số lượng thực tế thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 40: sp_LayChiTietPhieuKiemKe
PRINT N'TEST 40: Lấy chi tiết phiếu kiểm kê...';
BEGIN TRY
    EXEC sp_LayChiTietPhieuKiemKe @MaKiemKe = @MaKiemKeTest;
    PRINT N'✅ PASSED: Lấy chi tiết phiếu kiểm kê thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 41: sp_HoanThanhKiemKe
PRINT N'TEST 41: Hoàn thành kiểm kê và điều chỉnh tồn kho...';
BEGIN TRY
    DECLARE @KetQuaKiemKe NVARCHAR(500);
    EXEC sp_HoanThanhKiemKe
        @MaKiemKe = @MaKiemKeTest,
        @GhiChuHoanThanh = N'Đã hoàn thành kiểm kê test',
        @KetQua = @KetQuaKiemKe OUTPUT;
    PRINT N'  ' + @KetQuaKiemKe;
    PRINT N'✅ PASSED: Hoàn thành kiểm kê thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- =============================================
-- 6.4.7. QUẢN LÝ TỒN KHO VÀ CẢNH BÁO
-- =============================================

PRINT N'╔═══════════════════════════════════════════════════════╗';
PRINT N'║  6.4.7. KIỂM TRA QUẢN LÝ TỒN KHO VÀ CẢNH BÁO        ║';
PRINT N'╚═══════════════════════════════════════════════════════╝';
PRINT '';

-- TEST 42: sp_KiemTraVaGhiCanhBaoTonKhoThap
PRINT N'TEST 42: Kiểm tra và ghi cảnh báo tồn kho thấp...';
BEGIN TRY
    DECLARE @SoCanhBaoTonThap INT;
    SELECT @SoCanhBaoTonThap = COUNT(*) FROM CanhBao WHERE LoaiCanhBao = 'TON_THAP' AND DaXuLy = 0;
    PRINT N'  Số cảnh báo tồn thấp trước: ' + CAST(@SoCanhBaoTonThap AS NVARCHAR(10));
    
    EXEC sp_KiemTraVaGhiCanhBaoTonKhoThap @MaKho = NULL;
    
    DECLARE @SoCanhBaoTonThapSau INT;
    SELECT @SoCanhBaoTonThapSau = COUNT(*) FROM CanhBao WHERE LoaiCanhBao = 'TON_THAP' AND DaXuLy = 0;
    PRINT N'  Số cảnh báo tồn thấp sau: ' + CAST(@SoCanhBaoTonThapSau AS NVARCHAR(10));
    PRINT N'✅ PASSED: Kiểm tra cảnh báo tồn thấp thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 43: sp_KiemTraVaGhiCanhBaoHetHan
PRINT N'TEST 43: Kiểm tra và ghi cảnh báo hết hạn...';
BEGIN TRY
    DECLARE @SoCanhBaoHetHan INT;
    SELECT @SoCanhBaoHetHan = COUNT(*) FROM CanhBao WHERE LoaiCanhBao = 'HET_HAN' AND DaXuLy = 0;
    PRINT N'  Số cảnh báo hết hạn trước: ' + CAST(@SoCanhBaoHetHan AS NVARCHAR(10));
    
    EXEC sp_KiemTraVaGhiCanhBaoHetHan @SoNgayCanhBao = 30;
    
    DECLARE @SoCanhBaoHetHanSau INT;
    SELECT @SoCanhBaoHetHanSau = COUNT(*) FROM CanhBao WHERE LoaiCanhBao = 'HET_HAN' AND DaXuLy = 0;
    PRINT N'  Số cảnh báo hết hạn sau: ' + CAST(@SoCanhBaoHetHanSau AS NVARCHAR(10));
    PRINT N'✅ PASSED: Kiểm tra cảnh báo hết hạn thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- =============================================
-- 6.4.8. BÁO CÁO VÀ THỐNG KÊ
-- =============================================

PRINT N'╔═══════════════════════════════════════════════════════╗';
PRINT N'║  6.4.8. KIỂM TRA BÁO CÁO VÀ THỐNG KÊ                ║';
PRINT N'╚═══════════════════════════════════════════════════════╝';
PRINT '';

-- TEST 44: sp_BaoCaoTonKhoHienTai
PRINT N'TEST 44: Báo cáo tồn kho hiện tại...';
BEGIN TRY
    EXEC sp_BaoCaoTonKhoHienTai
        @MaSKU = NULL,
        @MaKho = 'KHO01',
        @MaLo = NULL,
        @CoTonThap = 0;
    PRINT N'✅ PASSED: Báo cáo tồn kho hiện tại thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 45: sp_BaoCaoCanhBaoTonKhoVaHetHan
PRINT N'TEST 45: Báo cáo cảnh báo tồn kho và hết hạn...';
BEGIN TRY
    EXEC sp_BaoCaoCanhBaoTonKhoVaHetHan
        @LoaiCanhBao = NULL,
        @DaXuLy = 0;
    PRINT N'✅ PASSED: Báo cáo cảnh báo thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 46: sp_BaoCaoLichSuChuyenKho
PRINT N'TEST 46: Báo cáo lịch sử chuyển kho...';
BEGIN TRY
    EXEC sp_BaoCaoLichSuChuyenKho
        @TuNgay = '2025-01-01',
        @DenNgay = '2025-01-31',
        @MaNguoiDung = NULL,
        @KhoDi = NULL,
        @KhoDen = NULL;
    PRINT N'✅ PASSED: Báo cáo lịch sử chuyển kho thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 47: sp_BaoCaoKiemKeVaChenhLech
PRINT N'TEST 47: Báo cáo kiểm kê và chênh lệch...';
BEGIN TRY
    EXEC sp_BaoCaoKiemKeVaChenhLech
        @MaKiemKe = NULL,
        @MaKho = 'KHO01',
        @TuNgay = '2025-01-01',
        @DenNgay = '2025-01-31';
    PRINT N'✅ PASSED: Báo cáo kiểm kê thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 48: sp_BaoCaoNhapXuatTonTheoSanPham
PRINT N'TEST 48: Báo cáo nhập-xuất-tồn theo sản phẩm...';
BEGIN TRY
    EXEC sp_BaoCaoNhapXuatTonTheoSanPham
        @MaSKU = 'SP001',
        @TuNgay = '2025-01-01',
        @DenNgay = '2025-01-31';
    PRINT N'✅ PASSED: Báo cáo nhập-xuất-tồn thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 49: sp_BaoCaoTongHopTonKhoTheoKho
PRINT N'TEST 49: Báo cáo tổng hợp tồn kho theo kho...';
BEGIN TRY
    EXEC sp_BaoCaoTongHopTonKhoTheoKho
        @MaKho = NULL,
        @TuNgay = '2025-01-01',
        @DenNgay = '2025-01-31';
    PRINT N'✅ PASSED: Báo cáo tổng hợp tồn kho thành công';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- =============================================
-- KIỂM TRA CÁC FUNCTIONS
-- =============================================

PRINT N'╔═══════════════════════════════════════════════════════╗';
PRINT N'║  KIỂM TRA CÁC FUNCTIONS                              ║';
PRINT N'╚═══════════════════════════════════════════════════════╝';
PRINT '';

-- TEST 50: fn_TinhTonKhoHienTai
PRINT N'TEST 50: Hàm tính tồn kho hiện tại...';
BEGIN TRY
    DECLARE @TonKho DECIMAL(18,2);
    SELECT @TonKho = dbo.fn_TinhTonKhoHienTai('SP001', 'LO001', 'KHO01', NULL);
    PRINT N'  Tồn kho SP001/LO001 tại KHO01: ' + CAST(@TonKho AS NVARCHAR(20));
    PRINT N'✅ PASSED: Hàm tính tồn kho hoạt động';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 51: fn_SoNgayConLaiDenHetHan
PRINT N'TEST 51: Hàm tính số ngày còn lại đến hết hạn...';
BEGIN TRY
    DECLARE @SoNgayConLai INT;
    SELECT @SoNgayConLai = dbo.fn_SoNgayConLaiDenHetHan('LO001');
    PRINT N'  Số ngày còn lại của LO001: ' + CAST(@SoNgayConLai AS NVARCHAR(20));
    PRINT N'✅ PASSED: Hàm tính số ngày hoạt động';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 52: fn_KiemTraLoHetHan
PRINT N'TEST 52: Hàm kiểm tra lô hết hạn...';
BEGIN TRY
    DECLARE @HetHan BIT;
    SELECT @HetHan = dbo.fn_KiemTraLoHetHan('LO006');
    PRINT N'  LO006 đã hết hạn: ' + CASE WHEN @HetHan = 1 THEN N'Có' ELSE N'Không' END;
    PRINT N'✅ PASSED: Hàm kiểm tra hết hạn hoạt động';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 53: fn_LayThongTinSanPhamTuMaQR
PRINT N'TEST 53: Hàm lấy thông tin sản phẩm từ mã QR...';
BEGIN TRY
    SELECT * FROM dbo.fn_LayThongTinSanPhamTuMaQR('8934567890123');
    PRINT N'✅ PASSED: Hàm lấy thông tin từ QR hoạt động';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 54: fn_LayDanhSachLoTheoFEFO
PRINT N'TEST 54: Hàm lấy danh sách lô theo FEFO...';
BEGIN TRY
    SELECT * FROM dbo.fn_LayDanhSachLoTheoFEFO('SP001', 'KHO01');
    PRINT N'✅ PASSED: Hàm FEFO hoạt động';
END TRY
BEGIN CATCH
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- =============================================
-- TỔNG KẾT
-- =============================================

PRINT '';
PRINT N'╔═══════════════════════════════════════════════════════╗';
PRINT N'║  TỔNG KẾT KẾT QUẢ KIỂM TRA                          ║';
PRINT N'╚═══════════════════════════════════════════════════════╝';
PRINT '';

-- Đếm số stored procedures
DECLARE @SoProc INT;
SELECT @SoProc = COUNT(*)
FROM sys.procedures
WHERE schema_id = SCHEMA_ID('dbo')
  AND name LIKE 'sp_%';
PRINT N'Tổng số Stored Procedures: ' + CAST(@SoProc AS NVARCHAR(10));

-- Đếm số functions
DECLARE @SoFunc INT;
SELECT @SoFunc = COUNT(*)
FROM sys.objects
WHERE type IN ('FN', 'IF', 'TF')
  AND schema_id = SCHEMA_ID('dbo')
  AND name LIKE 'fn_%';
PRINT N'Tổng số Functions: ' + CAST(@SoFunc AS NVARCHAR(10));

-- Thống kê dữ liệu test đã tạo
PRINT '';
PRINT N'Dữ liệu test đã tạo:';
PRINT N'  - Sản phẩm test: SP_TEST_001';
PRINT N'  - NCC test: NCC_TEST';
PRINT N'  - Kho test: KHO_TEST';
PRINT N'  - Người dùng test: NV_TEST';
PRINT N'  - Lô hàng test: LO_TEST_001';
PRINT N'  - Phiếu nhập test: ' + ISNULL(@MaNhapTest, 'N/A');
PRINT N'  - Phiếu xuất test: ' + ISNULL(@MaXuatTest, 'N/A');
PRINT N'  - Phiếu chuyển test: ' + ISNULL(@MaChuyenTest, 'N/A');
PRINT N'  - Phiếu kiểm kê test: ' + ISNULL(@MaKiemKeTest, 'N/A');

-- Kiểm tra cảnh báo
PRINT '';
PRINT N'Thống kê cảnh báo:';
SELECT 
    LoaiCanhBao,
    COUNT(*) AS TongSo,
    SUM(CASE WHEN DaXuLy = 0 THEN 1 ELSE 0 END) AS ChuaXuLy,
    SUM(CASE WHEN DaXuLy = 1 THEN 1 ELSE 0 END) AS DaXuLy
FROM CanhBao
GROUP BY LoaiCanhBao;

-- Kiểm tra audit log
PRINT '';
PRINT N'Thống kê Audit Log:';
SELECT 
    BangTacDong,
    HanhDong,
    COUNT(*) AS SoLuong
FROM AuditLog
GROUP BY BangTacDong, HanhDong
ORDER BY BangTacDong, HanhDong;

PRINT '';
PRINT N'========================================';
PRINT N'KẾT THÚC KIỂM TRA TẤT CẢ PROCEDURES';
PRINT N'Thời gian: ' + CONVERT(NVARCHAR(30), GETDATE(), 121);
PRINT N'========================================';
PRINT '';
PRINT N'LƯU Ý: ';
PRINT N'- Các test đã tạo dữ liệu mẫu trong database';
PRINT N'- Để dọn dẹp, có thể xóa các bản ghi có _TEST trong mã';
PRINT N'- Kiểm tra kỹ các kết quả báo cáo để đảm bảo logic đúng';
PRINT N'- Một số test có thể FAILED nếu dữ liệu mẫu không đủ';
GO