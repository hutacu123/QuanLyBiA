using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Security.Cryptography;

namespace QuanLyQuanBiA
{
    public sealed class NguoiDung
    {
        public string MaNV, HoTen, VaiTro;
        public bool LaChuQuan { get { return VaiTro == "CHU_QUAN"; } }
    }

    public static class Db
    {
        public static string Server = ConfigurationManager.AppSettings["Server"] ?? @".\SQLEXPRESS";
        public static string Database = ConfigurationManager.AppSettings["Database"] ?? "QuanLyQuanBiAHoanChinh";
        public static NguoiDung User;
        public static string NV { get { return User == null ? "" : User.MaNV; } }
        public static bool Admin { get { return User != null && User.LaChuQuan; } }
        public static void CanChuQuan() { if (!Admin) throw new InvalidOperationException("Chức năng dành cho chủ quán."); }
        public static string MaMoi(string prefix) { return prefix + Guid.NewGuid().ToString("N").Substring(0, 16).ToUpperInvariant(); }

        static SqlConnection Open()
        {
            var cs = new SqlConnectionStringBuilder { DataSource = Server, InitialCatalog = Database,
                IntegratedSecurity = true, TrustServerCertificate = true, ConnectTimeout = 8 };
            var cn = new SqlConnection(cs.ConnectionString);
            cn.Open();
            return cn;
        }
        public static SqlParameter P(string name, object value)
        {
            if (value == null) return new SqlParameter(name, DBNull.Value);
            return new SqlParameter(name, value);
        }
        static DataTable Run(string sql, CommandType type, SqlParameter[] parameters)
        {
            using (var cn = Open())
            using (var cmd = new SqlCommand(sql, cn))
            using (var adapter = new SqlDataAdapter(cmd))
            {
                cmd.CommandType = type;
                cmd.CommandTimeout = 30;
                cmd.Parameters.AddRange(parameters);
                var dt = new DataTable();
                adapter.Fill(dt);
                return dt;
            }
        }
        public static DataTable Query(string sql, params SqlParameter[] parameters) { return Run(sql, CommandType.Text, parameters); }
        public static DataTable Proc(string name, params SqlParameter[] parameters) { return Run("dbo." + name, CommandType.StoredProcedure, parameters); }
        public static int Execute(string sql, params SqlParameter[] parameters)
        {
            using (var cn = Open()) using (var cmd = new SqlCommand(sql, cn))
            { cmd.Parameters.AddRange(parameters); return cmd.ExecuteNonQuery(); }
        }
        public static bool Login(string username, string password)
        {
            var dt = Query(@"SELECT n.MaNV,n.HoTen,n.VaiTro,n.MatKhauBam
FROM dbo.NhanVien n
WHERE n.TenDangNhap=@u AND n.TrangThaiTaiKhoan='HOAT_DONG' AND n.TrangThai='HOAT_DONG'", P("@u", username));
            if (dt.Rows.Count != 1 || !Verify(password, dt.Rows[0]["MatKhauBam"].ToString())) return false;
            var r = dt.Rows[0];
            User = new NguoiDung { MaNV = r["MaNV"].ToString(), HoTen = r["HoTen"].ToString(), VaiTro = r["VaiTro"].ToString() };
            return true;
        }
        static bool Verify(string password, string encoded)
        {
            try
            {
                string[] data = encoded.Split('$');
                if (data.Length != 4 || data[0] != "PBKDF2-SHA256") return false;
                int rounds = int.Parse(data[1]);
                if (rounds < 10000 || rounds > 2000000) return false;
                var salt = Convert.FromBase64String(data[2]); var expected = Convert.FromBase64String(data[3]);
                byte[] actual;
                using (var k = new Rfc2898DeriveBytes(password, salt, rounds, HashAlgorithmName.SHA256)) actual = k.GetBytes(expected.Length);
                int diff = actual.Length ^ expected.Length;
                for (int i = 0; i < actual.Length && i < expected.Length; i++) diff |= actual[i] ^ expected[i];
                return diff == 0;
            }
            catch (FormatException) { return false; }
            catch (ArgumentException) { return false; }
        }
        public static string Hash(string password)
        {
            if (password.Length < 8) throw new ArgumentException("Mật khẩu phải có ít nhất 8 ký tự.");
            var salt = new byte[16]; using (var rng = RandomNumberGenerator.Create()) rng.GetBytes(salt);
            byte[] key; using (var k = new Rfc2898DeriveBytes(password, salt, 600000, HashAlgorithmName.SHA256)) key = k.GetBytes(32);
            return "PBKDF2-SHA256$600000$" + Convert.ToBase64String(salt) + "$" + Convert.ToBase64String(key);
        }
    }
}
