# Builds dist\PickyLooter-<version>.zip for uploading to CurseForge. The version comes from the vX.Y.Z tag on HEAD
# and fills the .toc's @project-version@ (the BigWigs packager does the same from the tag).
# Test build from an untagged commit: -Version 1.2.3-test
# The zip holds one top-level PickyLooter/ folder. Lessons from earlier releases (WaterboyReimagined\release.ps1):
# entries use forward slashes (Compress-Archive on Windows PowerShell 5.1 writes backslashes) and are dated
# 00:00 UTC of today, like the commits, so the zip doesn't show when you worked.
param([string]$Version)
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$src = Join-Path $PSScriptRoot "PickyLooter"

$tag = $null
if (-not $Version) {
    # git writes to stderr on an untagged commit, which "Stop" would turn into an error
    $ErrorActionPreference = "Continue"
    # Only a plain vX.Y.Z tag is a release (no candidate/ or pre-release tags)
    $tag = git -C $PSScriptRoot describe --tags --exact-match --match "v[0-9]*.[0-9]*.[0-9]*" --exclude "*-*" 2>$null
    $ErrorActionPreference = "Stop"
    if (-not $tag) { Write-Error "HEAD has no release tag. Tag the release on main first (git tag vX.Y.Z), or pass -Version for a test build."; exit 1 }
    $Version = $tag -replace "^v", ""
}
# The TOC gets the plain X.Y.Z (versions are X.Y.Z only)
$tocVersion = $Version

$dist = Join-Path $PSScriptRoot "dist"
New-Item -ItemType Directory -Force $dist | Out-Null
$zipPath = Join-Path $dist "PickyLooter-$Version.zip"
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }

$stamp = [DateTimeOffset]::new([DateTime]::UtcNow.Date, [TimeSpan]::Zero)
# Dev-only files sit in the TOC's #@do-not-package@ block (the BigWigs packager drops it the same way):
# leave them out of the zip and drop the block from the TOC.
$devBlock = '(?s)#@do-not-package@.*?#@end-do-not-package@\r?\n?'
$tocText = [IO.File]::ReadAllText((Join-Path $src "PickyLooter.toc"))
$devFiles = @([regex]::Matches($tocText, $devBlock) | ForEach-Object { $_.Value -split "`r?`n" } |
    ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith("#") })
$files = @(Get-ChildItem $src -Recurse -File | Where-Object { $devFiles -notcontains $_.Name })
$zip = [System.IO.Compression.ZipFile]::Open($zipPath, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($f in $files) {
        $name = "PickyLooter/" + $f.FullName.Substring($src.Length + 1).Replace('\', '/')
        $entry = $zip.CreateEntry($name, [System.IO.Compression.CompressionLevel]::Optimal)
        $entry.LastWriteTime = $stamp
        if ($f.Extension -eq ".toc") {
            # fill the version token, keeping the file's bytes otherwise
            $bytes = [Text.Encoding]::UTF8.GetBytes(([regex]::Replace([IO.File]::ReadAllText($f.FullName), $devBlock, "")).Replace("@project-version@", $tocVersion))
        } else {
            $bytes = [IO.File]::ReadAllBytes($f.FullName)
        }
        $out = $entry.Open()
        try { $out.Write($bytes, 0, $bytes.Length) } finally { $out.Dispose() }
    }
    # The license travels with the addon (tools/check-zip.js requires PickyLooter/LICENSE)
    $lic = $zip.CreateEntry("PickyLooter/LICENSE", [System.IO.Compression.CompressionLevel]::Optimal)
    $lic.LastWriteTime = $stamp
    $licBytes = [IO.File]::ReadAllBytes((Join-Path $PSScriptRoot "LICENSE"))
    $out = $lic.Open()
    try { $out.Write($licBytes, 0, $licBytes.Length) } finally { $out.Dispose() }
} finally { $zip.Dispose() }

Write-Host "Built $zipPath ($($files.Count) files, version $tocVersion)"
