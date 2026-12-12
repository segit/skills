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

# The main (browser) process of the Chrome instance using the user data dir, or $null. Windows only; elsewhere always $null.
function Find-UserDataDirChrome {
    param([string]$UserDataDir)
    if (-not ($IsWindows -or $env:OS -eq 'Windows_NT')) { return $null }
    $dir = [regex]::Escape($UserDataDir.TrimEnd('\'))
    Get-CimInstance Win32_Process -Filter "name='chrome.exe'" |
        Where-Object { $_.CommandLine -match "--user-data-dir=`"?$dir`"?(\s|$)" -and $_.CommandLine -notmatch '--type=' } |
        Select-Object -First 1
}

# The CDP endpoint of the Chrome instance running on the user data dir, or $null.
# Chrome launched with --remote-debugging-port=0 writes the port it picked and its browser id to
# <user data dir>\DevToolsActivePort and leaves the file behind when killed, so the id must match.
# A Chrome launched with a fixed port writes no file: its port is read from its command line.
function Get-UserDataDirCdp {
    param([string]$UserDataDir, $Process)
    $portFile = Join-Path $UserDataDir 'DevToolsActivePort'
    if (Test-Path -LiteralPath $portFile) {
        $lines = @(Get-Content -LiteralPath $portFile -ErrorAction SilentlyContinue)
        if ($lines.Count -ge 2 -and $lines[0] -match '^\d+$') {
            $endpoint = "http://127.0.0.1:$($lines[0])"
            $version = Get-ChromeCdpVersion $endpoint
            if ($version -and $version.webSocketDebuggerUrl.EndsWith($lines[1])) {
                return [pscustomobject]@{ Endpoint = $endpoint; Version = $version }
            }
        }
    }
    if ($Process -and $Process.CommandLine -match '--remote-debugging-port=(\d+)' -and $Matches[1] -ne '0') {
        $endpoint = "http://127.0.0.1:$($Matches[1])"
        $version = Get-ChromeCdpVersion $endpoint
        if ($version) { return [pscustomobject]@{ Endpoint = $endpoint; Version = $version } }
    }
    $null
}

<#
.SYNOPSIS
Starts Chrome with the DevTools Protocol (CDP) on a free port, using <temp>\chrome-cdp as the user data dir.

.DESCRIPTION
Idempotent per user data dir: if a Chrome already runs on <temp>\chrome-cdp with CDP, returns its endpoint
without launching. Otherwise launches Chrome with --remote-debugging-port=0, so Chrome picks a free
port, and waits until the port it wrote to <user data dir>\DevToolsActivePort answers.
The returned Endpoint always belongs to this Chrome instance, never to another browser.

.EXAMPLE
Import-Module .\chrome-cdp.psm1; Start-ChromeCdp

.EXAMPLE
Start-ChromeCdp -Url https://example.com
#>
function Start-ChromeCdp {
    [CmdletBinding()]
    param(
        [string]$ChromePath,
        [string]$Url = 'about:blank',
        [int]$TimeoutSeconds = 20
    )

    $userDataDir = Join-Path ([IO.Path]::GetTempPath()) 'chrome-cdp'

    $process = Find-UserDataDirChrome $userDataDir
    $running = Get-UserDataDirCdp $userDataDir $process
    if ($running) {
        Write-Verbose "CDP already listening on $($running.Endpoint)"
        return [pscustomobject]@{
            Endpoint             = $running.Endpoint
            WebSocketDebuggerUrl = $running.Version.webSocketDebuggerUrl
            Browser              = $running.Version.Browser
            UserDataDir          = $userDataDir
            ProcessId            = if ($process) { $process.ProcessId } else { $null }
            AlreadyRunning       = $true
        }
    }
    if ($process) {
        throw "Chrome (PID $($process.ProcessId)) already uses $userDataDir without a CDP port. Close it, then run Start-ChromeCdp again."
    }

    if (-not $ChromePath) { $ChromePath = Find-ChromeExecutable }
    New-Item -ItemType Directory -Path $userDataDir -Force | Out-Null
    Remove-Item -LiteralPath (Join-Path $userDataDir 'DevToolsActivePort') -Force -ErrorAction SilentlyContinue

    $chromeArgs = @(
        '--remote-debugging-port=0'
        "--user-data-dir=`"$userDataDir`""
        '--no-first-run'
        '--no-default-browser-check'
        $Url
    )
    $launched = Start-Process -FilePath $ChromePath -ArgumentList $chromeArgs -PassThru

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        $running = Get-UserDataDirCdp $userDataDir $null
        if ($running) {
            $process = Find-UserDataDirChrome $userDataDir
            return [pscustomobject]@{
                Endpoint             = $running.Endpoint
                WebSocketDebuggerUrl = $running.Version.webSocketDebuggerUrl
                Browser              = $running.Version.Browser
                UserDataDir          = $userDataDir
                ProcessId            = if ($process) { $process.ProcessId } else { $launched.Id }
                AlreadyRunning       = $false
            }
        }
        Start-Sleep -Milliseconds 250
    }
    throw "Chrome started (PID $($launched.Id)) but CDP did not answer within $TimeoutSeconds s. If another Chrome already had $userDataDir open, the launch was handed to it: close that Chrome and run Start-ChromeCdp again."
}

Export-ModuleMember -Function Start-ChromeCdp
