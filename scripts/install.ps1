[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$InstallRoot = (Join-Path $HOME '.cursor\skills\autoclean'),
    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$source = Join-Path $repoRoot 'skills\autoclean'
$skillFile = Join-Path $source 'SKILL.md'

if (-not (Test-Path -LiteralPath $skillFile -PathType Leaf)) {
    throw "AutoClean skill source was not found at $skillFile"
}

$destinationParent = Split-Path -Parent $InstallRoot
if (-not (Test-Path -LiteralPath $destinationParent)) {
    New-Item -ItemType Directory -Path $destinationParent -Force | Out-Null
}

if ((Test-Path -LiteralPath $InstallRoot) -and -not $Force) {
    throw "Destination already exists: $InstallRoot. Re-run with -Force only when replacing an AutoClean installation."
}

$staging = Join-Path ([System.IO.Path]::GetTempPath()) ("autoclean-install-" + [guid]::NewGuid().ToString('N'))
try {
    New-Item -ItemType Directory -Path $staging -Force | Out-Null
    Copy-Item -LiteralPath $source -Destination $staging -Recurse -Force
    $stagedSkill = Join-Path $staging 'autoclean'
    if ($PSCmdlet.ShouldProcess($InstallRoot, 'Install AutoClean skill')) {
        if (Test-Path -LiteralPath $InstallRoot) { Remove-Item -LiteralPath $InstallRoot -Recurse -Force }
        New-Item -ItemType Directory -Path (Split-Path -Parent $InstallRoot) -Force | Out-Null
        Move-Item -LiteralPath $stagedSkill -Destination $InstallRoot
        Write-Output "Installed AutoClean 1.0.0 to $InstallRoot"
    }
}
finally {
    if (Test-Path -LiteralPath $staging) { Remove-Item -LiteralPath $staging -Recurse -Force -ErrorAction SilentlyContinue }
}
