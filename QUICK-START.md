# 🚀 HƯỚNG DẪN TỪNG BƯỚC – Chạy Ngay (Quick Start)

## ⏱️ Thời gian ước tính: 15-20 phút

---

## BƯỚC 1 – Cài GitLab Runner (5 phút)

Mở **PowerShell với quyền Administrator**:

```powershell
# Cho phép chạy script PowerShell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Chạy script cài đặt
cd "D:\active-projects\Training Multi Agent\GitLab CI-CD - GitLab Runner"
.\install-gitlab-runner.ps1
```

✅ Kết quả mong đợi: `Service đang chạy!`

---

## BƯỚC 2 – Lấy Registration Token từ GitLab (2 phút)

1. Đăng nhập [gitlab.com](https://gitlab.com)
2. Chọn project của bạn (hoặc tạo project mới)
3. Vào: **Settings** → **CI/CD** → **Runners**
4. Expand **"Specific runners"**
5. Copy **Registration token** (dạng: `GR1348941xxxxxxxxxx`)

---

## BƯỚC 3 – Đăng ký Runner (3 phút)

```powershell
# Vẫn trong PowerShell Admin
.\register-runner.ps1
```

Điền thông tin theo prompt:
- **URL**: `https://gitlab.com`
- **Token**: token vừa copy ở bước 2
- **Description**: `my-laptop-runner`
- **Tags**: `my-laptop,windows,local`
- **Executor**: `shell`

✅ Kết quả: Runner hiện màu **xanh lá** trong GitLab → Settings → CI/CD → Runners

---

## BƯỚC 4 – Tạo file .gitlab-ci.yml trong repo (5 phút)

Copy file ví dụ vào root repo của bạn:

```powershell
# Ví dụ: copy basic pipeline
Copy-Item "examples\basic\.gitlab-ci.yml" -Destination "D:\your-repo\.gitlab-ci.yml"

# Hoặc Python pipeline
Copy-Item "examples\python\.gitlab-ci.yml" -Destination "D:\your-repo\.gitlab-ci.yml"
```

**Quan trọng:** Đảm bảo file có tag `my-laptop`:
```yaml
tags:
  - my-laptop
```

---

## BƯỚC 5 – Push và xem pipeline chạy (2 phút)

```bash
cd D:\your-repo
git add .gitlab-ci.yml
git commit -m "feat: add GitLab CI/CD pipeline"
git push
```

Vào GitLab → **CI/CD** → **Pipelines** để xem pipeline chạy trực tiếp! 🎉

---

## Kiểm tra Runner bất cứ lúc nào

```powershell
.\manage-runner.ps1 -Action status    # Xem status
.\manage-runner.ps1 -Action logs      # Xem logs
.\manage-runner.ps1 -Action restart   # Restart
.\manage-runner.ps1 -Action verify    # Kiểm tra kết nối
```

---

## ⚠️ Nếu gặp lỗi

| Triệu chứng | Giải pháp |
|-------------|-----------|
| Job stuck ở "pending" | Kiểm tra tag trong .gitlab-ci.yml khớp với runner |
| "This job is stuck" | Bật "Run untagged jobs" trong GitLab runner settings |
| Runner offline | Chạy `.\manage-runner.ps1 -Action start` |
| Download thất bại | Kiểm tra kết nối internet, thử lại |
| Permission denied | Chạy PowerShell với quyền Administrator |
