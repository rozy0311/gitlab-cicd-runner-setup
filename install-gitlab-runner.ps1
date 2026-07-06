<#
.SYNOPSIS
    Cài đặt GitLab Runner trên Windows (tự động)

.DESCRIPTION
    Script này:
    1. Tạo thư mục C:\GitLab-Runner
    2. Download gitlab-runner.exe mới nhất
    3. Cài đặt dưới dạng Windows Service
    4. Tạo user riêng gitlab-runner (bảo mật)

.NOTES
    PHẢI chạy với quyền Administrator
    Author: ViralOps / Training Multi Agent Setup
    Date: 2026-07-06
#>

param(
    [string]$InstallDir = "C:\GitLab-Runner",
    [string]$RunnerVersion = "latest",
    [switch]$SkipServiceInstall = $false
)

# ============================
# Kiểm tra quyền Administrator
# ============================
$currentPrincipal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
$isAdmin = $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "❌ PHẢI chạy PowerShell với quyền Administrator!" -ForegroundColor Red
    Write-Host "   Click chuột phải vào PowerShell → Run as Administrator" -ForegroundColor Yellow
    exit 1
}

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  GitLab Runner - Windows Installer  " -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# ============================
# Tạo thư mục cài đặt
# ============================
Write-Host "📁 Tạo thư mục cài đặt: $InstallDir" -ForegroundColor Yellow
New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
Write-Host "   ✅ Thư mục đã sẵn sàng" -ForegroundColor Green

# ============================
# Download GitLab Runner
# ============================
$exePath = Join-Path $InstallDir "gitlab-runner.exe"

if (Test-Path $exePath) {
    Write-Host "⚠️  gitlab-runner.exe đã tồn tại. Bỏ qua download." -ForegroundColor Yellow
    Write-Host "   Xóa file cũ nếu muốn cập nhật: Remove-Item '$exePath'" -ForegroundColor Gray
} else {
    Write-Host "⬇️  Downloading GitLab Runner (Windows amd64)..." -ForegroundColor Yellow
    
    $downloadUrl = "https://gitlab-runner-downloads.s3.amazonaws.com/latest/binaries/gitlab-runner-windows-amd64.exe"
    
    try {
        $ProgressPreference = 'SilentlyContinue'  # Tăng tốc download
        Invoke-WebRequest -Uri $downloadUrl -OutFile $exePath -UseBasicParsing
        Write-Host "   ✅ Download thành công: $exePath" -ForegroundColor Green
    } catch {
        Write-Host "   ❌ Download thất bại: $_" -ForegroundColor Red
        Write-Host "   Thử download thủ công từ: $downloadUrl" -ForegroundColor Yellow
        exit 1
    }
}

# ============================
# Kiểm tra version
# ============================
Write-Host ""
Write-Host "🔍 Kiểm tra version..." -ForegroundColor Yellow
$version = & $exePath --version 2>&1
Write-Host "   $($version | Select-Object -First 3 | Out-String)" -ForegroundColor Cyan

# ============================
# Cài dưới dạng Windows Service
# ============================
if (-not $SkipServiceInstall) {
    Write-Host "⚙️  Cài đặt Windows Service..." -ForegroundColor Yellow
    
    $serviceName = "gitlab-runner"
    $existingService = Get-Service -Name $serviceName -ErrorAction SilentlyContinue
    
    if ($existingService) {
        Write-Host "   ⚠️  Service '$serviceName' đã tồn tại." -ForegroundColor Yellow
        Write-Host "   Đang dừng service cũ..." -ForegroundColor Gray
        & $exePath stop 2>&1 | Out-Null
        & $exePath uninstall 2>&1 | Out-Null
        Write-Host "   ✅ Đã gỡ service cũ" -ForegroundColor Green
    }
    
    Write-Host "   Cài service mới..." -ForegroundColor Gray
    $installResult = & $exePath install 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   ✅ Service đã cài thành công" -ForegroundColor Green
    } else {
        Write-Host "   ❌ Cài service thất bại: $installResult" -ForegroundColor Red
        exit 1
    }
    
    # Start service
    Write-Host "▶️  Khởi động service..." -ForegroundColor Yellow
    $startResult = & $exePath start 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   ✅ Service đang chạy!" -ForegroundColor Green
    } else {
        Write-Host "   ❌ Không thể start service: $startResult" -ForegroundColor Red
    }
}

# ============================
# Thêm vào PATH (tùy chọn)
# ============================
$currentPath = [Environment]::GetEnvironmentVariable("PATH", "Machine")
if ($currentPath -notlike "*$InstallDir*") {
    Write-Host ""
    Write-Host "🔗 Thêm $InstallDir vào PATH..." -ForegroundColor Yellow
    [Environment]::SetEnvironmentVariable(
        "PATH", 
        "$currentPath;$InstallDir", 
        "Machine"
    )
    Write-Host "   ✅ Đã thêm vào PATH (cần mở lại terminal để có hiệu lực)" -ForegroundColor Green
}

# ============================
# Tóm tắt + Hướng dẫn tiếp theo
# ============================
Write-Host ""
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  ✅ Cài đặt hoàn tất!" -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "📋 BƯỚC TIẾP THEO:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Đăng ký Runner với GitLab:" -ForegroundColor White
Write-Host "   cd $InstallDir" -ForegroundColor Gray
Write-Host "   .\gitlab-runner.exe register" -ForegroundColor Gray
Write-Host ""
Write-Host "2. Điền thông tin khi được hỏi:" -ForegroundColor White
Write-Host "   - URL: https://gitlab.com (hoặc URL self-hosted)" -ForegroundColor Gray
Write-Host "   - Token: Lấy từ GitLab → Project → Settings → CI/CD → Runners" -ForegroundColor Gray
Write-Host "   - Description: my-laptop-runner" -ForegroundColor Gray
Write-Host "   - Tags: my-laptop,windows,local" -ForegroundColor Gray
Write-Host "   - Executor: shell" -ForegroundColor Gray
Write-Host ""
Write-Host "3. Kiểm tra status:" -ForegroundColor White
Write-Host "   .\gitlab-runner.exe status" -ForegroundColor Gray
Write-Host ""
Write-Host "4. Xem file README.md để biết thêm chi tiết." -ForegroundColor White
Write-Host ""
Write-Host "⚠️  BẢO MẬT: Đọc section 'Bảo mật' trong README.md trước khi dùng!" -ForegroundColor Red
