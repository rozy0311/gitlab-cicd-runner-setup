<#
.SYNOPSIS
    Đăng ký GitLab Runner với GitLab project (interactive)

.DESCRIPTION
    Script hướng dẫn từng bước đăng ký runner với GitLab.
    Có sẵn validation và hướng dẫn lấy token.

.NOTES
    Chạy SAU khi đã cài xong bằng install-gitlab-runner.ps1
#>

param(
    [string]$InstallDir = "C:\GitLab-Runner",
    [string]$GitLabUrl = "",
    [string]$Token = "",
    [string]$Description = "my-laptop-runner",
    [string]$Tags = "my-laptop,windows,local",
    [string]$Executor = "shell"
)

$exePath = Join-Path $InstallDir "gitlab-runner.exe"

# Kiểm tra runner đã cài chưa
if (-not (Test-Path $exePath)) {
    Write-Host "❌ Không tìm thấy gitlab-runner.exe tại: $exePath" -ForegroundColor Red
    Write-Host "   Chạy install-gitlab-runner.ps1 trước!" -ForegroundColor Yellow
    exit 1
}

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  GitLab Runner - Registration        " -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# ============================
# Hướng dẫn lấy Token
# ============================
Write-Host "📌 Cách lấy Registration Token:" -ForegroundColor Yellow
Write-Host "   1. Mở GitLab project của bạn" -ForegroundColor White
Write-Host "   2. Vào: Settings → CI/CD → Runners" -ForegroundColor White
Write-Host "   3. Expand 'Specific runners'" -ForegroundColor White
Write-Host "   4. Copy 'Registration token'" -ForegroundColor White
Write-Host ""

# ============================
# Hỏi GitLab URL nếu chưa có
# ============================
if ([string]::IsNullOrEmpty($GitLabUrl)) {
    $defaultUrl = "https://gitlab.com"
    $input = Read-Host "🌐 GitLab URL (Enter để dùng '$defaultUrl')"
    if ([string]::IsNullOrEmpty($input)) {
        $GitLabUrl = $defaultUrl
    } else {
        $GitLabUrl = $input.TrimEnd('/')
    }
}

# ============================
# Hỏi Token
# ============================
if ([string]::IsNullOrEmpty($Token)) {
    $Token = Read-Host "🔑 Registration Token (từ GitLab → Settings → CI/CD → Runners)"
    if ([string]::IsNullOrEmpty($Token)) {
        Write-Host "❌ Token không được để trống!" -ForegroundColor Red
        exit 1
    }
}

# ============================
# Confirm thông tin
# ============================
Write-Host ""
Write-Host "📋 Thông tin đăng ký:" -ForegroundColor Cyan
Write-Host "   URL:         $GitLabUrl" -ForegroundColor White
Write-Host "   Description: $Description" -ForegroundColor White
Write-Host "   Tags:        $Tags" -ForegroundColor White
Write-Host "   Executor:    $Executor" -ForegroundColor White
Write-Host ""

$confirm = Read-Host "✅ Tiếp tục đăng ký? (y/N)"
if ($confirm -ne 'y' -and $confirm -ne 'Y') {
    Write-Host "❌ Đã hủy." -ForegroundColor Red
    exit 0
}

# ============================
# Thực hiện đăng ký
# ============================
Write-Host ""
Write-Host "⚙️  Đang đăng ký runner..." -ForegroundColor Yellow

& $exePath register `
    --non-interactive `
    --url "$GitLabUrl" `
    --registration-token "$Token" `
    --description "$Description" `
    --tag-list "$Tags" `
    --executor "$Executor" `
    --shell "powershell"

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "=====================================" -ForegroundColor Green
    Write-Host "  ✅ Đăng ký Runner thành công!      " -ForegroundColor Green
    Write-Host "=====================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "🔄 Restart service để áp dụng config..." -ForegroundColor Yellow
    & $exePath restart 2>&1 | Out-Null
    Write-Host "   ✅ Service đã restart" -ForegroundColor Green
    Write-Host ""
    Write-Host "📋 KIỂM TRA:" -ForegroundColor Yellow
    Write-Host "   Vào GitLab → Settings → CI/CD → Runners" -ForegroundColor White
    Write-Host "   Runner '$Description' phải hiện màu xanh lá (●)" -ForegroundColor White
    Write-Host ""
    Write-Host "🚀 Tạo .gitlab-ci.yml trong repo với tag '$Tags' là runner sẽ nhận job!" -ForegroundColor Cyan
} else {
    Write-Host ""
    Write-Host "❌ Đăng ký thất bại!" -ForegroundColor Red
    Write-Host "   - Kiểm tra lại URL và Token" -ForegroundColor Yellow
    Write-Host "   - Đảm bảo máy có kết nối internet" -ForegroundColor Yellow
    Write-Host "   - Token chỉ dùng được 1 lần, lấy token mới nếu đã dùng rồi" -ForegroundColor Yellow
    exit 1
}
