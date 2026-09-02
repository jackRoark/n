# Ensure script is running as Administrator
$currUser = [Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()
$adminRole = [Security.Principal.WindowsBuiltInRole]::Administrator

if (-not $currUser.IsInRole($adminRole)) {
    Write-Host "Please run this script as Administrator!" -ForegroundColor Red
    Exit 1
}

Write-Host "Running Bluetooth Troubleshooter in silent mode..." -ForegroundColor Yellow

# Run Bluetooth troubleshooter automatically (No user interaction)
Start-Process -FilePath "msdt.exe" -ArgumentList "/id BluetoothDiagnostic /detectProblems auto /skip yes /force yes" -NoNewWindow -Wait

Write-Host "Restarting Bluetooth services..." -ForegroundColor Yellow

# Restart Bluetooth services
$bluetoothServices = @("bthserv", "DeviceAssociationService")

foreach ($service in $bluetoothServices) {
    $svc = Get-Service -Name $service -ErrorAction SilentlyContinue
    if ($svc -and $svc.Status -eq 'Running') {
        Restart-Service -Name $service -Force
        Write-Host "$service restarted."
    } else {
        Start-Service -Name $service
        Write-Host "$service started."
    }
}

Write-Host "Opening Bluetooth settings..." -ForegroundColor Green
Start-Process "ms-settings:bluetooth"

Write-Host "Bluetooth troubleshooting complete!" -ForegroundColor Green
