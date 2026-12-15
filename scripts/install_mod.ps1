param(
    [string]$ModsDir = "",
    [switch]$Link
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$SourceModDir = Join-Path $RepoRoot "mod"

if (-not (Test-Path (Join-Path $SourceModDir "data\items.lua"))) {
    Write-Warning "mod\data\items.lua not found."
}

if (-not $ModsDir) {
    $Candidates = @(
        "C:\Program Files (x86)\Steam\steamapps\common\The Binding of Isaac Rebirth\mods",
        "C:\Program Files\Steam\steamapps\common\The Binding of Isaac Rebirth\mods",
        (Join-Path $env:USERPROFILE "Documents\My Games\Binding of Isaac Repentance\mods")
    )
    foreach ($Candidate in $Candidates) {
        if (Test-Path $Candidate) {
            $ModsDir = $Candidate
            break
        }
    }
}

if (-not $ModsDir) {
    Write-Error "Could not auto-detect your Binding of Isaac Repentance 'mods' folder. Pass it explicitly with: .\scripts\install_mod.ps1 -ModsDir 'D:\SteamLibrary\steamapps\common\The Binding of Isaac Rebirth\mods'"
}

$TargetDir = Join-Path $ModsDir "isaac_aux"

if (Test-Path $TargetDir) {
    Write-Host "Removing existing installation at $TargetDir..."
    Remove-Item -Recurse -Force $TargetDir
}

if ($Link) {
    Write-Host "Creating junction from $TargetDir -> $SourceModDir..."
    New-Item -ItemType Junction -Path $TargetDir -Target $SourceModDir | Out-Null
} else {
    Write-Host "Copying mod files to $TargetDir..."
    Copy-Item -Recurse -Force $SourceModDir $TargetDir
}

Write-Host "Done! Launch Binding of Isaac: Repentance and enable 'Isaac Aux' in the Mods menu."
