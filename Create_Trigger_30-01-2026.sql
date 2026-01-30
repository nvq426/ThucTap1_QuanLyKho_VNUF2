-- =============================================
-- TRIGGER CHO HỆ THỐNG QUẢN LÝ KHO
-- Nhóm 6.3.1 đến 6.3.5
-- Created at: 30/01/2026
-- Created by: Nhom6_{NguyenVanQuoc, DaoNgocTinh, DoThiToTrinh, KieuVietHung, NguyenMinhThuan}
-- =============================================
/**
    Phân công công việc:
    - Nguyễn Văn Quốc: Thực hiện toàn bộ các trigger và function
    - Đào Ngọc Tình: Viết các stored procedure liên quan đến tồn kho
    - Đỗ Thị Tố Trinh: Viết các stored procedure liên quan đến chuyển kho
    - Kiều Việt Hưng: Viết các stored procedure liên quan đến kiểm kê kho
    - Nguyễn Minh Thuận: Viết các stored procedure liên quan đến chuyển và kiểm kê kho
**/

-- USE QuanLyKho;
-- GO

-- =============================================
-- 6.3.1. Nhóm TRIGGER trên bảng danh mục cơ bản
-- =============================================

/**
Trigger Name: trig_BeforeDelete_SanPham
Description: Ngăn xóa sản phẩm nếu đã có lô hàng, tồn kho hoặc giao dịch
Created at: 30/01/2026
Created by: Nhom6_NguyenVanQuoc
Updated at:
Updated by:
**/
/**
    Note: Trigger kiểm tra các ràng buộc trước khi cho phép xóa sản phẩm:
    - Không được xóa nếu sản phẩm đã có lô hàng (LoHang)
    - Không được xóa nếu sản phẩm đã có tồn kho (TonKho)
    - Không được xóa nếu sản phẩm đã có giao dịch nhập hàng (CT_NhapHang)
    - Không được xóa nếu sản phẩm đã có giao dịch xuất hàng (CT_XuatHang)
**/
CREATE OR ALTER TRIGGER trig_BeforeDelete_SanPham
ON SanPham
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1 FROM deleted d
        INNER JOIN LoHang l ON l.MaSKU = d.MaSKU
    ) OR EXISTS (
        SELECT 1 FROM deleted d
        INNER JOIN TonKho t ON t.MaSKU = d.MaSKU
    ) OR EXISTS (
        SELECT 1 FROM deleted d
        INNER JOIN CT_NhapHang cn ON cn.MaSKU = d.MaSKU
    ) OR EXISTS (
        SELECT 1 FROM deleted d
        INNER JOIN CT_XuatHang cx ON cx.MaSKU = d.MaSKU
    )
    BEGIN
        RAISERROR(N'Không thể xóa sản phẩm vì đã tồn tại lô hàng, tồn kho hoặc giao dịch nhập/xuất.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    DELETE FROM SanPham WHERE MaSKU IN (SELECT MaSKU FROM deleted);
END
GO

/**
Trigger Name: trig_BeforeDelete_NhaCungCap
Description: Ngăn xóa nhà cung cấp nếu có phiếu nhập
Created at: 30/01/2026
Created by: Nhom6_NguyenVanQuoc
Updated at:
Updated by:
**/
/**
    Note: Trigger bảo vệ tính toàn vẹn dữ liệu:
    - Không được xóa nhà cung cấp nếu đã có phiếu nhập hàng liên quan
**/
CREATE OR ALTER TRIGGER trig_BeforeDelete_NhaCungCap
ON NhaCungCap
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1 FROM deleted d
        INNER JOIN NhapHang n ON n.MaNhaCungCap = d.MaNhaCungCap
    )
    BEGIN
        RAISERROR(N'Không thể xóa nhà cung cấp vì đã có phiếu nhập hàng liên quan.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    DELETE FROM NhaCungCap WHERE MaNhaCungCap IN (SELECT MaNhaCungCap FROM deleted);
END
GO

/**
Trigger Name: trig_BeforeDelete_Kho
Description: Ngăn xóa kho nếu có tồn kho, vị trí hoặc phiếu liên quan
Created at: 30/01/2026
Created by: Nhom6_NguyenVanQuoc
Updated at:
Updated by:
**/
/**
    Note: Trigger kiểm tra các ràng buộc phức tạp trước khi xóa kho:
    - Không được xóa nếu còn tồn kho (TonKho)
    - Không được xóa nếu còn vị trí lưu trữ (ViTriKho)
    - Không được xóa nếu có phiếu chuyển kho (ChuyenKho - cả kho đi và kho đến)
    - Không được xóa nếu có phiếu kiểm kê (KiemKe)
    - Không được xóa nếu có chi tiết nhập hàng vào các vị trí thuộc kho này
**/
CREATE OR ALTER TRIGGER trig_BeforeDelete_Kho
ON Kho
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- Kiểm tra nếu có bất kỳ ràng buộc nào
    IF EXISTS (
        SELECT 1 
        FROM deleted d
        WHERE EXISTS (SELECT 1 FROM TonKho t WHERE t.MaKho = d.MaKho)
           OR EXISTS (SELECT 1 FROM ViTriKho v WHERE v.MaKho = d.MaKho)
           OR EXISTS (SELECT 1 FROM ChuyenKho ck WHERE ck.KhoDi = d.MaKho OR ck.KhoDen = d.MaKho)
           OR EXISTS (SELECT 1 FROM KiemKe k WHERE k.MaKho = d.MaKho)
           OR EXISTS (
               SELECT 1 
               FROM CT_NhapHang cn 
               INNER JOIN ViTriKho v ON cn.MaViTri = v.MaViTri 
               WHERE v.MaKho = d.MaKho
           )
    )
    BEGIN
        -- Ném lỗi (dùng RAISERROR để tương thích rộng)
        RAISERROR(N'Không thể xóa kho vì đang có tồn kho, vị trí lưu trữ hoặc phiếu giao dịch liên quan.', 16, 1);
        RETURN;  -- Dừng trigger, không thực hiện DELETE → hành động DELETE gốc bị hủy
    END

    -- Nếu không vi phạm → thực hiện xóa thật
    DELETE FROM Kho
    WHERE MaKho IN (SELECT MaKho FROM deleted);
END
GO

/**
Trigger Name: trig_BeforeUpdate_SanPham_MaSKU
Description: Ngăn sửa mã SKU nếu sản phẩm đã có giao dịch
Created at: 30/01/2026
Created by: Nhom6_NguyenVanQuoc
Updated at:
Updated by:
**/
/**
    Note: Trigger bảo vệ khóa chính nghiệp vụ:
    - Không cho phép thay đổi MaSKU nếu sản phẩm đã có lô hàng
    - Không cho phép thay đổi MaSKU nếu sản phẩm đã có tồn kho
    - Không cho phép thay đổi MaSKU nếu sản phẩm đã có giao dịch nhập/xuất
**/
CREATE OR ALTER TRIGGER trig_BeforeUpdate_SanPham_MaSKU
ON SanPham
FOR UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(MaSKU)
    BEGIN
        IF EXISTS (
            SELECT 1 FROM inserted i INNER JOIN deleted d ON i.MaSKU <> d.MaSKU
            INNER JOIN LoHang l ON l.MaSKU = d.MaSKU
        ) OR EXISTS (
            SELECT 1 FROM inserted i INNER JOIN deleted d ON i.MaSKU <> d.MaSKU
            INNER JOIN TonKho t ON t.MaSKU = d.MaSKU
        ) OR EXISTS (
            SELECT 1 FROM inserted i INNER JOIN deleted d ON i.MaSKU <> d.MaSKU
            INNER JOIN CT_NhapHang cn ON cn.MaSKU = d.MaSKU
        ) OR EXISTS (
            SELECT 1 FROM inserted i INNER JOIN deleted d ON i.MaSKU <> d.MaSKU
            INNER JOIN CT_XuatHang cx ON cx.MaSKU = d.MaSKU
        )
        BEGIN
            RAISERROR(N'Không thể sửa mã SKU vì sản phẩm đã có giao dịch (lô hàng, tồn kho, nhập/xuất).', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END
    END
END
GO

/**
Trigger Name: trig_BeforeInsertUpdate_LoHang
Description: Kiểm tra hạn sử dụng hợp lệ và mã lô duy nhất theo SKU
Created at: 30/01/2026
Created by: Nhom6_NguyenVanQuoc
Updated at:
Updated by:
**/
/**
    Note: Trigger đảm bảo tính hợp lệ của dữ liệu lô hàng:
    - HanSuDung phải >= NgaySanXuat
    - Mã lô (MaLo) phải duy nhất trong phạm vi một sản phẩm (MaSKU)
    - Kiểm tra cả trường hợp insert batch và update
**/
CREATE OR ALTER TRIGGER trig_BeforeInsertUpdate_LoHang
ON LoHang
FOR INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Kiểm tra HanSuDung >= NgaySanXuat
    IF EXISTS (SELECT 1 FROM inserted WHERE HanSuDung < NgaySanXuat)
    BEGIN
        RAISERROR(N'Hạn sử dụng phải lớn hơn hoặc bằng ngày sản xuất.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    -- Kiểm tra mã lô duy nhất theo SKU
    IF EXISTS (
        SELECT MaSKU, MaLo, COUNT(*) 
        FROM inserted i
        GROUP BY MaSKU, MaLo
        HAVING COUNT(*) > 1
    ) OR EXISTS (
        SELECT 1 FROM inserted i
        INNER JOIN LoHang l ON l.MaSKU = i.MaSKU AND l.MaLo = i.MaLo
        WHERE l.MaLo <> ISNULL((SELECT MaLo FROM deleted WHERE MaLo = i.MaLo), '')
    )
    BEGIN
        RAISERROR(N'Mã lô đã tồn tại cho sản phẩm này.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

/**
Trigger Name: trig_BeforeInsert_ChiTietPhieuNhap_KiemTraTrungQR
Description: Kiểm tra trùng QR/Barcode trong cùng phiếu nhập
Created at: 30/01/2026
Created by: Nhom6_NguyenVanQuoc
Updated at:
Updated by:
**/
/**
    Note: Trigger ngăn trùng lặp mã vạch trong phiếu nhập:
    - Không được phép có 2 sản phẩm cùng mã vạch (MaVach) trong cùng một phiếu nhập
    - Chỉ kiểm tra khi MaVach IS NOT NULL
**/
CREATE OR ALTER TRIGGER trig_BeforeInsert_ChiTietPhieuNhap_KiemTraTrungQR
ON CT_NhapHang
FOR INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        INNER JOIN SanPham sp ON sp.MaSKU = i.MaSKU
        INNER JOIN CT_NhapHang cn ON cn.MaNhapHang = i.MaNhapHang
        INNER JOIN SanPham sp2 ON sp2.MaSKU = cn.MaSKU
        WHERE sp.MaVach = sp2.MaVach
          AND sp.MaVach IS NOT NULL
          AND cn.MaCTNhap <> i.MaCTNhap  -- Không so với chính nó (nếu batch insert)
    )
    BEGIN
        RAISERROR(N'Phát hiện trùng QR/Barcode trong cùng phiếu nhập. Không thể thêm dòng này.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

-- =============================================
-- 6.3.2. Nhóm TRIGGER cập nhật tồn kho tự động
-- =============================================

/**
Trigger Name: trig_AfterInsert_ChiTietPhieuNhap
Description: Tăng tồn kho khi phiếu nhập được duyệt
Created at: 30/01/2026
Created by: Nhom6_NguyenVanQuoc
Updated at:
Updated by:
**/
/**
    Note: Trigger tự động cập nhật tồn kho sau khi thêm chi tiết phiếu nhập:
    - Chỉ xử lý nếu phiếu nhập ở trạng thái 'Đã nhập' hoặc 'Đã duyệt'
    - Tăng SoLuongTon trong bảng TonKho theo số lượng nhập
    - Cập nhật NgayCapNhatCuoi
**/
CREATE OR ALTER TRIGGER trig_AfterInsert_ChiTietPhieuNhap
ON CT_NhapHang
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Chỉ xử lý nếu phiếu nhập đã ở trạng thái 'Đã nhập' hoặc 'Đã duyệt'
    UPDATE t
    SET t.SoLuongTon = t.SoLuongTon + i.SoLuong,
        t.NgayCapNhatCuoi = GETDATE()
    FROM TonKho t
    INNER JOIN inserted i ON t.MaSKU = i.MaSKU 
                         AND t.MaLo = i.MaLo 
                         AND (t.MaViTri = i.MaViTri OR i.MaViTri IS NULL)
    INNER JOIN NhapHang nh ON nh.MaNhapHang = i.MaNhapHang
    WHERE nh.TrangThai IN (N'Đã duyệt', N'Đã nhập');
END
GO

/**
Trigger Name: trig_AfterUpdate_ChiTietPhieuNhap
Description: Điều chỉnh tồn kho khi sửa chi tiết phiếu nhập
Created at: 30/01/2026
Created by: Nhom6_NguyenVanQuoc
Updated at:
Updated by:
**/
/**
    Note: Trigger điều chỉnh tồn kho khi cập nhật số lượng chi tiết phiếu nhập:
    - Chỉ xử lý nếu phiếu đã duyệt và có thay đổi số lượng
    - Tính chênh lệch: SoLuongMoi - SoLuongCu
    - Cập nhật tồn kho theo chênh lệch
**/
CREATE OR ALTER TRIGGER trig_AfterUpdate_ChiTietPhieuNhap
ON CT_NhapHang
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Chỉ xử lý nếu phiếu đã duyệt và có thay đổi số lượng
    IF UPDATE(SoLuong)
    BEGIN
        DECLARE @MaNhapHang NVARCHAR(20) = (SELECT TOP 1 MaNhapHang FROM inserted);

        IF EXISTS (SELECT 1 FROM NhapHang WHERE MaNhapHang = @MaNhapHang AND TrangThai IN (N'Đã duyệt', N'Đã nhập'))
        BEGIN
            -- Tính chênh lệch số lượng (inserted.SoLuong - deleted.SoLuong)
            UPDATE t
            SET t.SoLuongTon = t.SoLuongTon + (i.SoLuong - d.SoLuong),
                t.NgayCapNhatCuoi = GETDATE()
            FROM TonKho t
            INNER JOIN inserted i ON t.MaSKU = i.MaSKU AND t.MaLo = i.MaLo AND t.MaViTri = i.MaViTri
            INNER JOIN deleted d ON i.MaCTNhap = d.MaCTNhap;
        END
    END
END
GO

/**
Trigger Name: trig_AfterInsert_ChiTietPhieuXuat
Description: Giảm tồn kho khi phiếu xuất được duyệt
Created at: 30/01/2026
Created by: Nhom6_NguyenVanQuoc
Updated at:
Updated by:
**/
/**
    Note: Trigger tự động giảm tồn kho sau khi thêm chi tiết phiếu xuất:
    - Chỉ xử lý nếu phiếu xuất ở trạng thái 'Đã xuất'
    - Giảm SoLuongTon trong bảng TonKho theo số lượng xuất
    - Cập nhật NgayCapNhatCuoi
**/
CREATE OR ALTER TRIGGER trig_AfterInsert_ChiTietPhieuXuat
ON CT_XuatHang
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE t
    SET t.SoLuongTon = t.SoLuongTon - i.SoLuong,
        t.NgayCapNhatCuoi = GETDATE()
    FROM TonKho t
    INNER JOIN inserted i ON t.MaSKU = i.MaSKU 
                         AND t.MaLo = i.MaLo 
                         AND t.MaViTri = i.MaViTri
    INNER JOIN XuatHang xh ON xh.MaXuatHang = i.MaXuatHang
    WHERE xh.TrangThai = N'Đã xuất';
END
GO

/**
Trigger Name: trig_AfterUpdate_PhieuChuyenKho_TrangThai
Description: Cập nhật tồn kho khi phiếu chuyển kho được xác nhận nhận hàng
Created at: 30/01/2026
Created by: Nhom6_NguyenVanQuoc
Updated at:
Updated by:
**/
/**
    Note: Trigger xử lý tồn kho khi chuyển kho:
    - Chỉ xử lý khi trạng thái chuyển sang 'Đã nhận'
    - Giảm tồn kho tại kho đi (KhoDi)
    - Tăng tồn kho tại kho đến (KhoDen)
    - Cập nhật cả vị trí lưu trữ nếu có
**/
CREATE OR ALTER TRIGGER trig_AfterUpdate_PhieuChuyenKho_TrangThai
ON ChuyenKho
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(TrangThai)
    BEGIN
        -- Chỉ xử lý khi trạng thái chuyển sang 'Đã nhận'
        IF EXISTS (SELECT 1 FROM inserted WHERE TrangThai = N'Đã nhận')
        BEGIN
            -- Giảm tồn kho nguồn (KhoDi)
            UPDATE t
            SET t.SoLuongTon = t.SoLuongTon - ctc.SoLuong,
                t.NgayCapNhatCuoi = GETDATE()
            FROM TonKho t
            INNER JOIN CT_ChuyenKho ctc ON t.MaSKU = ctc.MaSKU 
                                       AND t.MaLo = ctc.MaLo 
                                       AND t.MaViTri = ctc.MaViTriDi
            INNER JOIN inserted i ON i.MaChuyenKho = ctc.MaChuyenKho
            WHERE t.MaKho = i.KhoDi;

            -- Tăng tồn kho đích (KhoDen) - giả sử vị trí đến đã được chỉ định
            UPDATE t
            SET t.SoLuongTon = t.SoLuongTon + ctc.SoLuong,
                t.NgayCapNhatCuoi = GETDATE()
            FROM TonKho t
            INNER JOIN CT_ChuyenKho ctc ON t.MaSKU = ctc.MaSKU 
                                       AND t.MaLo = ctc.MaLo 
                                       AND t.MaViTri = ISNULL(ctc.MaViTriDen, t.MaViTri)
            INNER JOIN inserted i ON i.MaChuyenKho = ctc.MaChuyenKho
            WHERE t.MaKho = i.KhoDen;
        END
    END
END
GO

-- =============================================
-- 6.3.3. Nhóm TRIGGER kiểm soát và cảnh báo hạn sử dụng
-- =============================================

/**
Trigger Name: trig_BeforeInsert_ChiTietPhieuXuat
Description: Ngăn xuất hàng nếu lô đã hết hạn
Created at: 30/01/2026
Created by: Nhom6_NguyenVanQuoc
Updated at:
Updated by:
**/
/**
    Note: Trigger kiểm tra hạn sử dụng trước khi xuất hàng:
    - Không cho phép xuất hàng nếu HanSuDung của lô < ngày hiện tại
    - Đảm bảo không xuất hàng đã hết hạn
**/
CREATE OR ALTER TRIGGER trig_BeforeInsert_ChiTietPhieuXuat
ON CT_XuatHang
FOR INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1 FROM inserted i
        INNER JOIN LoHang l ON l.MaLo = i.MaLo
        WHERE l.HanSuDung < GETDATE()
    )
    BEGIN
        RAISERROR(N'Không thể xuất hàng vì lô đã hết hạn sử dụng.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

/**
Trigger Name: trig_AfterInsertUpdate_LoHang
Description: Tự động tạo cảnh báo nếu hạn sử dụng còn dưới 30 ngày
Created at: 30/01/2026
Created by: Nhom6_NguyenVanQuoc
Updated at:
Updated by:
**/
/**
    Note: Trigger cảnh báo hạn sử dụng:
    - Tự động tạo cảnh báo khi HanSuDung <= 30 ngày kể từ hiện tại
    - Loại cảnh báo: 'HET_HAN'
    - Tránh tạo trùng cảnh báo cho cùng một lô
    - Cảnh báo bao gồm số ngày còn lại
**/
CREATE OR ALTER TRIGGER trig_AfterInsertUpdate_LoHang
ON LoHang
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO CanhBao (MaCanhBao, MaSKU, MaLo, LoaiCanhBao, ThoiGianTao, DaXuLy, NoiDungCanhBao)
    SELECT 
        'CB_' + CONVERT(NVARCHAR(20), GETDATE(), 112) + '_' + i.MaLo,
        i.MaSKU,
        i.MaLo,
        'HET_HAN',
        GETDATE(),
        0,
        N'Lô ' + i.MaLo + ' của sản phẩm ' + sp.TenSanPham + ' sắp hết hạn (còn ' + 
        CONVERT(NVARCHAR(10), DATEDIFF(DAY, GETDATE(), i.HanSuDung)) + ' ngày).'
    FROM inserted i
    INNER JOIN SanPham sp ON sp.MaSKU = i.MaSKU
    WHERE i.HanSuDung <= DATEADD(DAY, 30, GETDATE())
      AND NOT EXISTS (
          SELECT 1 FROM CanhBao cb 
          WHERE cb.MaLo = i.MaLo 
            AND cb.LoaiCanhBao = 'HET_HAN'
      );
END
GO

-- =============================================
-- 6.3.4. Nhóm TRIGGER kiểm tra ràng buộc nghiệp vụ
-- =============================================

/**
Trigger Name: trig_BeforeInsert_ChiTietPhieuXuat_CheckTon
Description: Kiểm tra tồn kho đủ để xuất
Created at: 30/01/2026
Created by: Nhom6_NguyenVanQuoc
Updated at:
Updated by:
**/
/**
    Note: Trigger kiểm tra tồn kho trước khi xuất:
    - Kiểm tra SoLuongKhaDung >= SoLuong xuất
    - Ngăn xuất vượt quá số lượng khả dụng
    - Kiểm tra theo: MaSKU, MaLo, MaViTri
**/
CREATE OR ALTER TRIGGER trig_BeforeInsert_ChiTietPhieuXuat_CheckTon
ON CT_XuatHang
FOR INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1 FROM inserted i
        INNER JOIN TonKho t ON t.MaSKU = i.MaSKU 
                           AND t.MaLo = i.MaLo 
                           AND t.MaViTri = i.MaViTri
        WHERE t.SoLuongKhaDung < i.SoLuong
    )
    BEGIN
        RAISERROR(N'Tồn kho khả dụng không đủ để xuất số lượng yêu cầu.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

/**
Trigger Name: trig_BeforeInsert_ChiTietPhieuChuyenKho_CheckTon
Description: Kiểm tra tồn kho đủ để chuyển
Created at: 30/01/2026
Created by: Nhom6_NguyenVanQuoc
Updated at:
Updated by:
**/
/**
    Note: Trigger kiểm tra tồn kho trước khi chuyển kho:
    - Kiểm tra SoLuongKhaDung tại vị trí đi >= SoLuong chuyển
    - Ngăn chuyển vượt quá số lượng khả dụng
    - Kiểm tra theo: MaSKU, MaLo, MaViTriDi, MaKho
**/
CREATE OR ALTER TRIGGER trig_BeforeInsert_ChiTietPhieuChuyenKho_CheckTon
ON CT_ChuyenKho
FOR INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1 FROM inserted i
        INNER JOIN TonKho t ON t.MaSKU = i.MaSKU 
                           AND t.MaLo = i.MaLo 
                           AND t.MaViTri = i.MaViTriDi
        INNER JOIN ChuyenKho ck ON ck.MaChuyenKho = i.MaChuyenKho
        WHERE t.MaKho = ck.KhoDi 
          AND t.SoLuongKhaDung < i.SoLuong
    )
    BEGIN
        RAISERROR(N'Tồn kho tại vị trí đi không đủ để chuyển số lượng yêu cầu.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END
GO

-- =============================================
-- 6.3.5. Nhóm TRIGGER ghi log và audit
-- =============================================

/**
Trigger Name: trig_Audit_PhieuNhap
Description: Ghi log audit cho bảng NhapHang
Created at: 30/01/2026
Created by: Nhom6_NguyenVanQuoc
Updated at:
Updated by:
**/
/**
    Note: Trigger audit cho phiếu nhập hàng:
    - Ghi lại mọi thao tác INSERT, UPDATE, DELETE
    - Lưu trữ nội dung cũ và mới dạng JSON
    - Ghi nhận người dùng thực hiện và thời gian
**/
CREATE OR ALTER TRIGGER trig_Audit_PhieuNhap
ON NhapHang
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO AuditLog (NguoiDungID, BangTacDong, BanGhiID, HanhDong, NoiDungCu, NoiDungMoi, ThoiGian)
    SELECT 
        ISNULL(i.MaNguoiDung, d.MaNguoiDung),
        'NhapHang',
        ISNULL(i.MaNhapHang, d.MaNhapHang),
        CASE 
            WHEN i.MaNhapHang IS NULL THEN 'DELETE'
            WHEN d.MaNhapHang IS NULL THEN 'INSERT'
            ELSE 'UPDATE'
        END,
        (SELECT * FROM deleted FOR JSON AUTO),
        (SELECT * FROM inserted FOR JSON AUTO),
        GETDATE()
    FROM inserted i
    FULL OUTER JOIN deleted d ON i.MaNhapHang = d.MaNhapHang;
END
GO

/**
Trigger Name: trig_Audit_CT_NhapHang
Description: Ghi log audit cho bảng CT_NhapHang
Created at: 30/01/2026
Created by: Nhom6_NguyenVanQuoc
Updated at:
Updated by:
**/
/**
    Note: Trigger audit cho chi tiết phiếu nhập:
    - Ghi lại mọi thao tác INSERT, UPDATE, DELETE
    - Lưu trữ nội dung cũ và mới dạng JSON
    - Lấy MaNguoiDung từ bảng NhapHang
**/
CREATE OR ALTER TRIGGER trig_Audit_CT_NhapHang
ON CT_NhapHang
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO AuditLog (NguoiDungID, BangTacDong, BanGhiID, HanhDong, NoiDungCu, NoiDungMoi, ThoiGian)
    SELECT 
        (SELECT TOP 1 MaNguoiDung FROM NhapHang WHERE MaNhapHang = ISNULL(i.MaNhapHang, d.MaNhapHang)),
        'CT_NhapHang',
        ISNULL(i.MaCTNhap, d.MaCTNhap),
        CASE 
            WHEN i.MaCTNhap IS NULL THEN 'DELETE'
            WHEN d.MaCTNhap IS NULL THEN 'INSERT'
            ELSE 'UPDATE'
        END,
        (SELECT * FROM deleted FOR JSON AUTO),
        (SELECT * FROM inserted FOR JSON AUTO),
        GETDATE()
    FROM inserted i
    FULL OUTER JOIN deleted d ON i.MaCTNhap = d.MaCTNhap;
END
GO

/**
Trigger Name: trig_Audit_PhieuXuat
Description: Ghi log audit cho bảng XuatHang
Created at: 30/01/2026
Created by: Nhom6_NguyenVanQuoc
Updated at:
Updated by:
**/
/**
    Note: Trigger audit cho phiếu xuất hàng:
    - Ghi lại mọi thao tác INSERT, UPDATE, DELETE
    - Lưu trữ nội dung cũ và mới dạng JSON
    - Ghi nhận người dùng thực hiện và thời gian
**/
CREATE OR ALTER TRIGGER trig_Audit_PhieuXuat
ON XuatHang
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO AuditLog (NguoiDungID, BangTacDong, BanGhiID, HanhDong, NoiDungCu, NoiDungMoi, ThoiGian)
    SELECT 
        ISNULL(i.MaNguoiDung, d.MaNguoiDung),
        'XuatHang',
        ISNULL(i.MaXuatHang, d.MaXuatHang),
        CASE 
            WHEN i.MaXuatHang IS NULL THEN 'DELETE'
            WHEN d.MaXuatHang IS NULL THEN 'INSERT'
            ELSE 'UPDATE'
        END,
        (SELECT * FROM deleted FOR JSON AUTO),
        (SELECT * FROM inserted FOR JSON AUTO),
        GETDATE()
    FROM inserted i
    FULL OUTER JOIN deleted d ON i.MaXuatHang = d.MaXuatHang;
END
GO

/**
Trigger Name: trig_Audit_PhieuChuyenKho
Description: Ghi log audit cho bảng ChuyenKho
Created at: 30/01/2026
Created by: Nhom6_NguyenVanQuoc
Updated at:
Updated by:
**/
/**
    Note: Trigger audit cho phiếu chuyển kho:
    - Ghi lại mọi thao tác INSERT, UPDATE, DELETE
    - Lưu trữ nội dung cũ và mới dạng JSON
    - Ghi nhận người dùng thực hiện và thời gian
**/
CREATE OR ALTER TRIGGER trig_Audit_PhieuChuyenKho
ON ChuyenKho
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO AuditLog (NguoiDungID, BangTacDong, BanGhiID, HanhDong, NoiDungCu, NoiDungMoi, ThoiGian)
    SELECT 
        ISNULL(i.MaNguoiDung, d.MaNguoiDung),
        'ChuyenKho',
        ISNULL(i.MaChuyenKho, d.MaChuyenKho),
        CASE 
            WHEN i.MaChuyenKho IS NULL THEN 'DELETE'
            WHEN d.MaChuyenKho IS NULL THEN 'INSERT'
            ELSE 'UPDATE'
        END,
        (SELECT * FROM deleted FOR JSON AUTO),
        (SELECT * FROM inserted FOR JSON AUTO),
        GETDATE()
    FROM inserted i
    FULL OUTER JOIN deleted d ON i.MaChuyenKho = d.MaChuyenKho;
END
GO

/**
Trigger Name: trig_Audit_KiemKe
Description: Ghi log audit cho bảng KiemKe
Created at: 30/01/2026
Created by: Nhom6_NguyenVanQuoc
Updated at:
Updated by:
**/
/**
    Note: Trigger audit cho phiếu kiểm kê:
    - Ghi lại mọi thao tác INSERT, UPDATE, DELETE
    - Lưu trữ nội dung cũ và mới dạng JSON
    - Ghi nhận người dùng thực hiện và thời gian
**/
CREATE OR ALTER TRIGGER trig_Audit_KiemKe
ON KiemKe
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO AuditLog (NguoiDungID, BangTacDong, BanGhiID, HanhDong, NoiDungCu, NoiDungMoi, ThoiGian)
    SELECT 
        ISNULL(i.MaNguoiDung, d.MaNguoiDung),
        'KiemKe',
        ISNULL(i.MaKiemKe, d.MaKiemKe),
        CASE 
            WHEN i.MaKiemKe IS NULL THEN 'DELETE'
            WHEN d.MaKiemKe IS NULL THEN 'INSERT'
            ELSE 'UPDATE'
        END,
        (SELECT * FROM deleted FOR JSON AUTO),
        (SELECT * FROM inserted FOR JSON AUTO),
        GETDATE()
    FROM inserted i
    FULL OUTER JOIN deleted d ON i.MaKiemKe = d.MaKiemKe;
END
GO