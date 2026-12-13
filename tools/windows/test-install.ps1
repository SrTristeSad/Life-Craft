[CmdletBinding()]
param([string]$OutputPath)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$installer = Join-Path $PSScriptRoot 'install.ps1'
$temp = Join-Path ([IO.Path]::GetTempPath()) ('Life Craft installer test ' + [Guid]::NewGuid().ToString('N'))
function Check([bool]$Ok,[string]$Message) {
    if (!$Ok) { throw "Installer test failed: $Message" }
}
try {
    $data = Join-Path $temp 'Luanti data'
    $world = Join-Path $data 'worlds/Existing farm'
    New-Item -ItemType Directory -Path $world -Force | Out-Null
    $save = Join-Path $world 'world.mt'
    Set-Content -LiteralPath $save -Value 'gameid = lifecraft'
    $hash = (Get-FileHash -LiteralPath $save).Hash
    & $installer -DataPath $data -SourcePath $root -NonInteractive
    $game = Join-Path $data 'games/lifecraft'
    Check (Test-Path -LiteralPath (Join-Path $game 'mods/lifecraft_life/init.lua')) 'first installation'
    Check (Test-Path -LiteralPath (Join-Path $game 'update.bat')) 'updater included'
    Check (Test-Path -LiteralPath (Join-Path $game 'tools/windows/install.ps1')) 'installed script included'
    Check (!(Test-Path -LiteralPath (Join-Path $game 'tests'))) 'development tests excluded'
    Check (!(Test-Path -LiteralPath (Join-Path $game 'tools/smoke_mod'))) 'engine test mod excluded'
    Set-Content -LiteralPath (Join-Path $game 'old-custom-file.txt') -Value 'preserve in backup'
    & $installer -DataPath $data -SourcePath $root -NonInteractive
    Check (!(Test-Path -LiteralPath (Join-Path $game 'old-custom-file.txt'))) 'clean replacement'
    $backups = @(Get-ChildItem -LiteralPath (Join-Path $data 'lifecraft-backups') -Directory)
    Check ($backups.Count -eq 1) 'one previous version backed up'
    Check (Test-Path -LiteralPath (Join-Path $backups[0].FullName 'old-custom-file.txt')) 'custom file preserved in backup'
    Check ((Get-FileHash -LiteralPath $save).Hash -eq $hash) 'world unchanged after upgrade'
    $rejected = $false
    try { & $installer -DataPath $data -SourcePath $world -NonInteractive } catch { $rejected = $true }
    Check $rejected 'invalid source rejected'
    Check (Test-Path -LiteralPath (Join-Path $game 'game.conf')) 'existing game survives invalid source'
    Check ((Get-FileHash -LiteralPath $save).Hash -eq $hash) 'world unchanged after failure'
    $unrelated = Join-Path $temp 'Other data'
    $unrelatedGame = Join-Path $unrelated 'games/lifecraft'
    New-Item -ItemType Directory -Path $unrelatedGame -Force | Out-Null
    Set-Content -LiteralPath (Join-Path $unrelatedGame 'game.conf') -Value 'title = Unrelated Game'
    $rejected = $false
    try { & $installer -DataPath $unrelated -SourcePath $root -NonInteractive } catch { $rejected = $true }
    Check $rejected 'unrelated game rejected'
    Check ((Get-Content -LiteralPath (Join-Path $unrelatedGame 'game.conf') -Raw).Trim() -eq 'title = Unrelated Game') 'unrelated game untouched'
    if ($OutputPath) {
        if (Test-Path -LiteralPath $OutputPath) { throw "Output already exists: $OutputPath" }
        New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null
        Get-ChildItem -LiteralPath $game -Force | ForEach-Object {
            Copy-Item -LiteralPath $_.FullName -Destination $OutputPath -Recurse
        }
    }
    Write-Host 'LIFECRAFT_WINDOWS_INSTALL_PASS'
} finally {
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Recurse -Force }
}
