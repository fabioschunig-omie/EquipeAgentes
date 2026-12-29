# PreToolUse (Edit|Write) dos agentes da equipe: cada agente so altera o que cabe ao seu papel.
# As pastas de cada papel vem de .claude/equipe.json, no projeto. Sem esse arquivo, nada e editado.
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)
. (Join-Path $PSScriptRoot 'equipe-comum.ps1')

function Block-Edicao([string]$Motivo) {
    [Console]::Error.WriteLine("Trava de papeis: $Motivo")
    exit 2
}

try {
    $entrada = Read-EntradaHook
    $agente = $entrada.agent_type
    # Sessao principal (orquestrador e usuario): sem restricao de papel.
    if (-not $agente) { exit 0 }

    $raiz = Get-RaizProjeto
    $config = Get-ConfigEquipe $raiz
    $arquivo = $entrada.tool_input.file_path
    if (-not [IO.Path]::IsPathRooted($arquivo)) { $arquivo = Join-Path $entrada.cwd $arquivo }
    $arquivo = [IO.Path]::GetFullPath($arquivo)
}
catch {
    Block-Edicao "nao foi possivel validar a edicao ($($_.Exception.Message))."
}

if (-not $config) {
    Block-Edicao "este projeto nao foi preparado para a equipe (falta $NomeConfig). Nao edite nada: relate isso ao orquestrador."
}
if (-not $arquivo.StartsWith($raiz, [StringComparison]::OrdinalIgnoreCase)) {
    Block-Edicao 'agentes da equipe so alteram arquivos dentro do projeto.'
}
$relativo = $arquivo.Substring($raiz.Length).Replace('\', '/')
$pastas = $config.pastas

$doOrquestrador = @('.claude/', '.git/') + @($pastas.demandas) + @($config.reservado)
if (Test-Dentro $relativo $doOrquestrador) {
    Block-Edicao "'$relativo' pertence ao orquestrador. Relate a necessidade em vez de editar."
}
if ($agente -eq 'testador' -and -not (Test-Dentro $relativo $pastas.testes)) {
    Block-Edicao "o testador so altera as pastas de teste (pastas.testes em $NomeConfig). Se '$relativo' tem defeito, responda com BUG ENCONTRADO."
}
if ($agente -eq 'designer' -and -not (Test-Dentro $relativo $pastas.prototipos)) {
    Block-Edicao "o designer so altera a pasta de prototipos (pastas.prototipos em $NomeConfig). Relate a necessidade em vez de editar '$relativo'."
}
if ($agente -ne 'designer' -and (Test-Dentro $relativo $pastas.prototipos)) {
    Block-Edicao "'$relativo' e o prototipo aprovado e so o designer o altera. Relate a divergencia em vez de editar."
}
exit 0
