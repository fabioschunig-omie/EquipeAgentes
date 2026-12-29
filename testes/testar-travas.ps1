# Testa as travas da equipe (guardar-papeis e verificar-entrega) em projetos ficticios.
# Uso: powershell -NoProfile -File testes\testar-travas.ps1    (sai com 1 se algum caso falhar)
# Nao depende de linguagem: os "comandos de verificacao" dos projetos ficticios so devolvem 0 ou 1.
$ErrorActionPreference = 'Stop'
$travas = Join-Path (Split-Path $PSScriptRoot -Parent) 'equipe'
$base = Join-Path ([IO.Path]::GetTempPath()) "equipe-agentes-teste-$([Guid]::NewGuid().ToString('N').Substring(0, 8))"
$utf8 = New-Object Text.UTF8Encoding($false)

function New-Projeto([string]$Nome, [string]$Config) {
    $pasta = Join-Path $base $Nome
    $null = New-Item -ItemType Directory -Force (Join-Path $pasta '.claude')
    if ($Config) { [IO.File]::WriteAllText((Join-Path $pasta '.claude\equipe.json'), $Config, $utf8) }
    return $pasta
}

# Roda a trava como o Claude Code roda: "& script; exit $LASTEXITCODE", com o JSON na entrada padrao.
function Invoke-Trava([string]$Trava, [string]$Projeto, $Dados) {
    $json = if ($Dados -is [string]) { $Dados } else { $Dados | ConvertTo-Json -Compress }
    $psi = New-Object Diagnostics.ProcessStartInfo
    $psi.FileName = 'powershell.exe'
    $psi.Arguments = "-NoProfile -Command `"& '$travas\$Trava'; exit `$LASTEXITCODE`""
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardInput = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.StandardErrorEncoding = $utf8
    $psi.EnvironmentVariables['CLAUDE_PROJECT_DIR'] = $Projeto.Replace('\', '/')
    $p = [Diagnostics.Process]::Start($psi)
    $saida = $p.StandardOutput.ReadToEndAsync()
    $erro = $p.StandardError.ReadToEndAsync()
    $bytes = $utf8.GetBytes($json)
    $p.StandardInput.BaseStream.Write($bytes, 0, $bytes.Length)
    $p.StandardInput.Close()
    $p.WaitForExit()
    return @{ Codigo = $p.ExitCode; Erro = $erro.Result.Trim() }
}

$script:falhas = 0
$script:total = 0
function Assert-Trava([string]$Caso, $Resultado, [int]$Esperado, [string]$Contem) {
    $script:total++
    $ok = $Resultado.Codigo -eq $Esperado -and (-not $Contem -or $Resultado.Erro -like "*$Contem*")
    if (-not $ok) { $script:falhas++ }
    $marca = if ($ok) { 'OK   ' } else { 'FALHA' }
    $resumo = ($Resultado.Erro -replace '\s+', ' ')
    if ($resumo.Length -gt 110) { $resumo = $resumo.Substring(0, 110) }
    Write-Output "$marca $Caso -> $($Resultado.Codigo) $resumo"
}

function Edicao([string]$Projeto, [string]$Agente, [string]$Arquivo) {
    $d = @{ cwd = $Projeto; tool_name = 'Edit'; tool_input = @{ file_path = $Arquivo } }
    if ($Agente) { $d.agent_type = $Agente }
    return Invoke-Trava 'guardar-papeis.ps1' $Projeto $d
}
function Fim([string]$Projeto, [string]$Agente, [string]$Id, [string]$Mensagem = '') {
    $d = @{ agent_type = $Agente; agent_id = $Id; last_assistant_message = $Mensagem; stop_hook_active = $false }
    return Invoke-Trava 'verificar-entrega.ps1' $Projeto $d
}

try {
    $completo = New-Projeto 'completo' @'
{
  "verificacao": { "compilar": "cmd /c exit 0", "testar": "./verifica.cmd falhar" },
  "pastas": { "demandas": "docs/demandas/", "testes": ["tests/", "testes-e2e/"],
              "prototipos": "docs/prototipos/", "capturas": "artifacts/telas/" },
  "reservado": ["CLAUDE.md", "build.cmd", "infra/"]
}
'@
    # So funciona se a trava rodar o comando a partir da raiz do projeto.
    [IO.File]::WriteAllText("$completo\verifica.cmd", "@echo off`r`nif `"%1`"==`"falhar`" (echo teste ficticio falhou& exit /b 1)`r`nexit /b 0`r`n")
    $passa = New-Projeto 'passa' '{ "verificacao": { "compilar": "cmd /c \"echo nao compila& exit 1\"", "testar": "cmd /c exit 0" } }'
    $minimo = New-Projeto 'minimo' '{}'
    $semConfig = New-Projeto 'sem-config' ''
    $invalido = New-Projeto 'invalido' '{ isto nao e json'
    $acento = "a$([char]0xE7)$([char]0xE3)o"

    Write-Output '--- guardar-papeis: papeis e pastas'
    Assert-Trava 'designer no prototipo' (Edicao $completo 'designer' 'docs\prototipos\tela.html') 0
    Assert-Trava 'designer, caminho absoluto com barra normal e acento' (Edicao $completo 'designer' ("$completo/docs/prototipos/$acento.html".Replace('\', '/'))) 0
    Assert-Trava 'designer no codigo' (Edicao $completo 'designer' 'src\Programa.cs') 2 'designer so altera'
    Assert-Trava 'designer saindo com ..' (Edicao $completo 'designer' 'docs\prototipos\..\..\src\A.cs') 2
    Assert-Trava 'designer em pasta de nome parecido' (Edicao $completo 'designer' 'docs\prototipos-x\a.html') 2
    Assert-Trava 'designer no plano' (Edicao $completo 'designer' 'docs\demandas\p.md') 2 'orquestrador'
    Assert-Trava 'desenvolvedor no codigo' (Edicao $completo 'desenvolvedor' 'src\A.cs') 0
    Assert-Trava 'desenvolvedor no prototipo' (Edicao $completo 'desenvolvedor' 'docs\prototipos\tela.html') 2 'so o designer'
    Assert-Trava 'desenvolvedor na configuracao da equipe' (Edicao $completo 'desenvolvedor' '.claude\equipe.json') 2 'orquestrador'
    Assert-Trava 'desenvolvedor no .git' (Edicao $completo 'desenvolvedor' '.git\config') 2
    Assert-Trava 'desenvolvedor no plano' (Edicao $completo 'desenvolvedor' 'docs\demandas\p.md') 2
    Assert-Trava 'desenvolvedor em arquivo reservado' (Edicao $completo 'desenvolvedor' 'CLAUDE.md') 2 'orquestrador'
    Assert-Trava 'desenvolvedor em arquivo reservado, outra caixa' (Edicao $completo 'desenvolvedor' 'BUILD.CMD') 2
    Assert-Trava 'desenvolvedor em pasta reservada' (Edicao $completo 'desenvolvedor' 'infra\x.yml') 2
    Assert-Trava 'arquivo reservado so vale na raiz' (Edicao $completo 'desenvolvedor' 'src\CLAUDE.md') 0
    Assert-Trava 'desenvolvedor fora do projeto' (Edicao $completo 'desenvolvedor' "$base\completo2\a.cs") 2 'dentro do projeto'
    Assert-Trava 'testador nos testes' (Edicao $completo 'testador' 'tests\A.cs') 0
    Assert-Trava 'testador na segunda pasta de testes' (Edicao $completo 'testador' 'testes-e2e\a.js') 0
    Assert-Trava 'testador no codigo, caminho relativo' (Edicao $completo 'testador' 'src/A.cs') 2 'BUG ENCONTRADO'
    Assert-Trava 'testador saindo com ..' (Edicao $completo 'testador' 'tests\..\src\A.cs') 2
    Assert-Trava 'testador no prototipo' (Edicao $completo 'testador' 'docs\prototipos\tela.html') 2
    Assert-Trava 'sessao principal em .claude' (Edicao $completo '' '.claude\x.md') 0
    Assert-Trava 'outro agente no codigo' (Edicao $completo 'general-purpose' 'src\A.cs') 0
    Assert-Trava 'outro agente em .claude' (Edicao $completo 'general-purpose' '.claude\x.md') 2
    Assert-Trava 'entrada que nao e JSON' (Invoke-Trava 'guardar-papeis.ps1' $completo 'xx') 2 'nao foi possivel validar'

    Write-Output '--- guardar-papeis: projeto nao preparado ou incompleto'
    Assert-Trava 'sem equipe.json: desenvolvedor' (Edicao $semConfig 'desenvolvedor' 'src\A.cs') 2 'nao foi preparado'
    Assert-Trava 'sem equipe.json: testador' (Edicao $semConfig 'testador' 'tests\A.cs') 2 'nao foi preparado'
    Assert-Trava 'sem equipe.json: sessao principal' (Edicao $semConfig '' 'src\A.cs') 0
    Assert-Trava 'equipe.json invalido' (Edicao $invalido 'desenvolvedor' 'src\A.cs') 2 'nao foi possivel validar'
    Assert-Trava 'equipe.json vazio: desenvolvedor' (Edicao $minimo 'desenvolvedor' 'src\A.cs') 0
    Assert-Trava 'equipe.json vazio: testador sem pasta definida' (Edicao $minimo 'testador' 'tests\A.cs') 2
    Assert-Trava 'equipe.json vazio: designer sem pasta definida' (Edicao $minimo 'designer' 'docs\prototipos\a.html') 2

    Write-Output '--- verificar-entrega'
    $decisao = "DECIS$([char]0xC3)O NECESS$([char]0xC1)RIA"
    Assert-Trava 'testador, compila' (Fim $completo 'testador' 't-comp') 0
    Assert-Trava 'desenvolvedor pediu decisao' (Fim $completo 'desenvolvedor' 't-dec' "${decisao}: qual opcao?") 0
    Assert-Trava 'desenvolvedor pediu decisao em negrito' (Fim $completo 'desenvolvedor' 't-neg' "**$decisao**") 0
    Assert-Trava 'desenvolvedor, teste falhando, vez 1' (Fim $completo 'desenvolvedor' 't-falha') 2 'Verificacao 1 de 3'
    Assert-Trava 'desenvolvedor, teste falhando, vez 2' (Fim $completo 'desenvolvedor' 't-falha') 2 'teste ficticio falhou'
    Assert-Trava 'desenvolvedor, teste falhando, vez 3' (Fim $completo 'desenvolvedor' 't-falha') 2 'Verificacao 3 de 3'
    Assert-Trava 'desenvolvedor, teste falhando, vez 4 libera' (Fim $completo 'desenvolvedor' 't-falha') 0
    Assert-Trava 'desenvolvedor, testes passam' (Fim $passa 'desenvolvedor' 't-ok') 0
    Assert-Trava 'testador, nao compila' (Fim $passa 'testador' 't-build') 2 'nao compila'
    Assert-Trava 'sem equipe.json' (Fim $semConfig 'desenvolvedor' 't-sem') 0
    Assert-Trava 'sem comando de verificacao' (Fim $minimo 'desenvolvedor' 't-min') 0
}
finally {
    Remove-Item $base -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item (Join-Path ([IO.Path]::GetTempPath()) 'equipe-agentes-t-*.txt') -ErrorAction SilentlyContinue
}

Write-Output "$script:total casos, $script:falhas falhas"
if ($script:falhas) { exit 1 }
