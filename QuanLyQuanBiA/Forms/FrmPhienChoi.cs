using System;
namespace QuanLyQuanBiA
{
    public class FrmPhienChoi : ScreenForm
    {
        public FrmPhienChoi(string maPhien = "", Action<string> onClosed = null):base("Phiên chơi","Gọi món, chuyển bàn, xác nhận món hoặc chốt giờ.")
        {
            TextField("MaPhien","Mã phiên",maPhien); TextField("MaDV","Mã dịch vụ"); Number("SoLuong","Số lượng",1,1,1000);
            TextField("MaCT","Mã chi tiết món"); TextField("MaBanMoi","Mã bàn chuyển tới");
            AddAction("Danh sách phiên",()=>ShowResult(Phien()),false,false);
            AddAction("Xem dịch vụ",()=>ShowResult(Db.Query("SELECT MaDV,TenDV,GiaBan,DonVi FROM dbo.DichVu WHERE TrangThai='HOAT_DONG'")),false,false);
            AddAction("Xem món của phiên",()=>ShowResult(Db.Query("SELECT * FROM dbo.ChiTietDichVu WHERE MaPhien=@p",P("p",Required("MaPhien")))),false,false);
            AddAction("Gọi món",()=>Procedure("SpGoiMon",P("MaCT",Db.MaMoi("CT")),P("MaPhien",Required("MaPhien")),P("MaDV",Required("MaDV")),P("SoLuong",(int)N("SoLuong")),P("MaNV",Db.NV)));
            AddAction("Sửa số lượng",()=>XuLy("DA_GOI",(int)N("SoLuong")),false);
            AddAction("Xác nhận món",()=>XuLy("DA_PHUC_VU",null));
            AddAction("Hủy món",()=>XuLy("DA_HUY",null),false);
            AddAction("Chuyển bàn",()=>Procedure("SpChuyenBan",P("MaPhien",Required("MaPhien")),P("MaLuotMoi",Db.MaMoi("L")),P("MaBanMoi",Required("MaBanMoi")),P("MaNV",Db.NV)));
            AddAction("Chốt giờ",()=>{string hd=Db.MaMoi("HD"); Procedure("SpChotGio",P("MaPhien",Required("MaPhien")),P("MaHD",hd),P("MaNV",Db.NV)); if(onClosed!=null) onClosed(hd);});
            Init(Phien);
        }
        System.Data.DataTable Phien(){return Db.Query(@"SELECT p.MaPhien,p.MaNV,l.MaBan,p.GioMo,p.TrangThai,dbo.FnTienGio(p.MaPhien) AS TienGio,dbo.FnTienDichVu(p.MaPhien) AS TienDichVu FROM dbo.PhienChoi p LEFT JOIN dbo.LuotSuDungBan l ON p.MaPhien=l.MaPhien AND l.GioKetThuc IS NULL WHERE p.TrangThai<>'DA_THANH_TOAN' ORDER BY p.GioMo DESC");}
        void XuLy(string state,object qty){Procedure("SpXuLyMon",P("MaCT",Required("MaCT")),P("MaNV",Db.NV),P("TrangThai",state),P("SoLuong",qty));}
    }
}
