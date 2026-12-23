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

-- Dữ liệu giả định theo báo cáo, không phải nhân viên thật.
IF NOT EXISTS (SELECT 1 FROM dbo.NhanVien WHERE MaNV = 'QL01')
    INSERT INTO dbo.NhanVien (MaNV,HoTen,DienThoai,TrangThai) VALUES ('QL01',N'Chủ quán mẫu',NULL,'HOAT_DONG');
IF NOT EXISTS (SELECT 1 FROM dbo.NhanVien WHERE MaNV = 'NV01')
    INSERT INTO dbo.NhanVien (MaNV,HoTen,DienThoai,TrangThai) VALUES ('NV01',N'Nhân viên mẫu 01',NULL,'HOAT_DONG');
IF NOT EXISTS (SELECT 1 FROM dbo.NhanVien WHERE MaNV = 'NV02')
    INSERT INTO dbo.NhanVien (MaNV,HoTen,DienThoai,TrangThai) VALUES ('NV02',N'Nhân viên mẫu 02',NULL,'HOAT_DONG');
-- Mật khẩu thử nghiệm BiaDemo@2026; ứng dụng C# phải xác minh PBKDF2 theo salt riêng.
UPDATE dbo.NhanVien SET TenDangNhap='chuquan', MatKhauBam='PBKDF2-SHA256$600000$WJTW/nvMvJRmi5ZLspN4dg==$Y11HvzrJG0+8P1Izu6CRDQgq7n0Af8q0Un9XIGUTmIg=', VaiTro='CHU_QUAN', TrangThaiTaiKhoan='HOAT_DONG' WHERE MaNV='QL01' AND TenDangNhap IS NULL;
UPDATE dbo.NhanVien SET TenDangNhap='nv01', MatKhauBam='PBKDF2-SHA256$600000$eWuPhOVAlFv3wjQw/ODPyw==$ieQ8ePBVm1ddt3TbmSQerH+wnWR95RmJcUj0gxlEeWU=', VaiTro='NHAN_VIEN', TrangThaiTaiKhoan='HOAT_DONG' WHERE MaNV='NV01' AND TenDangNhap IS NULL;
UPDATE dbo.NhanVien SET TenDangNhap='nv02', MatKhauBam='PBKDF2-SHA256$600000$ErwhGSJVOI3mJ49ELmR0aw==$D/rRr5C6PCmezNvF5NvvgpobpivCEPQSziek6zDpGeM=', VaiTro='NHAN_VIEN', TrangThaiTaiKhoan='HOAT_DONG' WHERE MaNV='NV02' AND TenDangNhap IS NULL;
IF NOT EXISTS (SELECT 1 FROM dbo.BanBiA WHERE MaBan = 'B01')
    INSERT INTO dbo.BanBiA (MaBan,TenBan,LoaiBan,GiaGio,TrangThai) VALUES ('B01',N'Bàn 01',N'Pool',60000,'TRONG');
IF NOT EXISTS (SELECT 1 FROM dbo.BanBiA WHERE MaBan = 'B02')
    INSERT INTO dbo.BanBiA (MaBan,TenBan,LoaiBan,GiaGio,TrangThai) VALUES ('B02',N'Bàn 02',N'Pool',72000,'TRONG');
IF NOT EXISTS (SELECT 1 FROM dbo.BanBiA WHERE MaBan = 'B03')
    INSERT INTO dbo.BanBiA (MaBan,TenBan,LoaiBan,GiaGio,TrangThai) VALUES ('B03',N'Bàn 03',N'Pool',60000,'NGUNG_HOAT_DONG');
IF NOT EXISTS (SELECT 1 FROM dbo.BanBiA WHERE MaBan = 'B04')
    INSERT INTO dbo.BanBiA (MaBan,TenBan,LoaiBan,GiaGio,TrangThai) VALUES ('B04',N'Bàn 04',N'Pool',60000,'TRONG');
GO

-- BM04: dữ liệu ca và chấm công; dùng các lệnh đã sửa, mỗi mã một lệnh.
    -- Ca làm của tuần 07–13/12/2026.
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

-- BM03: 1 giờ B01 và 30 phút B02; giữ nguyên mã phiên.
IF NOT EXISTS (SELECT 1 FROM dbo.PhienChoi WHERE MaPhien = 'PC001')
    INSERT INTO dbo.PhienChoi VALUES ('PC001','NV01','2026-12-09T14:20:00','2026-12-09T15:50:00','DA_THANH_TOAN');
IF NOT EXISTS (SELECT 1 FROM dbo.LuotSuDungBan WHERE MaLuot = 'L001')
    INSERT INTO dbo.LuotSuDungBan VALUES ('L001','PC001','B01','2026-12-09T14:20:00','2026-12-09T15:20:00',60000);
IF NOT EXISTS (SELECT 1 FROM dbo.LuotSuDungBan WHERE MaLuot = 'L002')
    INSERT INTO dbo.LuotSuDungBan VALUES ('L002','PC001','B02','2026-12-09T15:20:00','2026-12-09T15:50:00',72000);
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

-- Thêm sự cố sau khi mã đăng ký ca đã tồn tại.
    IF NOT EXISTS (SELECT 1 FROM dbo.SuCo WHERE MaSC = 'SC001')
        INSERT INTO dbo.SuCo (MaSC, MaDK, MaBan, ThoiDiemBao, NoiDung, TrangThai, MaNVXuLy, HuongXuLy, KetQua, ThoiDiemXuLy)
        VALUES ('SC001','DK001','B03','2026-12-09T16:10:00',N'Bàn B03 bị lỏng chân','DA_XU_LY','QL01',N'Ngừng sử dụng và bố trí sửa',N'Đã kiểm tra an toàn; bàn tiếp tục ngừng hoạt động chờ cho phép mở lại','2026-12-09T17:00:00');
GO
