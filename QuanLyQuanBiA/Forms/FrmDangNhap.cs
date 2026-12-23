using System;
using System.Drawing;
using System.Windows.Forms;
namespace QuanLyQuanBiA
{
    public class FrmDangNhap : Form
    {
        TextBox txtServer, txtDatabase, txtUser, txtPassword;
        public FrmDangNhap()
        {
            Text = "Quản lý quán bi a | Đăng nhập"; StartPosition = FormStartPosition.CenterScreen;
            ClientSize = new Size(890, 540); MinimumSize = new Size(890, 540); BackColor = Theme.Bg; Font = Theme.Font();
            var brand = new Panel { Dock = DockStyle.Left, Width = 345, BackColor = Theme.Navy, Padding = new Padding(28) };
            var mark = Theme.Label("QUẢN LÝ QUÁN BI A", 20, true); mark.ForeColor = Color.White; mark.Location = new Point(26, 68);
            var info = Theme.Label("Bàn chơi · Dịch vụ · Ca làm", 13); info.ForeColor = Color.FromArgb(161, 206, 193); info.Location = new Point(26, 124);
            brand.Controls.Add(mark); brand.Controls.Add(info); Controls.Add(brand);
            var area = new Panel { Dock = DockStyle.Fill, BackColor = Theme.Bg };
            var card = new Panel { Location = new Point(36, 28), Size = new Size(460, 484), BackColor = Color.White };
            area.Controls.Add(card); Controls.Add(area); area.BringToFront();
            Label t = Theme.Label("Đăng nhập", 22, true); t.Location = new Point(32, 26); card.Controls.Add(t);
            txtServer = Input(card, "Máy chủ SQL Server", Db.Server, 79);
            txtDatabase = Input(card, "Cơ sở dữ liệu", Db.Database, 158);
            txtUser = Input(card, "Tên đăng nhập", "", 237);
            txtPassword = Input(card, "Mật khẩu", "", 316); txtPassword.UseSystemPasswordChar = true;
            var login = Theme.Button("Đăng nhập"); login.Location = new Point(32, 416); login.Size = new Size(396, 40); login.AutoSize = false;
            login.Click += (s,e) =>
            {
                if (txtUser.Text.Trim()=="" || txtPassword.Text=="") { MessageBox.Show("Nhập tên đăng nhập và mật khẩu."); return; }
                Db.Server=txtServer.Text.Trim(); Db.Database=txtDatabase.Text.Trim();
                try { if(Db.Login(txtUser.Text.Trim(),txtPassword.Text)) DialogResult=DialogResult.OK; else MessageBox.Show("Sai tài khoản hoặc mật khẩu, hoặc tài khoản đã bị ngừng."); }
                catch(Exception ex) { MessageBox.Show(ex.Message, "Không kết nối được hoặc lỗi đăng nhập"); }
            };
            card.Controls.Add(login); AcceptButton = login;
        }
        TextBox Input(Panel parent, string label, string value, int y)
        {
            var l=Theme.Label(label,10,true);l.Location=new Point(32,y);parent.Controls.Add(l);
            var t=new TextBox { Text=value, Location=new Point(32,y+27),Width=396,Font=Theme.Font(11) };parent.Controls.Add(t); return t;
        }
    }
}
