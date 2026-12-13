[CmdletBinding()]
param(
    [string]$DataPath,
    [string]$SourcePath,
    [switch]$Update,
    [switch]$NonInteractive
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
if (!$SourcePath -and !$Update) {
    $scriptDirectory = $PSScriptRoot
    if (!$scriptDirectory) { $scriptDirectory = Split-Path -Parent $MyInvocation.MyCommand.Path }
    if (!$scriptDirectory) { throw 'Nao foi possivel localizar a pasta do instalador.' }
    $SourcePath = [IO.Path]::GetFullPath((Join-Path $scriptDirectory '../..'))
}
function Confirm-Game([string]$Path) {
    $conf = Join-Path $Path 'game.conf'
    if (!(Test-Path -LiteralPath $conf -PathType Leaf) -or
        !(Test-Path -LiteralPath (Join-Path $Path 'mods/lifecraft_world/init.lua') -PathType Leaf)) {
        throw "Nao e uma pasta Life Craft valida: $Path"
    }
    if ((Get-Content -LiteralPath $conf -Raw) -notmatch '(?m)^title\s*=\s*Life Craft\s*$') {
        throw "Identidade do jogo nao reconhecida: $Path"
    }
}
function Assert-PlainDirectory([string]$Path) {
    $dir = Get-Item -LiteralPath $Path -Force
    if (!$dir.PSIsContainer -or ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "Pasta invalida ou link de redirecionamento: $Path"
    }
}
function Resolve-DataPath {
    if (!$DataPath) {
        if ($NonInteractive) { throw 'Informe -DataPath no modo nao interativo.' }
        $candidates = @()
        if ($env:APPDATA) {
            foreach ($name in @('Luanti','Minetest')) {
                $p = Join-Path $env:APPDATA $name
                if (Test-Path -LiteralPath $p -PathType Container) { $candidates += $p }
            }
        }
        Write-Host 'Informe a pasta de dados do Luanti (a que contem games e/ou worlds).'
        Write-Host 'Em uma instalacao portatil, informe a pasta principal do Luanti.'
        if ($candidates.Count -eq 1) {
            $answer = Read-Host "Pasta [$($candidates[0])]"
            if (!$answer) { $answer = $candidates[0] }
        } else {
            foreach ($p in $candidates) { Write-Host "Encontrada: $p" }
            $answer = Read-Host 'Pasta de dados'
        }
    } else { $answer = $DataPath }
    if ([string]::IsNullOrWhiteSpace($answer)) { throw 'Nenhuma pasta informada.' }
    $answer = [Environment]::ExpandEnvironmentVariables($answer.Trim().Trim('"'))
    if (!(Test-Path -LiteralPath $answer -PathType Container)) {
        throw 'A pasta deve existir. Instale e abra o Luanti primeiro.'
    }
    $resolved = (Resolve-Path -LiteralPath $answer).ProviderPath
    if ($resolved.TrimEnd('\','/') -eq [IO.Path]::GetPathRoot($resolved).TrimEnd('\','/')) {
        throw 'Escolha a pasta de dados do Luanti, nao a raiz de um disco.'
    }
    Assert-PlainDirectory $resolved
    return $resolved
}
function Copy-Game([string]$Source,[string]$Stage) {
    Confirm-Game $Source
    $required = @('game.conf','minetest.conf','VERSION','README.md','mods','docs','install.bat','update.bat')
    foreach ($name in $required) {
        $p = Join-Path $Source $name
        if (!(Test-Path -LiteralPath $p)) { throw "Arquivo ou pasta ausente: $name" }
        Copy-Item -LiteralPath $p -Destination $Stage -Recurse
    }
    $windows = Join-Path $Stage 'tools/windows'
    New-Item -ItemType Directory -Path $windows -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $Source 'tools/windows/install.ps1') -Destination $windows
    foreach ($name in @('LICENSE','LICENSE.md','COPYING')) {
        $p = Join-Path $Source $name
        if (Test-Path -LiteralPath $p -PathType Leaf) { Copy-Item -LiteralPath $p -Destination $Stage }
    }
    Confirm-Game $Stage
    $version = (Get-Content -LiteralPath (Join-Path $Stage 'VERSION') -Raw).Trim()
    if ($version -notmatch '^\d+\.\d+\.\d+$') { throw 'VERSION invalida.' }
    return $version
}
if (Get-Process -Name 'luanti','minetest','luantiserver','minetestserver' -ErrorAction SilentlyContinue) {
    throw 'Feche o Luanti antes de instalar ou atualizar o jogo.'
}
$data = Resolve-DataPath
$games = Join-Path $data 'games'
$target = Join-Path $games 'lifecraft'
$backups = Join-Path $data 'lifecraft-backups'
Write-Host "Destino: $target"
Write-Host 'Somente os arquivos do jogo serao substituidos. Worlds nao sera alterada.'
if ($Update) { Write-Host 'A atualizacao baixara o codigo da main de SrTristeSad/Life-Craft.' }
if (!$NonInteractive -and (Read-Host 'Confirmar? [S/N]') -notmatch '^[sS]$') {
    Write-Host 'Cancelado.'
    return
}
if (Test-Path -LiteralPath $games) { Assert-PlainDirectory $games }
else { New-Item -ItemType Directory -Path $games | Out-Null }
if (Test-Path -LiteralPath $target) {
    Assert-PlainDirectory $target
    Confirm-Game $target
    if ((Test-Path -LiteralPath (Join-Path $target 'worlds')) -or
        (Test-Path -LiteralPath (Join-Path $target 'world.mt'))) {
        throw 'Foram encontrados saves dentro da pasta do jogo. Mova-os manualmente para a pasta worlds do Luanti antes de atualizar.'
    }
}
if (Test-Path -LiteralPath $backups) { Assert-PlainDirectory $backups }
$token = [Guid]::NewGuid().ToString('N')
$stage = Join-Path $data ('.lifecraft-stage-' + $token)
$download = $null
$backup = $null
try {
    if ($Update) {
        $download = Join-Path ([IO.Path]::GetTempPath()) ('lifecraft-download-' + $token)
        New-Item -ItemType Directory -Path $download | Out-Null
        $zip = Join-Path $download 'source.zip'
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/SrTristeSad/Life-Craft/archive/refs/heads/main.zip' -OutFile $zip
        $expanded = Join-Path $download 'expanded'
        Expand-Archive -LiteralPath $zip -DestinationPath $expanded
        $roots = @(Get-ChildItem -LiteralPath $expanded -Directory)
        if ($roots.Count -ne 1) { throw 'Estrutura inesperada no ZIP do GitHub.' }
        $SourcePath = $roots[0].FullName
    }
    New-Item -ItemType Directory -Path $stage | Out-Null
    $version = Copy-Game $SourcePath $stage
    if (Test-Path -LiteralPath $target) {
        if (!(Test-Path -LiteralPath $backups)) { New-Item -ItemType Directory -Path $backups | Out-Null }
        $backup = Join-Path $backups ('lifecraft-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + $token.Substring(0,8))
        Move-Item -LiteralPath $target -Destination $backup
    }
    try {
        Move-Item -LiteralPath $stage -Destination $target
    } catch {
        if ($backup -and !(Test-Path -LiteralPath $target)) {
            Move-Item -LiteralPath $backup -Destination $target
        }
        throw
    }
    Write-Host "Life Craft $version instalado com sucesso." -ForegroundColor Green
    if ($backup) { Write-Host "Arquivos da versao anterior: $backup" }
    Write-Host 'Abra o Luanti e selecione Life Craft.'
} finally {
    if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
    if ($download -and (Test-Path -LiteralPath $download)) { Remove-Item -LiteralPath $download -Recurse -Force }
}
