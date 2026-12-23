using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Windows.Forms;

namespace QuanLyQuanBiA
{
    public class ScreenForm : Form
    {
        protected readonly DataGridView Grid = Theme.Grid();
        protected readonly Dictionary<string, Control> Inputs = new Dictionary<string, Control>();
        readonly FlowLayoutPanel fields = new FlowLayoutPanel { Dock = DockStyle.Top, AutoSize = true, WrapContents = true, Padding = new Padding(14, 8, 8, 5), BackColor = Color.White };
        readonly FlowLayoutPanel actions = new FlowLayoutPanel { Dock = DockStyle.Top, AutoSize = true, WrapContents = true, Padding = new Padding(14, 8, 8, 4), BackColor = Color.White };
        readonly Label note = Theme.Label("Chọn một dòng để điền các mã có trong biểu mẫu.", 9);
        readonly Panel formArea = new Panel { Dock = DockStyle.Top, Padding = new Padding(0, 0, 0, 7), BackColor = Theme.Bg, AutoScroll = true, Height = 240 };
        protected Func<DataTable> LoadData;
        protected ScreenForm(string title, string subtitle)
        {
            Text = title; Font = Theme.Font(); BackColor = Theme.Bg;
            AutoScaleMode = AutoScaleMode.Dpi;
            var header = new Panel { Dock = DockStyle.Top, Height = 74, Padding = new Padding(14, 8, 8, 6), BackColor = Theme.Bg };
            var titleLabel = Theme.Label(title, 19, true); titleLabel.Location = new Point(14, 8);
            var sub = Theme.Label(subtitle, 10); sub.Location = new Point(16, 46); sub.ForeColor = Theme.Muted;
            header.Controls.Add(titleLabel); header.Controls.Add(sub);
            var gridPanel = new Panel { Dock = DockStyle.Fill, Padding = new Padding(0, 8, 0, 0) };
            note.Dock = DockStyle.Bottom; note.Height = 24; note.AutoSize = false; note.ForeColor = Theme.Muted;
            gridPanel.Controls.Add(Grid); gridPanel.Controls.Add(note);
            formArea.Controls.Add(actions); formArea.Controls.Add(fields);
            Controls.Add(gridPanel); Controls.Add(formArea); Controls.Add(header);
            Grid.CellClick += (s, e) => { if (e.RowIndex >= 0) Fill(Grid.Rows[e.RowIndex]); };
            Resize += (s, e) => Adjust();
        }
        protected void Adjust() { formArea.Height = Math.Min(Math.Max(130, fields.PreferredSize.Height + actions.PreferredSize.Height + 14), Math.Max(160, ClientSize.Height / 2)); }
        protected void Init(Func<DataTable> query)
        {
            LoadData = query;
            AddAction("Làm mới", () => Reload(), false, false);
            Shown += (s, e) => { Adjust(); Reload(); };
        }
        protected void TextField(string key, string label, string value = "", bool secret = false, bool memo = false)
        {
            var box = new TextBox { Name = "txt" + key, Text = value, Width = 208, Height = memo ? 54 : 29, Multiline = memo, UseSystemPasswordChar = secret, Font = Theme.Font() };
            AddField(key, label, box, memo ? 83 : 57);
        }
        protected void Choice(string key, string label, params string[] values)
        {
            var c = new ComboBox { Name = "cbo" + key, Width = 208, DropDownStyle = ComboBoxStyle.DropDownList, Font = Theme.Font() };
            c.Items.AddRange(values); if (values.Length > 0) c.SelectedIndex = 0; AddField(key, label, c, 57);
        }
        protected void Number(string key, string label, decimal value = 0, decimal min = 0, decimal max = 1000000000)
        {
            var c = new NumericUpDown { Name = "num" + key, Width = 208, Minimum = min, Maximum = max, Value = value, ThousandsSeparator = true, Font = Theme.Font() };
            AddField(key, label, c, 57);
        }
        protected void DateField(string key, string label, DateTime value, bool time = false)
        {
            var c = new DateTimePicker { Name = "dtp" + key, Width = 208, Format = DateTimePickerFormat.Custom, CustomFormat = time ? "dd/MM/yyyy HH:mm" : "dd/MM/yyyy", Value = value };
            AddField(key, label, c, 57);
        }
        protected void Flag(string key, string label)
        {
            var c = new CheckBox { Text = label, AutoSize = true, Checked = false, Name = "chk" + key };
            AddField(key, "", c, 57);
        }
        void AddField(string key, string label, Control control, int height)
        {
            var cell = new Panel { Width = 223, Height = height, Margin = new Padding(0, 0, 6, 5) };
            var l = Theme.Label(label, 9, true); l.Location = new Point(0, 0);
            control.Location = new Point(0, 23); cell.Controls.Add(l); cell.Controls.Add(control);
            fields.Controls.Add(cell); Inputs.Add(key, control);
        }
        protected void AddAction(string title, Action action, bool primary = true, bool reload = true, bool adminOnly = false)
        {
            if (adminOnly && !Db.Admin) return;
            var btn = Theme.Button(title, primary);
            btn.Click += (s,e) => { try { if (adminOnly) Db.CanChuQuan(); action(); if (reload) { Reload(); } } catch(Exception ex) { ShowError(ex); } };
            actions.Controls.Add(btn);
        }
        protected string S(string key) { return Inputs[key].Text.Trim(); }
        protected string Required(string key) { string v = S(key); if (v.Length == 0) throw new ArgumentException("Vui lòng nhập " + key + "."); return v; }
        protected object Optional(string key) { string v = S(key); return v.Length == 0 ? null : (object)v; }
        protected decimal N(string key) { return ((NumericUpDown)Inputs[key]).Value; }
        protected DateTime D(string key) { return ((DateTimePicker)Inputs[key]).Value; }
        protected bool B(string key) { return ((CheckBox)Inputs[key]).Checked; }
        protected SqlParameter P(string name, object value) { return Db.P("@" + name, value); }
        protected void Procedure(string proc, params SqlParameter[] args) { Db.Proc(proc,args); }
        protected void Set(string key, object value)
        {
            if (!Inputs.ContainsKey(key)) return;
            var c = Inputs[key];
            if(value == null || value == DBNull.Value) { if(c is TextBox && !((TextBox)c).UseSystemPasswordChar) c.Text=""; return; }
            if(c is NumericUpDown) { var n=(NumericUpDown)c; decimal val; if(decimal.TryParse(value.ToString(),out val)) n.Value=Math.Max(n.Minimum,Math.Min(n.Maximum,val)); }
            else if(c is DateTimePicker) { DateTime val; if(DateTime.TryParse(value.ToString(),out val)) ((DateTimePicker)c).Value=val; }
            else if(c is ComboBox) { var x=(ComboBox)c; if(x.Items.Contains(value.ToString())) x.SelectedItem=value.ToString(); }
            else if(c is TextBox && !((TextBox)c).UseSystemPasswordChar) c.Text=value.ToString();
        }
        protected virtual void Fill(DataGridViewRow row)
        {
            foreach(DataGridViewCell cell in row.Cells) Set(cell.OwningColumn.DataPropertyName,cell.Value);
        }
        protected void Reload()
        {
            if (LoadData == null) return;
            try { Grid.DataSource = LoadData(); note.Text="Đã tải dữ liệu từ SQL Server."; }
            catch(Exception ex) { note.Text="Chưa tải được dữ liệu: " + ex.Message; ShowError(ex); }
        }
        protected void ShowResult(DataTable data) { Grid.DataSource = data; note.Text = "Đã tải kết quả."; }
        protected void ShowError(Exception ex) { MessageBox.Show(this, ex.Message, "Thông báo", MessageBoxButtons.OK, MessageBoxIcon.Information); }
        protected static DateTime Monday(DateTime d) { return d.Date.AddDays(-(((int)d.DayOfWeek+6)%7)); }
    }
}
