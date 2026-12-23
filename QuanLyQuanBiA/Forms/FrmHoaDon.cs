using System;
namespace QuanLyQuanBiA
{
    public class FrmHoaDon : ScreenForm
    {
        public FrmHoaDon(string maHD = "", Action onPaid = null):base("Hóa đơn","Chọn hóa đơn chờ thanh toán, kiểm tra số tiền rồi xác nhận đã thu.")
        {
            TextField("MaHD","Mã hóa đơn",maHD); Choice("PhuongThuc","Phương thức","TIEN_MAT","CHUYEN_KHOAN");Number("TongTien","Số tiền đã thu",0,0,99999999999m);
            AddAction("Xác nhận thanh toán",()=>{Procedure("SpThanhToan",P("MaHD",Required("MaHD")),P("MaNV",Db.NV),P("PhuongThuc",S("PhuongThuc")),P("SoTienDaThu",N("TongTien")));if(onPaid!=null) onPaid();});
            Init(()=>Db.Query("SELECT MaHD,MaPhien,TienGio,TienDichVu,TongTien,PhuongThuc,GioThanhToan,TrangThai FROM dbo.HoaDon ORDER BY CASE WHEN TrangThai='CHO_THANH_TOAN' THEN 0 ELSE 1 END,GioThanhToan DESC"));
            if(!string.IsNullOrEmpty(maHD)) Shown+=(s,e)=>{ foreach(System.Windows.Forms.DataGridViewRow row in Grid.Rows) if(Convert.ToString(row.Cells["MaHD"].Value)==maHD) {row.Selected=true; Fill(row);break;} };
        }
    }
}
