# Hướng dẫn chạy AI-Web trên Railway
## 0. Push project lên github chỉ phần ai-web (push lên repo tên ai-web và chỉ chưá nội dung
folder ai-web không phải ai-web/ai-web)
## 1. Tạo tài khoản Railway

- Truy cập https://railway.app
- Đăng ký tài khoản ( dùng GitHub)
- Xác thực email
có thể deploy trực tiếp qua GitHub mà không cần CLI.

Làm theo hướng dẫn trên web để đăng nhập.

## 4. Tạo Database MySQL trên Railway

- Vào Railway Dashboard → New Project
- Thêm MySQL service

## 6. Cấu hình Environment Variables

Trong Railway Dashboard → Variables, CHỌN RAW_JSON (CHỌN ENV) copy nguyên si file .env với nội dụng của bạn đã sửa 

(Nhớ thay giá trị đúng không là working false)
```env 
APP_MODE=production
SECRET_KEY=your-secret-key-here-change-in-production
DATABASE_URL=mysql+pymysql://user:password@host:port/database
MYSQL_PUBLIC_URL=mysql+pymysql://user:password@host:port/database
RAILWAY_STORAGE_ACCESS_KEY=your_access_key
RAILWAY_STORAGE_SECRET_KEY=your_secret_key
RAILWAY_STORAGE_BUCKET=your_bucket_name
RAILWAY_STORAGE_ENDPOINT=https://storage.railway.app
AI_SERVER_URL=https://your-workspace--ai-server-fastapi-app.modal.run
```

**Lưu ý:**
- `AI_SERVER_URL`: URL của ai-server đã deploy trên Modal (bắt buộc) (Lấy bên ai-server sai AI k hoạt động )
- Database: Lấy từ Railway services đã tạo

## 7. Deploy lên Railway

### Cách 1: Deploy qua GitHub (Khuyến nghị)

- Kết nối GitHub repo với Railway
- Railway sẽ tự động detect
- Thêm  thiết lập add các variable liên kết với mysql (trong settings của cái này)
-Ấn deploy

### Connect mysql url vs phần mêm mysql workbench ở máy b rồi chạy script data.sql để sinh dữ liệu


### chạy 2 lệnh này

### pip install -r requirements.txt
### python run.py
### Vậy là xong

