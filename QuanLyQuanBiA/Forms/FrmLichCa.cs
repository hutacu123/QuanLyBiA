using System;
namespace QuanLyQuanBiA
{
    public class FrmLichCa : ScreenForm
    {
        public FrmLichCa():base("Lịch và đăng ký ca","Ca sáng 08–14h · chiều 14–19h · tối 19–23h. Đăng ký lại theo tuần.")
        {
            DateField("ThuHai","Thứ Hai của tuần",Monday(DateTime.Today.AddDays(7)));
            TextField("MaCa","Mã ca");
            if(!Db.Admin) TextField("MaDK","Mã đăng ký (khi hủy)");
            if(Db.Admin){DateField("NgayCa","Ngày làm",Monday(DateTime.Today.AddDays(7))); Choice("LoaiCa","Ca làm","Sáng","Chiều","Tối");Number("SoNguoiCan","Số người cần",2,1,20);}
            AddAction("Xem lịch tuần",()=>ShowResult(LoadWeek()),false,false);
            if(!Db.Admin) {
            AddAction("Đăng ký ca",()=>Procedure("SpDangKyCa",P("MaDK",Db.MaMoi("DK")),P("MaCa",Required("MaCa")),P("MaNV",Db.NV)));
            AddAction("Ca đã đăng ký",()=>ShowResult(Db.Query("SELECT MaDK,MaCa,ThoiDiemDK,TrangThai,ThoiDiemDuyet,LyDoDuyetHuy FROM dbo.DangKyCa WHERE MaNV=@n ORDER BY ThoiDiemDK DESC",P("n",Db.NV))),false,false);
            AddAction("Hủy đăng ký",()=>Procedure("SpHuyDangKy",P("MaDK",Required("MaDK")),P("MaNV",Db.NV)),false);
            }
            AddAction("Tạo ca",()=>{var day=D("NgayCa").Date;var type=S("LoaiCa");int start=type=="Sáng"?8:type=="Chiều"?14:19;int end=type=="Sáng"?14:type=="Chiều"?19:23;Procedure("SpTaoCa",P("MaCa",S("MaCa")==""?Db.MaMoi("CA"):S("MaCa")),P("BatDau",day.AddHours(start)),P("KetThuc",day.AddHours(end)),P("SoNguoiCan",(int)N("SoNguoiCan")),P("MaQL",Db.NV));},true,true,true);
            AddAction("Mở lịch tuần",()=>Procedure("SpMoLichTuan",P("ThuHai",D("ThuHai").Date),P("MaQL",Db.NV)),false,true,true);
            AddAction("Chốt lịch tuần",()=>Procedure("SpChotLichTuan",P("ThuHai",D("ThuHai").Date),P("MaQL",Db.NV)),true,true,true);
            Init(LoadWeek);
        }
        System.Data.DataTable LoadWeek(){var m=Monday(D("ThuHai"));return Db.Query("SELECT MaCa,BatDau,KetThuc,SoNguoiCan,SoDaDuyet,TrangThai,MoDangKy,HanDangKy,HanChot FROM dbo.VwLichCa WHERE BatDau>=@m AND BatDau<DATEADD(day,7,@m) ORDER BY BatDau",P("m",m));}
    }
}
