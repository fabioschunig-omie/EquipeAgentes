# Copia a equipe deste repositorio para a pasta de usuario do Claude Code (%USERPROFILE%\.claude)
# e prepara o cerebro, a pasta de notas que a equipe le e atualiza.
# Uso:
#   .\instalar.ps1                    instala, sobrescrevendo os arquivos da equipe
#   .\instalar.ps1 -Conferir          so compara; sai com 1 se a instalacao estiver diferente do repositorio
#   .\instalar.ps1 -Cerebro <pasta>   instala e passa a usar essa pasta como cerebro
# So toca nos arquivos listados aqui: outros agentes e skills do usuario ficam como estao.
# No cerebro, so o LEIA-ME.md e o .gitattributes sao sobrescritos: as notas sao do usuario e
# nunca sao alteradas aqui.
param([switch]$Conferir, [string]$Cerebro)
$ErrorActionPreference = 'Stop'
$utf8 = New-Object Text.UTF8Encoding($false)

$destino = Join-Path $env:USERPROFILE '.claude'
# Arquivo de uma linha com o caminho do cerebro. E dele que a skill le onde o cerebro esta.
$ponteiro = Join-Path $destino 'equipe\cerebro.txt'
$registrado = ''
if (Test-Path -LiteralPath $ponteiro) { $registrado = ([IO.File]::ReadAllText($ponteiro, $utf8)).Trim() }

# Pasta do cerebro: a informada, a ja registrada ou, na falta das duas, "Cerebro" ao lado deste repositorio.
if ($Cerebro) { $Cerebro = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Cerebro) }
elseif ($registrado) { $Cerebro = $registrado }
else { $Cerebro = Join-Path (Split-Path $PSScriptRoot -Parent) 'Cerebro' }

# Pasta do repositorio -> pasta de destino. So os arquivos do primeiro nivel de cada pasta sao copiados.
$pastas = [ordered]@{
    'agents'        = Join-Path $destino 'agents'
    'skills\equipe' = Join-Path $destino 'skills\equipe'
    'equipe'        = Join-Path $destino 'equipe'
}
# Arquivos que versoes anteriores instalaram e que deixaram de existir.
$aposentados = @('skills\demanda\SKILL.md')
# No cerebro: arquivos que so sao criados se faltarem, e as pastas das notas.
$soSeFaltar = @('preferencias.md')
$pastasCerebro = @('projetos', 'licoes', 'ideias', 'arquivo')

$script:diferentes = 0
function Write-Situacao([string]$Situacao, [string]$Alvo) {
    Write-Output ("{0,-28} {1}" -f $Situacao, $Alvo)
}

# Compara um arquivo do repositorio com a copia instalada e, fora do -Conferir, atualiza a copia.
function Sync-Arquivo([string]$De, [string]$Alvo) {
    $situacao = 'igual'
    if (-not (Test-Path -LiteralPath $Alvo)) { $situacao = 'ausente' }
    elseif ((Get-FileHash -LiteralPath $Alvo).Hash -ne (Get-FileHash -LiteralPath $De).Hash) { $situacao = 'diferente' }

    if ($situacao -ne 'igual') {
        $script:diferentes++
        if (-not $Conferir) {
            $null = New-Item -ItemType Directory -Force (Split-Path $Alvo -Parent)
            Copy-Item -LiteralPath $De -Destination $Alvo -Force
            $situacao = "instalado (estava $situacao)"
        }
    }
    Write-Situacao $situacao $Alvo
}

foreach ($origem in $pastas.Keys) {
    foreach ($arquivo in Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot $origem) -File) {
        Sync-Arquivo $arquivo.FullName (Join-Path $pastas[$origem] $arquivo.Name)
    }
}

foreach ($relativo in $aposentados) {
    $alvo = Join-Path $destino $relativo
    if (-not (Test-Path -LiteralPath $alvo)) { continue }
    $script:diferentes++
    if ($Conferir) { Write-Situacao 'sobrando' $alvo; continue }
    Remove-Item -LiteralPath $alvo -Force
    $pasta = Split-Path $alvo -Parent
    if (-not (Get-ChildItem -LiteralPath $pasta -Force)) { Remove-Item -LiteralPath $pasta -Force }
    Write-Situacao 'removido (aposentado)' $alvo
}

# Todo arquivo da pasta cerebro vai para o cerebro, inclusive o .gitattributes, que fixa o fim
# de linha em LF para a comparacao por hash nao acusar diferenca depois que o Git regrava um arquivo.
foreach ($arquivo in Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'cerebro') -File) {
    $alvo = Join-Path $Cerebro $arquivo.Name
    if (($soSeFaltar -contains $arquivo.Name) -and (Test-Path -LiteralPath $alvo)) {
        Write-Situacao 'do usuario (mantido)' $alvo
        continue
    }
    Sync-Arquivo $arquivo.FullName $alvo
}
foreach ($nome in $pastasCerebro) {
    $pasta = Join-Path $Cerebro $nome
    if (Test-Path -LiteralPath $pasta) { continue }
    $script:diferentes++
    if ($Conferir) { Write-Situacao 'ausente' $pasta; continue }
    $null = New-Item -ItemType Directory -Force $pasta
    Write-Situacao 'criada' $pasta
}

if ($registrado -ne $Cerebro) {
    $script:diferentes++
    if ($Conferir) { Write-Situacao 'diferente' $ponteiro }
    else {
        [IO.File]::WriteAllText($ponteiro, $Cerebro, $utf8)
        Write-Situacao 'registrado' $ponteiro
    }
}

# O Git guarda o historico das notas. Sem o Git instalado, o cerebro funciona do mesmo jeito.
if (-not $Conferir -and -not (Test-Path -LiteralPath (Join-Path $Cerebro '.git')) -and (Get-Command git -ErrorAction SilentlyContinue)) {
    & git -C $Cerebro init --quiet --initial-branch=main
    Write-Situacao 'repositorio Git criado' $Cerebro
}

if ($Conferir) {
    if ($script:diferentes) {
        Write-Output "$script:diferentes item(ns) diferem do repositorio. Se a mudanca foi feita em .claude, traga-a para o repositorio antes de instalar."
        exit 1
    }
    Write-Output 'A instalacao esta igual ao repositorio.'
}
else {
    Write-Output "$script:diferentes item(ns) instalado(s). Equipe em $destino; cerebro em $Cerebro."
}
