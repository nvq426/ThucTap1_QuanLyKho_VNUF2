-- =============================================
-- HỆ THỐNG QUẢN LÝ KHO HÀNG
-- SQL Server Database Schema
-- =============================================

-- Tạo database
-- CREATE DATABASE QuanLyKho;
-- GO

-- USE QuanLyKho;
-- GO

-- =============================================
-- 1. TẠO CÁC BẢNG DANH MỤC CƠ BẢN
-- =============================================

-- Bảng Đơn vị tính
CREATE TABLE DonViTinh (
    MaDonViTinh NVARCHAR(20) PRIMARY KEY,
    TenDonVi NVARCHAR(100) NOT NULL,
    MoTa NVARCHAR(500) NULL
);

-- Bảng Nhóm hàng hóa (hỗ trợ phân cấp)
CREATE TABLE NhomHang (
    MaNhomHang NVARCHAR(20) PRIMARY KEY,
    TenNhom NVARCHAR(200) NOT NULL,
    MaNhomCha NVARCHAR(20) NULL,
    MoTa NVARCHAR(500) NULL,
    CONSTRAINT FK_NhomHang_NhomCha FOREIGN KEY (MaNhomCha) 
        REFERENCES NhomHang(MaNhomHang)
);

-- Bảng Sản phẩm
CREATE TABLE SanPham (
    MaSKU NVARCHAR(50) PRIMARY KEY,
    TenSanPham NVARCHAR(300) NOT NULL,
    MaDonViTinh NVARCHAR(20) NOT NULL,
    MaNhomHang NVARCHAR(20) NULL,
    TrangThai NVARCHAR(50) NOT NULL DEFAULT N'Đang kinh doanh',
    TonToiThieu DECIMAL(18,2) NULL,
    MaVach NVARCHAR(100) NULL,
    TrongLuong DECIMAL(18,3) NULL,
    TheTich DECIMAL(18,3) NULL,
    GiaBan DECIMAL(18,2) NULL,
    PhuongPhapTinhGia NVARCHAR(50) NULL DEFAULT 'FIFO',
    AnhSanPham NVARCHAR(500) NULL,
    ThoiGianTao DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_SanPham_DonViTinh FOREIGN KEY (MaDonViTinh) 
        REFERENCES DonViTinh(MaDonViTinh),
    CONSTRAINT FK_SanPham_NhomHang FOREIGN KEY (MaNhomHang) 
        REFERENCES NhomHang(MaNhomHang),
    CONSTRAINT CK_SanPham_TrangThai CHECK (TrangThai IN (N'Đang kinh doanh', N'Ngừng kinh doanh')),
    CONSTRAINT CK_SanPham_PhuongPhap CHECK (PhuongPhapTinhGia IN ('FIFO', 'BinhQuanGiaQuyen', 'DichDanh'))
);

-- Bảng Lô hàng
CREATE TABLE LoHang (
    MaLo NVARCHAR(50) PRIMARY KEY,
    MaSKU NVARCHAR(50) NOT NULL,
    NgaySanXuat DATE NOT NULL,
    HanSuDung DATE NOT NULL,
    TrangThai NVARCHAR(50) NOT NULL DEFAULT N'Còn hạn',
    SoLuongNhapBanDau DECIMAL(18,2) NULL,
    CONSTRAINT FK_LoHang_SanPham FOREIGN KEY (MaSKU) 
        REFERENCES SanPham(MaSKU),
    CONSTRAINT CK_LoHang_TrangThai CHECK (TrangThai IN (N'Còn hạn', N'Sắp hết hạn', N'Hết hạn', N'Đã hủy')),
    CONSTRAINT CK_LoHang_NgayHopLe CHECK (HanSuDung >= NgaySanXuat)
);

-- Bảng Kho
CREATE TABLE Kho (
    MaKho NVARCHAR(20) PRIMARY KEY,
    TenKho NVARCHAR(200) NOT NULL,
    DiaChi NVARCHAR(500) NOT NULL,
    LoaiKho NVARCHAR(50) NOT NULL,
    CONSTRAINT CK_Kho_LoaiKho CHECK (LoaiKho IN (N'Tổng', N'Chi nhánh', N'Sản xuất'))
);

-- Bảng Vị trí kho
CREATE TABLE ViTriKho (
    MaViTri NVARCHAR(50) PRIMARY KEY,
    MaKho NVARCHAR(20) NOT NULL,
    Ke NVARCHAR(10) NOT NULL,
    Day NVARCHAR(10) NOT NULL,
    Hang NVARCHAR(10) NOT NULL,
    Tang NVARCHAR(10) NULL,
    Pallet NVARCHAR(20) NULL,
    MoTa NVARCHAR(500) NULL,
    TrangThai NVARCHAR(50) NOT NULL DEFAULT N'Trống',
    CONSTRAINT FK_ViTriKho_Kho FOREIGN KEY (MaKho) 
        REFERENCES Kho(MaKho),
    CONSTRAINT CK_ViTriKho_TrangThai CHECK (TrangThai IN (N'Trống', N'Đang chứa', N'Bảo trì', N'Hỏng'))
);

-- Bảng Nhà cung cấp
CREATE TABLE NhaCungCap (
    MaNhaCungCap NVARCHAR(20) PRIMARY KEY,
    TenNhaCungCap NVARCHAR(300) NOT NULL,
    DiaChi NVARCHAR(500) NULL,
    DienThoai NVARCHAR(20) NULL,
    Email NVARCHAR(100) NULL,
    MaSoThue NVARCHAR(20) NULL,
    TrangThai NVARCHAR(50) NOT NULL DEFAULT N'Hoạt động',
    ThoiGianTao DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT CK_NhaCungCap_TrangThai CHECK (TrangThai IN (N'Hoạt động', N'Ngừng hợp tác'))
);

-- Bảng Người dùng
CREATE TABLE NguoiDung (
    MaND NVARCHAR(20) PRIMARY KEY,
    Ten NVARCHAR(200) NOT NULL,
    VaiTro NVARCHAR(50) NOT NULL,
    MatKhauHash NVARCHAR(500) NOT NULL,
    Salt NVARCHAR(100) NOT NULL,
    TrangThai NVARCHAR(50) NOT NULL DEFAULT N'Hoạt động',
    ThoiGianTao DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT CK_NguoiDung_VaiTro CHECK (VaiTro IN (N'Nhân viên kho', N'Quản lý kho', N'Kế toán', N'Admin')),
    CONSTRAINT CK_NguoiDung_TrangThai CHECK (TrangThai IN (N'Hoạt động', N'Khóa tài khoản'))
);

-- =============================================
-- 2. TẠO BẢNG TỒN KHO
-- =============================================

CREATE TABLE TonKho (
    MaTonKho NVARCHAR(50) PRIMARY KEY,
    MaKho NVARCHAR(20) NOT NULL,
    MaSKU NVARCHAR(50) NOT NULL,
    MaLo NVARCHAR(50) NOT NULL,
    MaViTri NVARCHAR(50) NOT NULL,
    MaDonViTinh NVARCHAR(20) NOT NULL,
    SoLuongTon DECIMAL(18,2) NOT NULL DEFAULT 0,
    SoLuongDatCoc DECIMAL(18,2) NOT NULL DEFAULT 0,
    SoLuongKhaDung AS (SoLuongTon - SoLuongDatCoc) PERSISTED,
    NgayCapNhatCuoi DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_TonKho_Kho FOREIGN KEY (MaKho) 
        REFERENCES Kho(MaKho),
    CONSTRAINT FK_TonKho_SanPham FOREIGN KEY (MaSKU) 
        REFERENCES SanPham(MaSKU),
    CONSTRAINT FK_TonKho_LoHang FOREIGN KEY (MaLo) 
        REFERENCES LoHang(MaLo),
    CONSTRAINT FK_TonKho_ViTriKho FOREIGN KEY (MaViTri) 
        REFERENCES ViTriKho(MaViTri),
    CONSTRAINT FK_TonKho_DonViTinh FOREIGN KEY (MaDonViTinh) 
        REFERENCES DonViTinh(MaDonViTinh),
    CONSTRAINT CK_TonKho_SoLuong CHECK (SoLuongTon >= 0 AND SoLuongDatCoc >= 0),
    CONSTRAINT UQ_TonKho_Unique UNIQUE (MaKho, MaSKU, MaLo, MaViTri)
);

-- =============================================
-- 3. TẠO BẢNG NHẬP HÀNG
-- =============================================

CREATE TABLE NhapHang (
    MaNhapHang NVARCHAR(20) PRIMARY KEY,
    NgayNhap DATE NOT NULL,
    MaNguoiDung NVARCHAR(20) NOT NULL,
    TrangThai NVARCHAR(50) NOT NULL DEFAULT N'Chờ duyệt',
    NguoiDuyet NVARCHAR(20) NULL,
    MaNhaCungCap NVARCHAR(20) NOT NULL,
    ThoiGianDuyet DATETIME NULL,
    GhiChu NVARCHAR(1000) NULL,
    CONSTRAINT FK_NhapHang_NguoiDung FOREIGN KEY (MaNguoiDung) 
        REFERENCES NguoiDung(MaND),
    CONSTRAINT FK_NhapHang_NguoiDuyet FOREIGN KEY (NguoiDuyet) 
        REFERENCES NguoiDung(MaND),
    CONSTRAINT FK_NhapHang_NhaCungCap FOREIGN KEY (MaNhaCungCap) 
        REFERENCES NhaCungCap(MaNhaCungCap),
    CONSTRAINT CK_NhapHang_TrangThai CHECK (TrangThai IN (N'Chờ duyệt', N'Đã duyệt', N'Đã nhập', N'Hủy'))
);

CREATE TABLE CT_NhapHang (
    MaCTNhap NVARCHAR(30) PRIMARY KEY,
    MaNhapHang NVARCHAR(20) NOT NULL,
    MaSKU NVARCHAR(50) NOT NULL,
    MaLo NVARCHAR(50) NOT NULL,
    SoLuong DECIMAL(18,2) NOT NULL,
    DonGiaNhap DECIMAL(18,2) NOT NULL,
    ThanhTien AS (SoLuong * DonGiaNhap) PERSISTED,
    MaViTri NVARCHAR(50) NULL,
    CONSTRAINT FK_CTNhap_NhapHang FOREIGN KEY (MaNhapHang) 
        REFERENCES NhapHang(MaNhapHang) ON DELETE CASCADE,
    CONSTRAINT FK_CTNhap_SanPham FOREIGN KEY (MaSKU) 
        REFERENCES SanPham(MaSKU),
    CONSTRAINT FK_CTNhap_LoHang FOREIGN KEY (MaLo) 
        REFERENCES LoHang(MaLo),
    CONSTRAINT FK_CTNhap_ViTriKho FOREIGN KEY (MaViTri) 
        REFERENCES ViTriKho(MaViTri),
    CONSTRAINT CK_CTNhap_SoLuong CHECK (SoLuong > 0),
    CONSTRAINT CK_CTNhap_DonGia CHECK (DonGiaNhap >= 0)
);

-- =============================================
-- 4. TẠO BẢNG XUẤT HÀNG
-- =============================================

CREATE TABLE XuatHang (
    MaXuatHang NVARCHAR(20) PRIMARY KEY,
    NgayXuat DATE NOT NULL,
    MaNguoiDung NVARCHAR(20) NOT NULL,
    TrangThai NVARCHAR(50) NOT NULL DEFAULT N'Chờ duyệt',
    NguoiDuyet NVARCHAR(20) NULL,
    ThoiGianDuyet DATETIME NULL,
    GhiChu NVARCHAR(1000) NULL,
    CONSTRAINT FK_XuatHang_NguoiDung FOREIGN KEY (MaNguoiDung) 
        REFERENCES NguoiDung(MaND),
    CONSTRAINT FK_XuatHang_NguoiDuyet FOREIGN KEY (NguoiDuyet) 
        REFERENCES NguoiDung(MaND),
    CONSTRAINT CK_XuatHang_TrangThai CHECK (TrangThai IN (N'Chờ duyệt', N'Đã duyệt', N'Đã xuất', N'Hủy'))
);

CREATE TABLE CT_XuatHang (
    MaCTXuat NVARCHAR(30) PRIMARY KEY,
    MaXuatHang NVARCHAR(20) NOT NULL,
    MaSKU NVARCHAR(50) NOT NULL,
    MaLo NVARCHAR(50) NOT NULL,
    SoLuong DECIMAL(18,2) NOT NULL,
    DonGiaXuat DECIMAL(18,2) NOT NULL,
    ThanhTien AS (SoLuong * DonGiaXuat) PERSISTED,
    MaViTri NVARCHAR(50) NULL,
    CONSTRAINT FK_CTXuat_XuatHang FOREIGN KEY (MaXuatHang) 
        REFERENCES XuatHang(MaXuatHang) ON DELETE CASCADE,
    CONSTRAINT FK_CTXuat_SanPham FOREIGN KEY (MaSKU) 
        REFERENCES SanPham(MaSKU),
    CONSTRAINT FK_CTXuat_LoHang FOREIGN KEY (MaLo) 
        REFERENCES LoHang(MaLo),
    CONSTRAINT FK_CTXuat_ViTriKho FOREIGN KEY (MaViTri) 
        REFERENCES ViTriKho(MaViTri),
    CONSTRAINT CK_CTXuat_SoLuong CHECK (SoLuong > 0),
    CONSTRAINT CK_CTXuat_DonGia CHECK (DonGiaXuat >= 0)
);

-- =============================================
-- 5. TẠO BẢNG CHUYỂN KHO
-- =============================================

CREATE TABLE ChuyenKho (
    MaChuyenKho NVARCHAR(20) PRIMARY KEY,
    KhoDi NVARCHAR(20) NOT NULL,
    KhoDen NVARCHAR(20) NOT NULL,
    TrangThai NVARCHAR(50) NOT NULL DEFAULT N'Chờ duyệt',
    MaNguoiDung NVARCHAR(20) NOT NULL,
    NguoiXacNhan NVARCHAR(20) NULL,
    ThoiGianNhan DATETIME NULL,
    GhiChu NVARCHAR(1000) NULL,
    CONSTRAINT FK_ChuyenKho_KhoDi FOREIGN KEY (KhoDi) 
        REFERENCES Kho(MaKho),
    CONSTRAINT FK_ChuyenKho_KhoDen FOREIGN KEY (KhoDen) 
        REFERENCES Kho(MaKho),
    CONSTRAINT FK_ChuyenKho_NguoiDung FOREIGN KEY (MaNguoiDung) 
        REFERENCES NguoiDung(MaND),
    CONSTRAINT FK_ChuyenKho_NguoiXacNhan FOREIGN KEY (NguoiXacNhan) 
        REFERENCES NguoiDung(MaND),
    CONSTRAINT CK_ChuyenKho_TrangThai CHECK (TrangThai IN (N'Chờ duyệt', N'Đang vận chuyển', N'Đã nhận', N'Hủy')),
    CONSTRAINT CK_ChuyenKho_KhoKhacNhau CHECK (KhoDi <> KhoDen)
);

CREATE TABLE CT_ChuyenKho (
    MaCTChuyen NVARCHAR(30) PRIMARY KEY,
    MaChuyenKho NVARCHAR(20) NOT NULL,
    MaSKU NVARCHAR(50) NOT NULL,
    MaLo NVARCHAR(50) NOT NULL,
    SoLuong DECIMAL(18,2) NOT NULL,
    MaViTriDi NVARCHAR(50) NULL,
    MaViTriDen NVARCHAR(50) NULL,
    CONSTRAINT FK_CTChuyen_ChuyenKho FOREIGN KEY (MaChuyenKho) 
        REFERENCES ChuyenKho(MaChuyenKho) ON DELETE CASCADE,
    CONSTRAINT FK_CTChuyen_SanPham FOREIGN KEY (MaSKU) 
        REFERENCES SanPham(MaSKU),
    CONSTRAINT FK_CTChuyen_LoHang FOREIGN KEY (MaLo) 
        REFERENCES LoHang(MaLo),
    CONSTRAINT FK_CTChuyen_ViTriDi FOREIGN KEY (MaViTriDi) 
        REFERENCES ViTriKho(MaViTri),
    CONSTRAINT FK_CTChuyen_ViTriDen FOREIGN KEY (MaViTriDen) 
        REFERENCES ViTriKho(MaViTri),
    CONSTRAINT CK_CTChuyen_SoLuong CHECK (SoLuong > 0)
);

-- =============================================
-- 6. TẠO BẢNG KIỂM KÊ
-- =============================================

CREATE TABLE KiemKe (
    MaKiemKe NVARCHAR(20) PRIMARY KEY,
    MaKho NVARCHAR(20) NOT NULL,
    NgayKiemKe DATE NOT NULL,
    MaNguoiDung NVARCHAR(20) NOT NULL,
    TrangThai NVARCHAR(50) NOT NULL DEFAULT N'Đang kiểm kê',
    GhiChu NVARCHAR(1000) NULL,
    CONSTRAINT FK_KiemKe_Kho FOREIGN KEY (MaKho) 
        REFERENCES Kho(MaKho),
    CONSTRAINT FK_KiemKe_NguoiDung FOREIGN KEY (MaNguoiDung) 
        REFERENCES NguoiDung(MaND),
    CONSTRAINT CK_KiemKe_TrangThai CHECK (TrangThai IN (N'Đang kiểm kê', N'Hoàn thành', N'Hủy'))
);

CREATE TABLE CT_KiemKe (
    MaCTKK NVARCHAR(30) PRIMARY KEY,
    MaKiemKe NVARCHAR(20) NOT NULL,
    MaSKU NVARCHAR(50) NOT NULL,
    MaLo NVARCHAR(50) NOT NULL,
    SL_HeThong DECIMAL(18,2) NOT NULL,
    SL_ThucTe DECIMAL(18,2) NOT NULL,
    ChenhLech AS (SL_ThucTe - SL_HeThong) PERSISTED,
    LyDoChenhLech NVARCHAR(500) NULL,
    CONSTRAINT FK_CTKK_KiemKe FOREIGN KEY (MaKiemKe) 
        REFERENCES KiemKe(MaKiemKe) ON DELETE CASCADE,
    CONSTRAINT FK_CTKK_SanPham FOREIGN KEY (MaSKU) 
        REFERENCES SanPham(MaSKU),
    CONSTRAINT FK_CTKK_LoHang FOREIGN KEY (MaLo) 
        REFERENCES LoHang(MaLo)
);

-- =============================================
-- 7. TẠO BẢNG CẢNH BÁO
-- =============================================

CREATE TABLE CanhBao (
    MaCanhBao NVARCHAR(30) PRIMARY KEY,
    MaSKU NVARCHAR(50) NOT NULL,
    MaLo NVARCHAR(50) NULL,
    MaKho NVARCHAR(20) NULL,
    LoaiCanhBao NVARCHAR(50) NOT NULL,
    ThoiGianTao DATETIME NOT NULL DEFAULT GETDATE(),
    DaXuLy BIT NOT NULL DEFAULT 0,
    NoiDungCanhBao NVARCHAR(1000) NULL,
    CONSTRAINT FK_CanhBao_SanPham FOREIGN KEY (MaSKU) 
        REFERENCES SanPham(MaSKU),
    CONSTRAINT FK_CanhBao_LoHang FOREIGN KEY (MaLo) 
        REFERENCES LoHang(MaLo),
    CONSTRAINT FK_CanhBao_Kho FOREIGN KEY (MaKho) 
        REFERENCES Kho(MaKho),
    CONSTRAINT CK_CanhBao_Loai CHECK (LoaiCanhBao IN ('TON_THAP', 'HET_HAN', 'TON_QUA_NHIEU'))
);

CREATE TABLE CaiDatCanhBao (
    MaCaiDat NVARCHAR(30) PRIMARY KEY,
    MaSKU NVARCHAR(50) NULL,
    MaKho NVARCHAR(20) NULL,
    LoaiCanhBao NVARCHAR(50) NOT NULL,
    Nguong DECIMAL(18,2) NULL,
    SoNgayTruocHetHan INT NULL,
    MaNguoiDung NVARCHAR(20) NULL,
    TrangThai BIT NOT NULL DEFAULT 1,
    CONSTRAINT FK_CaiDatCB_SanPham FOREIGN KEY (MaSKU) 
        REFERENCES SanPham(MaSKU),
    CONSTRAINT FK_CaiDatCB_Kho FOREIGN KEY (MaKho) 
        REFERENCES Kho(MaKho),
    CONSTRAINT FK_CaiDatCB_NguoiDung FOREIGN KEY (MaNguoiDung) 
        REFERENCES NguoiDung(MaND),
    CONSTRAINT CK_CaiDatCB_Loai CHECK (LoaiCanhBao IN ('TON_THAP', 'HET_HAN', 'TON_QUA_NHIEU'))
);

-- =============================================
-- 8. TẠO BẢNG AUDIT LOG
-- =============================================

CREATE TABLE AuditLog (
    AuditLogID BIGINT IDENTITY(1,1) PRIMARY KEY,
    NguoiDungID NVARCHAR(20) NOT NULL,
    BangTacDong NVARCHAR(100) NOT NULL,
    BanGhiID NVARCHAR(50) NOT NULL,
    HanhDong NVARCHAR(20) NOT NULL,
    NoiDungCu NVARCHAR(MAX) NULL,
    NoiDungMoi NVARCHAR(MAX) NULL,
    ThoiGian DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_AuditLog_NguoiDung FOREIGN KEY (NguoiDungID) 
        REFERENCES NguoiDung(MaND),
    CONSTRAINT CK_AuditLog_HanhDong CHECK (HanhDong IN ('INSERT', 'UPDATE', 'DELETE'))
);

-- =============================================
-- 9. TẠO CÁC CHỈ MỤC (INDEXES)
-- =============================================

-- Indexes cho bảng SanPham
CREATE INDEX IX_SanPham_MaDonViTinh ON SanPham(MaDonViTinh);
CREATE INDEX IX_SanPham_MaNhomHang ON SanPham(MaNhomHang);
CREATE INDEX IX_SanPham_TrangThai ON SanPham(TrangThai);
CREATE INDEX IX_SanPham_MaVach ON SanPham(MaVach);

-- Indexes cho bảng LoHang
CREATE INDEX IX_LoHang_MaSKU ON LoHang(MaSKU);
CREATE INDEX IX_LoHang_HanSuDung ON LoHang(HanSuDung);
CREATE INDEX IX_LoHang_TrangThai ON LoHang(TrangThai);

-- Indexes cho bảng ViTriKho
CREATE INDEX IX_ViTriKho_MaKho ON ViTriKho(MaKho);
CREATE INDEX IX_ViTriKho_TrangThai ON ViTriKho(TrangThai);

-- Indexes cho bảng TonKho
CREATE INDEX IX_TonKho_MaKho ON TonKho(MaKho);
CREATE INDEX IX_TonKho_MaSKU ON TonKho(MaSKU);
CREATE INDEX IX_TonKho_MaLo ON TonKho(MaLo);
CREATE INDEX IX_TonKho_MaViTri ON TonKho(MaViTri);
CREATE INDEX IX_TonKho_SoLuongTon ON TonKho(SoLuongTon);

-- Indexes cho bảng NhapHang
CREATE INDEX IX_NhapHang_NgayNhap ON NhapHang(NgayNhap);
CREATE INDEX IX_NhapHang_TrangThai ON NhapHang(TrangThai);
CREATE INDEX IX_NhapHang_MaNhaCungCap ON NhapHang(MaNhaCungCap);
CREATE INDEX IX_NhapHang_MaNguoiDung ON NhapHang(MaNguoiDung);

-- Indexes cho bảng CT_NhapHang
CREATE INDEX IX_CTNhap_MaNhapHang ON CT_NhapHang(MaNhapHang);
CREATE INDEX IX_CTNhap_MaSKU ON CT_NhapHang(MaSKU);
CREATE INDEX IX_CTNhap_MaLo ON CT_NhapHang(MaLo);

-- Indexes cho bảng XuatHang
CREATE INDEX IX_XuatHang_NgayXuat ON XuatHang(NgayXuat);
CREATE INDEX IX_XuatHang_TrangThai ON XuatHang(TrangThai);
CREATE INDEX IX_XuatHang_MaNguoiDung ON XuatHang(MaNguoiDung);

-- Indexes cho bảng CT_XuatHang
CREATE INDEX IX_CTXuat_MaXuatHang ON CT_XuatHang(MaXuatHang);
CREATE INDEX IX_CTXuat_MaSKU ON CT_XuatHang(MaSKU);
CREATE INDEX IX_CTXuat_MaLo ON CT_XuatHang(MaLo);

-- Indexes cho bảng ChuyenKho
CREATE INDEX IX_ChuyenKho_KhoDi ON ChuyenKho(KhoDi);
CREATE INDEX IX_ChuyenKho_KhoDen ON ChuyenKho(KhoDen);
CREATE INDEX IX_ChuyenKho_TrangThai ON ChuyenKho(TrangThai);

-- Indexes cho bảng CT_ChuyenKho
CREATE INDEX IX_CTChuyen_MaChuyenKho ON CT_ChuyenKho(MaChuyenKho);
CREATE INDEX IX_CTChuyen_MaSKU ON CT_ChuyenKho(MaSKU);

-- Indexes cho bảng KiemKe
CREATE INDEX IX_KiemKe_MaKho ON KiemKe(MaKho);
CREATE INDEX IX_KiemKe_NgayKiemKe ON KiemKe(NgayKiemKe);
CREATE INDEX IX_KiemKe_TrangThai ON KiemKe(TrangThai);

-- Indexes cho bảng CT_KiemKe
CREATE INDEX IX_CTKK_MaKiemKe ON CT_KiemKe(MaKiemKe);
CREATE INDEX IX_CTKK_MaSKU ON CT_KiemKe(MaSKU);

-- Indexes cho bảng CanhBao
CREATE INDEX IX_CanhBao_MaSKU ON CanhBao(MaSKU);
CREATE INDEX IX_CanhBao_LoaiCanhBao ON CanhBao(LoaiCanhBao);
CREATE INDEX IX_CanhBao_DaXuLy ON CanhBao(DaXuLy);
CREATE INDEX IX_CanhBao_ThoiGianTao ON CanhBao(ThoiGianTao);

-- Indexes cho bảng AuditLog
CREATE INDEX IX_AuditLog_NguoiDungID ON AuditLog(NguoiDungID);
CREATE INDEX IX_AuditLog_BangTacDong ON AuditLog(BangTacDong);
CREATE INDEX IX_AuditLog_ThoiGian ON AuditLog(ThoiGian);
CREATE INDEX IX_AuditLog_HanhDong ON AuditLog(HanhDong);

-- =============================================
-- =============================================
-- 10. TẠO DỮ LIỆU MẪU (Mở rộng - Nhiều dữ liệu hơn)
-- =============================================
-- Thêm đơn vị tính (đã có trong script của bạn, giữ nguyên)
INSERT INTO DonViTinh (MaDonViTinh, TenDonVi, MoTa) VALUES
('CAI', N'Cái', N'Đơn vị tính theo cái'),
('KG', N'Kilogram', N'Đơn vị tính theo khối lượng'),
('THUNG', N'Thùng', N'Đơn vị tính theo thùng'),
('LIT', N'Lít', N'Đơn vị tính theo thể tích'),
('BO', N'Bộ', N'Đơn vị tính theo bộ'),
('HOP', N'Hộp', N'Đơn vị tính theo hộp');
-- Thêm nhóm hàng (đã có, bổ sung thêm để đa dạng)
INSERT INTO NhomHang (MaNhomHang, TenNhom, MaNhomCha, MoTa) VALUES
('TP', N'Thực phẩm', NULL, N'Nhóm thực phẩm và đồ uống'),
('TP-SUA', N'Sữa và sản phẩm từ sữa', 'TP', N'Sữa tươi, sữa chua, phô mai...'),
('TP-BANH', N'Bánh kẹo', 'TP', N'Bánh quy, kẹo, socola...'),
('TP-GA', N'Thịt gia cầm & hải sản', 'TP', N'Gà, cá, tôm...'),
('HM', N'Hóa mỹ phẩm', NULL, N'Hóa chất, mỹ phẩm, vệ sinh cá nhân'),
('HM-MP', N'Mỹ phẩm', 'HM', N'Son, kem dưỡng da...'),
('HM-VS', N'Vệ sinh gia đình', 'HM', N'Nước rửa chén, bột giặt...');

-- Thêm sản phẩm mẫu (tăng lên 10 sản phẩm)
INSERT INTO SanPham (MaSKU, TenSanPham, MaDonViTinh, MaNhomHang, TrangThai, TonToiThieu, MaVach, TrongLuong, TheTich, GiaBan, PhuongPhapTinhGia, AnhSanPham) VALUES
('SP001', N'Sữa tươi Vinamilk 1L', 'LIT', 'TP-SUA', N'Đang kinh doanh', 50, '8934567890123', 1.05, 0.001, 28000, 'FIFO', '/images/sua-vinamilk-1l.jpg'),
('SP002', N'Bánh quy Cosy vị socola', 'HOP', 'TP-BANH', N'Đang kinh doanh', 100, '8931234567890', 0.2, 0.0005, 25000, 'BinhQuanGiaQuyen', '/images/banh-quy-cosy.jpg'),
('SP003', N'Kem dưỡng da Pond''s 50g', 'CAI', 'HM-MP', N'Đang kinh doanh', 30, '4901872345678', 0.06, 0.0001, 120000, 'FIFO', '/images/kem-duong-da-ponds.jpg'),
('SP004', N'Nước rửa chén Sunlight 1L', 'LIT', 'HM-VS', N'Đang kinh doanh', 40, '8934561234567', 1.1, 0.0012, 35000, 'FIFO', '/images/nuoc-rua-chen-sunlight.jpg'),
('SP005', N'Cá basa fillet đông lạnh 500g', 'KG', 'TP-GA', N'Đang kinh doanh', 20, '8937890123456', 0.5, 0.0008, 65000, 'FIFO', '/images/ca-basa-fillet.jpg'),
('SP006', N'Sữa chua uống Yakult 65ml x 5', 'BO', 'TP-SUA', N'Đang kinh doanh', 80, '8936543210987', 0.35, 0.0006, 45000, 'FIFO', '/images/sua-chua-yakult.jpg'),
('SP007', N'Bột giặt Omo 3kg', 'KG', 'HM-VS', N'Đang kinh doanh', 30, '8939876543210', 3.0, 0.004, 95000, 'BinhQuanGiaQuyen', '/images/bot-giat-omo.jpg'),
('SP008', N'Son môi Maybelline 3.5g', 'CAI', 'HM-MP', N'Đang kinh doanh', 15, '4901234567890', 0.01, 0.00005, 180000, 'FIFO', '/images/son-maybelline.jpg'),
('SP009', N'Tôm sú tươi 1kg', 'KG', 'TP-GA', N'Đang kinh doanh', 10, '8931112223334', 1.0, 0.0015, 250000, 'FIFO', '/images/tom-su-tuoi.jpg'),
('SP010', N'Kẹo dẻo Haribo 200g', 'HOP', 'TP-BANH', N'Đang kinh doanh', 60, '4001686532101', 0.22, 0.0004, 55000, 'FIFO', '/images/keo-deo-haribo.jpg');

-- Thêm lô hàng mẫu (tăng lên 15 lô để test FEFO, cảnh báo hết hạn)
INSERT INTO LoHang (MaLo, MaSKU, NgaySanXuat, HanSuDung, TrangThai, SoLuongNhapBanDau) VALUES
('LO001', 'SP001', '2025-10-01', '2026-04-01', N'Còn hạn', 800),
('LO002', 'SP001', '2025-11-15', '2026-05-15', N'Còn hạn', 600),
('LO003', 'SP002', '2025-09-20', '2026-03-20', N'Còn hạn', 1200),
('LO004', 'SP003', '2025-12-01', '2026-12-01', N'Còn hạn', 300),
('LO005', 'SP004', '2025-08-10', '2026-02-10', N'Sắp hết hạn', 400),
('LO006', 'SP005', '2025-07-05', '2026-01-05', N'Hết hạn', 150),  -- Test cảnh báo hết hạn
('LO007', 'SP006', '2025-12-20', '2026-06-20', N'Còn hạn', 1000),
('LO008', 'SP007', '2025-11-01', '2026-05-01', N'Còn hạn', 500),
('LO009', 'SP008', '2025-10-15', '2026-10-15', N'Còn hạn', 200),
('LO010', 'SP009', '2025-12-10', '2026-03-10', N'Còn hạn', 250),
('LO011', 'SP010', '2025-09-01', '2026-03-01', N'Còn hạn', 900),
('LO012', 'SP001', '2025-06-01', '2025-12-01', N'Hết hạn', 100),  -- Test cảnh báo
('LO013', 'SP002', '2025-05-01', '2025-11-01', N'Hết hạn', 200),
('LO014', 'SP004', '2025-04-01', '2025-10-01', N'Hết hạn', 50),
('LO015', 'SP007', '2025-03-01', '2025-09-01', N'Hết hạn', 80);

-- Thêm kho (đã có, bổ sung thêm 1 kho)
INSERT INTO Kho (MaKho, TenKho, DiaChi, LoaiKho) VALUES
('KHO01', N'Kho Tổng Đồng Nai', N'Đường số 1, KCN Biên Hòa 2, Đồng Nai', N'Tổng'),
('KHO02', N'Kho Chi nhánh TP.HCM', N'Quận 7, TP.HCM', N'Chi nhánh'),
('KHO03', N'Kho Chi nhánh Hà Nội', N'Quận Cầu Giấy, Hà Nội', N'Chi nhánh');

-- Thêm vị trí kho (tăng lên 12 vị trí)
INSERT INTO ViTriKho (MaViTri, MaKho, Ke, Day, Hang, Tang, Pallet, MoTa, TrangThai) VALUES
('KHO01-K01-P01', 'KHO01', 'K01', '01', '01', NULL, 'PAL001', N'Kệ chính tầng trệt', N'Đang chứa'),
('KHO01-K01-P02', 'KHO01', 'K01', '01', '02', NULL, 'PAL002', N'Kệ bên phải', N'Đang chứa'),
('KHO01-K02-P01', 'KHO01', 'K02', '02', '01', '02', NULL, N'Kệ cao tầng 2', N'Trống'),
('KHO01-K03-P01', 'KHO01', 'K03', '03', '01', NULL, 'PAL003', N'Khu vực hàng đông lạnh', N'Đang chứa'),
('KHO02-K01-P01', 'KHO02', 'K01', '01', '01', NULL, 'PAL004', N'Kệ chính chi nhánh TP.HCM', N'Đang chứa'),
('KHO02-K01-P02', 'KHO02', 'K01', '01', '02', NULL, NULL, N'Khu vực mỹ phẩm', N'Trống'),
('KHO02-K02-P01', 'KHO02', 'K02', '02', '01', '01', 'PAL005', N'Kệ tầng 1', N'Đang chứa'),
('KHO03-K01-P01', 'KHO03', 'K01', '01', '01', NULL, 'PAL006', N'Kệ chính Hà Nội', N'Đang chứa'),
('KHO03-K02-P01', 'KHO03', 'K02', '02', '01', NULL, NULL, N'Khu vực bánh kẹo', N'Trống'),
('KHO01-K04-P01', 'KHO01', 'K04', '04', '01', NULL, 'PAL007', N'Khu vực hóa chất', N'Đang chứa'),
('KHO02-K03-P01', 'KHO02', 'K03', '03', '01', '03', NULL, N'Kệ cao tầng 3', N'Trống'),
('KHO03-K03-P01', 'KHO03', 'K03', '03', '01', NULL, 'PAL008', N'Khu vực thực phẩm tươi', N'Đang chứa');

-- Thêm nhà cung cấp (tăng lên 5 NCC)
INSERT INTO NhaCungCap (MaNhaCungCap, TenNhaCungCap, DiaChi, DienThoai, Email, MaSoThue, TrangThai) VALUES
('NCC001', N'Công ty Vinamilk', N'TP.HCM', '19001001', 'contact@vinamilk.com.vn', '0300588569', N'Hoạt động'),
('NCC002', N'Công ty Cosy', N'Bình Dương', '0274388888', 'cosy@cosy.vn', '3700587890', N'Hoạt động'),
('NCC003', N'Công ty Unilever Việt Nam', N'Bình Dương', '18001515', 'info@unilever.com.vn', '3700123456', N'Hoạt động'),
('NCC004', N'Công ty Pond''s Việt Nam', N'Hà Nội', '0241234567', 'ponds@ponds.vn', '0109876543', N'Hoạt động'),
('NCC005', N'Công ty Thủy sản Minh Phú', N'Cà Mau', '0290388888', 'minhphu@minhphu.com', '6200456789', N'Hoạt động');

-- Thêm người dùng (tăng lên 6 người)
INSERT INTO NguoiDung (MaND, Ten, VaiTro, MatKhauHash, Salt, TrangThai) VALUES
('NV001', N'Nguyễn Văn A', N'Nhân viên kho', 'hash123abc', 'salt001', N'Hoạt động'),
('NV002', N'Phạm Thị D', N'Nhân viên kho', 'hash456def', 'salt002', N'Hoạt động'),
('QL001', N'Trần Thị B', N'Quản lý kho', 'hash789ghi', 'salt003', N'Hoạt động'),
('QL002', N'Lê Văn E', N'Quản lý kho', 'hashabc123', 'salt004', N'Hoạt động'),
('KT001', N'Võ Thị F', N'Kế toán', 'hashdef456', 'salt005', N'Hoạt động'),
('AD001', N'Admin System', N'Admin', 'adminhash999', 'adminsalt', N'Hoạt động');

-- Thêm tồn kho mẫu (tăng lên 20 bản ghi để đa dạng)
INSERT INTO TonKho (MaTonKho, MaKho, MaSKU, MaLo, MaViTri, MaDonViTinh, SoLuongTon, SoLuongDatCoc, NgayCapNhatCuoi) VALUES
('TK001', 'KHO01', 'SP001', 'LO001', 'KHO01-K01-P01', 'LIT', 720, 0, GETDATE()),
('TK002', 'KHO01', 'SP001', 'LO002', 'KHO01-K01-P02', 'LIT', 580, 50, GETDATE()),
('TK003', 'KHO01', 'SP002', 'LO003', 'KHO01-K02-P01', 'HOP', 1100, 100, GETDATE()),
('TK004', 'KHO02', 'SP001', 'LO001', 'KHO02-K01-P01', 'LIT', 450, 0, GETDATE()),
('TK005', 'KHO02', 'SP003', 'LO004', 'KHO02-K01-P02', 'CAI', 280, 20, GETDATE()),
('TK006', 'KHO01', 'SP004', 'LO005', 'KHO01-K03-P01', 'LIT', 380, 0, GETDATE()),
('TK007', 'KHO03', 'SP005', 'LO010', 'KHO03-K01-P01', 'KG', 220, 30, GETDATE()),
('TK008', 'KHO01', 'SP006', 'LO007', 'KHO01-K04-P01', 'BO', 950, 0, GETDATE()),
('TK009', 'KHO02', 'SP007', 'LO008', 'KHO02-K02-P01', 'KG', 480, 50, GETDATE()),
('TK010', 'KHO03', 'SP008', 'LO009', 'KHO03-K03-P01', 'CAI', 180, 0, GETDATE()),
('TK011', 'KHO01', 'SP009', 'LO010', 'KHO01-K01-P01', 'KG', 230, 0, GETDATE()),
('TK012', 'KHO02', 'SP010', 'LO011', 'KHO02-K01-P01', 'HOP', 850, 0, GETDATE()),
('TK013', 'KHO01', 'SP001', 'LO012', 'KHO01-K02-P01', 'LIT', 80, 0, GETDATE()),   -- Hết hạn
('TK014', 'KHO01', 'SP002', 'LO013', 'KHO01-K03-P01', 'HOP', 150, 0, GETDATE()),  -- Hết hạn
('TK015', 'KHO02', 'SP004', 'LO014', 'KHO02-K02-P01', 'LIT', 40, 0, GETDATE()),   -- Hết hạn
('TK016', 'KHO03', 'SP007', 'LO015', 'KHO03-K01-P01', 'KG', 60, 0, GETDATE()),    -- Hết hạn
('TK017', 'KHO01', 'SP005', 'LO006', 'KHO01-K04-P01', 'KG', 120, 0, GETDATE()),
('TK018', 'KHO02', 'SP006', 'LO007', 'KHO02-K03-P01', 'BO', 900, 0, GETDATE()),
('TK019', 'KHO03', 'SP009', 'LO010', 'KHO03-K02-P01', 'KG', 200, 0, GETDATE()),
('TK020', 'KHO01', 'SP010', 'LO011', 'KHO01-K01-P02', 'HOP', 820, 0, GETDATE());

-- Thêm phiếu nhập mẫu (3 phiếu)
INSERT INTO NhapHang (MaNhapHang, NgayNhap, MaNguoiDung, TrangThai, NguoiDuyet, MaNhaCungCap, ThoiGianDuyet) VALUES
('NH001', '2026-01-05', 'NV001', N'Đã nhập', 'QL001', 'NCC001', '2026-01-06'),
('NH002', '2026-01-10', 'NV002', N'Đã nhập', 'QL002', 'NCC003', '2026-01-11'),
('NH003', '2026-01-15', 'NV001', N'Đã nhập', 'QL001', 'NCC005', '2026-01-16');

INSERT INTO CT_NhapHang (MaCTNhap, MaNhapHang, MaSKU, MaLo, SoLuong, DonGiaNhap, MaViTri) VALUES
('CTNH001', 'NH001', 'SP001', 'LO001', 800, 25000, 'KHO01-K01-P01'),
('CTNH002', 'NH001', 'SP006', 'LO007', 1000, 42000, 'KHO01-K04-P01'),
('CTNH003', 'NH002', 'SP004', 'LO005', 400, 32000, 'KHO02-K01-P01'),
('CTNH004', 'NH002', 'SP007', 'LO008', 500, 90000, 'KHO02-K02-P01'),
('CTNH005', 'NH003', 'SP005', 'LO010', 250, 60000, 'KHO03-K01-P01'),
('CTNH006', 'NH003', 'SP009', 'LO010', 200, 240000, 'KHO03-K03-P01');

-- Thêm phiếu xuất mẫu (3 phiếu)
INSERT INTO XuatHang (MaXuatHang, NgayXuat, MaNguoiDung, TrangThai, NguoiDuyet, ThoiGianDuyet) VALUES
('XH001', '2026-01-12', 'NV001', N'Đã xuất', 'QL001', '2026-01-13'),
('XH002', '2026-01-18', 'NV002', N'Đã xuất', 'QL002', '2026-01-19'),
('XH003', '2026-01-20', 'NV001', N'Đã xuất', 'QL001', '2026-01-21');

INSERT INTO CT_XuatHang (MaCTXuat, MaXuatHang, MaSKU, MaLo, SoLuong, DonGiaXuat, MaViTri) VALUES
('CTXH001', 'XH001', 'SP001', 'LO001', 80, 28000, 'KHO01-K01-P01'),
('CTXH002', 'XH001', 'SP002', 'LO003', 100, 25000, 'KHO01-K02-P01'),
('CTXH003', 'XH002', 'SP003', 'LO004', 20, 120000, 'KHO02-K01-P02'),
('CTXH004', 'XH002', 'SP004', 'LO005', 50, 35000, 'KHO02-K01-P01'),
('CTXH005', 'XH003', 'SP006', 'LO007', 100, 45000, 'KHO03-K01-P01');

-- Thêm phiếu chuyển kho mẫu
INSERT INTO ChuyenKho (MaChuyenKho, KhoDi, KhoDen, TrangThai, MaNguoiDung, NguoiXacNhan, ThoiGianNhan) VALUES
('CK001', 'KHO01', 'KHO02', N'Đã nhận', 'QL001', 'QL002', '2026-01-17'),
('CK002', 'KHO01', 'KHO03', N'Đang vận chuyển', 'NV001', NULL, NULL);

INSERT INTO CT_ChuyenKho (MaCTChuyen, MaChuyenKho, MaSKU, MaLo, SoLuong, MaViTriDi, MaViTriDen) VALUES
('CTCK001', 'CK001', 'SP001', 'LO002', 200, 'KHO01-K01-P02', 'KHO02-K01-P01'),
('CTCK002', 'CK001', 'SP007', 'LO008', 100, 'KHO01-K04-P01', 'KHO02-K02-P01'),
('CTCK003', 'CK002', 'SP005', 'LO010', 80, 'KHO01-K03-P01', NULL);

-- Thêm kiểm kê mẫu
INSERT INTO KiemKe (MaKiemKe, MaKho, NgayKiemKe, MaNguoiDung, TrangThai) VALUES
('KK001', 'KHO01', '2026-01-20', 'QL001', N'Hoàn thành');

INSERT INTO CT_KiemKe (MaCTKK, MaKiemKe, MaSKU, MaLo, SL_HeThong, SL_ThucTe, LyDoChenhLech) VALUES
('CTKK001', 'KK001', 'SP001', 'LO001', 720, 715, N'Mất mát nhỏ do vận chuyển'),
('CTKK002', 'KK001', 'SP002', 'LO003', 1100, 1100, NULL);

-- Thêm cảnh báo và cài đặt cảnh báo mẫu
INSERT INTO CanhBao (MaCanhBao, MaSKU, MaLo, MaKho, LoaiCanhBao, ThoiGianTao, DaXuLy, NoiDungCanhBao) VALUES
('CB001', 'SP001', 'LO012', 'KHO01', 'HET_HAN', GETDATE(), 0, N'Lô LO012 sữa tươi đã hết hạn'),
('CB002', 'SP001', NULL, 'KHO02', 'TON_THAP', GETDATE(), 0, N'Tồn kho SP001 tại kho chi nhánh TP.HCM dưới 100'),
('CB003', 'SP005', 'LO006', NULL, 'HET_HAN', GETDATE(), 1, N'Lô cá basa LO006 đã hết hạn - đã xử lý');

INSERT INTO CaiDatCanhBao (MaCaiDat, MaSKU, MaKho, LoaiCanhBao, Nguong, SoNgayTruocHetHan, MaNguoiDung, TrangThai) VALUES
('CBD001', 'SP001', NULL, 'TON_THAP', 100, NULL, 'QL001', 1),
('CBD002', NULL, NULL, 'HET_HAN', NULL, 30, 'QL001', 1),
('CBD003', 'SP002', 'KHO01', 'TON_QUA_NHIEU', 1500, NULL, 'QL002', 1),
('CBD004', 'SP005', NULL, 'HET_HAN', NULL, 45, 'QL001', 1);

PRINT N'Dữ liệu mẫu mở rộng đã được thêm thành công! Tổng cộng: 10 sản phẩm, 15 lô hàng, 20 tồn kho, 3 phiếu nhập, 3 phiếu xuất, 2 phiếu chuyển, 1 kiểm kê, 3 cảnh báo, 4 cài đặt cảnh báo.';