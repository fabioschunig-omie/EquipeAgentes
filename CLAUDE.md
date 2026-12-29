# EquipeAgentes

Origem da equipe de agentes do Claude Code usada em vários projetos. O `README.md` explica a
estrutura, a instalação e como preparar um projeto: leia-o antes de mudar qualquer coisa.

## Comandos

- Testar as travas: `powershell -NoProfile -File testes/testar-travas.ps1`
- Conferir se a instalação está igual ao repositório: `powershell -NoProfile -File instalar.ps1 -Conferir`
- Instalar em `~/.claude`: `powershell -NoProfile -File instalar.ps1`. Instale só quando o
  usuário pedir: a instalação muda a equipe em todos os projetos dele.

## Regras

- Edite aqui, nunca os arquivos instalados em `~/.claude`.
- A skill e os agentes não citam linguagem, framework, comando ou pasta de um projeto. Esses
  fatos vêm do `CLAUDE.md` e do `.claude/equipe.json` de cada projeto.
- Os arquivos `.ps1` usam só caracteres ASCII, sem acentos: o PowerShell 5.1 lê arquivo sem BOM
  como ANSI.
- Mudança em uma trava vem com um caso novo em `testes/testar-travas.ps1`.
- Chave nova no `equipe.json` é mudança de contrato com todos os projetos: apresente ao usuário
  com prós e contras, e atualize a tabela do `README.md` e o `equipe/equipe.exemplo.json`.
- Texto e commits em português.
