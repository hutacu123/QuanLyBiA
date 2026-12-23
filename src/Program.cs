using System; using System.Collections.Generic; using System.Drawing; using System.Windows.Forms;

static class Program {
  [STAThread] static void Main() { Application.EnableVisualStyles(); if (Login()) Application.Run(Main_()); }

  static bool Login() {
    var f = new Form { Text = "Đăng nhập", ClientSize = new Size(300, 150), StartPosition = FormStartPosition.CenterScreen };
    var u = new TextBox { Left = 110, Top = 20, Width = 170 };
    var p = new TextBox { Left = 110, Top = 60, Width = 170, UseSystemPasswordChar = true };
    var ok = new Button { Text = "Đăng nhập", Left = 110, Top = 100, Width = 110 };
    f.Controls.AddRange(new Control[] { new Label { Text = "Tài khoản", Left = 20, Top = 23 }, u,
      new Label { Text = "Mật khẩu", Left = 20, Top = 63 }, p, ok });
    f.AcceptButton = ok;
    ok.Click += (s, e) => {
      try {
        var t = Db.Query("SELECT t.MaNV,t.MatKhauBam,t.VaiTro FROM TaiKhoan t JOIN NhanVien n ON n.MaNV=t.MaNV WHERE TenDangNhap=@u AND t.TrangThai='HOAT_DONG' AND n.TrangThai='HOAT_DONG'",
          new Dictionary<string, object> { { "u", u.Text.Trim() } });
        if (t.Rows.Count == 1 && Password.Verify(p.Text, (string)t.Rows[0][1])) {
          Db.Me = (string)t.Rows[0][0]; Db.Role = (string)t.Rows[0][2]; f.DialogResult = DialogResult.OK;
        } else MessageBox.Show("Sai tài khoản hoặc mật khẩu.");
      } catch (Exception ex) { MessageBox.Show(ex.Message); }
    };
    return f.ShowDialog() == DialogResult.OK;
  }

  const string Ban = "q:SELECT MaBan,TenBan FROM BanBiA";
  const string Phien = "q:SELECT p.MaPhien,b.TenBan+' - '+p.MaPhien FROM PhienChoi p JOIN LuotSuDungBan l ON l.MaPhien=p.MaPhien JOIN BanBiA b ON b.MaBan=l.MaBan WHERE l.GioKetThuc IS NULL";
  const string Nv = "q:SELECT MaNV,HoTen FROM NhanVien";
  const string Dk = "q:SELECT MaDK,MaDK+' - '+MaNV+' - '+MaCa FROM DangKyCa ORDER BY ThoiDiemDK DESC";
  const string Ca = "q:SELECT MaCa,MaCa+' '+CONVERT(varchar(16),BatDau,120) FROM CaLam ORDER BY BatDau DESC";

  static Form Main_() {
    var m = new Form { Text = "Quản lý quán bi a - " + Db.Me, IsMdiContainer = true, WindowState = FormWindowState.Maximized };
    var bar = new MenuStrip(); m.MainMenuStrip = bar; m.Controls.Add(bar);
    bool boss = Db.Role == "CHU_QUAN";
    Action<string, string, Func<Screen>> add = (group, name, make) => {
      var found = bar.Items.Find(group, false);
      var g = found.Length > 0 ? (ToolStripMenuItem)found[0] : new ToolStripMenuItem(group) { Name = group };
      if (found.Length == 0) bar.Items.Add(g);
      g.DropDownItems.Add(name, null, (s, e) => { var f = make(); f.MdiParent = m; f.Show(); });
    };

    add("Phục vụ", "Bàn và phiên chơi", () => new Screen("Bàn và phiên chơi", "SELECT * FROM BanBiA",
      new[] { "MaBan|Bàn|" + Ban, "Phien|Phiên đang chơi|" + Phien, "MaPhien|Mã phiên mới|id:P", "MaLuot|Mã lượt mới|id:L", "MaHD|Mã hóa đơn mới|id:HD" },
      "Mở bàn|EXEC SpMoBan @MaPhien,@MaLuot,@MaBan,@me",
      "Chuyển sang bàn đã chọn|EXEC SpChuyenBan @Phien,@MaLuot,@MaBan,@me",
      "Chốt giờ|EXEC SpChotGio @Phien,@MaHD,@me"));
    add("Phục vụ", "Gọi món", () => new Screen("Gọi món", "SELECT * FROM ChiTietDichVu ORDER BY MaCT DESC",
      new[] { "MaPhien|Phiên|" + Phien, "MaDV|Dịch vụ|q:SELECT MaDV,TenDV FROM DichVu WHERE TrangThai='HOAT_DONG'", "SoLuong|Số lượng", "MaCT|Mã chi tiết|id:CT", "TrangThai|Xử lý|l:DA_PHUC_VU,DA_HUY,DA_GOI" },
      "Gọi món|EXEC SpGoiMon @MaCT,@MaPhien,@MaDV,@SoLuong,@me",
      "Cập nhật món đang chọn|EXEC SpXuLyMon @MaCT,@me,@TrangThai,@SoLuong"));
    add("Phục vụ", "Hóa đơn", () => new Screen("Hóa đơn", "SELECT * FROM HoaDon ORDER BY MaHD DESC",
      new[] { "MaHD|Mã hóa đơn", "TongTien|Số tiền đã thu", "PhuongThuc|Phương thức|l:TIEN_MAT,CHUYEN_KHOAN" },
      "Xác nhận thanh toán|EXEC SpThanhToan @MaHD,@me,@PhuongThuc,@TongTien"));
    add("Ca làm", "Đăng ký, chấm công", () => new Screen("Đăng ký ca và chấm công",
      "SELECT d.MaDK,d.MaCa,c.BatDau,c.KetThuc,d.TrangThai,d.GioVao,d.GioRa FROM DangKyCa d JOIN CaLam c ON c.MaCa=d.MaCa WHERE d.MaNV=@me ORDER BY c.BatDau DESC",
      new[] { "MaCa|Ca|" + Ca, "MaDK|Mã đăng ký|id:DK", "LyDo|Lý do (nếu muộn/sớm)", "BanGiao|Ghi chú bàn giao" },
      "Đăng ký ca|EXEC SpDangKyCa @MaDK,@MaCa,@me", "Hủy đăng ký|EXEC SpHuyDangKy @MaDK,@me",
      "Chấm công vào|EXEC SpChamCongVao @MaDK,@me,@LyDo", "Chấm công ra|EXEC SpChamCongRa @MaDK,@me,@BanGiao,@LyDo"));
    add("Ca làm", "Báo sự cố", () => new Screen("Báo sự cố", "SELECT * FROM SuCo ORDER BY ThoiDiemBao DESC",
      new[] { "MaDK|Ca đang làm|q:SELECT MaDK,MaDK+' - '+MaCa FROM DangKyCa WHERE MaNV=@me AND GioVao IS NOT NULL AND GioRa IS NULL", "MaBan|Bàn|" + Ban, "NoiDung|Nội dung", "MaSC|Mã sự cố|id:SC" },
      "Gửi|EXEC SpBaoSuCo @MaSC,@MaDK,@me,@NoiDung,@MaBan"));
    if (!boss) return m;

    add("Quản lý", "Bàn", () => new Screen("Bàn và giá giờ", "SELECT * FROM BanBiA", new[] { "MaBan|Mã bàn", "TenBan|Tên bàn", "LoaiBan|Loại", "GiaGio|Giá giờ", "Ngung|Ngừng hoạt động|b" },
      "Lưu|UPDATE BanBiA SET TenBan=@TenBan,LoaiBan=@LoaiBan,GiaGio=@GiaGio WHERE MaBan=@MaBan; IF @@ROWCOUNT=0 INSERT BanBiA(MaBan,TenBan,LoaiBan,GiaGio) VALUES(@MaBan,@TenBan,@LoaiBan,@GiaGio)",
      "Đổi trạng thái|EXEC SpDoiTrangThaiBan @MaBan,@me,@Ngung"));
    add("Quản lý", "Dịch vụ", () => new Screen("Dịch vụ", "SELECT * FROM DichVu", new[] { "MaDV|Mã", "TenDV|Tên", "DonVi|Đơn vị", "GiaBan|Giá bán", "TrangThai|Trạng thái|l:HOAT_DONG,NGUNG_HOAT_DONG" },
      "Lưu|UPDATE DichVu SET TenDV=@TenDV,DonVi=@DonVi,GiaBan=@GiaBan,TrangThai=@TrangThai WHERE MaDV=@MaDV; IF @@ROWCOUNT=0 INSERT DichVu VALUES(@MaDV,@TenDV,@DonVi,@GiaBan,@TrangThai)",
      "Nhập từ Excel (CSV)|CSV"));
    add("Quản lý", "Nhân viên, tài khoản", () => new Screen("Nhân viên và tài khoản",
      "SELECT n.MaNV,n.HoTen,n.DienThoai,n.TrangThai,t.TenDangNhap,t.VaiTro FROM NhanVien n LEFT JOIN TaiKhoan t ON t.MaNV=n.MaNV",
      new[] { "MaNV|Mã NV", "HoTen|Họ tên", "DienThoai|Điện thoại", "TrangThai|Trạng thái|l:HOAT_DONG,NGUNG_HOAT_DONG", "TenDangNhap|Tên đăng nhập", "MatKhau|Mật khẩu mới|p", "VaiTro|Vai trò|l:NHAN_VIEN,CHU_QUAN" },
      "Lưu nhân viên|UPDATE NhanVien SET HoTen=@HoTen,DienThoai=@DienThoai,TrangThai=@TrangThai WHERE MaNV=@MaNV; IF @@ROWCOUNT=0 INSERT NhanVien VALUES(@MaNV,@HoTen,@DienThoai,@TrangThai)",
      "Lưu tài khoản|UPDATE TaiKhoan SET TenDangNhap=@TenDangNhap,VaiTro=@VaiTro,TrangThai=@TrangThai,MatKhauBam=COALESCE(@MatKhau,MatKhauBam) WHERE MaNV=@MaNV; IF @@ROWCOUNT=0 INSERT TaiKhoan VALUES('TK_'+@MaNV,@MaNV,@TenDangNhap,@MatKhau,@VaiTro,@TrangThai)"));
    add("Quản lý", "Lịch và duyệt ca", () => new Screen("Lịch và duyệt ca", "SELECT d.MaDK,d.MaNV,c.MaCa,c.BatDau,d.TrangThai,c.TrangThai AS Lich FROM CaLam c LEFT JOIN DangKyCa d ON d.MaCa=c.MaCa ORDER BY c.BatDau DESC",
      new[] { "MaCa|Mã ca mới", "BatDau|Bắt đầu|d", "KetThuc|Kết thúc|d", "SoNguoi|Số người cần", "ThuHai|Thứ Hai của tuần|d", "MaDK|Đăng ký|" + Dk, "LyDo|Lý do" },
      "Tạo ca|EXEC SpTaoCa @MaCa,@BatDau,@KetThuc,@SoNguoi,@me", "Mở đăng ký tuần|DECLARE @n date=@ThuHai; EXEC SpMoLichTuan @n,@me",
      "Duyệt|EXEC SpDuyetCa @MaDK,@me,1,@LyDo", "Từ chối|EXEC SpDuyetCa @MaDK,@me,0,@LyDo", "Chốt lịch tuần|DECLARE @n date=@ThuHai; EXEC SpChotLichTuan @n,@me"));
    add("Quản lý", "Xác nhận công", () => new Screen("Xác nhận công", "SELECT * FROM VwChamCong ORDER BY BatDau DESC", new[] { "MaDK|Đăng ký|" + Dk, "Vang|Vắng mặt|b", "GhiChu|Ghi chú" },
      "Xác nhận|EXEC SpXacNhanCong @MaDK,@me,@Vang,@GhiChu"));
    add("Quản lý", "Xử lý sự cố", () => new Screen("Xử lý sự cố", "SELECT * FROM SuCo ORDER BY ThoiDiemBao DESC", new[] { "MaSC|Mã sự cố", "HuongXuLy|Hướng xử lý", "KetQua|Kết quả", "Dong|Đóng sự cố|b" },
      "Lưu|EXEC SpXuLySuCo @MaSC,@me,@HuongXuLy,@KetQua,@Dong"));
    add("Báo cáo", "Doanh thu", () => new Screen("Doanh thu", "SELECT * FROM HoaDon WHERE TrangThai='DA_THANH_TOAN' ORDER BY GioThanhToan DESC", new[] { "TuNgay|Từ ngày|d", "DenNgay|Đến ngày|d" },
      "Xem tổng (HĐ, giờ, dịch vụ, tổng)|EXEC SpBaoCaoDoanhThu @TuNgay,@DenNgay,@me"));
    return m;
  }
}
