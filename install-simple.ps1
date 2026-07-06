# Install GitLab Runner - Windows (No Admin Service Install)
param(
    [string]$InstallDir = "C:\GitLab-Runner"
)

Write-Host "====================================="
Write-Host "  GitLab Runner - Installer"
Write-Host "====================================="

# Create install directory
New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
Write-Host "[OK] Install dir: $InstallDir"

# Download binary
$exePath = Join-Path $InstallDir "gitlab-runner.exe"

if (Test-Path $exePath) {
    Write-Host "[SKIP] gitlab-runner.exe already exists"
} else {
    Write-Host "[...] Downloading GitLab Runner binary..."
    $url = "https://gitlab-runner-downloads.s3.amazonaws.com/latest/binaries/gitlab-runner-windows-amd64.exe"
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $wc = New-Object System.Net.WebClient
        $wc.DownloadFile($url, $exePath)
        Write-Host "[OK] Downloaded to: $exePath"
    } catch {
        Write-Host "[ERROR] Download failed: $_"
        exit 1
    }
}

# Check version
Write-Host ""
Write-Host "[INFO] GitLab Runner version:"
& $exePath --version 2>&1 | Select-Object -First 3

# Add to PATH
$currentPath = [Environment]::GetEnvironmentVariable("PATH", "User")
if ($currentPath -notlike "*$InstallDir*") {
    [Environment]::SetEnvironmentVariable("PATH", "$currentPath;$InstallDir", "User")
    Write-Host "[OK] Added to User PATH (restart terminal to take effect)"
} else {
    Write-Host "[OK] Already in PATH"
}

Write-Host ""
Write-Host "====================================="
Write-Host "  Installation complete!"
Write-Host "====================================="
Write-Host ""
Write-Host "NEXT: Run register-runner-simple.ps1 to register with GitLab"
