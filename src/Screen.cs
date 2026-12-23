using System; using System.Collections.Generic; using System.Data; using System.Drawing; using System.IO; using System.Windows.Forms;

// Form nhập liệu dùng chung. Trường: "Tên|Nhãn|kiểu"
// kiểu: t=chữ, p=mật khẩu, d=ngày giờ, b=có/không, id:XX=mã tự sinh, q:SQL=danh sách, l:A,B=lựa chọn
class Screen : Form {
  readonly Dictionary<string, Control> inputs = new Dictionary<string, Control>();
  readonly Dictionary<string, string> kinds = new Dictionary<string, string>();
  readonly DataGridView grid = new DataGridView { Dock = DockStyle.Fill, ReadOnly = true, AllowUserToAddRows = false,
    AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill, SelectionMode = DataGridViewSelectionMode.FullRowSelect };
  readonly string list;

  public Screen(string title, string list, string[] fields, params string[] actions) {
    Text = title; this.list = list; Size = new Size(1000, 600); Font = new Font("Segoe UI", 10);
    var side = new FlowLayoutPanel { Dock = DockStyle.Left, Width = 300, FlowDirection = FlowDirection.TopDown,
      WrapContents = false, AutoScroll = true, Padding = new Padding(10) };
    foreach (var f in fields) Add(side, f.Split(new[] { '|' }, 3));
    foreach (var a in actions) {             // "Nút|SQL"
      var x = a.Split(new[] { '|' }, 2);
      var b = new Button { Text = x[0], Width = 250, Height = 34 };
      b.Click += (s, e) => Run(x[1]); side.Controls.Add(b);
    }
    grid.CellClick += (s, e) => {
      if (e.RowIndex < 0) return;
      foreach (DataGridViewColumn c in grid.Columns)
        if (inputs.ContainsKey(c.Name) && kinds[c.Name] != "p") {
          var v = grid.Rows[e.RowIndex].Cells[c.Index].Value; var i = inputs[c.Name];
          if (i is ComboBox && kinds[c.Name].StartsWith("q:")) ((ComboBox)i).SelectedValue = v;
          else if (v != DBNull.Value) i.Text = Convert.ToString(v);
        }
    };
    Controls.Add(grid); Controls.Add(side);
    Load += (s, e) => Safe(Reload);
  }

  void Add(Control side, string[] f) {
    var kind = f.Length > 2 ? f[2] : "t"; Control c;
    if (kind.StartsWith("q:") || kind.StartsWith("l:")) c = new ComboBox { DropDownStyle = ComboBoxStyle.DropDownList };
    else if (kind == "d") c = new DateTimePicker { Format = DateTimePickerFormat.Custom, CustomFormat = "dd/MM/yyyy HH:mm" };
    else if (kind == "b") c = new CheckBox { Text = f[1] };
    else c = new TextBox { UseSystemPasswordChar = kind == "p" };
    if (kind.StartsWith("l:")) { ((ComboBox)c).Items.AddRange(kind.Substring(2).Split(',')); ((ComboBox)c).SelectedIndex = 0; }
    c.Width = 250; inputs[f[0]] = c; kinds[f[0]] = kind;
    if (kind != "b") side.Controls.Add(new Label { Text = f[1], AutoSize = true });
    side.Controls.Add(c);
  }

  void Reload() {
    foreach (var k in kinds) if (k.Value.StartsWith("q:")) {   // cột 1 = mã, cột 2 = tên hiển thị
      var box = (ComboBox)inputs[k.Key]; var old = box.SelectedValue; var t = Db.Query(k.Value.Substring(2));
      box.DisplayMember = t.Columns[1].ColumnName; box.ValueMember = t.Columns[0].ColumnName; box.DataSource = t;
      if (old != null) box.SelectedValue = old;
    }
    grid.DataSource = Db.Query(list);
  }

  Dictionary<string, object> Values(string sql) {
    var p = new Dictionary<string, object>();
    foreach (var i in inputs) {
      var kind = kinds[i.Key]; var c = i.Value; object v;
      if (c is CheckBox) v = ((CheckBox)c).Checked;
      else if (c is DateTimePicker) v = ((DateTimePicker)c).Value;
      else if (kind.StartsWith("q:")) v = ((ComboBox)c).SelectedValue;
      else if (kind.StartsWith("id:")) v = c.Text.Trim() != "" ? c.Text.Trim() : kind.Substring(3) + DateTime.Now.ToString("yyMMddHHmmss");
      else if (kind == "p") v = c.Text == "" || !sql.Contains("@" + i.Key) ? null : Password.Hash(c.Text);
      else v = c.Text.Trim() == "" ? null : c.Text.Trim();
      p[i.Key] = v;
    }
    return p;
  }

  void Run(string sql) {
    Safe(() => {
      if (sql == "CSV") Import();
      else {
        var r = Db.Query(sql, Values(sql));
        if (r.Rows.Count > 0) MessageBox.Show(string.Join("\n", Array.ConvertAll(r.Rows[0].ItemArray, Convert.ToString)), "Kết quả");
        else MessageBox.Show("Đã thực hiện.");
        foreach (var k in kinds) if (k.Value.StartsWith("id:")) inputs[k.Key].Text = "";
      }
      Reload();
    });
  }

  // Excel: Save As "CSV UTF-8", cột: MaDV,TenDV,DonVi,GiaBan (dòng đầu là tiêu đề)
  void Import() {
    using (var d = new OpenFileDialog { Filter = "CSV|*.csv" }) {
      if (d.ShowDialog() != DialogResult.OK) return;
      var lines = File.ReadAllLines(d.FileName); int n = 0;
      for (int i = 1; i < lines.Length; i++) {
        var a = lines[i].Split(lines[0].Contains(";") ? ';' : ',');
        if (a.Length < 4) continue;
        Db.Query("IF NOT EXISTS(SELECT 1 FROM DichVu WHERE MaDV=@a) INSERT DichVu(MaDV,TenDV,DonVi,GiaBan) VALUES(@a,@b,@c,@d)",
          new Dictionary<string, object> { { "a", a[0] }, { "b", a[1] }, { "c", a[2] }, { "d", decimal.Parse(a[3]) } });
        n++;
      }
      MessageBox.Show("Đã xử lý " + n + " dòng (mã trùng được bỏ qua).");
    }
  }

  static void Safe(Action a) {
    try { a(); } catch (Exception ex) { MessageBox.Show(ex.Message, "Lỗi", MessageBoxButtons.OK, MessageBoxIcon.Warning); }
  }
}
