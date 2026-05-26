$ErrorActionPreference = "Stop"

$source = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "..")).Path
$targetRoot = Join-Path $env:APPDATA "Adobe\CEP\extensions"
$extensionId = "com.sixure.aftereffects.base"
$target = Join-Path $targetRoot $extensionId
$excluded = @(".git", "node_modules", "dist")

if (-not (Test-Path -LiteralPath $targetRoot)) {
    New-Item -ItemType Directory -Path $targetRoot -Force | Out-Null
}

$resolvedRoot = (Resolve-Path -LiteralPath $targetRoot).Path
$targetFullPath = [System.IO.Path]::GetFullPath($target)
$rootPrefix = $resolvedRoot.TrimEnd("\", "/") + [System.IO.Path]::DirectorySeparatorChar

if (-not $targetFullPath.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "Resolved target is outside the CEP extensions folder: $targetFullPath"
}

if (Test-Path -LiteralPath $targetFullPath) {
    Remove-Item -LiteralPath $targetFullPath -Recurse -Force
}

New-Item -ItemType Directory -Path $targetFullPath -Force | Out-Null

Get-ChildItem -LiteralPath $source -Force |
    Where-Object { $excluded -notcontains $_.Name } |
    ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $targetFullPath -Recurse -Force
    }

Write-Host "Installed development extension to $targetFullPath"
