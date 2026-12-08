[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$Repository = 'malove7/AutoCleanAgent',
    [string]$InstallRoot = (Join-Path $HOME '.cursor\skills\autoclean'),
    [string]$Version = 'latest',
    [string]$GitExecutable = 'git'
)

$ErrorActionPreference = 'Stop'
$remote = "https://github.com/$Repository.git"
$tagLines = & $GitExecutable ls-remote --tags --refs $remote 2>&1
if ($LASTEXITCODE -ne 0) { throw "Unable to read approved GitHub tags from $remote. Ensure Git authentication is available." }
$tags = @($tagLines | ForEach-Object {
    if ($_ -match 'refs/tags/(v?\d+\.\d+\.\d+)$') { $matches[1] }
} | Sort-Object { [version]($_ -replace '^v','') } -Descending)
if (-not $tags) { throw "No semantic release tags were found in $remote." }
$resolvedTag = if ($Version -eq 'latest') { $tags[0] } else { $Version }
if ($tags -notcontains $resolvedTag) { throw "Approved release tag '$resolvedTag' was not found in $remote." }

$checkout = Join-Path ([System.IO.Path]::GetTempPath()) ("autoclean-update-" + [guid]::NewGuid().ToString('N'))
try {
    & $GitExecutable clone --quiet --depth 1 --branch $resolvedTag $remote $checkout 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Unable to retrieve approved release tag '$resolvedTag'." }
    $skill = Join-Path $checkout 'skills\autoclean'
    if (-not (Test-Path -LiteralPath (Join-Path $skill 'SKILL.md') -PathType Leaf)) { throw 'The approved release did not contain skills/autoclean/SKILL.md.' }

    $stage = Join-Path ([System.IO.Path]::GetTempPath()) ("autoclean-stage-" + [guid]::NewGuid().ToString('N'))
    try {
        Copy-Item -LiteralPath $skill -Destination $stage -Recurse -Force
        if ($PSCmdlet.ShouldProcess($InstallRoot, "Update AutoClean to $resolvedTag")) {
            if (Test-Path -LiteralPath $InstallRoot) { Remove-Item -LiteralPath $InstallRoot -Recurse -Force }
            New-Item -ItemType Directory -Path (Split-Path -Parent $InstallRoot) -Force | Out-Null
            Move-Item -LiteralPath $stage -Destination $InstallRoot
            Write-Output "Updated AutoClean to $resolvedTag at $InstallRoot"
        }
    }
    finally { if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue } }
}
finally {
    if (Test-Path -LiteralPath $checkout) { Remove-Item -LiteralPath $checkout -Recurse -Force -ErrorAction SilentlyContinue }
}
