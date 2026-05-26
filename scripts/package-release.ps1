$ErrorActionPreference = "Stop"

$source = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "..")).Path
$dist = Join-Path $source "dist"
$stagingRoot = Join-Path $dist "release-staging"
$extensionSlug = "sixure-extension-base"
$excluded = @(".git", "node_modules", "dist", "scripts", ".debug", ".gitignore", "package.json")

function Assert-ChildPath {
    param(
        [string] $Parent,
        [string] $Child
    )

    $parentFullPath = [System.IO.Path]::GetFullPath($Parent)
    $childFullPath = [System.IO.Path]::GetFullPath($Child)
    $parentPrefix = $parentFullPath.TrimEnd("\", "/") + [System.IO.Path]::DirectorySeparatorChar

    if (-not $childFullPath.StartsWith($parentPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Resolved path is outside expected parent: $childFullPath"
    }
}

function Copy-Project {
    param(
        [string] $Destination,
        [string] $RemoveInstaller
    )

    Assert-ChildPath -Parent $stagingRoot -Child $Destination

    if (Test-Path -LiteralPath $Destination) {
        Remove-Item -LiteralPath $Destination -Recurse -Force
    }

    New-Item -ItemType Directory -Path $Destination -Force | Out-Null

    Get-ChildItem -LiteralPath $source -Force |
        Where-Object { $excluded -notcontains $_.Name } |
        ForEach-Object {
            Copy-Item -LiteralPath $_.FullName -Destination $Destination -Recurse -Force
        }

    $installerToRemove = Join-Path $Destination $RemoveInstaller
    if (Test-Path -LiteralPath $installerToRemove) {
        Remove-Item -LiteralPath $installerToRemove -Force
    }
}

function New-ReleaseZip {
    param(
        [string] $Platform,
        [string] $RemoveInstaller
    )

    $staging = Join-Path $stagingRoot "$extensionSlug-$Platform"
    $zipPath = Join-Path $dist "$extensionSlug-$Platform.zip"

    Copy-Project -Destination $staging -RemoveInstaller $RemoveInstaller

    if (Test-Path -LiteralPath $zipPath) {
        Remove-Item -LiteralPath $zipPath -Force
    }

    Compress-Archive -Path (Join-Path $staging "*") -DestinationPath $zipPath -Force
    Write-Host "Created $zipPath"
}

if (-not (Test-Path -LiteralPath $dist)) {
    New-Item -ItemType Directory -Path $dist -Force | Out-Null
}

if (-not (Test-Path -LiteralPath $stagingRoot)) {
    New-Item -ItemType Directory -Path $stagingRoot -Force | Out-Null
}

New-ReleaseZip -Platform "windows" -RemoveInstaller "install-mac.sh"
New-ReleaseZip -Platform "mac" -RemoveInstaller "install-win.bat"

Write-Host "Release packages are ready in $dist"
