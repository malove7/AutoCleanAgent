[CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
param(
    [string]$InstallRoot = (Join-Path $HOME '.cursor\skills\autoclean')
)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $InstallRoot)) {
    Write-Output "AutoClean is not installed at $InstallRoot"
    exit 0
}

if ($PSCmdlet.ShouldProcess($InstallRoot, 'Uninstall AutoClean skill')) {
    Remove-Item -LiteralPath $InstallRoot -Recurse -Force
    Write-Output "Uninstalled AutoClean from $InstallRoot"
}
