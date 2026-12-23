using System;
namespace QuanLyQuanBiA
{
    public class FrmBaoCao:ScreenForm
    {
        public FrmBaoCao():base("Báo cáo doanh thu","Chọn khoảng ngày cần xem. Doanh thu lấy từ hóa đơn đã thanh toán.")
        {
            DateField("TuNgay","Từ ngày",new DateTime(DateTime.Today.Year,DateTime.Today.Month,1)); DateField("DenNgay","Đến ngày",DateTime.Today);
            AddAction("Tổng hợp",()=>{Db.CanChuQuan();ShowResult(Db.Proc("SpBaoCaoDoanhThu",P("TuNgay",D("TuNgay").Date),P("DenNgay",D("DenNgay").Date),P("MaQL",Db.NV)));},true,false,true);
            AddAction("Chi tiết theo ngày",()=>ShowResult(Report()),false,false,true);
            Init(Report);
        }
        System.Data.DataTable Report(){Db.CanChuQuan();return Db.Query("SELECT * FROM dbo.VwDoanhThuNgay WHERE Ngay>=@a AND Ngay<=@b ORDER BY Ngay DESC",P("a",D("TuNgay").Date),P("b",D("DenNgay").Date));}
    }
}
