$env:RIVE_HOME = Join-Path $PSScriptRoot '.tools\rive'
$cli = Join-Path $env:RIVE_HOME 'bin\rive.exe'
if (-not (Test-Path -LiteralPath $cli -PathType Leaf)) {
    throw 'Proje içindeki Rive CLI bulunamadı: .tools\rive\bin\rive.exe'
}
& $cli @args
exit $LASTEXITCODE
