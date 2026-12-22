# Releases a new version.
# Usage: .\release.ps1 -Version 1.5.0
#
# Sets the version everywhere, commits, and pushes a tag. GitHub then tests the
# code, builds the image with the web app and the signed APK, and publishes it
# to Docker Hub. See .github/workflows/release.yml.
param(
  [Parameter(Mandatory)][string]$Version
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

# Windows PowerShell does not stop when git fails, so check every call.
function Invoke-Git {
  & git @args
  if ($LASTEXITCODE -ne 0) { throw "git $($args -join ' ') failed" }
}

function Update-Text([string]$Path, [string]$Pattern, [string]$Replacement) {
  $file = Join-Path $PSScriptRoot $Path
  $text = [IO.File]::ReadAllText($file)
  if ($text -notmatch $Pattern) { throw "No version found in $Path" }
  # Written without a byte order mark, unlike Set-Content.
  [IO.File]::WriteAllText($file, ($text -replace $Pattern, $Replacement))
}

if ($Version -notmatch '^\d+\.\d+\.\d+$') {
  throw 'Version must look like 1.5.0'
}
$current = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'VERSION')).Trim()
if ([version]$Version -le [version]$current) {
  throw "Version must be higher than the current version, $current"
}
if ((Invoke-Git rev-parse --abbrev-ref HEAD) -ne 'main') {
  throw 'Switch to main first: git switch main'
}
if (Invoke-Git status --porcelain) {
  throw 'Commit or undo your changes first'
}
Invoke-Git fetch --quiet origin main
if ((Invoke-Git rev-list --count HEAD..origin/main) -ne '0') {
  throw 'GitHub has newer changes. Get them first: git pull'
}

$pubspec = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'frontend/pubspec.yaml'))
if ($pubspec -notmatch '(?m)^version: [\d.]+\+(\d+)') { throw 'No build number found' }
# Android only installs an update with a higher build number.
$build = [int]$Matches[1] + 1

Write-Host "Release $current -> $Version (build $build) and publish it to Docker Hub?"
if ((Read-Host 'Continue? (y/N)') -ne 'y') { return }

[IO.File]::WriteAllText((Join-Path $PSScriptRoot 'VERSION'), $Version)
Update-Text 'frontend/pubspec.yaml' '(?m)^version: [\d.]+\+\d+' "version: $Version+$build"
Update-Text 'frontend/lib/config/app_config.dart' "appVersion = '[^']*'" "appVersion = '$Version'"
Update-Text 'backend/pb_hooks/version.pb.js' '(version|minAppVersion): "[^"]*"' "`$1: `"$Version`""

Invoke-Git commit --quiet --all --message "Release v$Version"
Invoke-Git tag --annotate "v$Version" --message "Release v$Version"
Invoke-Git push --atomic origin main "v$Version"

Write-Host ''
Write-Host "Version $Version is being built. Follow it here (about 15 minutes):"
Write-Host 'https://github.com/IceBlackz/householdchores/actions'
