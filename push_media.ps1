<#
.SYNOPSIS
  Regenerates manifest.json for NYE Mapper v2.0 (tracking relative path, SHA-256 hash, size, and timestamp)
   across media/{panel_b,cafe_wall,alley_wall,any_wall}/{layers,alternates,stingers}, commits, and pushes to GitHub.

.PARAMETER Message
  Optional git commit message. Defaults to timestamped media sync message.

.PARAMETER NoPush
  Regenerate manifest.json only without running git commit / git push.
#>
param(
  [string]$Message = "",
  [switch]$NoPush
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $RepoRoot

$GithubUser = "bobbehpierce"
$RepoName   = "nye-show-media"
$Branch     = "main"
$BaseMediaUrl = "https://raw.githubusercontent.com/$GithubUser/$RepoName/$Branch/media"

$MediaRoot = Join-Path $RepoRoot "media"
$Walls = @("panel_b", "cafe_wall", "alley_wall", "any_wall")
$Subfolders = @("layers", "alternates", "stingers")

foreach ($w in $Walls) {
  foreach ($s in $Subfolders) {
    $dir = Join-Path (Join-Path $MediaRoot $w) $s
    if (-not (Test-Path $dir)) {
      New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    $keep = Join-Path $dir ".gitkeep"
    if (-not (Test-Path $keep)) {
      Set-Content -Path $keep -Value "" -Encoding UTF8
    }
  }
}

$AllowedExt = @(".mp4", ".webm", ".mov", ".m4v", ".ogv", ".png", ".webp", ".jpg", ".jpeg", ".gif", ".avif")
$AllowedExactNames = @("landmarks.json")
$FileEntries = @()

$AllFiles = Get-ChildItem -Path $MediaRoot -Recurse -File | Sort-Object FullName
foreach ($f in $AllFiles) {
  if ($f.Name.StartsWith(".") -or $f.Name.Contains(".partial.") -or $f.Name.EndsWith(".tmp")) {
    continue
  }
  $ext = $f.Extension.ToLowerInvariant()
  if (($AllowedExt -notcontains $ext) -and ($AllowedExactNames -notcontains $f.Name.ToLowerInvariant())) {
    continue
  }

  $relFromMedia = $f.FullName.Substring($MediaRoot.Length).TrimStart('\', '/').Replace('\', '/')
  $hash = (Get-FileHash -Path $f.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
  $updatedIso = $f.LastWriteTimeUtc.ToString("yyyy-MM-ddTHH:mm:ssZ")

  $FileEntries += [ordered]@{
    path      = $relFromMedia
    repoPath  = "media/$relFromMedia"
    sha256    = $hash
    size      = [int64]$f.Length
    updatedAt = $updatedIso
  }
}

$NowUtc = (Get-Date).ToUniversalTime()
$ManifestObj = [ordered]@{
  version       = $NowUtc.ToString("yyyy-MM-ddTHH:mm:ssZ")
  generatedAtMs = [int64]([DateTimeOffset]$NowUtc).ToUnixTimeMilliseconds()
  baseUrl       = $BaseMediaUrl
  fileCount     = $FileEntries.Count
  files         = $FileEntries
}

$ManifestPath = Join-Path $RepoRoot "manifest.json"
$JsonText = $ManifestObj | ConvertTo-Json -Depth 6
[System.IO.File]::WriteAllText($ManifestPath, $JsonText, (New-Object System.Text.UTF8Encoding($false)))

Write-Host "[nye-show-media] Generated manifest.json ($($FileEntries.Count) media file(s))."

if ($NoPush) {
  exit 0
}

git add -A
$status = git status --porcelain
if (-not $status) {
  Write-Host "[nye-show-media] Working tree clean — pushing any unpushed commits..."
  git push -u origin $Branch
  exit $LASTEXITCODE
}

if ([string]::IsNullOrWhiteSpace($Message)) {
  $Message = "Sync NYE show media ($($FileEntries.Count) files) @ $($NowUtc.ToString('yyyy-MM-dd HH:mm:ss')) UTC"
}

git commit -m $Message
git push -u origin $Branch
exit $LASTEXITCODE
