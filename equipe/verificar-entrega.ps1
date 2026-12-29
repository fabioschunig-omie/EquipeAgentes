# Stop (SubagentStop) do desenvolvedor e do testador: o agente so encerra com o projeto saudavel.
#   desenvolvedor: o comando verificacao.testar precisa passar.
#   testador: so verificacao.compilar, porque um teste falhando pode ser justamente o bug encontrado.
# Os comandos vem de .claude/equipe.json e rodam no PowerShell, a partir da raiz do projeto.
# Depois de $LimiteBloqueios devolucoes, libera para nao prender o agente em um ciclo.
$LimiteBloqueios = 3
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)
. (Join-Path $PSScriptRoot 'equipe-comum.ps1')

$entrada = Read-EntradaHook

# O agente parou para pedir uma decisao: o trabalho pode estar legitimamente incompleto.
if ("$($entrada.last_assistant_message)" -match '^\W*DECIS.O NECESS.RIA') { exit 0 }

$raiz = Get-RaizProjeto
$config = Get-ConfigEquipe $raiz
# Projeto nao preparado: a trava de papeis ja impediu qualquer edicao.
if (-not $config) { exit 0 }

$etapa = if ($entrada.agent_type -eq 'testador') { 'compilar' } else { 'testar' }
$comando = $config.verificacao.$etapa
# Projeto sem esse comando (por exemplo, compilacao so na IDE): nada a verificar aqui.
if (-not $comando) { exit 0 }

$id = "$($entrada.agent_id)" -replace '[^\w-]', ''
$contador = Join-Path ([IO.Path]::GetTempPath()) "equipe-agentes-$id.txt"

Set-Location -LiteralPath $raiz
$global:LASTEXITCODE = 0
$saida = Invoke-Expression "& { $comando } 2>&1"
if ($LASTEXITCODE -eq 0) {
    Remove-Item $contador -ErrorAction SilentlyContinue
    exit 0
}

$bloqueios = 0
if (Test-Path $contador) { $bloqueios = [int](Get-Content $contador) }
if ($bloqueios -ge $LimiteBloqueios) {
    Remove-Item $contador
    exit 0
}
Set-Content $contador ($bloqueios + 1)

$resumo = ($saida | Select-Object -Last 40 | ForEach-Object { "$_" }) -join "`n"
[Console]::Error.WriteLine("Verificacao $($bloqueios + 1) de ${LimiteBloqueios}: '$comando' falhou. Corrija a causa e atualize seu relatorio.`n$resumo")
exit 2
