$ErrorActionPreference = 'Stop'
$root = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
$runtime = Join-Path $root 'runtime'
$exe = Join-Path $runtime 'bin/luanti.exe'
if (!(Test-Path -LiteralPath $exe)) {
    $temp = Join-Path ([IO.Path]::GetTempPath()) ('lifecraft-engine-' + [Guid]::NewGuid().ToString('N'))
    try {
        New-Item -ItemType Directory -Path $temp | Out-Null
        $zip = Join-Path $temp 'engine.zip'
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        Write-Host 'Baixando motor oficial Luanti (somente na primeira vez)...'
        Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/luanti-org/luanti/releases/download/5.18.1/luanti-5.18.1-win64.zip' -OutFile $zip
        if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne 'f83e985f3cad0ea69bc121086a15f2fdb726f282ff5e429fe998df91fa33d2fc') { throw 'Checksum do motor invalido.' }
        Expand-Archive -LiteralPath $zip -DestinationPath (Join-Path $temp 'expanded')
        $found = @(Get-ChildItem -LiteralPath (Join-Path $temp 'expanded') -Filter luanti.exe -Recurse -File | Where-Object { $_.Directory.Name -eq 'bin' })
        if ($found.Count -ne 1) { throw 'Executavel do motor nao localizado.' }
        if (Test-Path -LiteralPath $runtime) { throw 'Runtime incompleto. Renomeie a pasta runtime antes de tentar novamente.' }
        Move-Item -LiteralPath $found[0].Directory.Parent.FullName -Destination $runtime
    } finally { if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Recurse -Force } }
}
$env:MINETEST_USER_PATH = $runtime
$games = Join-Path $runtime 'games'
$game = Join-Path $games 'lifecraft'
if (!(Test-Path -LiteralPath (Join-Path $game 'game.conf'))) {
    New-Item -ItemType Directory -Path $game -Force | Out-Null
}
foreach ($name in @('game.conf','minetest.conf','VERSION','mods')) {
    Copy-Item -LiteralPath (Join-Path $root $name) -Destination $game -Recurse -Force
}
if ($env:LIFECRAFT_PREPARE_ONLY -ne '1') {
    Start-Process -FilePath $exe -WorkingDirectory (Join-Path $runtime 'bin') -ArgumentList '--gameid','lifecraft'
}
