USE master;
GO
IF DB_ID(N'QuanLyQuanBiA10Bang') IS NULL
    EXEC(N'CREATE DATABASE QuanLyQuanBiA10Bang;');
GO
USE QuanLyQuanBiA10Bang;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
GO

IF OBJECT_ID(N'dbo.NhanVien', N'U') IS NULL
CREATE TABLE dbo.NhanVien
(
    MaNV VARCHAR(20) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    DienThoai VARCHAR(15) NULL,
    TrangThai VARCHAR(20) NOT NULL DEFAULT 'HOAT_DONG',
    TenDangNhap VARCHAR(50) NULL,
    MatKhauBam NVARCHAR(255) NULL,
    VaiTro VARCHAR(20) NULL,
    TrangThaiTaiKhoan VARCHAR(20) NULL,

    CHECK (TrangThai IN ('HOAT_DONG','NGUNG_HOAT_DONG')),
    -- Có thể thêm nhân viên trước khi cấp tài khoản; một nhân viên có tối đa một tài khoản.
    CHECK ((TenDangNhap IS NULL AND MatKhauBam IS NULL AND VaiTro IS NULL AND TrangThaiTaiKhoan IS NULL)
        OR (TenDangNhap IS NOT NULL AND LEN(LTRIM(RTRIM(TenDangNhap))) > 0
            AND MatKhauBam IS NOT NULL AND LEN(MatKhauBam) > 0
            AND VaiTro IS NOT NULL AND VaiTro IN ('CHU_QUAN','NHAN_VIEN')
            AND TrangThaiTaiKhoan IS NOT NULL AND TrangThaiTaiKhoan IN ('HOAT_DONG','NGUNG_HOAT_DONG')))
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.NhanVien') AND name=N'UX_NhanVien_TenDangNhap')
    CREATE UNIQUE INDEX UX_NhanVien_TenDangNhap ON dbo.NhanVien(TenDangNhap)
    WHERE TenDangNhap IS NOT NULL;
GO

IF OBJECT_ID(N'dbo.BanBiA', N'U') IS NULL
CREATE TABLE dbo.BanBiA
(
    MaBan VARCHAR(20) PRIMARY KEY,
    TenBan NVARCHAR(50) NOT NULL,
    LoaiBan NVARCHAR(50) NOT NULL,
    GiaGio DECIMAL(18,0) NOT NULL CHECK (GiaGio > 0),
    TrangThai VARCHAR(25) NOT NULL DEFAULT 'TRONG' CHECK (TrangThai IN ('TRONG','DANG_CHOI','CHO_THANH_TOAN','NGUNG_HOAT_DONG'))
);
GO

IF OBJECT_ID(N'dbo.CaLam', N'U') IS NULL
CREATE TABLE dbo.CaLam
(
    MaCa VARCHAR(20) PRIMARY KEY,
    BatDau DATETIME2(0) NOT NULL,
    KetThuc DATETIME2(0) NOT NULL,
    SoNguoiCan INT NOT NULL CHECK (SoNguoiCan>0),
    TrangThai VARCHAR(20) NOT NULL DEFAULT 'CHUA_MO' CHECK (TrangThai IN ('CHUA_MO','DANG_MO','DONG_DANG_KY','DA_CHOT')),

    UNIQUE (BatDau),
    CHECK (KetThuc>BatDau),
    CHECK (CONVERT(date,BatDau)=CONVERT(date,KetThuc)
        AND ((CONVERT(time,BatDau)='08:00'
        AND CONVERT(time,KetThuc)='14:00')
        OR (CONVERT(time,BatDau)='14:00'
        AND CONVERT(time,KetThuc)='19:00')
        OR (CONVERT(time,BatDau)='19:00'
        AND CONVERT(time,KetThuc)='23:00')))
);
GO

IF OBJECT_ID(N'dbo.DangKyCa', N'U') IS NULL
CREATE TABLE dbo.DangKyCa
(
    MaDK VARCHAR(20) PRIMARY KEY,
    MaCa VARCHAR(20) NOT NULL,
    MaNV VARCHAR(20) NOT NULL,
    ThoiDiemDK DATETIME2(0) NOT NULL,
    TrangThai VARCHAR(20) NOT NULL DEFAULT 'CHO_DUYET' CHECK (TrangThai IN ('CHO_DUYET','DA_DUYET','TU_CHOI','HUY')),
    MaNVDuyet VARCHAR(20) NULL,
    ThoiDiemDuyet DATETIME2(0) NULL,
    LyDoDuyetHuy NVARCHAR(300) NULL,
    GioVao DATETIME2(0) NULL,
    GioRa DATETIME2(0) NULL,
    LyDoBatThuong NVARCHAR(300) NULL,
    GhiChuBanGiao NVARCHAR(500) NULL,
    TrangThaiCong VARCHAR(20) NOT NULL DEFAULT 'CHUA_XAC_NHAN' CHECK (TrangThaiCong IN ('CHUA_XAC_NHAN','DA_XAC_NHAN','VANG')),
    MaNVXacNhan VARCHAR(20) NULL,
    ThoiDiemXacNhan DATETIME2(0) NULL,
    GhiChuXacNhan NVARCHAR(300) NULL,
    GioVaoBoSung DATETIME2(0) NULL,
    GioRaBoSung DATETIME2(0) NULL,

    FOREIGN KEY (MaCa) REFERENCES dbo.CaLam(MaCa),
    FOREIGN KEY (MaNV) REFERENCES dbo.NhanVien(MaNV),
    FOREIGN KEY (MaNVDuyet) REFERENCES dbo.NhanVien(MaNV),
    FOREIGN KEY (MaNVXacNhan) REFERENCES dbo.NhanVien(MaNV),

    UNIQUE(MaCa,MaNV),
    CHECK (GioRa IS NULL OR GioVao IS NULL OR GioRa>=GioVao),
    CHECK (GioVaoBoSung IS NULL OR GioVao IS NULL),
    CHECK (GioRaBoSung IS NULL OR GioRa IS NULL),
    CHECK (COALESCE(GioRa,GioRaBoSung) IS NULL
        OR COALESCE(GioVao,GioVaoBoSung) IS NULL
        OR COALESCE(GioRa,GioRaBoSung)>=COALESCE(GioVao,GioVaoBoSung))
);
GO

IF OBJECT_ID(N'dbo.PhienChoi', N'U') IS NULL
CREATE TABLE dbo.PhienChoi
(
    MaPhien VARCHAR(20) PRIMARY KEY,
    MaNV VARCHAR(20) NOT NULL,
    GioMo DATETIME2(0) NOT NULL,
    GioKetThuc DATETIME2(0) NULL,
    TrangThai VARCHAR(25) NOT NULL CHECK (TrangThai IN ('DANG_CHOI','CHO_THANH_TOAN','DA_THANH_TOAN')),

    FOREIGN KEY (MaNV) REFERENCES dbo.NhanVien(MaNV),

    CHECK (GioKetThuc IS NULL OR GioKetThuc>=GioMo),
    CHECK ((TrangThai='DANG_CHOI' AND GioKetThuc IS NULL) OR (TrangThai<>'DANG_CHOI' AND GioKetThuc IS NOT NULL))
);
GO

IF OBJECT_ID(N'dbo.LuotSuDungBan', N'U') IS NULL
CREATE TABLE dbo.LuotSuDungBan
(
    MaLuot VARCHAR(20) PRIMARY KEY,
    MaPhien VARCHAR(20) NOT NULL,
    MaBan VARCHAR(20) NOT NULL,
    GioBatDau DATETIME2(0) NOT NULL,
    GioKetThuc DATETIME2(0) NULL,
    DonGiaGio DECIMAL(18,0) NOT NULL CHECK (DonGiaGio>0),

    FOREIGN KEY (MaPhien) REFERENCES dbo.PhienChoi(MaPhien),
    FOREIGN KEY (MaBan) REFERENCES dbo.BanBiA(MaBan),

    CHECK(GioKetThuc IS NULL OR GioKetThuc>=GioBatDau)
);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.LuotSuDungBan') AND name = N'UXLuotBanMo')
CREATE UNIQUE INDEX UXLuotBanMo ON dbo.LuotSuDungBan(MaBan) WHERE GioKetThuc IS NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.LuotSuDungBan') AND name = N'UXLuotPhienMo')
CREATE UNIQUE INDEX UXLuotPhienMo ON dbo.LuotSuDungBan(MaPhien) WHERE GioKetThuc IS NULL;
GO

IF OBJECT_ID(N'dbo.DichVu', N'U') IS NULL
CREATE TABLE dbo.DichVu
(
    MaDV VARCHAR(20) PRIMARY KEY,
    TenDV NVARCHAR(100) NOT NULL,
    DonVi NVARCHAR(30) NOT NULL,
    GiaBan DECIMAL(18,0) NOT NULL CHECK(GiaBan>=0),
    TrangThai VARCHAR(20) NOT NULL DEFAULT 'HOAT_DONG' CHECK (TrangThai IN ('HOAT_DONG','NGUNG_HOAT_DONG'))
);
GO

IF OBJECT_ID(N'dbo.ChiTietDichVu', N'U') IS NULL
CREATE TABLE dbo.ChiTietDichVu
(
    MaCT VARCHAR(20) PRIMARY KEY,
    MaPhien VARCHAR(20) NOT NULL,
    MaDV VARCHAR(20) NOT NULL,
    SoLuong INT NOT NULL CHECK(SoLuong>0),
    DonGia DECIMAL(18,0) NOT NULL CHECK(DonGia>=0),
    TrangThai VARCHAR(20) NOT NULL DEFAULT 'DA_GOI' CHECK(TrangThai IN ('DA_GOI','DA_PHUC_VU','DA_HUY')),

    FOREIGN KEY (MaPhien) REFERENCES dbo.PhienChoi(MaPhien),
    FOREIGN KEY (MaDV) REFERENCES dbo.DichVu(MaDV)
);
GO

IF OBJECT_ID(N'dbo.HoaDon', N'U') IS NULL
CREATE TABLE dbo.HoaDon
(
    MaHD VARCHAR(20) PRIMARY KEY,
    MaPhien VARCHAR(20) NOT NULL UNIQUE,
    MaNVThu VARCHAR(20) NULL,
    TienGio DECIMAL(18,0) NOT NULL CHECK(TienGio>=0),
    TienDichVu DECIMAL(18,0) NOT NULL CHECK(TienDichVu>=0),
    TongTien DECIMAL(18,0) NOT NULL,
    PhuongThuc VARCHAR(20) NULL CHECK(PhuongThuc IN ('TIEN_MAT','CHUYEN_KHOAN')),
    GioThanhToan DATETIME2(0) NULL,
    TrangThai VARCHAR(25) NOT NULL CHECK(TrangThai IN ('CHO_THANH_TOAN','DA_THANH_TOAN')),

    FOREIGN KEY (MaPhien) REFERENCES dbo.PhienChoi(MaPhien),
    FOREIGN KEY (MaNVThu) REFERENCES dbo.NhanVien(MaNV),

    CHECK(TongTien=TienGio+TienDichVu),
    CHECK((TrangThai='CHO_THANH_TOAN'
        AND MaNVThu IS NULL
        AND PhuongThuc IS NULL
        AND GioThanhToan IS NULL)
        OR (TrangThai='DA_THANH_TOAN'
        AND MaNVThu IS NOT NULL
        AND PhuongThuc IS NOT NULL
        AND GioThanhToan IS NOT NULL))
);
GO

IF OBJECT_ID(N'dbo.SuCo', N'U') IS NULL
CREATE TABLE dbo.SuCo
(
    MaSC VARCHAR(20) PRIMARY KEY,
    MaDK VARCHAR(20) NOT NULL,
    MaBan VARCHAR(20) NULL,
    ThoiDiemBao DATETIME2(0) NOT NULL,
    NoiDung NVARCHAR(500) NOT NULL,
    TrangThai VARCHAR(20) NOT NULL DEFAULT 'MOI' CHECK (TrangThai IN ('MOI','DANG_XU_LY','DA_XU_LY')),
    MaNVXuLy VARCHAR(20) NULL,
    HuongXuLy NVARCHAR(500) NULL,
    KetQua NVARCHAR(500) NULL,
    ThoiDiemXuLy DATETIME2(0) NULL,

    FOREIGN KEY (MaDK) REFERENCES dbo.DangKyCa(MaDK),
    FOREIGN KEY (MaBan) REFERENCES dbo.BanBiA(MaBan),
    FOREIGN KEY (MaNVXuLy) REFERENCES dbo.NhanVien(MaNV),

    CHECK (ThoiDiemXuLy IS NULL OR ThoiDiemXuLy>=ThoiDiemBao),
    CHECK (TrangThai<>'DA_XU_LY' OR (MaNVXuLy IS NOT NULL AND KetQua IS NOT NULL AND ThoiDiemXuLy IS NOT NULL))
);
GO
