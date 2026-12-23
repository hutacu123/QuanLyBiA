using System.Drawing;
using System.Windows.Forms;

namespace QuanLyQuanBiA
{
    public static class Theme
    {
        public static readonly Color Navy = Color.FromArgb(18, 37, 45);
        public static readonly Color Teal = Color.FromArgb(14, 115, 101);
        public static readonly Color Bg = Color.FromArgb(242, 246, 246);
        public static readonly Color Text = Color.FromArgb(25, 47, 54);
        public static readonly Color Muted = Color.FromArgb(86, 111, 116);
        public static Font Font(float size = 10f, bool bold = false) { return new Font("Segoe UI", size, bold ? FontStyle.Bold : FontStyle.Regular); }
        public static Label Label(string value, float size = 10, bool bold = false)
        { return new Label { Text = value, Font = Font(size, bold), ForeColor = Text, AutoSize = true, Margin = new Padding(0, 5, 0, 4) }; }
        public static Button Button(string value, bool primary = true)
        {
            var b = new Button { Text = value, Font = Font(10, true), AutoSize = true, Height = 36, Padding = new Padding(10, 4, 10, 4), FlatStyle = FlatStyle.Flat,
                BackColor = primary ? Teal : Color.White, ForeColor = primary ? Color.White : Text, Cursor = Cursors.Hand, Margin = new Padding(0, 0, 8, 8) };
            b.FlatAppearance.BorderColor = primary ? Teal : Color.FromArgb(200, 216, 216);
            return b;
        }
        public static DataGridView Grid()
        {
            var grid = new DataGridView { Dock = DockStyle.Fill, BackgroundColor = Color.White, BorderStyle = BorderStyle.None,
                RowHeadersVisible = false, AllowUserToAddRows = false, AllowUserToDeleteRows = false, ReadOnly = true, MultiSelect = false,
                SelectionMode = DataGridViewSelectionMode.FullRowSelect, AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.DisplayedCells,
                ColumnHeadersHeight = 35, EnableHeadersVisualStyles = false, Font = Font(9), RowTemplate = { Height = 31 } };
            grid.ColumnHeadersDefaultCellStyle.BackColor = Navy;
            grid.ColumnHeadersDefaultCellStyle.ForeColor = Color.White;
            grid.ColumnHeadersDefaultCellStyle.Font = Font(9, true);
            grid.AlternatingRowsDefaultCellStyle.BackColor = Bg;
            grid.DefaultCellStyle.SelectionBackColor = Color.FromArgb(206, 235, 228);
            grid.DefaultCellStyle.SelectionForeColor = Text;
            return grid;
        }
    }
}
