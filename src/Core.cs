using System; using System.Collections.Generic; using System.Configuration; using System.Data;
using System.Data.SqlClient; using System.Security.Cryptography;

static class Db {
  public static string Me = "", Role = "";
  public static DataTable Query(string sql, Dictionary<string, object> p = null) {
    using (var c = new SqlConnection(ConfigurationManager.ConnectionStrings["db"].ConnectionString))
    using (var cmd = new SqlCommand(sql, c)) {
      cmd.Parameters.AddWithValue("@me", Me);
      if (p != null) foreach (var x in p) cmd.Parameters.AddWithValue("@" + x.Key, x.Value ?? DBNull.Value);
      var t = new DataTable(); new SqlDataAdapter(cmd).Fill(t); return t;
    }
  }
}
static class Password {
  static byte[] Derive(string pw, byte[] salt, int n) {
    using (var k = new Rfc2898DeriveBytes(pw, salt, n, HashAlgorithmName.SHA256)) return k.GetBytes(32);
  }
  public static string Hash(string pw) {
    var salt = new byte[16]; using (var r = RandomNumberGenerator.Create()) r.GetBytes(salt);
    return "PBKDF2-SHA256$600000$" + Convert.ToBase64String(salt) + "$" + Convert.ToBase64String(Derive(pw, salt, 600000));
  }
  public static bool Verify(string pw, string stored) {
    var a = stored.Split('$'); if (a.Length != 4) return false;
    return Convert.ToBase64String(Derive(pw, Convert.FromBase64String(a[2]), int.Parse(a[1]))) == a[3];
  }
}
