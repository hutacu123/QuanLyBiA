namespace QuanLyQuanBiA
{
    public class FrmChamCong:ScreenForm
    {
        public FrmChamCong():base("Chấm công và bàn giao","Giờ vào và ra lấy tự động từ SQL Server; đi muộn, về sớm cần ghi lý do.")
        {
            TextField("MaDK","Mã đăng ký ca"); TextField("LyDo","Lý do bất thường","",false,true);TextField("BanGiao","Nội dung bàn giao","",false,true);
            AddAction("Chấm công vào",()=>Procedure("SpChamCongVao",P("MaDK",Required("MaDK")),P("MaNV",Db.NV),P("LyDo",Optional("LyDo"))));
            AddAction("Chấm công ra",()=>Procedure("SpChamCongRa",P("MaDK",Required("MaDK")),P("MaNV",Db.NV),P("BanGiao",Required("BanGiao")),P("LyDo",Optional("LyDo"))));
            Init(()=>Db.Query("SELECT * FROM dbo.VwChamCong WHERE MaNV=@n ORDER BY BatDau DESC",P("n",Db.NV)));
        }
    }
}
