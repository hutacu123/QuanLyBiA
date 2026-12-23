BÀI THỰC HÀNH: THIẾT KẾ GIAO DIỆN VÀ CÀI ĐẶT WINFORMS
Đề tài: Quản lý quán bi a

YÊU CẦU TRÊN BẢNG — TỆP TƯƠNG ỨNG
1. Xác định biểu mẫu nhập liệu: ThietKeFigma/01_BieuMauNhapLieu.csv và Frame BM01, BM02.
2. Xác định hình thức nhập liệu: Frame BM03 (thủ công / chọn / tự động / Excel).
3. Thiết kế giao diện nhập liệu: các Frame MH01–MH10 và phiên bản dành cho nhân viên.
4. Thiết kế menu và sơ đồ luồng: Frame MH02, MH02NV và FLOW.
5. Cài đặt menu và biểu mẫu bằng WinForms .NET C#: QuanLyQuanBiA.sln.

PHẦN A — FIGMA
Giải nén toàn bộ ZIP rồi mở Figma Desktop. Tạo một Figma Design mới.
Chọn Plugins > Development > Import plugin from manifest.
Chọn ThietKeFigma/Plugin/manifest.json, rồi chạy plugin "Quản lý quán bi a — Tạo giao diện".
Plugin tạo 24 Frame gồm 20 màn hình, 3 Frame xác định biểu mẫu/hình thức nhập và 1 sơ đồ.
Các Frame là lớp hình chữ nhật, văn bản và liên kết prototype, sửa được trong Figma.
Để trình chiếu, chọn MH01 (chủ quán) hoặc MH01NV (nhân viên) > Present.
Nếu Figma yêu cầu plugin ID của riêng bạn, tạo Development plugin mới, giữ manifest được Figma sinh, chép đè code.js bằng code.js trong bộ bài rồi Run.
Nếu chỉ có Figma Web, có thể kéo các tệp SVG vào Canvas và nối Prototype thủ công.
Để lưu tệp .fig thực sự: sau khi tạo các frame trong Figma, dùng File > Save local copy (nếu quyền tài khoản cho phép), hoặc dùng Share để lấy link nộp.

PHẦN B — VISUAL STUDIO
Cần Windows, Visual Studio với workload .NET desktop development và .NET Framework 4.8 Developer Pack.
1. Mở QuanLyQuanBiA.sln.
2. Mở SQL Server/SSMS, kiểm tra cơ sở dữ liệu QuanLyQuanBiA10Bang.
   Chạy 01 > 02 > 03 trong thư mục SQL trên SSMS để tạo database mới 10 bảng.
   Database 11 bảng của bài trước được giữ nguyên, không xóa và không ghi đè.
   Nếu đã cài xong database 10 bảng, không cần chạy lại dữ liệu mẫu.
3. Build (Ctrl+Shift+B) rồi F5.
4. Máy chủ mặc định: .\SQLEXPRESS (đổi đúng tên server trong SSMS nếu khác).
5. Tài khoản mẫu: chuquan hoặc nv01 / nv02; mật khẩu BiaDemo@2026.
6. Chủ quán thấy menu danh mục, tạo/mở/chốt ca, duyệt, báo cáo.
   Nhân viên thấy đăng ký ca, chấm công, báo sự cố và nghiệp vụ phục vụ.
7. Mở bàn > phiên chơi > chốt giờ > hóa đơn > thanh toán.
8. Kiểm tra đăng ký ca và chấm công ở ngày hợp lệ; SQL giới hạn theo thời gian thật.
   Dữ liệu ca lịch sử chỉ để minh họa/xem. Không đổi ngày hệ thống để vượt kiểm tra.

LƯU Ý
File Word báo cáo được gửi riêng; dùng bản đã cập nhật 10 bảng.
Cơ sở dữ liệu gồm 10 bảng; tài khoản lưu trong NhanVien. Mã NV là khóa chính; tên đăng nhập duy nhất khi được cấp.
Các chức năng và 20 stored procedure được giữ lại. Database mới dùng dữ liệu mẫu, không tự chuyển dữ liệu đã nhập ở bản cũ.
Các ảnh thiết kế là dữ liệu minh họa. Không phải ảnh chụp chương trình đang chạy.
Bộ Figma là plugin tạo Frame + SVG (chưa phải tệp .fig xuất từ tài khoản Figma).
Mã nguồn WinForms cần build và thử trên máy Windows có SQL Server.
Không có phần web; không có thư viện NuGet ngoài.
