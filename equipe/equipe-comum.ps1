# Funcoes comuns as travas e ferramentas da equipe. Carregado com ". equipe-comum.ps1".
# Mantenha os .ps1 so com caracteres ASCII: o PowerShell 5.1 le arquivo sem BOM como ANSI.

$NomeConfig = '.claude/equipe.json'

# Le o JSON que o Claude Code entrega ao hook pela entrada padrao.
function Read-EntradaHook {
    $leitor = New-Object IO.StreamReader([Console]::OpenStandardInput(), [Text.Encoding]::UTF8)
    return $leitor.ReadToEnd() | ConvertFrom-Json
}

# Raiz do projeto, terminada em barra invertida. Nos hooks vem do Claude Code; fora deles
# (ferramentas chamadas pelo Bash) e a pasta atual ou a mais proxima acima dela que tenha a
# configuracao da equipe.
function Get-RaizProjeto {
    $pasta = $env:CLAUDE_PROJECT_DIR
    if (-not $pasta) {
        $pasta = (Get-Location).Path
        for ($p = $pasta; $p; $p = Split-Path $p -Parent) {
            if (Test-Path -LiteralPath (Join-Path $p $NomeConfig)) { $pasta = $p; break }
        }
    }
    return [IO.Path]::GetFullPath($pasta).TrimEnd('\') + '\'
}

# Configuracao da equipe no projeto, ou $null se o projeto nao foi preparado.
function Get-ConfigEquipe([string]$Raiz) {
    $arquivo = Join-Path $Raiz $NomeConfig
    if (-not (Test-Path -LiteralPath $arquivo)) { return $null }
    return Get-Content -LiteralPath $arquivo -Raw -Encoding UTF8 | ConvertFrom-Json
}

# $true se o caminho relativo (com barras normais) esta em uma das entradas.
# Entrada terminada em "/" e pasta; as demais sao arquivos, comparados por inteiro.
function Test-Dentro([string]$Relativo, $Entradas) {
    foreach ($entrada in @($Entradas)) {
        if (-not $entrada) { continue }
        $e = "$entrada".Replace('\', '/') -replace '^\./', ''
        if ($e.EndsWith('/')) {
            if ($Relativo.StartsWith($e, [StringComparison]::OrdinalIgnoreCase)) { return $true }
        }
        elseif ($Relativo -ieq $e) { return $true }
    }
    return $false
}
