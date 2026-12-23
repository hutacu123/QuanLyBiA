# Sinh lệnh SQL đặt lại mật khẩu cho 3 tài khoản mẫu: python mat_khau_demo.py
import hashlib, os, base64, getpass
pw = getpass.getpass("Mật khẩu mới: ").encode()
for u in ("chuquan", "nv01", "nv02"):
    s = os.urandom(16); h = hashlib.pbkdf2_hmac("sha256", pw, s, 600000)
    print(f"UPDATE TaiKhoan SET MatKhauBam='PBKDF2-SHA256$600000${base64.b64encode(s).decode()}${base64.b64encode(h).decode()}' WHERE TenDangNhap='{u}';")
