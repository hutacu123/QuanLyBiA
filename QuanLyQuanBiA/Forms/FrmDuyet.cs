using System;
using System.Windows.Forms;
namespace QuanLyQuanBiA
{
    public class FrmDuyet : Form
    {
        public FrmDuyet()
        {
            Db.CanChuQuan();Text="Duyệt ca / xử lý";BackColor=Theme.Bg;
            var tabs=new TabControl{Dock=DockStyle.Fill,Font=Theme.Font(11,true)};Controls.Add(tabs);
            Add(tabs,"Duyệt và điều chỉnh ca",new FrmDuyetCa());Add(tabs,"Xác nhận công",new FrmXacNhanCong());Add(tabs,"Xử lý sự cố",new FrmXuLySuCo());
        }
        static void Add(TabControl tabs,string title,Form f) {var tab=new TabPage(title);tabs.TabPages.Add(tab);f.TopLevel=false;f.FormBorderStyle=FormBorderStyle.None;f.Dock=DockStyle.Fill;tab.Controls.Add(f);f.Show();}
    }
    public class FrmDuyetCa:ScreenForm
    {
        public FrmDuyetCa():base("Duyệt và điều chỉnh ca","Chỉ chủ quán; SQL kiểm tra hạn duyệt, trùng ca và số lượng nhân viên.")
        {
            TextField("MaDK","Mã đăng ký");TextField("MaCa","Mã ca");TextField("MaNV","Mã nhân viên");TextField("LyDo","Lý do duyệt/từ chối","",false,true);
            AddAction("Duyệt",()=>Duyet(true));AddAction("Từ chối",()=>Duyet(false),false);
            AddAction("Bổ sung ca",()=>DieuChinh(false));AddAction("Hủy ca đã duyệt",()=>DieuChinh(true),false);
            Init(()=>Db.Query("SELECT d.MaDK,d.MaCa,d.MaNV,n.HoTen,c.BatDau,c.KetThuc,d.TrangThai,d.LyDoDuyetHuy FROM dbo.DangKyCa d JOIN dbo.NhanVien n ON n.MaNV=d.MaNV JOIN dbo.CaLam c ON c.MaCa=d.MaCa ORDER BY c.BatDau DESC"));
        }
        void Duyet(bool accept){Procedure("SpDuyetCa",P("MaDK",Required("MaDK")),P("MaQL",Db.NV),P("ChapNhan",accept),P("LyDo",accept?Optional("LyDo"):(object)Required("LyDo")));}
        void DieuChinh(bool cancel){Procedure("SpDieuChinhCa",P("MaDK",cancel?Required("MaDK"):Db.MaMoi("DK")),P("MaCa",Required("MaCa")),P("MaNV",Required("MaNV")),P("MaQL",Db.NV),P("Huy",cancel),P("LyDo",Required("LyDo")));}
    }
    public class FrmXacNhanCong:ScreenForm
    {
        public FrmXacNhanCong():base("Xác nhận công","Kiểm tra giờ vào, giờ ra, phút đi muộn và về sớm. Chỉ bổ sung khi thiếu giờ.")
        {
            TextField("MaDK","Mã đăng ký");TextField("GhiChu","Ghi chú / lý do","",false,true);Flag("Vang","Đánh dấu vắng");
            Flag("BoSungVao","Bổ sung giờ vào");DateField("VaoBoSung","Giờ vào bổ sung",DateTime.Today.AddHours(8),true);
            Flag("BoSungRa","Bổ sung giờ ra");DateField("RaBoSung","Giờ ra bổ sung",DateTime.Today.AddHours(14),true);
            AddAction("Xác nhận công",()=>Procedure("SpXacNhanCong",P("MaDK",Required("MaDK")),P("MaQL",Db.NV),P("Vang",B("Vang")),P("GhiChu",Optional("GhiChu")),P("VaoBoSung",B("BoSungVao")?(object)D("VaoBoSung"):null),P("RaBoSung",B("BoSungRa")?(object)D("RaBoSung"):null)));
            Init(()=>Db.Query("SELECT * FROM dbo.VwChamCong ORDER BY BatDau DESC"));
        }
    }
    public class FrmXuLySuCo:ScreenForm
    {
        public FrmXuLySuCo():base("Xử lý sự cố","Nhập hướng xử lý và kết quả trước khi đóng sự cố.")
        {
            TextField("MaSC","Mã sự cố");TextField("HuongXuLy","Hướng xử lý","",false,true);TextField("KetQua","Kết quả","",false,true);
            AddAction("Tiếp nhận / xử lý",()=>Luu(false));AddAction("Đóng sự cố",()=>Luu(true));
            Init(()=>Db.Query("SELECT * FROM dbo.VwSuCoChuaXong ORDER BY ThoiDiemBao DESC"));
        }
        void Luu(bool dong){Procedure("SpXuLySuCo",P("MaSC",Required("MaSC")),P("MaQL",Db.NV),P("HuongXuLy",Required("HuongXuLy")),P("KetQua",dong?(object)Required("KetQua"):Optional("KetQua")),P("Dong",dong));}
    }
}
