
USE master;
GO
IF DB_ID(N'QuanLyQuanBiAHoanChinh') IS NULL
    EXEC(N'CREATE DATABASE QuanLyQuanBiAHoanChinh;');
GO
USE QuanLyQuanBiAHoanChinh;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
GO


USE QuanLyQuanBiAHoanChinh;
GO

IF OBJECT_ID(N'dbo.NhanVien', N'U') IS NULL
CREATE TABLE dbo.NhanVien (
 MaNV VARCHAR(20) PRIMARY KEY, HoTen NVARCHAR(100) NOT NULL,
 DienThoai VARCHAR(15) NULL, TrangThai VARCHAR(20) NOT NULL DEFAULT 'HOAT_DONG',
 CHECK (TrangThai IN ('HOAT_DONG','NGUNG_HOAT_DONG'))
);
IF OBJECT_ID(N'dbo.TaiKhoan', N'U') IS NULL
CREATE TABLE dbo.TaiKhoan (
 MaTaiKhoan VARCHAR(20) PRIMARY KEY, MaNV VARCHAR(20) NOT NULL UNIQUE REFERENCES dbo.NhanVien(MaNV),
 TenDangNhap VARCHAR(50) NOT NULL UNIQUE, MatKhauBam NVARCHAR(255) NOT NULL,
 VaiTro VARCHAR(20) NOT NULL CHECK (VaiTro IN ('CHU_QUAN','NHAN_VIEN')),
 TrangThai VARCHAR(20) NOT NULL DEFAULT 'HOAT_DONG' CHECK (TrangThai IN ('HOAT_DONG','NGUNG_HOAT_DONG'))
);
IF OBJECT_ID(N'dbo.BanBiA', N'U') IS NULL
CREATE TABLE dbo.BanBiA (
 MaBan VARCHAR(20) PRIMARY KEY, TenBan NVARCHAR(50) NOT NULL, LoaiBan NVARCHAR(50) NOT NULL,
 GiaGio DECIMAL(18,0) NOT NULL CHECK (GiaGio > 0),
 TrangThai VARCHAR(25) NOT NULL DEFAULT 'TRONG' CHECK (TrangThai IN ('TRONG','DANG_CHOI','CHO_THANH_TOAN','NGUNG_HOAT_DONG'))
);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.NhanVien WHERE MaNV = 'QL01')
    INSERT INTO dbo.NhanVien (MaNV,HoTen,DienThoai,TrangThai) VALUES ('QL01',N'Chủ quán mẫu',NULL,'HOAT_DONG');
IF NOT EXISTS (SELECT 1 FROM dbo.NhanVien WHERE MaNV = 'NV01')
    INSERT INTO dbo.NhanVien (MaNV,HoTen,DienThoai,TrangThai) VALUES ('NV01',N'Nhân viên mẫu 01',NULL,'HOAT_DONG');
IF NOT EXISTS (SELECT 1 FROM dbo.NhanVien WHERE MaNV = 'NV02')
    INSERT INTO dbo.NhanVien (MaNV,HoTen,DienThoai,TrangThai) VALUES ('NV02',N'Nhân viên mẫu 02',NULL,'HOAT_DONG');

IF NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan WHERE MaTaiKhoan = 'TK01')
    INSERT INTO dbo.TaiKhoan (MaTaiKhoan,MaNV,TenDangNhap,MatKhauBam,VaiTro,TrangThai) VALUES ('TK01','QL01','chuquan','PBKDF2-SHA256$600000$WJTW/nvMvJRmi5ZLspN4dg==$Y11HvzrJG0+8P1Izu6CRDQgq7n0Af8q0Un9XIGUTmIg=','CHU_QUAN','HOAT_DONG');
IF NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan WHERE MaTaiKhoan = 'TK02')
    INSERT INTO dbo.TaiKhoan (MaTaiKhoan,MaNV,TenDangNhap,MatKhauBam,VaiTro,TrangThai) VALUES ('TK02','NV01','nv01','PBKDF2-SHA256$600000$eWuPhOVAlFv3wjQw/ODPyw==$ieQ8ePBVm1ddt3TbmSQerH+wnWR95RmJcUj0gxlEeWU=','NHAN_VIEN','HOAT_DONG');
IF NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan WHERE MaTaiKhoan = 'TK03')
    INSERT INTO dbo.TaiKhoan (MaTaiKhoan,MaNV,TenDangNhap,MatKhauBam,VaiTro,TrangThai) VALUES ('TK03','NV02','nv02','PBKDF2-SHA256$600000$ErwhGSJVOI3mJ49ELmR0aw==$D/rRr5C6PCmezNvF5NvvgpobpivCEPQSziek6zDpGeM=','NHAN_VIEN','HOAT_DONG');
IF NOT EXISTS (SELECT 1 FROM dbo.BanBiA WHERE MaBan = 'B01')
    INSERT INTO dbo.BanBiA (MaBan,TenBan,LoaiBan,GiaGio,TrangThai) VALUES ('B01',N'Bàn 01',N'Pool',60000,'TRONG');
IF NOT EXISTS (SELECT 1 FROM dbo.BanBiA WHERE MaBan = 'B02')
    INSERT INTO dbo.BanBiA (MaBan,TenBan,LoaiBan,GiaGio,TrangThai) VALUES ('B02',N'Bàn 02',N'Pool',72000,'TRONG');
IF NOT EXISTS (SELECT 1 FROM dbo.BanBiA WHERE MaBan = 'B03')
    INSERT INTO dbo.BanBiA (MaBan,TenBan,LoaiBan,GiaGio,TrangThai) VALUES ('B03',N'Bàn 03',N'Pool',60000,'NGUNG_HOAT_DONG');
IF NOT EXISTS (SELECT 1 FROM dbo.BanBiA WHERE MaBan = 'B04')
    INSERT INTO dbo.BanBiA (MaBan,TenBan,LoaiBan,GiaGio,TrangThai) VALUES ('B04',N'Bàn 04',N'Pool',60000,'TRONG');
GO
CREATE OR ALTER FUNCTION dbo.FnLaChuQuan(@MaNV VARCHAR(20))
RETURNS BIT
AS
BEGIN
 DECLARE @KQ BIT=0;
 IF EXISTS (SELECT 1 FROM dbo.TaiKhoan t JOIN dbo.NhanVien n ON t.MaNV=n.MaNV
 WHERE t.MaNV=@MaNV AND t.VaiTro='CHU_QUAN' AND t.TrangThai='HOAT_DONG' AND n.TrangThai='HOAT_DONG') SET @KQ=1;
 RETURN @KQ;
END;
GO
CREATE OR ALTER VIEW dbo.VwBanTrong AS
SELECT MaBan,TenBan,LoaiBan,GiaGio FROM dbo.BanBiA WHERE TrangThai='TRONG';
GO


USE QuanLyQuanBiAHoanChinh;
GO
IF OBJECT_ID(N'dbo.CaLam', N'U') IS NULL
CREATE TABLE dbo.CaLam (
 MaCa VARCHAR(20) PRIMARY KEY, BatDau DATETIME2(0) NOT NULL, KetThuc DATETIME2(0) NOT NULL,
 SoNguoiCan INT NOT NULL CHECK (SoNguoiCan>0),
 TrangThai VARCHAR(20) NOT NULL DEFAULT 'CHUA_MO' CHECK (TrangThai IN ('CHUA_MO','DANG_MO','DONG_DANG_KY','DA_CHOT')),
 UNIQUE (BatDau), CHECK (KetThuc>BatDau),
 CHECK (CONVERT(date,BatDau)=CONVERT(date,KetThuc) AND
 ((CONVERT(time,BatDau)='08:00' AND CONVERT(time,KetThuc)='14:00') OR
  (CONVERT(time,BatDau)='14:00' AND CONVERT(time,KetThuc)='19:00') OR
  (CONVERT(time,BatDau)='19:00' AND CONVERT(time,KetThuc)='23:00')))
);
IF OBJECT_ID(N'dbo.DangKyCa', N'U') IS NULL
CREATE TABLE dbo.DangKyCa (
 MaDK VARCHAR(20) PRIMARY KEY, MaCa VARCHAR(20) NOT NULL REFERENCES dbo.CaLam(MaCa),
 MaNV VARCHAR(20) NOT NULL REFERENCES dbo.NhanVien(MaNV), ThoiDiemDK DATETIME2(0) NOT NULL,
 TrangThai VARCHAR(20) NOT NULL DEFAULT 'CHO_DUYET' CHECK (TrangThai IN ('CHO_DUYET','DA_DUYET','TU_CHOI','HUY')),
 MaNVDuyet VARCHAR(20) NULL REFERENCES dbo.NhanVien(MaNV), ThoiDiemDuyet DATETIME2(0) NULL,
 LyDoDuyetHuy NVARCHAR(300) NULL, GioVao DATETIME2(0) NULL, GioRa DATETIME2(0) NULL,
 LyDoBatThuong NVARCHAR(300) NULL, GhiChuBanGiao NVARCHAR(500) NULL,
 TrangThaiCong VARCHAR(20) NOT NULL DEFAULT 'CHUA_XAC_NHAN' CHECK (TrangThaiCong IN ('CHUA_XAC_NHAN','DA_XAC_NHAN','VANG')),
 MaNVXacNhan VARCHAR(20) NULL REFERENCES dbo.NhanVien(MaNV), ThoiDiemXacNhan DATETIME2(0) NULL,
 GhiChuXacNhan NVARCHAR(300) NULL, GioVaoBoSung DATETIME2(0) NULL, GioRaBoSung DATETIME2(0) NULL,
 UNIQUE(MaCa,MaNV),
 CHECK (GioRa IS NULL OR GioVao IS NULL OR GioRa>=GioVao),
 CHECK (GioVaoBoSung IS NULL OR GioVao IS NULL), CHECK (GioRaBoSung IS NULL OR GioRa IS NULL),
 CHECK (COALESCE(GioRa,GioRaBoSung) IS NULL OR COALESCE(GioVao,GioVaoBoSung) IS NULL OR COALESCE(GioRa,GioRaBoSung)>=COALESCE(GioVao,GioVaoBoSung))
);
GO

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA01')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA01','2026-12-09T14:00:00','2026-12-09T19:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA02')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA02','2026-12-09T08:00:00','2026-12-09T14:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA03')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA03','2026-12-09T19:00:00','2026-12-09T23:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA04')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA04','2026-12-07T08:00:00','2026-12-07T14:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA05')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA05','2026-12-07T14:00:00','2026-12-07T19:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA06')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA06','2026-12-07T19:00:00','2026-12-07T23:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA07')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA07','2026-12-08T08:00:00','2026-12-08T14:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA08')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA08','2026-12-08T14:00:00','2026-12-08T19:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA09')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA09','2026-12-08T19:00:00','2026-12-08T23:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA10')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA10','2026-12-10T08:00:00','2026-12-10T14:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA11')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA11','2026-12-10T14:00:00','2026-12-10T19:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA12')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA12','2026-12-10T19:00:00','2026-12-10T23:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA13')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA13','2026-12-11T08:00:00','2026-12-11T14:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA14')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA14','2026-12-11T14:00:00','2026-12-11T19:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA15')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA15','2026-12-11T19:00:00','2026-12-11T23:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA16')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA16','2026-12-12T08:00:00','2026-12-12T14:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA17')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA17','2026-12-12T14:00:00','2026-12-12T19:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA18')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA18','2026-12-12T19:00:00','2026-12-12T23:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA19')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA19','2026-12-13T08:00:00','2026-12-13T14:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA20')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA20','2026-12-13T14:00:00','2026-12-13T19:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.CaLam WHERE MaCa = 'CA21')
        INSERT INTO dbo.CaLam (MaCa, BatDau, KetThuc, SoNguoiCan, TrangThai)
        VALUES ('CA21','2026-12-13T19:00:00','2026-12-13T23:00:00',2,'DA_CHOT');

    IF NOT EXISTS (SELECT 1 FROM dbo.DangKyCa WHERE MaDK = 'DK001')
        INSERT INTO dbo.DangKyCa (MaDK,MaCa,MaNV,ThoiDiemDK,TrangThai,MaNVDuyet,ThoiDiemDuyet,LyDoDuyetHuy,GioVao,GioRa,LyDoBatThuong,GhiChuBanGiao,TrangThaiCong,MaNVXacNhan,ThoiDiemXacNhan,GhiChuXacNhan)
        VALUES ('DK001','CA01','NV01','2026-12-04T09:00:00','DA_DUYET','QL01','2026-12-06T16:00:00',N'Đồng ý','2026-12-09T14:12:00','2026-12-09T18:45:00',N'Việc cá nhân, về sớm có phép',N'18:40: bàn giao việc còn dở; B03 ngừng hoạt động','DA_XAC_NHAN','QL01','2026-12-09T19:15:00',N'Đã kiểm tra giờ thực tế');

    IF NOT EXISTS (SELECT 1 FROM dbo.DangKyCa WHERE MaDK = 'DK002')
        INSERT INTO dbo.DangKyCa (MaDK,MaCa,MaNV,ThoiDiemDK,TrangThai,MaNVDuyet,ThoiDiemDuyet,LyDoDuyetHuy,GioVao,GioRa,LyDoBatThuong,GhiChuBanGiao,TrangThaiCong,MaNVXacNhan,ThoiDiemXacNhan,GhiChuXacNhan)
        VALUES ('DK002','CA03','NV02','2026-12-04T10:00:00','DA_DUYET','QL01','2026-12-06T16:10:00',N'Đồng ý','2026-12-09T19:00:00','2026-12-09T23:00:00',NULL,N'Đã bàn giao','DA_XAC_NHAN','QL01','2026-12-09T23:05:00',N'Đúng giờ');
GO
CREATE OR ALTER FUNCTION dbo.FnDauTuan(@Ngay DATE)
RETURNS DATE
AS
BEGIN
 RETURN DATEADD(DAY,-((DATEDIFF(DAY,CONVERT(date,'19000101'),@Ngay)%7+7)%7),@Ngay);
END;
GO
CREATE OR ALTER FUNCTION dbo.FnCoQuyenQuay(@MaNV VARCHAR(20))
RETURNS BIT
AS
BEGIN
 IF dbo.FnLaChuQuan(@MaNV)=1 RETURN 1;
 IF EXISTS (SELECT 1 FROM dbo.DangKyCa d JOIN dbo.CaLam c ON d.MaCa=c.MaCa
 JOIN dbo.TaiKhoan t ON t.MaNV=d.MaNV JOIN dbo.NhanVien n ON n.MaNV=d.MaNV
 WHERE d.MaNV=@MaNV AND d.TrangThai='DA_DUYET' AND c.TrangThai='DA_CHOT'
 AND d.GioVao IS NOT NULL AND d.GioRa IS NULL AND d.GioRaBoSung IS NULL AND d.TrangThaiCong='CHUA_XAC_NHAN'
 AND CONVERT(date,c.BatDau)=CONVERT(date,SYSDATETIME())
 AND t.TrangThai='HOAT_DONG' AND n.TrangThai='HOAT_DONG') RETURN 1;
 RETURN 0;
END;
GO
CREATE OR ALTER VIEW dbo.VwChamCong AS
SELECT d.MaDK,d.MaNV,n.HoTen,d.MaCa,c.BatDau,c.KetThuc,d.TrangThaiCong,
 COALESCE(d.GioVao,d.GioVaoBoSung) AS GioVaoThucTe, COALESCE(d.GioRa,d.GioRaBoSung) AS GioRaThucTe,
 CASE WHEN COALESCE(d.GioVao,d.GioVaoBoSung) IS NULL THEN NULL WHEN COALESCE(d.GioVao,d.GioVaoBoSung)>c.BatDau THEN DATEDIFF(SECOND,c.BatDau,COALESCE(d.GioVao,d.GioVaoBoSung))/60 ELSE 0 END AS PhutDiMuon,
 CASE WHEN COALESCE(d.GioRa,d.GioRaBoSung) IS NULL THEN NULL WHEN COALESCE(d.GioRa,d.GioRaBoSung)<c.KetThuc THEN DATEDIFF(SECOND,COALESCE(d.GioRa,d.GioRaBoSung),c.KetThuc)/60 ELSE 0 END AS PhutVeSom,
 DATEDIFF(SECOND,COALESCE(d.GioVao,d.GioVaoBoSung),COALESCE(d.GioRa,d.GioRaBoSung))/60 AS PhutHienDien,
 d.LyDoBatThuong,d.GhiChuBanGiao
FROM dbo.DangKyCa d JOIN dbo.CaLam c ON d.MaCa=c.MaCa JOIN dbo.NhanVien n ON d.MaNV=n.MaNV;
GO

CREATE OR ALTER VIEW dbo.VwLichCa AS
SELECT c.MaCa,c.BatDau,c.KetThuc,c.SoNguoiCan,c.TrangThai,
 DATEADD(HOUR,8,CONVERT(datetime2,DATEADD(DAY,-4,dbo.FnDauTuan(CONVERT(date,c.BatDau))))) AS MoDangKy,
 DATEADD(HOUR,18,CONVERT(datetime2,DATEADD(DAY,-2,dbo.FnDauTuan(CONVERT(date,c.BatDau))))) AS HanDangKy,
 DATEADD(HOUR,18,CONVERT(datetime2,DATEADD(DAY,-1,dbo.FnDauTuan(CONVERT(date,c.BatDau))))) AS HanChot,
 (SELECT COUNT(*) FROM dbo.DangKyCa d WHERE d.MaCa=c.MaCa AND d.TrangThai='DA_DUYET') AS SoDaDuyet
FROM dbo.CaLam c;
GO
CREATE OR ALTER PROCEDURE dbo.SpTaoCa @MaCa VARCHAR(20),@BatDau DATETIME2(0),@KetThuc DATETIME2(0),@SoNguoiCan INT,@MaQL VARCHAR(20)
AS
BEGIN
 SET NOCOUNT ON;
 IF dbo.FnLaChuQuan(@MaQL)=0 THROW 50001,N'Chỉ chủ quán được tạo ca.',1;
 IF EXISTS(SELECT 1 FROM dbo.CaLam WHERE dbo.FnDauTuan(CONVERT(date,BatDau))=dbo.FnDauTuan(CONVERT(date,@BatDau)) AND TrangThai='DA_CHOT') THROW 50002,N'Tuần đã chốt.',1;
 INSERT dbo.CaLam VALUES(@MaCa,@BatDau,@KetThuc,@SoNguoiCan,'CHUA_MO');
END;
GO
CREATE OR ALTER PROCEDURE dbo.SpMoLichTuan @ThuHai DATE,@MaQL VARCHAR(20)
AS
BEGIN
 SET NOCOUNT ON;
 IF dbo.FnLaChuQuan(@MaQL)=0 THROW 50001,N'Chỉ chủ quán được mở lịch.',1;
 IF @ThuHai IS NULL OR dbo.FnDauTuan(@ThuHai)<>@ThuHai THROW 50002,N'Ngày phải là thứ Hai.',1;
 DECLARE @Now DATETIME2(0)=SYSDATETIME();
 IF @Now<DATEADD(HOUR,8,CONVERT(datetime2,DATEADD(DAY,-4,@ThuHai))) OR @Now>=DATEADD(HOUR,18,CONVERT(datetime2,DATEADD(DAY,-2,@ThuHai))) THROW 50003,N'Ngoài thời gian mở đăng ký.',1;
 UPDATE dbo.CaLam SET TrangThai='DANG_MO' WHERE BatDau>=@ThuHai AND BatDau<DATEADD(DAY,7,@ThuHai) AND TrangThai='CHUA_MO';
END;
GO
CREATE OR ALTER PROCEDURE dbo.SpDangKyCa @MaDK VARCHAR(20),@MaCa VARCHAR(20),@MaNV VARCHAR(20)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 DECLARE @Now DATETIME2(0)=SYSDATETIME(),@BD DATETIME2(0),@KT DATETIME2(0),@Mo DATETIME2(0),@Han DATETIME2(0),@Can INT,@TT VARCHAR(20),@Lock INT;
 BEGIN TRY
 BEGIN TRAN;
 EXEC @Lock=sys.sp_getapplock @Resource='LICH_CA',@LockMode='Exclusive',@LockOwner='Transaction';
 IF @Lock<0 THROW 50001,N'Không khóa được lịch ca.',1;
 SELECT @BD=BatDau,@KT=KetThuc,@Mo=MoDangKy,@Han=HanDangKy,@Can=SoNguoiCan,@TT=TrangThai FROM dbo.VwLichCa WHERE MaCa=@MaCa;
 IF @BD IS NULL OR @TT<>'DANG_MO' OR @Now<@Mo OR @Now>=@Han THROW 50002,N'Không trong thời hạn đăng ký.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.NhanVien n JOIN dbo.TaiKhoan t ON t.MaNV=n.MaNV WHERE n.MaNV=@MaNV AND n.TrangThai='HOAT_DONG' AND t.TrangThai='HOAT_DONG' AND t.VaiTro='NHAN_VIEN') THROW 50003,N'Nhân viên không hợp lệ.',1;
 IF EXISTS(SELECT 1 FROM dbo.DangKyCa d JOIN dbo.CaLam c ON d.MaCa=c.MaCa WHERE d.MaNV=@MaNV AND d.TrangThai IN ('CHO_DUYET','DA_DUYET') AND c.BatDau<@KT AND c.KetThuc>@BD) THROW 50004,N'Trùng ca.',1;
 IF (SELECT COUNT(*) FROM dbo.DangKyCa WHERE MaCa=@MaCa AND TrangThai IN ('CHO_DUYET','DA_DUYET'))>=@Can THROW 50005,N'Ca đã đủ đăng ký.',1;
 IF EXISTS(SELECT 1 FROM dbo.DangKyCa WHERE MaCa=@MaCa AND MaNV=@MaNV AND TrangThai='HUY' AND MaNVDuyet IS NULL)
 BEGIN
  UPDATE dbo.DangKyCa SET TrangThai='CHO_DUYET',ThoiDiemDK=@Now,LyDoDuyetHuy=NULL WHERE MaCa=@MaCa AND MaNV=@MaNV AND TrangThai='HUY' AND MaNVDuyet IS NULL;
 END
 ELSE INSERT dbo.DangKyCa(MaDK,MaCa,MaNV,ThoiDiemDK) VALUES(@MaDK,@MaCa,@MaNV,@Now);
 COMMIT;
 END TRY BEGIN CATCH IF @@TRANCOUNT>0 ROLLBACK; THROW; END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.SpDuyetCa @MaDK VARCHAR(20),@MaQL VARCHAR(20),@ChapNhan BIT,@LyDo NVARCHAR(300)=NULL
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF dbo.FnLaChuQuan(@MaQL)=0 THROW 50001,N'Chỉ chủ quán được duyệt.',1;
 IF @ChapNhan IS NULL THROW 50002,N'Chọn duyệt hoặc từ chối.',1;
 DECLARE @Now DATETIME2(0)=SYSDATETIME(),@Ca VARCHAR(20),@NV VARCHAR(20),@BD DATETIME2(0),@KT DATETIME2(0),@Han DATETIME2(0),@Chot DATETIME2(0),@Can INT,@TT VARCHAR(20),@Lock INT;
 BEGIN TRY BEGIN TRAN;
 EXEC @Lock=sys.sp_getapplock @Resource='LICH_CA',@LockMode='Exclusive',@LockOwner='Transaction';
 IF @Lock<0 THROW 50003,N'Không khóa được lịch ca.',1;
 SELECT @Ca=d.MaCa,@NV=d.MaNV,@BD=c.BatDau,@KT=c.KetThuc,@Han=c.HanDangKy,@Chot=c.HanChot,@Can=c.SoNguoiCan,@TT=c.TrangThai
 FROM dbo.DangKyCa d JOIN dbo.VwLichCa c ON d.MaCa=c.MaCa WHERE d.MaDK=@MaDK AND d.TrangThai='CHO_DUYET';
 IF @Ca IS NULL OR @TT NOT IN ('DANG_MO','DONG_DANG_KY') OR @Now<@Han OR @Now>@Chot THROW 50004,N'Không thuộc đợt duyệt hợp lệ.',1;
 IF @ChapNhan=1 AND ((SELECT COUNT(*) FROM dbo.DangKyCa WHERE MaCa=@Ca AND TrangThai='DA_DUYET')>=@Can OR EXISTS(SELECT 1 FROM dbo.DangKyCa d JOIN dbo.CaLam c ON d.MaCa=c.MaCa WHERE d.MaNV=@NV AND d.TrangThai='DA_DUYET' AND c.BatDau<@KT AND c.KetThuc>@BD)) THROW 50005,N'Vượt chỉ tiêu hoặc trùng lịch.',1;
 UPDATE dbo.CaLam SET TrangThai='DONG_DANG_KY' WHERE MaCa=@Ca AND TrangThai='DANG_MO';
 UPDATE dbo.DangKyCa SET TrangThai=CASE WHEN @ChapNhan=1 THEN 'DA_DUYET' ELSE 'TU_CHOI' END,MaNVDuyet=@MaQL,ThoiDiemDuyet=@Now,LyDoDuyetHuy=@LyDo WHERE MaDK=@MaDK;
 COMMIT;
 END TRY BEGIN CATCH IF @@TRANCOUNT>0 ROLLBACK; THROW; END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.SpChotLichTuan @ThuHai DATE,@MaQL VARCHAR(20)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF dbo.FnLaChuQuan(@MaQL)=0 THROW 50001,N'Chỉ chủ quán được chốt.',1;
 IF @ThuHai IS NULL OR dbo.FnDauTuan(@ThuHai)<>@ThuHai THROW 50002,N'Ngày phải là thứ Hai.',1;
 DECLARE @Now DATETIME2(0)=SYSDATETIME(),@Lock INT;
 IF @Now<DATEADD(HOUR,18,CONVERT(datetime2,DATEADD(DAY,-2,@ThuHai))) OR @Now>DATEADD(HOUR,18,CONVERT(datetime2,DATEADD(DAY,-1,@ThuHai))) THROW 50003,N'Ngoài thời gian chốt lịch.',1;
 BEGIN TRY BEGIN TRAN;
 EXEC @Lock=sys.sp_getapplock @Resource='LICH_CA',@LockMode='Exclusive',@LockOwner='Transaction';
 IF @Lock<0 THROW 50004,N'Không khóa được lịch ca.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.CaLam WHERE BatDau>=@ThuHai AND BatDau<DATEADD(DAY,7,@ThuHai)) THROW 50005,N'Chưa tạo ca.',1;
 IF EXISTS(SELECT 1 FROM dbo.DangKyCa d JOIN dbo.CaLam c ON d.MaCa=c.MaCa WHERE c.BatDau>=@ThuHai AND c.BatDau<DATEADD(DAY,7,@ThuHai) AND d.TrangThai='CHO_DUYET') THROW 50006,N'Còn đăng ký chưa duyệt.',1;
 UPDATE dbo.CaLam SET TrangThai='DA_CHOT' WHERE BatDau>=@ThuHai AND BatDau<DATEADD(DAY,7,@ThuHai);
 COMMIT;
 SELECT MaCa,BatDau,SoNguoiCan,SoDaDuyet,SoNguoiCan-SoDaDuyet AS SoNguoiThieu FROM dbo.VwLichCa WHERE BatDau>=@ThuHai AND BatDau<DATEADD(DAY,7,@ThuHai);
 END TRY BEGIN CATCH IF @@TRANCOUNT>0 ROLLBACK; THROW; END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.SpChamCongVao @MaDK VARCHAR(20),@MaNV VARCHAR(20),@LyDo NVARCHAR(300)=NULL
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @Now DATETIME2(0)=SYSDATETIME();
 UPDATE d SET GioVao=@Now,LyDoBatThuong=@LyDo FROM dbo.DangKyCa d JOIN dbo.CaLam c ON c.MaCa=d.MaCa
 WHERE d.MaDK=@MaDK AND d.MaNV=@MaNV AND d.TrangThai='DA_DUYET' AND c.TrangThai='DA_CHOT' AND d.GioVao IS NULL AND d.GioVaoBoSung IS NULL AND d.GioRa IS NULL AND d.GioRaBoSung IS NULL AND d.TrangThaiCong='CHUA_XAC_NHAN' AND CONVERT(date,c.BatDau)=CONVERT(date,@Now) AND @Now<c.KetThuc
 AND EXISTS(SELECT 1 FROM dbo.NhanVien n JOIN dbo.TaiKhoan t ON t.MaNV=n.MaNV WHERE n.MaNV=@MaNV AND n.TrangThai='HOAT_DONG' AND t.TrangThai='HOAT_DONG' AND t.VaiTro='NHAN_VIEN')
 AND NOT EXISTS(SELECT 1 FROM dbo.DangKyCa x WHERE x.MaNV=@MaNV AND x.MaDK<>@MaDK AND x.TrangThai='DA_DUYET' AND x.GioVao IS NOT NULL AND x.GioRa IS NULL AND x.GioRaBoSung IS NULL AND x.TrangThaiCong='CHUA_XAC_NHAN');
 IF @@ROWCOUNT=0 THROW 50001,N'Không thể chấm công vào ca này.',1;
END;
GO
CREATE OR ALTER PROCEDURE dbo.SpChamCongRa @MaDK VARCHAR(20),@MaNV VARCHAR(20),@BanGiao NVARCHAR(500),@LyDo NVARCHAR(300)=NULL
AS
BEGIN
 SET NOCOUNT ON;
 IF NULLIF(LTRIM(RTRIM(@BanGiao)),N'') IS NULL THROW 50001,N'Cần ghi nội dung bàn giao.',1;
 DECLARE @Now DATETIME2(0)=SYSDATETIME();
 UPDATE dbo.DangKyCa SET GioRa=@Now,GhiChuBanGiao=@BanGiao,LyDoBatThuong=CASE WHEN @LyDo IS NULL THEN LyDoBatThuong ELSE CONCAT(LyDoBatThuong,N'; ',@LyDo) END
 WHERE MaDK=@MaDK AND MaNV=@MaNV AND TrangThai='DA_DUYET' AND GioVao IS NOT NULL AND GioVao<=@Now AND GioRa IS NULL AND GioRaBoSung IS NULL AND TrangThaiCong='CHUA_XAC_NHAN';
 IF @@ROWCOUNT=0 THROW 50002,N'Không thể chấm công ra.',1;
END;
GO
CREATE OR ALTER PROCEDURE dbo.SpXacNhanCong @MaDK VARCHAR(20),@MaQL VARCHAR(20),@Vang BIT=0,@GhiChu NVARCHAR(300)=NULL,@VaoBoSung DATETIME2(0)=NULL,@RaBoSung DATETIME2(0)=NULL
AS
BEGIN
 SET NOCOUNT ON;
 IF dbo.FnLaChuQuan(@MaQL)=0 THROW 50001,N'Chỉ chủ quán được xác nhận công.',1;
 IF (@Vang=1 OR @VaoBoSung IS NOT NULL OR @RaBoSung IS NOT NULL) AND NULLIF(LTRIM(RTRIM(@GhiChu)),N'') IS NULL THROW 50002,N'Cần ghi lý do xác nhận.',1;
 UPDATE d SET GioVaoBoSung=@VaoBoSung,GioRaBoSung=@RaBoSung,TrangThaiCong=CASE WHEN @Vang=1 THEN 'VANG' ELSE 'DA_XAC_NHAN' END,MaNVXacNhan=@MaQL,ThoiDiemXacNhan=SYSDATETIME(),GhiChuXacNhan=@GhiChu
 FROM dbo.DangKyCa d JOIN dbo.CaLam c ON c.MaCa=d.MaCa
 WHERE d.MaDK=@MaDK AND d.TrangThai='DA_DUYET' AND c.TrangThai='DA_CHOT' AND d.TrangThaiCong='CHUA_XAC_NHAN' AND c.KetThuc<=SYSDATETIME()
 AND ((@Vang=1 AND d.GioVao IS NULL AND d.GioRa IS NULL AND @VaoBoSung IS NULL AND @RaBoSung IS NULL) OR (@Vang=0 AND COALESCE(d.GioVao,@VaoBoSung) IS NOT NULL AND COALESCE(d.GioRa,@RaBoSung) IS NOT NULL AND COALESCE(d.GioRa,@RaBoSung)<=SYSDATETIME()));
 IF @@ROWCOUNT=0 THROW 50003,N'Không đủ điều kiện xác nhận công.',1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SpHuyDangKy @MaDK VARCHAR(20),@MaNV VARCHAR(20)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 DECLARE @Lock INT;
 BEGIN TRY BEGIN TRAN;
 EXEC @Lock=sys.sp_getapplock @Resource='LICH_CA',@LockMode='Exclusive',@LockOwner='Transaction';
 IF @Lock<0 THROW 50001,N'Không khóa được lịch ca.',1;
 UPDATE d SET TrangThai='HUY',LyDoDuyetHuy=N'Nhân viên hủy trước hạn' FROM dbo.DangKyCa d JOIN dbo.VwLichCa c ON c.MaCa=d.MaCa
 WHERE d.MaDK=@MaDK AND d.MaNV=@MaNV AND d.TrangThai='CHO_DUYET' AND c.TrangThai='DANG_MO' AND SYSDATETIME()>=c.MoDangKy AND SYSDATETIME()<c.HanDangKy;
 IF @@ROWCOUNT=0 THROW 50002,N'Không được hủy đăng ký này.',1;
 COMMIT;
 END TRY BEGIN CATCH IF @@TRANCOUNT>0 ROLLBACK; THROW; END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.SpDieuChinhCa @MaDK VARCHAR(20),@MaCa VARCHAR(20),@MaNV VARCHAR(20),@MaQL VARCHAR(20),@Huy BIT,@LyDo NVARCHAR(300)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF dbo.FnLaChuQuan(@MaQL)=0 THROW 50001,N'Chỉ chủ quán được điều chỉnh.',1;
 IF @Huy IS NULL OR NULLIF(LTRIM(RTRIM(@LyDo)),N'') IS NULL THROW 50002,N'Phải ghi lý do.',1;
 DECLARE @Now DATETIME2(0)=SYSDATETIME(),@BD DATETIME2(0),@KT DATETIME2(0),@Han DATETIME2(0),@Can INT,@TT VARCHAR(20),@Lock INT;
 BEGIN TRY BEGIN TRAN;
 EXEC @Lock=sys.sp_getapplock @Resource='LICH_CA',@LockMode='Exclusive',@LockOwner='Transaction';
 IF @Lock<0 THROW 50003,N'Không khóa được lịch ca.',1;
 SELECT @BD=BatDau,@KT=KetThuc,@Han=HanDangKy,@Can=SoNguoiCan,@TT=TrangThai FROM dbo.VwLichCa WHERE MaCa=@MaCa;
 IF @BD IS NULL OR @Now<@Han OR @Now>=@BD OR @TT NOT IN ('DANG_MO','DONG_DANG_KY','DA_CHOT') THROW 50004,N'Không được điều chỉnh ca này.',1;
 IF @Huy=1
 BEGIN
  UPDATE dbo.DangKyCa SET TrangThai='HUY',MaNVDuyet=@MaQL,ThoiDiemDuyet=@Now,LyDoDuyetHuy=@LyDo WHERE MaDK=@MaDK AND MaCa=@MaCa AND MaNV=@MaNV AND TrangThai IN ('CHO_DUYET','DA_DUYET') AND GioVao IS NULL AND GioVaoBoSung IS NULL AND GioRa IS NULL AND GioRaBoSung IS NULL;
  IF @@ROWCOUNT=0 THROW 50005,N'Không tìm thấy đăng ký có thể hủy.',1;
 END
 ELSE
 BEGIN
  IF NOT EXISTS(SELECT 1 FROM dbo.NhanVien n JOIN dbo.TaiKhoan t ON t.MaNV=n.MaNV WHERE n.MaNV=@MaNV AND n.TrangThai='HOAT_DONG' AND t.TrangThai='HOAT_DONG' AND t.VaiTro='NHAN_VIEN') THROW 50006,N'Nhân viên không hợp lệ.',1;
  IF (SELECT COUNT(*) FROM dbo.DangKyCa WHERE MaCa=@MaCa AND TrangThai='DA_DUYET')>=@Can OR EXISTS(SELECT 1 FROM dbo.DangKyCa d JOIN dbo.CaLam c ON d.MaCa=c.MaCa WHERE d.MaNV=@MaNV AND d.TrangThai='DA_DUYET' AND c.BatDau<@KT AND c.KetThuc>@BD) THROW 50007,N'Ca đủ người hoặc nhân viên trùng lịch.',1;
  IF EXISTS(SELECT 1 FROM dbo.DangKyCa WHERE MaCa=@MaCa AND MaNV=@MaNV)
  BEGIN
   UPDATE dbo.DangKyCa SET TrangThai='DA_DUYET',MaNVDuyet=@MaQL,ThoiDiemDuyet=@Now,LyDoDuyetHuy=@LyDo WHERE MaCa=@MaCa AND MaNV=@MaNV AND TrangThai IN ('CHO_DUYET','HUY','TU_CHOI') AND GioVao IS NULL AND GioVaoBoSung IS NULL AND GioRa IS NULL AND GioRaBoSung IS NULL;
   IF @@ROWCOUNT=0 THROW 50008,N'Đăng ký không thể điều chỉnh.',1;
  END
  ELSE INSERT dbo.DangKyCa(MaDK,MaCa,MaNV,ThoiDiemDK,TrangThai,MaNVDuyet,ThoiDiemDuyet,LyDoDuyetHuy) VALUES(@MaDK,@MaCa,@MaNV,@Now,'DA_DUYET',@MaQL,@Now,@LyDo);
 END
 COMMIT;
 END TRY BEGIN CATCH IF @@TRANCOUNT>0 ROLLBACK; THROW; END CATCH
END;
GO


USE QuanLyQuanBiAHoanChinh;
GO
IF OBJECT_ID(N'dbo.PhienChoi', N'U') IS NULL
CREATE TABLE dbo.PhienChoi (
 MaPhien VARCHAR(20) PRIMARY KEY, MaNV VARCHAR(20) NOT NULL REFERENCES dbo.NhanVien(MaNV),
 GioMo DATETIME2(0) NOT NULL, GioKetThuc DATETIME2(0) NULL,
 TrangThai VARCHAR(25) NOT NULL CHECK (TrangThai IN ('DANG_CHOI','CHO_THANH_TOAN','DA_THANH_TOAN')),
 CHECK (GioKetThuc IS NULL OR GioKetThuc>=GioMo),
 CHECK ((TrangThai='DANG_CHOI' AND GioKetThuc IS NULL) OR (TrangThai<>'DANG_CHOI' AND GioKetThuc IS NOT NULL))
);
IF OBJECT_ID(N'dbo.LuotSuDungBan', N'U') IS NULL
CREATE TABLE dbo.LuotSuDungBan (
 MaLuot VARCHAR(20) PRIMARY KEY, MaPhien VARCHAR(20) NOT NULL REFERENCES dbo.PhienChoi(MaPhien),
 MaBan VARCHAR(20) NOT NULL REFERENCES dbo.BanBiA(MaBan), GioBatDau DATETIME2(0) NOT NULL,
 GioKetThuc DATETIME2(0) NULL, DonGiaGio DECIMAL(18,0) NOT NULL CHECK (DonGiaGio>0),
 CHECK(GioKetThuc IS NULL OR GioKetThuc>=GioBatDau)
);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.LuotSuDungBan') AND name = N'UXLuotBanMo')
CREATE UNIQUE INDEX UXLuotBanMo ON dbo.LuotSuDungBan(MaBan) WHERE GioKetThuc IS NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.LuotSuDungBan') AND name = N'UXLuotPhienMo')
CREATE UNIQUE INDEX UXLuotPhienMo ON dbo.LuotSuDungBan(MaPhien) WHERE GioKetThuc IS NULL;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.PhienChoi WHERE MaPhien = 'PC001')
    INSERT INTO dbo.PhienChoi VALUES ('PC001','NV01','2026-12-09T14:20:00','2026-12-09T15:50:00','DA_THANH_TOAN');
IF NOT EXISTS (SELECT 1 FROM dbo.LuotSuDungBan WHERE MaLuot = 'L001')
    INSERT INTO dbo.LuotSuDungBan VALUES ('L001','PC001','B01','2026-12-09T14:20:00','2026-12-09T15:20:00',60000);
IF NOT EXISTS (SELECT 1 FROM dbo.LuotSuDungBan WHERE MaLuot = 'L002')
    INSERT INTO dbo.LuotSuDungBan VALUES ('L002','PC001','B02','2026-12-09T15:20:00','2026-12-09T15:50:00',72000);
GO
CREATE OR ALTER FUNCTION dbo.FnTienGio(@MaPhien VARCHAR(20))
RETURNS DECIMAL(18,0)
AS
BEGIN
 DECLARE @Tien DECIMAL(18,0);
 SELECT @Tien=COALESCE(SUM(ROUND(CONVERT(decimal(18,4),DATEDIFF_BIG(SECOND,GioBatDau,COALESCE(GioKetThuc,SYSDATETIME())))*DonGiaGio/3600.0,0)),0)
 FROM dbo.LuotSuDungBan WHERE MaPhien=@MaPhien;
 RETURN @Tien;
END;
GO
CREATE OR ALTER PROCEDURE dbo.SpMoBan @MaPhien VARCHAR(20),@MaLuot VARCHAR(20),@MaBan VARCHAR(20),@MaNV VARCHAR(20)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF dbo.FnCoQuyenQuay(@MaNV)=0 THROW 50001,N'Không có quyền hoặc chưa vào ca.',1;
 DECLARE @Now DATETIME2(0)=SYSDATETIME(),@Gia DECIMAL(18,0),@Lock INT;
 BEGIN TRY BEGIN TRAN;
 EXEC @Lock=sys.sp_getapplock @Resource='PHUC_VU',@LockMode='Exclusive',@LockOwner='Transaction';
 IF @Lock<0 THROW 50002,N'Không khóa được phiên.',1;
 SELECT @Gia=GiaGio FROM dbo.BanBiA WHERE MaBan=@MaBan AND TrangThai='TRONG';
 IF @Gia IS NULL THROW 50003,N'Bàn không trống.',1;
 INSERT dbo.PhienChoi VALUES(@MaPhien,@MaNV,@Now,NULL,'DANG_CHOI');
 INSERT dbo.LuotSuDungBan VALUES(@MaLuot,@MaPhien,@MaBan,@Now,NULL,@Gia);
 UPDATE dbo.BanBiA SET TrangThai='DANG_CHOI' WHERE MaBan=@MaBan;
 COMMIT;
 END TRY BEGIN CATCH IF @@TRANCOUNT>0 ROLLBACK; THROW; END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.SpChuyenBan @MaPhien VARCHAR(20),@MaLuotMoi VARCHAR(20),@MaBanMoi VARCHAR(20),@MaNV VARCHAR(20)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF dbo.FnCoQuyenQuay(@MaNV)=0 THROW 50001,N'Không có quyền hoặc chưa vào ca.',1;
 DECLARE @Now DATETIME2(0)=SYSDATETIME(),@BanCu VARCHAR(20),@Gia DECIMAL(18,0),@Lock INT;
 BEGIN TRY BEGIN TRAN;
 EXEC @Lock=sys.sp_getapplock @Resource='PHUC_VU',@LockMode='Exclusive',@LockOwner='Transaction';
 IF @Lock<0 THROW 50002,N'Không khóa được phiên.',1;
 SELECT @BanCu=l.MaBan FROM dbo.LuotSuDungBan l JOIN dbo.PhienChoi p ON p.MaPhien=l.MaPhien WHERE l.MaPhien=@MaPhien AND l.GioKetThuc IS NULL AND p.TrangThai='DANG_CHOI';
 SELECT @Gia=GiaGio FROM dbo.BanBiA WHERE MaBan=@MaBanMoi AND TrangThai='TRONG';
 IF @BanCu IS NULL OR @Gia IS NULL THROW 50003,N'Phiên hoặc bàn mới không hợp lệ.',1;
 IF EXISTS(SELECT 1 FROM dbo.LuotSuDungBan WHERE MaPhien=@MaPhien AND GioKetThuc IS NULL AND GioBatDau>=@Now) THROW 50004,N'Chờ sang giây tiếp theo trước khi chuyển bàn.',1;
 UPDATE dbo.LuotSuDungBan SET GioKetThuc=@Now WHERE MaPhien=@MaPhien AND GioKetThuc IS NULL;
 UPDATE dbo.BanBiA SET TrangThai='TRONG' WHERE MaBan=@BanCu;
 INSERT dbo.LuotSuDungBan VALUES(@MaLuotMoi,@MaPhien,@MaBanMoi,@Now,NULL,@Gia);
 UPDATE dbo.BanBiA SET TrangThai='DANG_CHOI' WHERE MaBan=@MaBanMoi;
 COMMIT;
 END TRY BEGIN CATCH IF @@TRANCOUNT>0 ROLLBACK; THROW; END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.SpDoiTrangThaiBan @MaBan VARCHAR(20),@MaQL VARCHAR(20),@Ngung BIT
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF dbo.FnLaChuQuan(@MaQL)=0 THROW 50001,N'Chỉ chủ quán được đổi trạng thái bàn.',1;
 IF @Ngung IS NULL THROW 50002,N'Chọn ngừng hoặc mở lại.',1;
 DECLARE @Lock INT;
 BEGIN TRY BEGIN TRAN;
 EXEC @Lock=sys.sp_getapplock @Resource='PHUC_VU',@LockMode='Exclusive',@LockOwner='Transaction';
 IF @Lock<0 THROW 50003,N'Không khóa được bàn.',1;
 UPDATE dbo.BanBiA SET TrangThai=CASE WHEN @Ngung=1 THEN 'NGUNG_HOAT_DONG' ELSE 'TRONG' END WHERE MaBan=@MaBan AND TrangThai IN ('TRONG','NGUNG_HOAT_DONG');
 IF @@ROWCOUNT=0 THROW 50004,N'Bàn đang có phiên hoặc không tồn tại.',1;
 COMMIT;
 END TRY BEGIN CATCH IF @@TRANCOUNT>0 ROLLBACK; THROW; END CATCH
END;
GO


USE QuanLyQuanBiAHoanChinh;
GO
IF OBJECT_ID(N'dbo.DichVu', N'U') IS NULL
CREATE TABLE dbo.DichVu (
 MaDV VARCHAR(20) PRIMARY KEY, TenDV NVARCHAR(100) NOT NULL, DonVi NVARCHAR(30) NOT NULL,
 GiaBan DECIMAL(18,0) NOT NULL CHECK(GiaBan>=0), TrangThai VARCHAR(20) NOT NULL DEFAULT 'HOAT_DONG' CHECK (TrangThai IN ('HOAT_DONG','NGUNG_HOAT_DONG'))
);
IF OBJECT_ID(N'dbo.ChiTietDichVu', N'U') IS NULL
CREATE TABLE dbo.ChiTietDichVu (
 MaCT VARCHAR(20) PRIMARY KEY, MaPhien VARCHAR(20) NOT NULL REFERENCES dbo.PhienChoi(MaPhien),
 MaDV VARCHAR(20) NOT NULL REFERENCES dbo.DichVu(MaDV), SoLuong INT NOT NULL CHECK(SoLuong>0),
 DonGia DECIMAL(18,0) NOT NULL CHECK(DonGia>=0), TrangThai VARCHAR(20) NOT NULL DEFAULT 'DA_GOI' CHECK(TrangThai IN ('DA_GOI','DA_PHUC_VU','DA_HUY'))
);
IF OBJECT_ID(N'dbo.HoaDon', N'U') IS NULL
CREATE TABLE dbo.HoaDon (
 MaHD VARCHAR(20) PRIMARY KEY, MaPhien VARCHAR(20) NOT NULL UNIQUE REFERENCES dbo.PhienChoi(MaPhien),
 MaNVThu VARCHAR(20) NULL REFERENCES dbo.NhanVien(MaNV), TienGio DECIMAL(18,0) NOT NULL CHECK(TienGio>=0),
 TienDichVu DECIMAL(18,0) NOT NULL CHECK(TienDichVu>=0), TongTien DECIMAL(18,0) NOT NULL,
 PhuongThuc VARCHAR(20) NULL CHECK(PhuongThuc IN ('TIEN_MAT','CHUYEN_KHOAN')), GioThanhToan DATETIME2(0) NULL,
 TrangThai VARCHAR(25) NOT NULL CHECK(TrangThai IN ('CHO_THANH_TOAN','DA_THANH_TOAN')),
 CHECK(TongTien=TienGio+TienDichVu),
 CHECK((TrangThai='CHO_THANH_TOAN' AND MaNVThu IS NULL AND PhuongThuc IS NULL AND GioThanhToan IS NULL) OR (TrangThai='DA_THANH_TOAN' AND MaNVThu IS NOT NULL AND PhuongThuc IS NOT NULL AND GioThanhToan IS NOT NULL))
);
GO
IF NOT EXISTS (SELECT 1 FROM dbo.DichVu WHERE MaDV = 'DV01')
    INSERT INTO dbo.DichVu VALUES ('DV01',N'Nước uống',N'Chai',15000,'HOAT_DONG');
IF NOT EXISTS (SELECT 1 FROM dbo.DichVu WHERE MaDV = 'DV02')
    INSERT INTO dbo.DichVu VALUES ('DV02',N'Nước ngọt',N'Lon',20000,'HOAT_DONG');
IF NOT EXISTS (SELECT 1 FROM dbo.DichVu WHERE MaDV = 'DV03')
    INSERT INTO dbo.DichVu VALUES ('DV03',N'Mì',N'Bát',25000,'HOAT_DONG');
IF NOT EXISTS (SELECT 1 FROM dbo.ChiTietDichVu WHERE MaCT = 'CT001')
    INSERT INTO dbo.ChiTietDichVu VALUES ('CT001','PC001','DV01',2,15000,'DA_PHUC_VU');
IF NOT EXISTS (SELECT 1 FROM dbo.HoaDon WHERE MaHD = 'HD001')
    INSERT INTO dbo.HoaDon VALUES ('HD001','PC001','NV01',96000,30000,126000,'TIEN_MAT','2026-12-09T15:52:00','DA_THANH_TOAN');
GO
CREATE OR ALTER FUNCTION dbo.FnTienDichVu(@MaPhien VARCHAR(20))
RETURNS DECIMAL(18,0)
AS
BEGIN
 DECLARE @Tien DECIMAL(18,0);
 SELECT @Tien=COALESCE(SUM(CONVERT(decimal(18,0),SoLuong)*DonGia),0) FROM dbo.ChiTietDichVu WHERE MaPhien=@MaPhien AND TrangThai='DA_PHUC_VU';
 RETURN @Tien;
END;
GO
CREATE OR ALTER PROCEDURE dbo.SpGoiMon @MaCT VARCHAR(20),@MaPhien VARCHAR(20),@MaDV VARCHAR(20),@SoLuong INT,@MaNV VARCHAR(20)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF dbo.FnCoQuyenQuay(@MaNV)=0 THROW 50001,N'Không có quyền hoặc chưa vào ca.',1;
 DECLARE @Gia DECIMAL(18,0),@Lock INT;
 BEGIN TRY BEGIN TRAN;
 EXEC @Lock=sys.sp_getapplock @Resource='PHUC_VU',@LockMode='Exclusive',@LockOwner='Transaction';
 IF @Lock<0 THROW 50002,N'Không khóa được phiên.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.PhienChoi WHERE MaPhien=@MaPhien AND TrangThai='DANG_CHOI') THROW 50003,N'Phiên không còn chơi.',1;
 SELECT @Gia=GiaBan FROM dbo.DichVu WHERE MaDV=@MaDV AND TrangThai='HOAT_DONG';
 IF @Gia IS NULL THROW 50004,N'Dịch vụ không bán.',1;
 INSERT dbo.ChiTietDichVu VALUES(@MaCT,@MaPhien,@MaDV,@SoLuong,@Gia,'DA_GOI');
 COMMIT;
 END TRY BEGIN CATCH IF @@TRANCOUNT>0 ROLLBACK; THROW; END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.SpXuLyMon @MaCT VARCHAR(20),@MaNV VARCHAR(20),@TrangThai VARCHAR(20),@SoLuong INT=NULL
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF dbo.FnCoQuyenQuay(@MaNV)=0 THROW 50001,N'Không có quyền hoặc chưa vào ca.',1;
 IF @TrangThai IS NULL OR @TrangThai NOT IN ('DA_GOI','DA_PHUC_VU','DA_HUY') THROW 50002,N'Trạng thái không hợp lệ.',1;
 DECLARE @Lock INT;
 BEGIN TRY BEGIN TRAN;
 EXEC @Lock=sys.sp_getapplock @Resource='PHUC_VU',@LockMode='Exclusive',@LockOwner='Transaction';
 IF @Lock<0 THROW 50003,N'Không khóa được phiên.',1;
 UPDATE c SET TrangThai=@TrangThai,SoLuong=COALESCE(@SoLuong,c.SoLuong) FROM dbo.ChiTietDichVu c JOIN dbo.PhienChoi p ON p.MaPhien=c.MaPhien WHERE c.MaCT=@MaCT AND c.TrangThai='DA_GOI' AND p.TrangThai='DANG_CHOI';
 IF @@ROWCOUNT=0 THROW 50004,N'Món đã xử lý hoặc phiên đã chốt.',1;
 COMMIT;
 END TRY BEGIN CATCH IF @@TRANCOUNT>0 ROLLBACK; THROW; END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.SpChotGio @MaPhien VARCHAR(20),@MaHD VARCHAR(20),@MaNV VARCHAR(20)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF dbo.FnCoQuyenQuay(@MaNV)=0 THROW 50001,N'Không có quyền hoặc chưa vào ca.',1;
 DECLARE @Now DATETIME2(0)=SYSDATETIME(),@Ban VARCHAR(20),@TienGio DECIMAL(18,0),@TienDV DECIMAL(18,0),@Lock INT;
 BEGIN TRY BEGIN TRAN;
 EXEC @Lock=sys.sp_getapplock @Resource='PHUC_VU',@LockMode='Exclusive',@LockOwner='Transaction';
 IF @Lock<0 THROW 50002,N'Không khóa được phiên.',1;
 SELECT @Ban=l.MaBan FROM dbo.LuotSuDungBan l JOIN dbo.PhienChoi p ON p.MaPhien=l.MaPhien WHERE l.MaPhien=@MaPhien AND l.GioKetThuc IS NULL AND p.TrangThai='DANG_CHOI';
 IF @Ban IS NULL THROW 50003,N'Phiên không hợp lệ.',1;
 IF EXISTS(SELECT 1 FROM dbo.ChiTietDichVu WHERE MaPhien=@MaPhien AND TrangThai='DA_GOI') THROW 50004,N'Còn món chưa xử lý.',1;
 UPDATE dbo.LuotSuDungBan SET GioKetThuc=@Now WHERE MaPhien=@MaPhien AND GioKetThuc IS NULL;
 SET @TienGio=dbo.FnTienGio(@MaPhien); SET @TienDV=dbo.FnTienDichVu(@MaPhien);
 UPDATE dbo.PhienChoi SET GioKetThuc=@Now,TrangThai='CHO_THANH_TOAN' WHERE MaPhien=@MaPhien;
 UPDATE dbo.BanBiA SET TrangThai='CHO_THANH_TOAN' WHERE MaBan=@Ban;
 INSERT dbo.HoaDon VALUES(@MaHD,@MaPhien,NULL,@TienGio,@TienDV,@TienGio+@TienDV,NULL,NULL,'CHO_THANH_TOAN');
 COMMIT;
 SELECT * FROM dbo.HoaDon WHERE MaHD=@MaHD;
 END TRY BEGIN CATCH IF @@TRANCOUNT>0 ROLLBACK; THROW; END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.SpThanhToan @MaHD VARCHAR(20),@MaNV VARCHAR(20),@PhuongThuc VARCHAR(20),@SoTienDaThu DECIMAL(18,0)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF dbo.FnCoQuyenQuay(@MaNV)=0 THROW 50001,N'Không có quyền hoặc chưa vào ca.',1;
 IF @PhuongThuc IS NULL OR @PhuongThuc NOT IN ('TIEN_MAT','CHUYEN_KHOAN') THROW 50002,N'Phương thức không hợp lệ.',1;
 DECLARE @Phien VARCHAR(20),@Tong DECIMAL(18,0),@Ban VARCHAR(20),@Lock INT;
 BEGIN TRY BEGIN TRAN;
 EXEC @Lock=sys.sp_getapplock @Resource='PHUC_VU',@LockMode='Exclusive',@LockOwner='Transaction';
 IF @Lock<0 THROW 50003,N'Không khóa được phiên.',1;
 SELECT @Phien=MaPhien,@Tong=TongTien FROM dbo.HoaDon WHERE MaHD=@MaHD AND TrangThai='CHO_THANH_TOAN';
 IF @Phien IS NULL THROW 50004,N'Hóa đơn không tồn tại hoặc đã trả.',1;
 IF @SoTienDaThu IS NULL OR @SoTienDaThu<>@Tong THROW 50005,N'Chỉ ghi nhận khi đã thu đủ số tiền hóa đơn.',1;
 SELECT TOP(1) @Ban=MaBan FROM dbo.LuotSuDungBan WHERE MaPhien=@Phien ORDER BY GioBatDau DESC,GioKetThuc DESC,MaLuot DESC;
 IF @Ban IS NULL OR NOT EXISTS(SELECT 1 FROM dbo.BanBiA WHERE MaBan=@Ban AND TrangThai='CHO_THANH_TOAN') THROW 50006,N'Không xác định được bàn chờ trả.',1;
 UPDATE dbo.HoaDon SET MaNVThu=@MaNV,PhuongThuc=@PhuongThuc,GioThanhToan=SYSDATETIME(),TrangThai='DA_THANH_TOAN' WHERE MaHD=@MaHD;
 UPDATE dbo.PhienChoi SET TrangThai='DA_THANH_TOAN' WHERE MaPhien=@Phien;
 UPDATE dbo.BanBiA SET TrangThai='TRONG' WHERE MaBan=@Ban;
 COMMIT;
 END TRY BEGIN CATCH IF @@TRANCOUNT>0 ROLLBACK; THROW; END CATCH
END;
GO

CREATE OR ALTER TRIGGER dbo.TrgHoaDonDaThanhToan ON dbo.HoaDon
AFTER UPDATE,DELETE
AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM deleted WHERE TrangThai='DA_THANH_TOAN')
    THROW 50010,N'Không được sửa hoặc xóa hóa đơn đã thanh toán.',1;
END;
GO


USE QuanLyQuanBiAHoanChinh;
GO
IF OBJECT_ID(N'dbo.SuCo', N'U') IS NULL
CREATE TABLE dbo.SuCo (
 MaSC VARCHAR(20) PRIMARY KEY, MaDK VARCHAR(20) NOT NULL REFERENCES dbo.DangKyCa(MaDK),
 MaBan VARCHAR(20) NULL REFERENCES dbo.BanBiA(MaBan), ThoiDiemBao DATETIME2(0) NOT NULL,
 NoiDung NVARCHAR(500) NOT NULL, TrangThai VARCHAR(20) NOT NULL DEFAULT 'MOI' CHECK (TrangThai IN ('MOI','DANG_XU_LY','DA_XU_LY')),
 MaNVXuLy VARCHAR(20) NULL REFERENCES dbo.NhanVien(MaNV), HuongXuLy NVARCHAR(500) NULL,
 KetQua NVARCHAR(500) NULL, ThoiDiemXuLy DATETIME2(0) NULL,
 CHECK (ThoiDiemXuLy IS NULL OR ThoiDiemXuLy>=ThoiDiemBao),
 CHECK (TrangThai<>'DA_XU_LY' OR (MaNVXuLy IS NOT NULL AND KetQua IS NOT NULL AND ThoiDiemXuLy IS NOT NULL))
);
GO

    IF NOT EXISTS (SELECT 1 FROM dbo.SuCo WHERE MaSC = 'SC001')
        INSERT INTO dbo.SuCo (MaSC, MaDK, MaBan, ThoiDiemBao, NoiDung, TrangThai, MaNVXuLy, HuongXuLy, KetQua, ThoiDiemXuLy)
        VALUES ('SC001','DK001','B03','2026-12-09T16:10:00',N'Bàn B03 bị lỏng chân','DA_XU_LY','QL01',N'Ngừng sử dụng và bố trí sửa',N'Đã kiểm tra an toàn; bàn tiếp tục ngừng hoạt động chờ cho phép mở lại','2026-12-09T17:00:00');
GO
CREATE OR ALTER PROCEDURE dbo.SpBaoSuCo @MaSC VARCHAR(20),@MaDK VARCHAR(20),@MaNV VARCHAR(20),@NoiDung NVARCHAR(500),@MaBan VARCHAR(20)=NULL
AS
BEGIN
 SET NOCOUNT ON;
 IF NULLIF(LTRIM(RTRIM(@NoiDung)),N'') IS NULL THROW 50001,N'Cần nhập nội dung sự cố.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.DangKyCa d JOIN dbo.CaLam c ON c.MaCa=d.MaCa WHERE d.MaDK=@MaDK AND d.MaNV=@MaNV AND d.TrangThai='DA_DUYET' AND c.TrangThai='DA_CHOT' AND d.GioVao IS NOT NULL AND d.GioRa IS NULL AND d.TrangThaiCong='CHUA_XAC_NHAN' AND CONVERT(date,c.BatDau)=CONVERT(date,SYSDATETIME())) THROW 50002,N'Nhân viên không trong ca.',1;
 INSERT dbo.SuCo(MaSC,MaDK,MaBan,ThoiDiemBao,NoiDung) VALUES(@MaSC,@MaDK,@MaBan,SYSDATETIME(),@NoiDung);
END;
GO
CREATE OR ALTER PROCEDURE dbo.SpXuLySuCo @MaSC VARCHAR(20),@MaQL VARCHAR(20),@HuongXuLy NVARCHAR(500),@KetQua NVARCHAR(500)=NULL,@Dong BIT=0
AS
BEGIN
 SET NOCOUNT ON;
 IF dbo.FnLaChuQuan(@MaQL)=0 THROW 50001,N'Chỉ chủ quán được xử lý.',1;
 IF NULLIF(LTRIM(RTRIM(@HuongXuLy)),N'') IS NULL OR (@Dong=1 AND NULLIF(LTRIM(RTRIM(@KetQua)),N'') IS NULL) THROW 50002,N'Cần hướng xử lý và kết quả khi đóng.',1;
 UPDATE dbo.SuCo SET TrangThai=CASE WHEN @Dong=1 THEN 'DA_XU_LY' ELSE 'DANG_XU_LY' END,MaNVXuLy=@MaQL,HuongXuLy=@HuongXuLy,KetQua=@KetQua,ThoiDiemXuLy=SYSDATETIME() WHERE MaSC=@MaSC AND TrangThai IN ('MOI','DANG_XU_LY');
 IF @@ROWCOUNT=0 THROW 50003,N'Sự cố không tồn tại hoặc đã đóng.',1;
END;
GO
CREATE OR ALTER VIEW dbo.VwDoanhThuNgay AS
SELECT CONVERT(date,GioThanhToan) AS Ngay,COUNT(*) AS SoHoaDon,SUM(TienGio) AS TienGio,SUM(TienDichVu) AS TienDichVu,SUM(TongTien) AS DoanhThu
FROM dbo.HoaDon WHERE TrangThai='DA_THANH_TOAN' GROUP BY CONVERT(date,GioThanhToan);
GO
CREATE OR ALTER VIEW dbo.VwSuCoChuaXong AS
SELECT s.MaSC,s.MaDK,d.MaNV,s.MaBan,s.ThoiDiemBao,s.NoiDung,s.TrangThai,s.HuongXuLy FROM dbo.SuCo s JOIN dbo.DangKyCa d ON d.MaDK=s.MaDK WHERE s.TrangThai<>'DA_XU_LY';
GO
CREATE OR ALTER PROCEDURE dbo.SpBaoCaoDoanhThu @TuNgay DATE,@DenNgay DATE,@MaQL VARCHAR(20)
AS
BEGIN
 SET NOCOUNT ON;
 IF dbo.FnLaChuQuan(@MaQL)=0 THROW 50001,N'Chỉ chủ quán được xem báo cáo.',1;
 IF @TuNgay IS NULL OR @DenNgay IS NULL OR @DenNgay<@TuNgay THROW 50002,N'Khoảng ngày không hợp lệ.',1;
 SELECT COUNT(*) AS SoHoaDon,COALESCE(SUM(TienGio),0) AS TienGio,COALESCE(SUM(TienDichVu),0) AS TienDichVu,COALESCE(SUM(TongTien),0) AS DoanhThu FROM dbo.HoaDon WHERE TrangThai='DA_THANH_TOAN' AND GioThanhToan>=@TuNgay AND GioThanhToan<DATEADD(DAY,1,@DenNgay);
END;
GO


USE QuanLyQuanBiAHoanChinh;
GO

SELECT name AS TenBang FROM sys.tables ORDER BY name;
SELECT dbo.FnTienGio('PC001') AS TienGio, dbo.FnTienDichVu('PC001') AS TienDichVu;
SELECT * FROM dbo.HoaDon WHERE MaHD='HD001';
SELECT MaDK,PhutDiMuon,PhutVeSom,PhutHienDien FROM dbo.VwChamCong WHERE MaDK='DK001';
SELECT MaCa,MoDangKy,HanDangKy,HanChot,SoNguoiCan,SoDaDuyet FROM dbo.VwLichCa WHERE MaCa='CA01';
SELECT * FROM dbo.VwDoanhThuNgay;
SELECT * FROM dbo.SuCo WHERE MaSC='SC001';
IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id=SCHEMA_ID(N'dbo'))<>11 THROW 50100,N'Số bảng không đúng (cần 11 bảng).',1;
IF (SELECT COUNT(*) FROM dbo.CaLam WHERE BatDau >= '2026-12-07T00:00:00' AND BatDau < '2026-12-14T00:00:00')<>21 THROW 50109,N'Thiếu ca làm mẫu.',1;
IF NOT EXISTS(SELECT 1 FROM dbo.SuCo WHERE MaSC='SC001' AND MaDK='DK001') THROW 50110,N'Thiếu sự cố mẫu.',1;
IF dbo.FnTienGio('PC001')<>96000 OR dbo.FnTienDichVu('PC001')<>30000 THROW 50101,N'Sai kết quả BM03.',1;
IF NOT EXISTS(SELECT 1 FROM dbo.HoaDon WHERE MaHD='HD001' AND TongTien=126000 AND TrangThai='DA_THANH_TOAN') THROW 50102,N'Sai hóa đơn mẫu.',1;
IF NOT EXISTS(SELECT 1 FROM dbo.VwChamCong WHERE MaDK='DK001' AND PhutDiMuon=12 AND PhutVeSom=15 AND PhutHienDien=273) THROW 50103,N'Sai kết quả BM04.',1;
IF (SELECT COUNT(*) FROM sys.objects WHERE schema_id=SCHEMA_ID(N'dbo') AND type IN ('FN','IF','TF'))<>5 THROW 50111,N'Số hàm không đúng.',1;
IF (SELECT COUNT(*) FROM sys.procedures WHERE schema_id=SCHEMA_ID(N'dbo'))<>20 THROW 50112,N'Số thủ tục không đúng.',1;
IF (SELECT COUNT(*) FROM sys.views WHERE schema_id=SCHEMA_ID(N'dbo'))<>5 THROW 50113,N'Số view không đúng.',1;
IF NOT EXISTS (SELECT 1 FROM sys.triggers WHERE parent_id=OBJECT_ID(N'dbo.HoaDon') AND name=N'TrgHoaDonDaThanhToan' AND is_disabled=0) THROW 50114,N'Thiếu trigger hoặc trigger bị tắt.',1;
PRINT N'Đối chiếu BM03 và BM04: đạt.';

SELECT
 (SELECT COUNT(*) FROM sys.tables WHERE schema_id=SCHEMA_ID(N'dbo')) AS SoBang,
 (SELECT COUNT(*) FROM sys.objects WHERE schema_id=SCHEMA_ID(N'dbo') AND type IN ('FN','IF','TF')) AS SoHam,
 (SELECT COUNT(*) FROM sys.procedures WHERE schema_id=SCHEMA_ID(N'dbo')) AS SoThuTuc,
 (SELECT COUNT(*) FROM sys.views WHERE schema_id=SCHEMA_ID(N'dbo')) AS SoView,
 (SELECT COUNT(*) FROM sys.triggers WHERE parent_id=OBJECT_ID(N'dbo.HoaDon')) AS SoTrigger,
 (SELECT COUNT(*) FROM dbo.CaLam) AS SoCaLam;
PRINT N'Hoàn tất cài đặt và kiểm tra dữ liệu mẫu.';
GO



