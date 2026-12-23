using System;
namespace QuanLyQuanBiA
{
    public class FrmBan : ScreenForm
    {
        public FrmBan(Action<string> onOpened = null) : base("Sơ đồ bàn", "Chọn bàn trống để mở phiên chơi. Giá giờ được lấy từ danh mục.")
        {
            TextField("MaBan","Mã bàn"); 
            AddAction("Mở bàn",()=>{string id=Db.MaMoi("PC"); Procedure("SpMoBan",P("MaPhien",id),P("MaLuot",Db.MaMoi("L")),P("MaBan",Required("MaBan")),P("MaNV",Db.NV)); if(onOpened!=null) onOpened(id);});
            Init(()=>Db.Query(@"SELECT b.MaBan,b.TenBan,b.LoaiBan,b.GiaGio,b.TrangThai,l.MaPhien,l.GioBatDau FROM dbo.BanBiA b LEFT JOIN dbo.LuotSuDungBan l ON l.MaBan=b.MaBan AND l.GioKetThuc IS NULL ORDER BY b.MaBan"));
        }
    }
}
