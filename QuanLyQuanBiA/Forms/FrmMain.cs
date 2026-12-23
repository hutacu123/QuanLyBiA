using System;
using System.Drawing;
using System.Collections.Generic;
using System.Windows.Forms;
namespace QuanLyQuanBiA
{
    public class FrmMain : Form
    {
        readonly Panel host = new Panel { Dock = DockStyle.Fill, BackColor = Theme.Bg, Padding = new Padding(18) };
        Form active;
        FlowLayoutPanel menu;
        Button selected;
        readonly Dictionary<string,Button> menuButtons = new Dictionary<string,Button>();
        public bool DangXuat { get; private set; }
        public FrmMain()
        {
            Text="Quản lý quán bi a"; StartPosition=FormStartPosition.CenterScreen;
            ClientSize=new Size(1320,840); MinimumSize=new Size(1100,700); WindowState=FormWindowState.Maximized;
            Font=Theme.Font(); BackColor=Theme.Bg;
            var sidebar=new Panel{Dock=DockStyle.Left,Width=228,BackColor=Theme.Navy};
            var brand=new Panel{Dock=DockStyle.Top,Height=86,Padding=new Padding(16)};
            var name=Theme.Label("QUẢN LÝ BI A",16,true);name.ForeColor=Color.White;name.Location=new Point(18,24);brand.Controls.Add(name);
            menu=new FlowLayoutPanel{Dock=DockStyle.Fill,FlowDirection=FlowDirection.TopDown,WrapContents=false,AutoScroll=true,Padding=new Padding(12,5,12,5)};
            sidebar.Controls.Add(menu);sidebar.Controls.Add(brand);
            var top=new Panel{Dock=DockStyle.Top,Height=61,BackColor=Color.White,Padding=new Padding(13,13,13,8)};
            var who=Theme.Label((Db.User==null?"":Db.User.HoTen)+"  |  "+(Db.Admin?"Chủ quán":"Nhân viên"),11,true);
            who.Dock=DockStyle.Left; top.Controls.Add(who);
            var outBtn=Theme.Button("Đăng xuất",false);outBtn.Dock=DockStyle.Right;outBtn.Click+=(s,e)=>{DangXuat=true;Close();};top.Controls.Add(outBtn);
            Controls.Add(host); Controls.Add(top); Controls.Add(sidebar);
            Add("Sơ đồ bàn",()=>CreateBan());
            Add("Phiên chơi",()=>CreatePhien());
            Add("Hóa đơn",()=>CreateHoaDon());
            if(Db.Admin) Add("Danh mục / nhân viên",()=>new FrmDanhMuc());
            Add("Lịch và đăng ký ca",()=>new FrmLichCa());
            if(!Db.Admin) { Add("Chấm công / bàn giao",()=>new FrmChamCong()); Add("Báo sự cố",()=>new FrmSuCo()); }
            if(Db.Admin) { Add("Duyệt ca / xử lý",()=>new FrmDuyet());Add("Báo cáo doanh thu",()=>new FrmBaoCao()); }
            Shown+=(s,e)=>{if(menu.Controls.Count>0)((Button)menu.Controls[0]).PerformClick();};
        }
        FrmBan CreateBan() { return new FrmBan(id => Go("Phiên chơi", () => CreatePhien(id))); }
        FrmPhienChoi CreatePhien(string id = "") { return new FrmPhienChoi(id, hd => Go("Hóa đơn", () => CreateHoaDon(hd))); }
        FrmHoaDon CreateHoaDon(string id = "") { return new FrmHoaDon(id, () => Go("Sơ đồ bàn", () => CreateBan())); }
        void Go(string label, Func<Form> form)
        {
            BeginInvoke(new Action(() => {
                if(IsDisposed) return;
                if(selected!=null) selected.BackColor=Theme.Navy;
                selected=menuButtons[label]; selected.BackColor=Theme.Teal;
                Open(form());
            }));
        }
        void Add(string label,Func<Form> factory)
        {
            var b=new Button{Text=label, Width=202, Height=44, TextAlign=ContentAlignment.MiddleLeft, Padding=new Padding(13,0,0,0), Font=Theme.Font(10,true), FlatStyle=FlatStyle.Flat, BackColor=Theme.Navy, ForeColor=Color.White, Margin=new Padding(0,0,0,5), Cursor=Cursors.Hand};
            b.FlatAppearance.BorderSize=0;
            b.Click+=(s,e)=>{ if(selected!=null)selected.BackColor=Theme.Navy;selected=b;b.BackColor=Theme.Teal;Open(factory());};
            menu.Controls.Add(b); menuButtons[label]=b;
        }
        void Open(Form frm)
        {
            if(active!=null){active.Close();active.Dispose();}
            active=frm;host.Controls.Clear();frm.TopLevel=false;frm.FormBorderStyle=FormBorderStyle.None;frm.Dock=DockStyle.Fill;host.Controls.Add(frm);frm.Show();
        }
    }
}
