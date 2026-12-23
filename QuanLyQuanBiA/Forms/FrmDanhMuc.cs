using System;
using System.Windows.Forms;
namespace QuanLyQuanBiA
{
    public class FrmDanhMuc : Form
    {
        public FrmDanhMuc()
        {
            Db.CanChuQuan(); Text="Danh mục"; BackColor=Theme.Bg;
            var tabs=new TabControl{Dock=DockStyle.Fill,Font=Theme.Font(11,true)};
            Controls.Add(tabs);
            Add(tabs,"Bàn bi a",new FrmDanhMucBan()); Add(tabs,"Dịch vụ",new FrmDanhMucDV());
            Add(tabs,"Nhân viên",new FrmNhanVien()); Add(tabs,"Tài khoản",new FrmTaiKhoan());
        }
        static void Add(TabControl tabs,string label,Form frm){var tab=new TabPage(label);tabs.TabPages.Add(tab);frm.TopLevel=false;frm.FormBorderStyle=FormBorderStyle.None;frm.Dock=DockStyle.Fill;tab.Controls.Add(frm);frm.Show();}
    }
    public class FrmDanhMucBan : ScreenForm
    {
        public FrmDanhMucBan():base("Danh mục bàn bi a","Thêm bàn, cập nhật tên và giá giờ; ngừng hoặc mở lại bàn theo trạng thái.")
        {
            TextField("MaBan","Mã bàn");TextField("TenBan","Tên bàn");TextField("LoaiBan","Loại bàn","Pool");Number("GiaGio","Giá giờ (đồng)",60000,1);
            AddAction("Thêm bàn",()=>{Db.CanChuQuan();Db.Execute("INSERT dbo.BanBiA(MaBan,TenBan,LoaiBan,GiaGio,TrangThai) VALUES(@m,@t,@l,@g,'TRONG')",P("m",Required("MaBan")),P("t",Required("TenBan")),P("l",Required("LoaiBan")),P("g",N("GiaGio")));});
            AddAction("Cập nhật",()=>{Db.CanChuQuan();Db.Execute("UPDATE dbo.BanBiA SET TenBan=@t,LoaiBan=@l,GiaGio=@g WHERE MaBan=@m",P("m",Required("MaBan")),P("t",Required("TenBan")),P("l",Required("LoaiBan")),P("g",N("GiaGio")));});
            AddAction("Ngừng bàn",()=>Doi(true),false);AddAction("Mở lại bàn",()=>Doi(false),false);
            Init(()=>Db.Query("SELECT * FROM dbo.BanBiA ORDER BY MaBan"));
        }
        void Doi(bool ngung){Procedure("SpDoiTrangThaiBan",P("MaBan",Required("MaBan")),P("MaQL",Db.NV),P("Ngung",ngung));}
    }
    public class FrmDanhMucDV : ScreenForm
    {
        public FrmDanhMucDV():base("Danh mục dịch vụ","Quản lý đồ uống và dịch vụ kèm theo phiên chơi.")
        {
            TextField("MaDV","Mã dịch vụ");TextField("TenDV","Tên dịch vụ");TextField("DonVi","Đơn vị","Chai");Number("GiaBan","Giá bán (đồng)",15000);Choice("TrangThai","Trạng thái","HOAT_DONG","NGUNG_HOAT_DONG");
            AddAction("Thêm dịch vụ",()=>Luu(true)); AddAction("Cập nhật",()=>Luu(false));
            Init(()=>Db.Query("SELECT * FROM dbo.DichVu ORDER BY MaDV"));
        }
        void Luu(bool add){Db.CanChuQuan();Db.Execute(add?"INSERT dbo.DichVu(MaDV,TenDV,DonVi,GiaBan,TrangThai) VALUES(@m,@t,@d,@g,@s)":"UPDATE dbo.DichVu SET TenDV=@t,DonVi=@d,GiaBan=@g,TrangThai=@s WHERE MaDV=@m",P("m",Required("MaDV")),P("t",Required("TenDV")),P("d",Required("DonVi")),P("g",N("GiaBan")),P("s",S("TrangThai")));}
    }
    public class FrmNhanVien : ScreenForm
    {
        public FrmNhanVien():base("Danh mục nhân viên","Thêm nhân viên, sửa thông tin hoặc ngừng hoạt động; không xóa lịch sử.")
        {
            TextField("MaNV","Mã nhân viên");TextField("HoTen","Họ và tên");TextField("DienThoai","Điện thoại");Choice("TrangThai","Trạng thái","HOAT_DONG","NGUNG_HOAT_DONG");
            AddAction("Thêm nhân viên",()=>Luu(true));AddAction("Cập nhật",()=>Luu(false));
            Init(()=>Db.Query("SELECT MaNV,HoTen,DienThoai,TrangThai FROM dbo.NhanVien ORDER BY MaNV"));
        }
        void Luu(bool add){Db.CanChuQuan();if(S("MaNV")==Db.NV&&S("TrangThai")!="HOAT_DONG")throw new InvalidOperationException("Không tự ngừng tài khoản đang sử dụng.");Db.Execute(add?"INSERT dbo.NhanVien(MaNV,HoTen,DienThoai,TrangThai) VALUES(@m,@t,@d,@s)":"UPDATE dbo.NhanVien SET HoTen=@t,DienThoai=@d,TrangThai=@s WHERE MaNV=@m",P("m",Required("MaNV")),P("t",Required("HoTen")),P("d",Optional("DienThoai")),P("s",S("TrangThai")));}
    }
    public class FrmTaiKhoan : ScreenForm
    {
        public FrmTaiKhoan():base("Danh mục tài khoản","Cấp tài khoản cho nhân viên đã có; lưu trong bảng NhanVien.")
        {
            TextField("MaNV","Mã nhân viên");
            TextField("TenDangNhap","Tên đăng nhập");
            TextField("MatKhau","Mật khẩu mới","",true);
            Choice("VaiTro","Vai trò","NHAN_VIEN","CHU_QUAN");
            Choice("TrangThaiTaiKhoan","Trạng thái tài khoản","HOAT_DONG","NGUNG_HOAT_DONG");
            AddAction("Tạo tài khoản",()=>Luu(true));
            AddAction("Cập nhật",()=>Luu(false));
            Init(()=>Db.Query("SELECT MaNV,HoTen,TenDangNhap,VaiTro,TrangThaiTaiKhoan FROM dbo.NhanVien ORDER BY MaNV"));
        }
        void Luu(bool tao)
        {
            Db.CanChuQuan();
            string nv=Required("MaNV");
            if(nv==Db.NV&&(S("VaiTro")!="CHU_QUAN"||S("TrangThaiTaiKhoan")!="HOAT_DONG"))
                throw new InvalidOperationException("Không tự khóa/hạ quyền tài khoản đang dùng.");
            string hash=tao?Db.Hash(Required("MatKhau")):S("MatKhau")==""?null:Db.Hash(S("MatKhau"));
            string sql=tao
                ?"UPDATE dbo.NhanVien SET TenDangNhap=@t,VaiTro=@v,TrangThaiTaiKhoan=@s,MatKhauBam=@h WHERE MaNV=@nv AND TenDangNhap IS NULL"
                :"UPDATE dbo.NhanVien SET TenDangNhap=@t,VaiTro=@v,TrangThaiTaiKhoan=@s,MatKhauBam=COALESCE(@h,MatKhauBam) WHERE MaNV=@nv AND TenDangNhap IS NOT NULL";
            int rows=Db.Execute(sql,P("nv",nv),P("t",Required("TenDangNhap")),P("v",S("VaiTro")),P("s",S("TrangThaiTaiKhoan")),P("h",hash));
            if(rows!=1) throw new InvalidOperationException(tao?"Nhân viên không tồn tại hoặc đã có tài khoản.":"Nhân viên chưa được cấp tài khoản.");
            Inputs["MatKhau"].Text="";
        }
        protected override void Fill(DataGridViewRow row)
        {
            Inputs["MatKhau"].Text="";
            ((ComboBox)Inputs["VaiTro"]).SelectedIndex=0;
            ((ComboBox)Inputs["TrangThaiTaiKhoan"]).SelectedIndex=0;
            base.Fill(row);
        }
    }
}
