# start-runner-task.ps1
# Registers gitlab-runner as a Windows Scheduled Task (no Admin needed)
# Runs at logon and auto-restarts if it crashes

$taskName = "GitLabRunner"
$exePath  = "C:\GitLab-Runner\gitlab-runner.exe"
$workDir  = "C:\GitLab-Runner"

# Remove old task if exists
Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction SilentlyContinue

$action    = New-ScheduledTaskAction -Execute $exePath -Argument "run --working-directory $workDir" -WorkingDirectory $workDir
$trigger   = New-ScheduledTaskTrigger -AtLogOn
$settings  = New-ScheduledTaskSettingsSet -ExecutionTimeLimit 0 -RestartCount 5 -RestartInterval (New-TimeSpan -Minutes 1) -MultipleInstances IgnoreNew
$principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive -RunLevel Limited

Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $settings -Principal $principal -Force
Write-Host "[OK] Task registered: $taskName"

Start-ScheduledTask -TaskName $taskName
Start-Sleep -Seconds 3

$state = (Get-ScheduledTask -TaskName $taskName).State
Write-Host "[STATE] $taskName = $state"

if ($state -eq "Running") {
    Write-Host "[OK] GitLab Runner is RUNNING via Scheduled Task!"
    Write-Host "     It will auto-start every time you log on to Windows."
} else {
    Write-Host "[WARN] State is '$state' - check Task Scheduler for details"
}
