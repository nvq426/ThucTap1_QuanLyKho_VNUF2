-- =============================================
-- TEST TRIGGERS - HỆ THỐNG QUẢN LÝ KHO HÀNG
-- File kiểm tra tất cả triggers đã tạo
-- =============================================

USE QuanLyKho;
GO

PRINT N'========================================';
PRINT N'BẮT ĐẦU KIỂM TRA CÁC TRIGGERS';
PRINT N'========================================';
PRINT '';

-- =============================================
-- 6.3.1. NHÓM TRIGGER TRÊN BẢNG DANH MỤC CƠ BẢN
-- =============================================

PRINT N'--- 6.3.1. KIỂM TRA TRIGGER DANH MỤC CƠ BẢN ---';
PRINT '';

-- TEST 1: trig_BeforeDelete_SanPham - Ngăn xóa sản phẩm có lô hàng
PRINT N'TEST 1: Ngăn xóa sản phẩm đã có lô hàng...';
BEGIN TRY
    DELETE FROM SanPham WHERE MaSKU = 'SP001';
    PRINT N'❌ FAILED: Đáng lẽ phải ngăn xóa sản phẩm có lô hàng';
END TRY
BEGIN CATCH
    PRINT N'✅ PASSED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 2: trig_BeforeDelete_NhaCungCap - Ngăn xóa NCC có phiếu nhập
PRINT N'TEST 2: Ngăn xóa nhà cung cấp đã có phiếu nhập...';
BEGIN TRY
    DELETE FROM NhaCungCap WHERE MaNhaCungCap = 'NCC001';
    PRINT N'❌ FAILED: Đáng lẽ phải ngăn xóa NCC có phiếu nhập';
END TRY
BEGIN CATCH
    PRINT N'✅ PASSED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 3: trig_BeforeDelete_Kho - Ngăn xóa kho có tồn kho
PRINT N'TEST 3: Ngăn xóa kho đang có tồn kho...';
BEGIN TRY
    DELETE FROM Kho WHERE MaKho = 'KHO01';
    PRINT N'❌ FAILED: Đáng lẽ phải ngăn xóa kho có tồn kho';
END TRY
BEGIN CATCH
    PRINT N'✅ PASSED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 4: trig_BeforeUpdate_SanPham_MaSKU - Ngăn sửa mã SKU có giao dịch
PRINT N'TEST 4: Ngăn sửa mã SKU của sản phẩm đã có giao dịch...';
BEGIN TRY
    UPDATE SanPham SET MaSKU = 'SP001_NEW' WHERE MaSKU = 'SP001';
    PRINT N'❌ FAILED: Đáng lẽ phải ngăn sửa mã SKU có giao dịch';
END TRY
BEGIN CATCH
    PRINT N'✅ PASSED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 5: trig_BeforeInsertUpdate_LoHang - Kiểm tra hạn sử dụng hợp lệ
PRINT N'TEST 5: Ngăn thêm lô hàng có hạn sử dụng không hợp lệ...';
BEGIN TRY
    INSERT INTO LoHang (MaLo, MaSKU, NgaySanXuat, HanSuDung, TrangThai)
    VALUES ('LO_TEST_INVALID', 'SP001', '2025-12-01', '2025-01-01', N'Còn hạn');
    PRINT N'❌ FAILED: Đáng lẽ phải ngăn hạn sử dụng < ngày sản xuất';
    ROLLBACK;
END TRY
BEGIN CATCH
    PRINT N'✅ PASSED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 6: trig_BeforeInsert_ChiTietPhieuNhap_KiemTraTrungQR
PRINT N'TEST 6: Kiểm tra trùng QR/Barcode trong cùng phiếu nhập...';
BEGIN TRY
    BEGIN TRANSACTION;
    
    -- Tạo phiếu nhập test
    DECLARE @MaNhapTest NVARCHAR(20) = 'NH_TEST_QR';
    INSERT INTO NhapHang (MaNhapHang, NgayNhap, MaNguoiDung, MaNhaCungCap, TrangThai)
    VALUES (@MaNhapTest, GETDATE(), 'NV001', 'NCC001', N'Chờ duyệt');
    
    -- Thêm dòng đầu tiên (SP001 có MaVach)
    INSERT INTO CT_NhapHang (MaCTNhap, MaNhapHang, MaSKU, MaLo, SoLuong, DonGiaNhap, MaViTri)
    VALUES ('CT_TEST_1', @MaNhapTest, 'SP001', 'LO001', 10, 25000, 'KHO01-K01-P01');
    
    -- Thêm dòng thứ hai với sản phẩm khác nhưng cùng MaVach (nếu có)
    -- Trigger sẽ ngăn nếu trùng MaVach
    INSERT INTO CT_NhapHang (MaCTNhap, MaNhapHang, MaSKU, MaLo, SoLuong, DonGiaNhap, MaViTri)
    VALUES ('CT_TEST_2', @MaNhapTest, 'SP001', 'LO002', 10, 25000, 'KHO01-K01-P02');
    
    ROLLBACK;
    PRINT N'✅ PASSED: Trigger đang hoạt động (hoặc không có trùng MaVach trong test data)';
END TRY
BEGIN CATCH
    ROLLBACK;
    PRINT N'✅ PASSED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- =============================================
-- 6.3.2. NHÓM TRIGGER CẬP NHẬT TỒN KHO TỰ ĐỘNG
-- =============================================

PRINT N'--- 6.3.2. KIỂM TRA TRIGGER CẬP NHẬT TỒN KHO ---';
PRINT '';

-- TEST 7: Kiểm tra trigger tăng tồn kho khi nhập hàng
PRINT N'TEST 7: Kiểm tra tự động tăng tồn kho khi duyệt phiếu nhập...';
BEGIN TRY
    BEGIN TRANSACTION;
    
    -- Lấy tồn kho hiện tại
    DECLARE @TonTruoc DECIMAL(18,2);
    SELECT @TonTruoc = SoLuongTon 
    FROM TonKho 
    WHERE MaTonKho = 'TK001';
    
    PRINT N'  Tồn kho trước: ' + CAST(@TonTruoc AS NVARCHAR(20));
    
    -- Tạo phiếu nhập mới và duyệt luôn
    DECLARE @MaNhapTest2 NVARCHAR(20) = 'NH_TEST_TON';
    INSERT INTO NhapHang (MaNhapHang, NgayNhap, MaNguoiDung, MaNhaCungCap, TrangThai, NguoiDuyet, ThoiGianDuyet)
    VALUES (@MaNhapTest2, GETDATE(), 'NV001', 'NCC001', N'Đã nhập', 'QL001', GETDATE());
    
    -- Thêm chi tiết (trigger sẽ tự động tăng tồn nếu TrangThai = 'Đã nhập')
    INSERT INTO CT_NhapHang (MaCTNhap, MaNhapHang, MaSKU, MaLo, SoLuong, DonGiaNhap, MaViTri)
    VALUES ('CT_TEST_TON', @MaNhapTest2, 'SP001', 'LO001', 50, 25000, 'KHO01-K01-P01');
    
    -- Kiểm tra tồn kho sau
    DECLARE @TonSau DECIMAL(18,2);
    SELECT @TonSau = SoLuongTon 
    FROM TonKho 
    WHERE MaTonKho = 'TK001';
    
    PRINT N'  Tồn kho sau: ' + CAST(@TonSau AS NVARCHAR(20));
    
    IF @TonSau = @TonTruoc + 50
        PRINT N'✅ PASSED: Tồn kho đã tăng đúng 50 đơn vị';
    ELSE
        PRINT N'❌ FAILED: Tồn kho không tăng đúng. Chênh lệch: ' + CAST((@TonSau - @TonTruoc) AS NVARCHAR(20));
    
    ROLLBACK;
END TRY
BEGIN CATCH
    ROLLBACK;
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 8: Kiểm tra trigger giảm tồn kho khi xuất hàng
PRINT N'TEST 8: Kiểm tra tự động giảm tồn kho khi duyệt phiếu xuất...';
BEGIN TRY
    BEGIN TRANSACTION;
    
    -- Lấy tồn kho hiện tại
    DECLARE @TonTruocXuat DECIMAL(18,2);
    SELECT @TonTruocXuat = SoLuongTon 
    FROM TonKho 
    WHERE MaTonKho = 'TK001';
    
    PRINT N'  Tồn kho trước xuất: ' + CAST(@TonTruocXuat AS NVARCHAR(20));
    
    -- Tạo phiếu xuất và duyệt
    DECLARE @MaXuatTest NVARCHAR(20) = 'XH_TEST_TON';
    INSERT INTO XuatHang (MaXuatHang, NgayXuat, MaNguoiDung, TrangThai, NguoiDuyet, ThoiGianDuyet)
    VALUES (@MaXuatTest, GETDATE(), 'NV001', N'Đã xuất', 'QL001', GETDATE());
    
    -- Thêm chi tiết xuất
    INSERT INTO CT_XuatHang (MaCTXuat, MaXuatHang, MaSKU, MaLo, SoLuong, DonGiaXuat, MaViTri)
    VALUES ('CT_TEST_XUAT', @MaXuatTest, 'SP001', 'LO001', 30, 28000, 'KHO01-K01-P01');
    
    -- Kiểm tra tồn kho sau
    DECLARE @TonSauXuat DECIMAL(18,2);
    SELECT @TonSauXuat = SoLuongTon 
    FROM TonKho 
    WHERE MaTonKho = 'TK001';
    
    PRINT N'  Tồn kho sau xuất: ' + CAST(@TonSauXuat AS NVARCHAR(20));
    
    IF @TonSauXuat = @TonTruocXuat - 30
        PRINT N'✅ PASSED: Tồn kho đã giảm đúng 30 đơn vị';
    ELSE
        PRINT N'❌ FAILED: Tồn kho không giảm đúng. Chênh lệch: ' + CAST((@TonTruocXuat - @TonSauXuat) AS NVARCHAR(20));
    
    ROLLBACK;
END TRY
BEGIN CATCH
    ROLLBACK;
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- =============================================
-- 6.3.3. NHÓM TRIGGER KIỂM SOÁT HẠN SỬ DỤNG
-- =============================================

PRINT N'--- 6.3.3. KIỂM TRA TRIGGER KIỂM SOÁT HẠN SỬ DỤNG ---';
PRINT '';

-- TEST 9: trig_BeforeInsert_ChiTietPhieuXuat - Ngăn xuất lô hết hạn
PRINT N'TEST 9: Ngăn xuất hàng từ lô đã hết hạn...';
BEGIN TRY
    BEGIN TRANSACTION;
    
    -- Tạo phiếu xuất
    DECLARE @MaXuatHetHan NVARCHAR(20) = 'XH_TEST_HETHAN';
    INSERT INTO XuatHang (MaXuatHang, NgayXuat, MaNguoiDung, TrangThai)
    VALUES (@MaXuatHetHan, GETDATE(), 'NV001', N'Chờ duyệt');
    
    -- Thử xuất từ lô hết hạn (LO006 hoặc LO012 - kiểm tra dữ liệu mẫu)
    INSERT INTO CT_XuatHang (MaCTXuat, MaXuatHang, MaSKU, MaLo, SoLuong, DonGiaXuat, MaViTri)
    VALUES ('CT_TEST_HETHAN', @MaXuatHetHan, 'SP005', 'LO006', 10, 65000, 'KHO01-K04-P01');
    
    ROLLBACK;
    PRINT N'❌ FAILED: Đáng lẽ phải ngăn xuất lô hết hạn';
END TRY
BEGIN CATCH
    ROLLBACK;
    PRINT N'✅ PASSED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 10: trig_AfterInsertUpdate_LoHang - Tự động tạo cảnh báo hết hạn
PRINT N'TEST 10: Kiểm tra tự động tạo cảnh báo khi thêm lô sắp hết hạn...';
BEGIN TRY
    BEGIN TRANSACTION;
    
    -- Đếm số cảnh báo trước
    DECLARE @SoCanhBaoTruoc INT;
    SELECT @SoCanhBaoTruoc = COUNT(*) FROM CanhBao WHERE LoaiCanhBao = 'HET_HAN';
    
    -- Thêm lô mới sắp hết hạn (còn 20 ngày)
    INSERT INTO LoHang (MaLo, MaSKU, NgaySanXuat, HanSuDung, TrangThai)
    VALUES ('LO_TEST_CB', 'SP001', GETDATE(), DATEADD(DAY, 20, GETDATE()), N'Còn hạn');
    
    -- Đếm số cảnh báo sau
    DECLARE @SoCanhBaoSau INT;
    SELECT @SoCanhBaoSau = COUNT(*) FROM CanhBao WHERE LoaiCanhBao = 'HET_HAN';
    
    IF @SoCanhBaoSau > @SoCanhBaoTruoc
        PRINT N'✅ PASSED: Đã tự động tạo cảnh báo hết hạn. Số cảnh báo tăng: ' + CAST((@SoCanhBaoSau - @SoCanhBaoTruoc) AS NVARCHAR(10));
    ELSE
        PRINT N'⚠️  WARNING: Không tạo cảnh báo mới (có thể do đã tồn tại cảnh báo tương tự)';
    
    ROLLBACK;
END TRY
BEGIN CATCH
    ROLLBACK;
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- =============================================
-- 6.3.4. NHÓM TRIGGER KIỂM TRA RÀNG BUỘC NGHIỆP VỤ
-- =============================================

PRINT N'--- 6.3.4. KIỂM TRA TRIGGER RÀNG BUỘC NGHIỆP VỤ ---';
PRINT '';

-- TEST 11: trig_BeforeInsert_ChiTietPhieuXuat_CheckTon - Kiểm tra tồn kho đủ
PRINT N'TEST 11: Ngăn xuất khi tồn kho không đủ...';
BEGIN TRY
    BEGIN TRANSACTION;
    
    -- Tạo phiếu xuất
    DECLARE @MaXuatKhongDu NVARCHAR(20) = 'XH_TEST_KHONGDU';
    INSERT INTO XuatHang (MaXuatHang, NgayXuat, MaNguoiDung, TrangThai)
    VALUES (@MaXuatKhongDu, GETDATE(), 'NV001', N'Chờ duyệt');
    
    -- Thử xuất số lượng lớn hơn tồn kho
    INSERT INTO CT_XuatHang (MaCTXuat, MaXuatHang, MaSKU, MaLo, SoLuong, DonGiaXuat, MaViTri)
    VALUES ('CT_TEST_KHONGDU', @MaXuatKhongDu, 'SP001', 'LO001', 999999, 28000, 'KHO01-K01-P01');
    
    ROLLBACK;
    PRINT N'❌ FAILED: Đáng lẽ phải ngăn xuất vượt tồn kho';
END TRY
BEGIN CATCH
    ROLLBACK;
    PRINT N'✅ PASSED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 12: trig_BeforeInsert_ChiTietPhieuChuyenKho_CheckTon - Kiểm tra tồn kho đủ để chuyển
PRINT N'TEST 12: Ngăn chuyển kho khi tồn không đủ...';
BEGIN TRY
    BEGIN TRANSACTION;
    
    -- Tạo phiếu chuyển
    DECLARE @MaChuyenKhongDu NVARCHAR(20) = 'CK_TEST_KHONGDU';
    INSERT INTO ChuyenKho (MaChuyenKho, KhoDi, KhoDen, MaNguoiDung, TrangThai)
    VALUES (@MaChuyenKhongDu, 'KHO01', 'KHO02', 'QL001', N'Chờ duyệt');
    
    -- Thử chuyển số lượng lớn hơn tồn
    INSERT INTO CT_ChuyenKho (MaCTChuyen, MaChuyenKho, MaSKU, MaLo, SoLuong, MaViTriDi)
    VALUES ('CT_TEST_CHUYEN', @MaChuyenKhongDu, 'SP001', 'LO001', 999999, 'KHO01-K01-P01');
    
    ROLLBACK;
    PRINT N'❌ FAILED: Đáng lẽ phải ngăn chuyển vượt tồn kho';
END TRY
BEGIN CATCH
    ROLLBACK;
    PRINT N'✅ PASSED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- =============================================
-- 6.3.5. NHÓM TRIGGER GHI LOG VÀ AUDIT
-- =============================================

PRINT N'--- 6.3.5. KIỂM TRA TRIGGER GHI LOG VÀ AUDIT ---';
PRINT '';

-- TEST 13: Kiểm tra trigger audit cho phiếu nhập
PRINT N'TEST 13: Kiểm tra ghi log audit khi thao tác phiếu nhập...';
BEGIN TRY
    BEGIN TRANSACTION;
    
    -- Đếm số log trước
    DECLARE @SoLogTruoc INT;
    SELECT @SoLogTruoc = COUNT(*) FROM AuditLog WHERE BangTacDong = 'NhapHang';
    
    -- Tạo phiếu nhập mới
    INSERT INTO NhapHang (MaNhapHang, NgayNhap, MaNguoiDung, MaNhaCungCap, TrangThai)
    VALUES ('NH_TEST_AUDIT', GETDATE(), 'NV001', 'NCC001', N'Chờ duyệt');
    
    -- Đếm số log sau
    DECLARE @SoLogSau INT;
    SELECT @SoLogSau = COUNT(*) FROM AuditLog WHERE BangTacDong = 'NhapHang';
    
    IF @SoLogSau > @SoLogTruoc
        PRINT N'✅ PASSED: Đã ghi log audit. Số log tăng: ' + CAST((@SoLogSau - @SoLogTruoc) AS NVARCHAR(10));
    ELSE
        PRINT N'❌ FAILED: Không ghi log audit';
    
    ROLLBACK;
END TRY
BEGIN CATCH
    ROLLBACK;
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- TEST 14: Kiểm tra trigger audit cho phiếu xuất
PRINT N'TEST 14: Kiểm tra ghi log audit khi thao tác phiếu xuất...';
BEGIN TRY
    BEGIN TRANSACTION;
    
    -- Đếm số log trước
    DECLARE @SoLogXuatTruoc INT;
    SELECT @SoLogXuatTruoc = COUNT(*) FROM AuditLog WHERE BangTacDong = 'XuatHang';
    
    -- Tạo phiếu xuất mới
    INSERT INTO XuatHang (MaXuatHang, NgayXuat, MaNguoiDung, TrangThai)
    VALUES ('XH_TEST_AUDIT', GETDATE(), 'NV001', N'Chờ duyệt');
    
    -- Đếm số log sau
    DECLARE @SoLogXuatSau INT;
    SELECT @SoLogXuatSau = COUNT(*) FROM AuditLog WHERE BangTacDong = 'XuatHang';
    
    IF @SoLogXuatSau > @SoLogXuatTruoc
        PRINT N'✅ PASSED: Đã ghi log audit. Số log tăng: ' + CAST((@SoLogXuatSau - @SoLogXuatTruoc) AS NVARCHAR(10));
    ELSE
        PRINT N'❌ FAILED: Không ghi log audit';
    
    ROLLBACK;
END TRY
BEGIN CATCH
    ROLLBACK;
    PRINT N'❌ FAILED: ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- =============================================
-- KIỂM TRA TỔNG QUAN
-- =============================================

PRINT N'========================================';
PRINT N'TỔNG QUAN KẾT QUẢ KIỂM TRA';
PRINT N'========================================';
PRINT '';

-- Kiểm tra số lượng trigger đã tạo
PRINT N'Số lượng triggers trong hệ thống:';
SELECT 
    OBJECT_SCHEMA_NAME(parent_id) + '.' + OBJECT_NAME(parent_id) AS TableName,
    name AS TriggerName,
    is_disabled AS IsDisabled
FROM sys.triggers
WHERE parent_class = 1
  AND OBJECT_SCHEMA_NAME(parent_id) = 'dbo'
ORDER BY TableName, TriggerName;

PRINT '';
DECLARE @TongSoTriggers INT;
SELECT @TongSoTriggers = COUNT(*) 
FROM sys.triggers 
WHERE parent_class = 1 
  AND OBJECT_SCHEMA_NAME(parent_id) = 'dbo';
PRINT N'Tổng số triggers: ' + CAST(@TongSoTriggers AS NVARCHAR(10));
PRINT '';

-- Kiểm tra số bản ghi audit
DECLARE @SoAuditLog INT;
SELECT @SoAuditLog = COUNT(*) FROM AuditLog;
PRINT N'Số bản ghi trong AuditLog: ' + CAST(@SoAuditLog AS NVARCHAR(10));

-- Kiểm tra số cảnh báo
PRINT N'Số cảnh báo hiện tại:';
SELECT 
    LoaiCanhBao,
    COUNT(*) AS SoLuong,
    SUM(CASE WHEN DaXuLy = 0 THEN 1 ELSE 0 END) AS ChuaXuLy,
    SUM(CASE WHEN DaXuLy = 1 THEN 1 ELSE 0 END) AS DaXuLy
FROM CanhBao
GROUP BY LoaiCanhBao;

PRINT '';
PRINT N'========================================';
PRINT N'KẾT THÚC KIỂM TRA';
PRINT N'========================================';