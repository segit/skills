Set-StrictMode -Version Latest

function Get-ChromeCdpVersion {
    param([string]$Endpoint)
    try {
        Invoke-RestMethod -Uri "$Endpoint/json/version" -TimeoutSec 2 -ErrorAction Stop
    } catch {
        $null
    }
}

function Find-ChromeExecutable {
    $candidates = @()
    if ($IsWindows -or $env:OS -eq 'Windows_NT') {
        foreach ($root in @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA)) {
            if ($root) { $candidates += Join-Path $root 'Google\Chrome\Application\chrome.exe' }
        }
    } elseif ($IsMacOS) {
        $candidates += '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
    }
    foreach ($path in $candidates) {
        if (Test-Path -LiteralPath $path) { return $path }
    }
    foreach ($name in @('chrome', 'google-chrome', 'google-chrome-stable', 'chromium', 'chromium-browser')) {
        $cmd = Get-Command $name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($cmd) { return $cmd.Source }
    }
    throw 'Chrome executable not found. Pass -ChromePath.'
}

<#
.SYNOPSIS
Starts Chrome with the DevTools Protocol (CDP) enabled, using <temp>\chrome-cdp as the user data dir.

.DESCRIPTION
Idempotent: if something already answers on the CDP port, returns its endpoint info without launching.
Otherwise creates the chrome-cdp folder in the temp directory, launches Chrome with
--remote-debugging-port and --user-data-dir, and waits until /json/version responds.

.EXAMPLE
Import-Module .\chrome-cdp.psm1; Start-ChromeCdp

.EXAMPLE
Start-ChromeCdp -Url https://example.com -Port 9223
#>
function Start-ChromeCdp {
    [CmdletBinding()]
    param(
        [int]$Port = 9222,
        [string]$ChromePath,
        [string]$Url = 'about:blank',
        [int]$TimeoutSeconds = 20
    )

    $endpoint = "http://127.0.0.1:$Port"
    $userDataDir = Join-Path ([IO.Path]::GetTempPath()) 'chrome-cdp'

    $version = Get-ChromeCdpVersion $endpoint
    if ($version) {
        Write-Verbose "CDP already listening on $endpoint"
        return [pscustomobject]@{
            Endpoint             = $endpoint
            WebSocketDebuggerUrl = $version.webSocketDebuggerUrl
            Browser              = $version.Browser
            UserDataDir          = $null
            ProcessId            = $null
            AlreadyRunning       = $true
        }
    }

    if (-not $ChromePath) { $ChromePath = Find-ChromeExecutable }
    New-Item -ItemType Directory -Path $userDataDir -Force | Out-Null

    $chromeArgs = @(
        "--remote-debugging-port=$Port"
        "--user-data-dir=`"$userDataDir`""
        '--no-first-run'
        '--no-default-browser-check'
        $Url
    )
    $process = Start-Process -FilePath $ChromePath -ArgumentList $chromeArgs -PassThru

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        $version = Get-ChromeCdpVersion $endpoint
        if ($version) {
            return [pscustomobject]@{
                Endpoint             = $endpoint
                WebSocketDebuggerUrl = $version.webSocketDebuggerUrl
                Browser              = $version.Browser
                UserDataDir          = $userDataDir
                ProcessId            = $process.Id
                AlreadyRunning       = $false
            }
        }
        Start-Sleep -Milliseconds 250
    }
    throw "Chrome started (PID $($process.Id)) but CDP did not respond on $endpoint within $TimeoutSeconds s."
}

Export-ModuleMember -Function Start-ChromeCdp
