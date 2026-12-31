<#
.SYNOPSIS
  Updates title_live/current_title.mp4 and title_live/manifest.json in nye-show-media
  (completely isolated from media/, root manifest.json, and tv/), commits, and pushes to GitHub.

.PARAMETER SourceFile
  Path to the MP4/WebM/MOV file to publish as the active live looping title sequence.
  If omitted, re-hashes the existing title_live/current_title.mp4.

.PARAMETER Label
  Optional human-readable label stored in manifest.json (defaults to source filename).

.PARAMETER Message
  Optional git commit message.

.PARAMETER NoPush
  Update title_live/ locally without running git commit / git push.
#>
param(
  [string]$SourceFile = "",
  [string]$Label = "",
  [string]$Message = "",
  [switch]$NoPush
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $RepoRoot

$GithubUser = "bobbehpierce"
$RepoName   = "nye-show-media"
$Branch     = "main"
$LiveDir    = Join-Path $RepoRoot "title_live"
$LiveFile   = Join-Path $LiveDir "current_title.mp4"
$Manifest   = Join-Path $LiveDir "manifest.json"

if (-not (Test-Path $LiveDir)) {
  New-Item -ItemType Directory -Path $LiveDir -Force | Out-Null
}

$sourceName = "current_title.mp4"
if (-not [string]::IsNullOrWhiteSpace($SourceFile)) {
  $resolvedSrc = Resolve-Path -Path $SourceFile
  if (-not (Test-Path $resolvedSrc -PathType Leaf)) {
    throw "SourceFile not found: $SourceFile"
  }
  $sourceName = Split-Path -Leaf $resolvedSrc
  Copy-Item -Path $resolvedSrc -Destination $LiveFile -Force
  Write-Host "[title_live] Updated current_title.mp4 from $sourceName"
} else {
  if (-not (Test-Path $LiveFile -PathType Leaf)) {
    throw "No existing $LiveFile and no -SourceFile provided."
  }
  if (Test-Path $Manifest) {
    try {
      $prev = Get-Content -Path $Manifest -Raw | ConvertFrom-Json
      if ($prev.sourceName) { $sourceName = [string]$prev.sourceName }
    } catch {}
  }
}

if ([string]::IsNullOrWhiteSpace($Label)) {
  $Label = [System.IO.Path]::GetFileNameWithoutExtension($sourceName) -replace '[_-]+', ' '
}

$fileInfo   = Get-Item -Path $LiveFile
$sha256     = (Get-FileHash -Path $LiveFile -Algorithm SHA256).Hash.ToLowerInvariant()
$nowUtc     = (Get-Date).ToUniversalTime()
$isoNow     = $nowUtc.ToString("yyyy-MM-ddTHH:mm:ssZ")
$epochMs    = [int64]([DateTimeOffset]$nowUtc).ToUnixTimeMilliseconds()
$rawBase    = "https://raw.githubusercontent.com/$GithubUser/$RepoName/$Branch/title_live"

$manifestObj = [ordered]@{
  schemaVersion = 1
  version       = $isoNow
  generatedAtMs = $epochMs
  label         = $Label
  sourceName    = $sourceName
  fileName      = "current_title.mp4"
  repoPath      = "title_live/current_title.mp4"
  rawUrl        = "$rawBase/current_title.mp4"
  sha256        = $sha256
  size          = [int64]$fileInfo.Length
  updatedAt     = $fileInfo.LastWriteTimeUtc.ToString("yyyy-MM-ddTHH:mm:ssZ")
}

$jsonText = $manifestObj | ConvertTo-Json -Depth 4
[System.IO.File]::WriteAllText($Manifest, $jsonText, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "[title_live] Wrote manifest.json (sha256=$($sha256.Substring(0,12))..., size=$($fileInfo.Length) bytes)"

if ($NoPush) {
  exit 0
}

git add -- "title_live/current_title.mp4" "title_live/manifest.json" "push_title_live.ps1"
$status = git status --porcelain -- "title_live" "push_title_live.ps1"
if (-not $status) {
  Write-Host "[title_live] No changes in title_live/ — ensuring branch is pushed..."
  git push -u origin $Branch
  exit $LASTEXITCODE
}

if ([string]::IsNullOrWhiteSpace($Message)) {
  $Message = "Update live title sequence ($sourceName) @ $($nowUtc.ToString('yyyy-MM-dd HH:mm:ss')) UTC"
}

git commit -m $Message
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
git push -u origin $Branch
exit $LASTEXITCODE
