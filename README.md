# EquipeAgentes

Equipe de agentes do Claude Code usada em vários projetos: a skill `/demanda` (o orquestrador),
cinco agentes e as travas que limitam cada um ao seu papel. Este repositório é a origem; o
Claude Code usa a cópia instalada em `%USERPROFILE%\.claude`.

## O que é comum e o que é do projeto

| Onde | O que guarda |
|---|---|
| Este repositório | Papéis e método: como planejar, desenvolver, testar, revisar e prototipar, e o processo da `/demanda`. Nada de linguagem, framework ou pasta de um projeto |
| `CLAUDE.md` do projeto | Fatos do projeto: linguagem, comandos, estrutura e convenções. Os agentes o seguem |
| `.claude/equipe.json` do projeto | O que as travas precisam saber: comandos de verificação e pastas de cada papel |

Sem o `.claude/equipe.json`, a `/demanda` não começa e os agentes da equipe não editam nenhum
arquivo do projeto.

## Estrutura

| Pasta | Instalada em | Conteúdo |
|---|---|---|
| `skills/demanda` | `.claude\skills\demanda` | A skill `/demanda` |
| `agents` | `.claude\agents` | `planejador`, `designer`, `desenvolvedor`, `testador` e `revisor` |
| `equipe` | `.claude\equipe` | Travas, captura de tela e o modelo de `equipe.json` |
| `testes` | não é instalada | Teste das travas |

As travas são declaradas no próprio agente (campo `hooks` do cabeçalho), então só rodam
enquanto ele trabalha:

| Trava | Agentes | O que faz |
|---|---|---|
| `guardar-papeis.ps1` | desenvolvedor, testador, designer | Antes de cada edição, recusa o que não cabe ao papel |
| `verificar-entrega.ps1` | desenvolvedor, testador | No encerramento, roda a verificação do projeto e devolve o trabalho se ela falhar. Libera depois de 3 devoluções |

## Instalar e conferir

```powershell
.\instalar.ps1
```

```powershell
.\instalar.ps1 -Conferir
```

O primeiro comando copia os arquivos para `.claude`. O segundo só compara e sai com 1 se a
instalação estiver diferente do repositório, o que acontece quando alguém edita direto em
`.claude`. Sessões do Claude Code já abertas podem continuar com a versão anterior: abra uma
sessão nova depois de instalar.

## Preparar um projeto

1. Escreva o `CLAUDE.md` do projeto com os comandos de compilar e testar, a estrutura e as
   convenções.
2. Crie `.claude/equipe.json` a partir de `equipe/equipe.exemplo.json`:

| Chave | Significado |
|---|---|
| `verificacao.compilar` | Comando que o testador precisa ver passar antes de encerrar |
| `verificacao.testar` | Comando que o desenvolvedor precisa ver passar antes de encerrar |
| `pastas.demandas` | Onde a `/demanda` grava o plano de cada demanda. Só o orquestrador edita |
| `pastas.testes` | Lista das pastas que o testador pode alterar |
| `pastas.prototipos` | Pasta que só o designer altera. Sem ela, a `/demanda` não faz protótipo |
| `pastas.capturas` | Onde ficam as imagens de conferência do designer. Deve estar no `.gitignore` |
| `reservado` | Arquivos e pastas que nenhum agente da equipe altera, além de `.claude/` e `.git/` |

Regras do arquivo:

- Os comandos rodam no PowerShell, a partir da raiz do projeto. Escreva-os de um jeito que
  também funcione no Bash, como `./build.cmd test`, porque os agentes rodam o mesmo comando.
- Pasta termina com `/`. Sem a barra, a entrada é um arquivo na raiz do projeto.
- Toda chave é opcional. Sem um comando, aquela verificação não acontece. Sem `pastas.testes`
  ou `pastas.prototipos`, o testador ou o designer não conseguem editar nada.

3. Não crie em `.claude/agents` do projeto um agente com nome da equipe: ele substitui o comum
   inteiro, inclusive as travas. Agentes com outros nomes, próprios do projeto, podem existir.

## Mudar a equipe

1. Edite aqui, nunca em `.claude`.
2. Rode o teste das travas:

```powershell
powershell -NoProfile -File testes\testar-travas.ps1
```

3. Instale com `.\instalar.ps1` e faça uma demanda pequena em um projeto para conferir.

Mudança que vem de um problema real em um projeto entra aqui só se valer para qualquer projeto.
O que for daquele projeto vai para o `CLAUDE.md` dele.

## Limites conhecidos

- As travas só veem as ferramentas de edição. Um agente que escreva arquivos pelo Bash não é
  barrado.
- Só os agentes da equipe têm travas. Outros subagentes, como os de uso geral, não passam por
  elas.
- O caminho das travas usa `%USERPROFILE%\.claude`. Não funciona com a pasta de configuração
  em outro lugar (`CLAUDE_CONFIG_DIR`).
- Depende do Windows: PowerShell 5.1 e, para a captura de tela, o Edge.

## Decisões

Tomadas em 2026-12-29, ao separar a equipe do projeto LabAgentes, onde ela nasceu:

| Decisão | Escolha | Alternativa recusada |
|---|---|---|
| Onde ficam as travas | No cabeçalho de cada agente | No `settings.json` do usuário: rodariam em toda edição de todo projeto. Em cada projeto: as cópias divergem |
| Projeto sem `equipe.json` | Bloquear a `/demanda` e as edições | Liberar: os agentes rodariam sem barreira em projetos com regras próprias |
| Designer | Parte comum | No projeto: cada projeto com tela teria de copiá-lo |
| Versão oficial | Este repositório, com instalador | Direto em `.claude`: sem histórico nem como desfazer |

O histórico anterior da equipe (criação, inclusão do designer e lições da tela de categorias)
está nos commits do LabAgentes até `0fc0c37`.
