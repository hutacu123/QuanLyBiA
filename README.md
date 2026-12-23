# Quản lý quán bi a (C# WinForms, .NET Framework 4.8, SQL Server)

## Chạy
1. SSMS: chạy `database/QuanLyQuanBiAHoanChinh.sql`.
2. Nếu không nhớ mật khẩu mẫu: chạy `python database/mat_khau_demo.py`, dán kết quả vào SSMS.
3. Sửa tên server trong `src/App.config`, mở `src/QuanLyBiA.csproj` bằng Visual Studio 2022, nhấn F5.

## Biểu mẫu và hình thức nhập liệu
| Biểu mẫu | Nhập tay | Excel (CSV) | Tự động |
|---|---|---|---|
| Đăng nhập | tài khoản, mật khẩu | | |
| Mở/chuyển/chốt bàn | chọn bàn, phiên | | mã, giờ, giá giờ, tiền |
| Gọi món | món, số lượng | | đơn giá |
| Hóa đơn | số tiền, phương thức | | tổng tiền, giờ thu |
| Ca, chấm công | ca, lý do, bàn giao | | giờ vào/ra |
| Sự cố | nội dung, hướng xử lý | | thời điểm |
| Dịch vụ | có | có | |
| Bàn, nhân viên | có | | |

## Thiết kế Figma
Kéo các file trong `docs/figma/` vào Figma.

## Menu và luồng màn hình
```mermaid
flowchart LR
  DN[Đăng nhập] --> M[Menu chính]
  M --> PV[Phục vụ] --> B[Bàn, phiên] --> G[Gọi món] --> H[Hóa đơn]
  M --> CA[Ca làm] --> DK[Đăng ký, chấm công]
  CA --> SC[Báo sự cố]
  M -->|chủ quán| QL[Quản lý: bàn, dịch vụ, nhân viên, duyệt ca, công, sự cố]
  M -->|chủ quán| BC[Doanh thu]
```
