<#
.SYNOPSIS
    Quản lý GitLab Runner Service (start/stop/restart/status/logs)

.DESCRIPTION
    Script tiện ích để quản lý GitLab Runner hàng ngày.

.EXAMPLE
    .\manage-runner.ps1 -Action status
    .\manage-runner.ps1 -Action restart
    .\manage-runner.ps1 -Action logs
#>

param(
    [ValidateSet("start", "stop", "restart", "status", "logs", "verify", "unregister")]
    [string]$Action = "status",
    [string]$InstallDir = "C:\GitLab-Runner",
    [int]$LogLines = 50
)

$exePath = Join-Path $InstallDir "gitlab-runner.exe"

if (-not (Test-Path $exePath)) {
    Write-Host "❌ Không tìm thấy: $exePath" -ForegroundColor Red
    exit 1
}

function Show-Header {
    param([string]$Title)
    Write-Host ""
    Write-Host "===== $Title =====" -ForegroundColor Cyan
    Write-Host ""
}

switch ($Action) {

    "status" {
        Show-Header "GitLab Runner Status"
        
        # Service status
        $service = Get-Service -Name "gitlab-runner" -ErrorAction SilentlyContinue
        if ($service) {
            $color = if ($service.Status -eq "Running") { "Green" } else { "Red" }
            Write-Host "Service Status: " -NoNewline
            Write-Host $service.Status -ForegroundColor $color
        } else {
            Write-Host "Service: ❌ Chưa cài đặt" -ForegroundColor Red
        }
        
        Write-Host ""
        Write-Host "Runner Details:" -ForegroundColor Yellow
        & $exePath status
        
        Write-Host ""
        Write-Host "Registered Runners:" -ForegroundColor Yellow
        & $exePath list
    }

    "start" {
        Show-Header "Starting GitLab Runner"
        & $exePath start
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Runner đã start!" -ForegroundColor Green
        } else {
            Write-Host "❌ Không thể start runner" -ForegroundColor Red
        }
    }

    "stop" {
        Show-Header "Stopping GitLab Runner"
        & $exePath stop
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Runner đã dừng!" -ForegroundColor Green
        } else {
            Write-Host "❌ Không thể stop runner" -ForegroundColor Red
        }
    }

    "restart" {
        Show-Header "Restarting GitLab Runner"
        Write-Host "Đang dừng..." -ForegroundColor Yellow
        & $exePath stop 2>&1 | Out-Null
        Start-Sleep -Seconds 2
        Write-Host "Đang khởi động lại..." -ForegroundColor Yellow
        & $exePath start
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Runner đã restart!" -ForegroundColor Green
        } else {
            Write-Host "❌ Restart thất bại" -ForegroundColor Red
        }
    }

    "logs" {
        Show-Header "GitLab Runner Logs (last $LogLines lines)"
        
        $logPath = Join-Path $InstallDir "*.log"
        $logFiles = Get-ChildItem -Path $InstallDir -Filter "*.log" -ErrorAction SilentlyContinue
        
        if ($logFiles) {
            foreach ($log in $logFiles) {
                Write-Host "📄 File: $($log.FullName)" -ForegroundColor Yellow
                Get-Content $log.FullName -Tail $LogLines
            }
        } else {
            Write-Host "Không tìm thấy log file trong $InstallDir" -ForegroundColor Yellow
            Write-Host "Xem Windows Event Log:" -ForegroundColor Yellow
            Write-Host "   Get-EventLog -LogName Application -Source 'gitlab-runner' -Newest 20" -ForegroundColor Gray
        }
    }

    "verify" {
        Show-Header "Verifying Runner Registration"
        & $exePath verify
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Runner đang kết nối tốt với GitLab!" -ForegroundColor Green
        } else {
            Write-Host "❌ Runner không kết nối được. Kiểm tra network và token." -ForegroundColor Red
        }
    }

    "unregister" {
        Show-Header "Unregister Runner"
        Write-Host "⚠️  Bạn có chắc muốn hủy đăng ký runner?" -ForegroundColor Yellow
        $confirm = Read-Host "Nhập 'yes' để xác nhận"
        
        if ($confirm -eq "yes") {
            & $exePath stop 2>&1 | Out-Null
            & $exePath uninstall 2>&1 | Out-Null
            Write-Host "✅ Runner đã được gỡ cài đặt" -ForegroundColor Green
        } else {
            Write-Host "❌ Đã hủy." -ForegroundColor Red
        }
    }
}

Write-Host ""
