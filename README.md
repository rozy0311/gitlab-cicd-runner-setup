# 🚀 GitLab CI/CD + GitLab Runner – Setup Guide (Windows Laptop)

## Kiến trúc tổng quan

```
Claude / GitLab Duo Agent / You
        ↓
  Push code / .gitlab-ci.yml → GitLab Repo
        ↓
  GitLab Pipeline tự trigger
        ↓
  GitLab Runner (cài trên laptop) nhận job
        ↓
  Laptop chạy script / test / build / deploy
```

---

## Mục lục

1. [Yêu cầu trước khi bắt đầu](#1-yêu-cầu)
2. [Cài GitLab Runner trên Windows](#2-cài-gitlab-runner)
3. [Đăng ký Runner với GitLab](#3-đăng-ký-runner)
4. [Cấu hình config.toml](#4-cấu-hình)
5. [Tạo .gitlab-ci.yml cho repo](#5-gitlab-ci-yml)
6. [Bảo mật – Những việc PHẢI làm](#6-bảo-mật)
7. [Chạy thử pipeline](#7-chạy-thử)
8. [Troubleshooting](#8-troubleshooting)

---

## 1. Yêu cầu

- Windows 10/11 (64-bit)
- Tài khoản GitLab (gitlab.com hoặc self-hosted)
- Đã có ít nhất 1 GitLab project/repo
- PowerShell 5.1+ (có sẵn trên Windows 10/11)

---

## 2. Cài GitLab Runner

**Chạy file:** `install-gitlab-runner.ps1`

```powershell
# Chạy PowerShell với quyền Administrator
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
.\install-gitlab-runner.ps1
```

Hoặc cài thủ công:

```powershell
# Tạo thư mục cài đặt
New-Item -ItemType Directory -Force -Path "C:\GitLab-Runner"
cd C:\GitLab-Runner

# Download runner binary
Invoke-WebRequest -Uri "https://gitlab-runner-downloads.s3.amazonaws.com/latest/binaries/gitlab-runner-windows-amd64.exe" -OutFile "gitlab-runner.exe"

# Cài dưới dạng Windows Service
.\gitlab-runner.exe install
.\gitlab-runner.exe start
```

---

## 3. Đăng ký Runner

### Lấy Registration Token
1. Vào GitLab project → **Settings** → **CI/CD** → **Runners**
2. Expand **Specific runners**
3. Copy **Registration token**

### Chạy đăng ký
```powershell
cd C:\GitLab-Runner
.\gitlab-runner.exe register
```

Điền theo prompt:
```
Enter the GitLab instance URL: https://gitlab.com
Enter the registration token: <TOKEN_CỦA_BẠN>
Enter a description for the runner: my-laptop-runner
Enter tags for the runner: my-laptop,windows,local
Enter optional maintenance note: 
Enter an executor: shell
```

> ⚠️ **Dùng tag `my-laptop`** để chỉ job nào có tag đó mới chạy trên máy bạn.

---

## 4. Cấu hình

File config được tạo tự động tại: `C:\GitLab-Runner\config.toml`

Xem file mẫu: `config.toml.example`

---

## 5. GitLab CI YML

Xem các ví dụ trong thư mục `examples/`:
- `basic/.gitlab-ci.yml` – Pipeline cơ bản
- `nodejs/.gitlab-ci.yml` – Node.js project
- `python/.gitlab-ci.yml` – Python project
- `ai-agent/.gitlab-ci.yml` – AI Agent pipeline (Claude/GPT trigger)

---

## 6. Bảo mật

| Việc | Nên | Không nên |
|------|-----|-----------|
| Executor | Docker / VM | Shell trực tiếp trên user chính |
| User chạy runner | User riêng `gitlab-runner` | Admin / user cá nhân |
| Job nhạy cảm | `when: manual` | Auto-trigger không kiểm soát |
| Secrets | GitLab CI/CD Variables (masked) | Hardcode trong .gitlab-ci.yml |
| Branch | Protected branches | Cho phép mọi branch trigger |

---

## 7. Chạy thử

```powershell
# Kiểm tra runner đang chạy
C:\GitLab-Runner\gitlab-runner.exe status

# Xem log
C:\GitLab-Runner\gitlab-runner.exe --log-level debug run

# Verify registration
C:\GitLab-Runner\gitlab-runner.exe verify
```

---

## 8. Troubleshooting

| Lỗi | Nguyên nhân | Giải pháp |
|-----|-------------|-----------|
| Runner offline | Service chưa start | `gitlab-runner.exe start` |
| Job pending mãi | Tag không khớp | Kiểm tra tag trong .gitlab-ci.yml vs runner |
| Permission denied | User không có quyền | Chạy lại register với user đúng |
| SSL error | Certificate issue | Thêm `--tls-ca-file` khi register |

---

## Tài liệu tham khảo

- [GitLab Runner Docs](https://docs.gitlab.com/runner/)
- [Shell Executor](https://docs.gitlab.com/runner/executors/shell/)
- [CI/CD Variables](https://docs.gitlab.com/ee/ci/variables/)
- [Protected Runners](https://docs.gitlab.com/ee/ci/runners/configure_runners.html)
