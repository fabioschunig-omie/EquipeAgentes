# Copia a equipe deste repositorio para a pasta de usuario do Claude Code (%USERPROFILE%\.claude).
# Uso:
#   .\instalar.ps1             instala, sobrescrevendo os arquivos da equipe
#   .\instalar.ps1 -Conferir   so compara; sai com 1 se a instalacao estiver diferente do repositorio
# So toca nos arquivos listados aqui: outros agentes e skills do usuario ficam como estao.
param([switch]$Conferir)
$ErrorActionPreference = 'Stop'

$destino = Join-Path $env:USERPROFILE '.claude'
# Pasta do repositorio -> pasta em .claude
$pastas = [ordered]@{
    'agents'         = 'agents'
    'skills\demanda' = 'skills\demanda'
    'equipe'         = 'equipe'
}

$diferentes = 0
foreach ($origem in $pastas.Keys) {
    $de = Join-Path $PSScriptRoot $origem
    $para = Join-Path $destino $pastas[$origem]
    foreach ($arquivo in Get-ChildItem -LiteralPath $de -File) {
        $alvo = Join-Path $para $arquivo.Name
        $situacao = 'igual'
        if (-not (Test-Path -LiteralPath $alvo)) { $situacao = 'ausente' }
        elseif ((Get-FileHash -LiteralPath $alvo).Hash -ne (Get-FileHash -LiteralPath $arquivo.FullName).Hash) { $situacao = 'diferente' }

        if ($situacao -ne 'igual') {
            $diferentes++
            if (-not $Conferir) {
                $null = New-Item -ItemType Directory -Force $para
                Copy-Item -LiteralPath $arquivo.FullName -Destination $alvo -Force
                $situacao = "instalado (estava $situacao)"
            }
        }
        Write-Output ("{0,-28} {1}" -f $situacao, $alvo)
    }
}

if ($Conferir) {
    if ($diferentes) {
        Write-Output "$diferentes arquivo(s) diferem do repositorio. Se a mudanca foi feita em .claude, traga-a para o repositorio antes de instalar."
        exit 1
    }
    Write-Output 'A instalacao esta igual ao repositorio.'
}
else {
    Write-Output "$diferentes arquivo(s) instalado(s) em $destino."
}
