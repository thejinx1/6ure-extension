$ErrorActionPreference = "Stop"

$source = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "..")).Path
$dist = Join-Path $source "dist"
$staging = Join-Path $dist "com.sixure.aftereffects.base"
$package = Join-Path $dist "sixure-after-effects-extension-base.zip"
$excluded = @(".git", "node_modules", "dist")

if (-not (Test-Path -LiteralPath $dist)) {
    New-Item -ItemType Directory -Path $dist -Force | Out-Null
}

$resolvedDist = (Resolve-Path -LiteralPath $dist).Path
$stagingFullPath = [System.IO.Path]::GetFullPath($staging)
$distPrefix = $resolvedDist.TrimEnd("\", "/") + [System.IO.Path]::DirectorySeparatorChar

if (-not $stagingFullPath.StartsWith($distPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "Resolved staging path is outside dist: $stagingFullPath"
}

if (Test-Path -LiteralPath $stagingFullPath) {
    Remove-Item -LiteralPath $stagingFullPath -Recurse -Force
}

if (Test-Path -LiteralPath $package) {
    Remove-Item -LiteralPath $package -Force
}

New-Item -ItemType Directory -Path $stagingFullPath -Force | Out-Null

Get-ChildItem -LiteralPath $source -Force |
    Where-Object { $excluded -notcontains $_.Name } |
    ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $stagingFullPath -Recurse -Force
    }

Compress-Archive -Path (Join-Path $stagingFullPath "*") -DestinationPath $package -Force

Write-Host "Created package: $package"
