$ErrorActionPreference = "Stop"

$versions = @("9", "10", "11", "12")

foreach ($version in $versions) {
    $path = "HKCU:\Software\Adobe\CSXS.$version"

    if (-not (Test-Path -LiteralPath $path)) {
        New-Item -Path $path -Force | Out-Null
    }

    New-ItemProperty -Path $path -Name "PlayerDebugMode" -Value "1" -PropertyType String -Force | Out-Null
}

Write-Host "CEP debug mode enabled for CSXS.9, CSXS.10, CSXS.11 and CSXS.12."
