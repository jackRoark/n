param(
    [string]$Instance = "instance-20250822-215637",
    [string]$Zone = "europe-west3-c",
    [string]$Project = "pn-bybitgermany",
    [string]$ProxyPort = "3128"
)

$regPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings"

function Refresh-Proxy {
    try {
        Add-Type -Namespace WinInet -Name Native -MemberDefinition '[DllImport("wininet.dll")] public static extern bool InternetSetOption(IntPtr hInternet, int dwOption, IntPtr lpBuffer, int dwBufferLength);' -ErrorAction SilentlyContinue
        [WinInet.Native]::InternetSetOption([IntPtr]::Zero, 39, [IntPtr]::Zero, 0) | Out-Null
        [WinInet.Native]::InternetSetOption([IntPtr]::Zero, 37, [IntPtr]::Zero, 0) | Out-Null
    } catch { }
}

Write-Host "================================================="
Write-Host "from https://www.meta.ai/prompt/03564c6c-d785-4776-9477-0fe2b5a9f2e2"
Write-Host "STEP 1: STARTING instance..."
Write-Host "================================================="
& gcloud compute instances start $Instance --zone=$Zone --project=$Project
if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "Start failed. Check the error above."
    Read-Host "Press ENTER to close"
    exit 1
}

Write-Host ""
Write-Host "================================================="
Write-Host "STEP 2: GETTING EXTERNAL IP..."
Write-Host "================================================="
$extIP = ""
for ($i = 1; $i -le 10; $i++) {
    $out = & gcloud compute instances describe $Instance --zone=$Zone --project=$Project --format="get(networkInterfaces[0].accessConfigs[0].natIP)"
    $extIP = ($out | Out-String).Trim()
    if ($extIP -ne "") { break }
    Write-Host "IP not ready yet, retry $i / 10..."
    Start-Sleep -Seconds 3
}

if ([string]::IsNullOrWhiteSpace($extIP)) {
    Write-Host "Could not get external IP."
    Read-Host "Press ENTER to close"
    exit 1
}

Write-Host "External IP: $extIP"

Write-Host ""
Write-Host "================================================="
Write-Host "STEP 3: PROXY ON to ${extIP}:${ProxyPort}"
Write-Host "================================================="
Set-ItemProperty -Path $regPath -Name ProxyEnable -Value 1
Set-ItemProperty -Path $regPath -Name ProxyServer -Value "${extIP}:${ProxyPort}"
Set-ItemProperty -Path $regPath -Name ProxyOverride -Value "<local>"
Refresh-Proxy
Write-Host "Proxy is now ON: ${extIP}:${ProxyPort}"
Write-Host "Check Settings > Proxy if you want to see it."
Write-Host ""
Read-Host "Press ENTER to stop instance and turn proxy OFF"

Write-Host ""
Write-Host "================================================="
Write-Host "STEP 4: STOPPING instance..."
Write-Host "================================================="
& gcloud compute instances stop $Instance --zone=$Zone --project=$Project

Write-Host ""
Write-Host "================================================="
Write-Host "STEP 5: PROXY OFF"
Write-Host "================================================="
Set-ItemProperty -Path $regPath -Name ProxyEnable -Value 0
Refresh-Proxy
Write-Host "Proxy is now OFF - Use a proxy server = Off"

Write-Host ""
Write-Host "================================================="
Write-Host "STEP 6: CHECKING STATUS..."
Write-Host "================================================="
& gcloud compute instances list --project=$Project
Write-Host ""
Write-Host "STATUS above should say TERMINATED."
Write-Host ""
Read-Host "Press ENTER to close"
