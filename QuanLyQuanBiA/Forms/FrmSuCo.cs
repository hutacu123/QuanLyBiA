namespace QuanLyQuanBiA
{
    public class FrmSuCo:ScreenForm
    {
        public FrmSuCo():base("Báo sự cố","Ghi nhận vấn đề trong ca làm; không bắt buộc gắn với bàn bi a.")
        {
            TextField("MaDK","Mã đăng ký ca"); TextField("MaBan","Mã bàn (nếu có)");TextField("NoiDung","Nội dung sự cố","",false,true);
            AddAction("Báo sự cố",()=>Procedure("SpBaoSuCo",P("MaSC",Db.MaMoi("SC")),P("MaDK",Required("MaDK")),P("MaNV",Db.NV),P("NoiDung",Required("NoiDung")),P("MaBan",Optional("MaBan"))));
            AddAction("Xem mã ca của tôi",()=>ShowResult(Db.Query("SELECT MaDK,MaCa,TrangThai,GioVao,GioRa FROM dbo.DangKyCa WHERE MaNV=@n ORDER BY ThoiDiemDK DESC",P("n",Db.NV))),false,false);
            Init(()=>Db.Query(@"SELECT s.MaSC,s.MaDK,s.MaBan,s.ThoiDiemBao,s.NoiDung,s.TrangThai,s.HuongXuLy,s.KetQua FROM dbo.SuCo s JOIN dbo.DangKyCa d ON s.MaDK=d.MaDK WHERE @a=1 OR d.MaNV=@n ORDER BY s.ThoiDiemBao DESC",P("a",Db.Admin),P("n",Db.NV)));
        }
    }
}
