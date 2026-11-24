<#
.SYNOPSIS
    Builds release artifacts for Handwrite Studio (Windows x64 and/or Android APK).
#>
[CmdletBinding()]
param(
    [ValidateSet("windows", "android")]
    [string[]]$Platforms = @("windows", "android"),

    [string]$OutputDir = ""
)

$ErrorActionPreference = "Stop"

$AppDir = Split-Path -Parent $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($OutputDir)) {
    $OutputDir = Join-Path $AppDir "build\release_artifacts"
}

$results = New-Object System.Collections.Generic.List[object]
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

Push-Location $AppDir
try {
    if ($Platforms -contains "windows") {
        Write-Host "`n--- [Windows Release x64] ---"
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        & flutter build windows --release
        if ($LASTEXITCODE -ne 0) { throw "flutter build windows failed" }
        $sw.Stop()

        $winSrc = Join-Path $AppDir "build\windows\x64\runner\Release"
        $winDest = Join-Path $OutputDir "windows"
        if (Test-Path $winDest) { Remove-Item -Path $winDest -Recurse -Force }
        New-Item -ItemType Directory -Force -Path $winDest | Out-Null
        Copy-Item -Path (Join-Path $winSrc "*") -Destination $winDest -Recurse -Force

        $totalBytes = (Get-ChildItem -Path $winDest -Recurse -File | Measure-Object -Property Length -Sum).Sum
        $results.Add([PSCustomObject]@{
            Platform = "windows"
            Artifact = $winDest
            SizeMB   = [math]::Round($totalBytes / 1MB, 2)
            Seconds  = [math]::Round($sw.Elapsed.TotalSeconds, 1)
        })
    }

    if ($Platforms -contains "android") {
        Write-Host "`n--- [Android Release APK] ---"
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        & flutter build apk --release
        if ($LASTEXITCODE -ne 0) { throw "flutter build apk failed" }
        $sw.Stop()

        $apkSrc = Join-Path $AppDir "build\app\outputs\flutter-apk\app-release.apk"
        if (-not (Test-Path $apkSrc)) { throw "Expected APK not found: $apkSrc" }
        $androidOutDir = Join-Path $OutputDir "android"
        New-Item -ItemType Directory -Force -Path $androidOutDir | Out-Null
        $apkDest = Join-Path $androidOutDir "handwrite-studio-release.apk"
        Copy-Item -Path $apkSrc -Destination $apkDest -Force

        $apkBytes = (Get-Item $apkDest).Length
        $results.Add([PSCustomObject]@{
            Platform = "android"
            Artifact = $apkDest
            SizeMB   = [math]::Round($apkBytes / 1MB, 2)
            Seconds  = [math]::Round($sw.Elapsed.TotalSeconds, 1)
        })
    }
}
finally {
    Pop-Location
}

Write-Host ""
Write-Host "============================================================"
Write-Host " Build Summary ($($results.Count) artifacts)"
Write-Host "============================================================"
$results | Format-Table -AutoSize
