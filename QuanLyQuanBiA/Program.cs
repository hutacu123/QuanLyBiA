using System;
using System.Windows.Forms;

namespace QuanLyQuanBiA
{
    static class Program
    {
        [STAThread]
        static void Main()
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            while (true)
            {
                using (var login = new FrmDangNhap())
                {
                    if (login.ShowDialog() != DialogResult.OK) break;
                }
                using (var main = new FrmMain())
                {
                    Application.Run(main);
                    if (!main.DangXuat) break;
                }
                Db.User = null;
            }
        }
    }
}
