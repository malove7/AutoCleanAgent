[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$Repository = 'malove7/AutoCleanAgent',
    [string]$InstallRoot = (Join-Path $HOME '.cursor\skills\autoclean'),
    [string]$Version = 'latest'
)

$ErrorActionPreference = 'Stop'
$apiHeaders = @{ 'Accept' = 'application/vnd.github+json'; 'User-Agent' = 'AutoClean-updater' }
$releaseUri = if ($Version -eq 'latest') { "https://api.github.com/repos/$Repository/releases/latest" } else { "https://api.github.com/repos/$Repository/releases/tags/$Version" }
$release = Invoke-RestMethod -Uri $releaseUri -Headers $apiHeaders
if (-not $release.tag_name) { throw "No approved AutoClean release was returned for $Repository ($Version)." }

$archive = Join-Path ([System.IO.Path]::GetTempPath()) ("autoclean-update-" + [guid]::NewGuid().ToString('N') + '.zip')
$unpack = Join-Path ([System.IO.Path]::GetTempPath()) ("autoclean-update-" + [guid]::NewGuid().ToString('N'))
try {
    Invoke-WebRequest -Uri $release.zipball_url -Headers $apiHeaders -OutFile $archive
    Expand-Archive -LiteralPath $archive -DestinationPath $unpack -Force
    $skill = Get-ChildItem -LiteralPath $unpack -Directory | ForEach-Object { Join-Path $_.FullName 'skills\autoclean' } | Where-Object { Test-Path (Join-Path $_ 'SKILL.md') } | Select-Object -First 1
    if (-not $skill) { throw 'The approved release did not contain skills/autoclean/SKILL.md.' }

    $stage = Join-Path ([System.IO.Path]::GetTempPath()) ("autoclean-stage-" + [guid]::NewGuid().ToString('N'))
    try {
        Copy-Item -LiteralPath $skill -Destination $stage -Recurse -Force
        if ($PSCmdlet.ShouldProcess($InstallRoot, "Update AutoClean to $($release.tag_name)")) {
            if (Test-Path -LiteralPath $InstallRoot) { Remove-Item -LiteralPath $InstallRoot -Recurse -Force }
            New-Item -ItemType Directory -Path (Split-Path -Parent $InstallRoot) -Force | Out-Null
            Move-Item -LiteralPath $stage -Destination $InstallRoot
            Write-Output "Updated AutoClean to $($release.tag_name) at $InstallRoot"
        }
    }
    finally { if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue } }
}
finally {
    if (Test-Path -LiteralPath $archive) { Remove-Item -LiteralPath $archive -Force -ErrorAction SilentlyContinue }
    if (Test-Path -LiteralPath $unpack) { Remove-Item -LiteralPath $unpack -Recurse -Force -ErrorAction SilentlyContinue }
}
