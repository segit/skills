<#
.SYNOPSIS
Deploys the chrome-cdp module into the current user's PSModulePath so Start-ChromeCdp autoloads.

.DESCRIPTION
Copies chrome-cdp.psm1 to <ModulesRoot>\chrome-cdp\ and writes a module manifest exporting
Start-ChromeCdp, so PowerShell command discovery finds it without Import-Module.
Defaults to the user Modules folder of the running edition
(Documents\PowerShell\Modules for PowerShell 7+, Documents\WindowsPowerShell\Modules for 5.1).

.EXAMPLE
.\chrome-cdp-deploy.ps1

.EXAMPLE
.\chrome-cdp-deploy.ps1 -ModulesRoot 'C:\Program Files\PowerShell\Modules'
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$ModulesRoot
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$moduleName = 'chrome-cdp'
$source = Join-Path $PSScriptRoot "$moduleName.psm1"
if (-not (Test-Path -LiteralPath $source)) { throw "Module source not found: $source" }

if (-not $ModulesRoot) {
    $documents = [Environment]::GetFolderPath('MyDocuments')
    $edition = if ($PSVersionTable.PSEdition -eq 'Core') { 'PowerShell' } else { 'WindowsPowerShell' }
    $ModulesRoot = Join-Path $documents "$edition\Modules"
}

$target = Join-Path $ModulesRoot $moduleName
if ($PSCmdlet.ShouldProcess($target, "Deploy $moduleName")) {
    Remove-Module $moduleName -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Path $target -Force | Out-Null
    Copy-Item -LiteralPath $source -Destination $target -Force

    New-ModuleManifest -Path (Join-Path $target "$moduleName.psd1") `
        -RootModule "$moduleName.psm1" `
        -ModuleVersion '1.0.0' `
        -Description 'Start Chrome with the DevTools Protocol enabled on an isolated temp profile.' `
        -FunctionsToExport 'Start-ChromeCdp' `
        -CmdletsToExport @() -VariablesToExport @() -AliasesToExport @()

    $onPath = ($env:PSModulePath -split [IO.Path]::PathSeparator) |
        Where-Object { $_ -and ([IO.Path]::GetFullPath($_).TrimEnd('\', '/') -eq [IO.Path]::GetFullPath($ModulesRoot).TrimEnd('\', '/')) }
    if (-not $onPath) {
        Write-Warning "$ModulesRoot is not in PSModulePath; Start-ChromeCdp will not autoload until it is added."
    }

    Write-Host "Deployed $moduleName to $target"
}
