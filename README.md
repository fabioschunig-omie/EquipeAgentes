# EquipeAgentes

Equipe de agentes do Claude Code para desenvolvimento de software, usada em vários projetos: a
skill `/equipe` (o orquestrador), seis agentes, as travas que limitam cada um ao seu papel e o
cérebro, a pasta de notas onde a equipe guarda o que aprende. Este repositório é a origem; o
Claude Code usa a cópia instalada em `%USERPROFILE%\.claude`.

## Como usar

Abra o Claude Code na pasta do projeto, ou em uma pasta vazia para um projeto novo, e chame:

    /equipe <o que você quer fazer ou conversar>

O orquestrador lê o cérebro, classifica o pedido e segue o caminho correspondente. A sessão
continua sendo da equipe até o fim da conversa.

| Pedido | Caminho |
|---|---|
| Conversa | O orquestrador responde com o cérebro e o código; chama o `investigador` quando depende de um fato que não conferiu |
| Projeto novo | Entrevista, `planejador` propõe a fundação, aprovação, `desenvolvedor` cria o esqueleto, `revisor`. Depois, as primeiras entregas, cada uma como feature |
| Feature e débito técnico | `planejador`, `designer` se houver tela, aprovação, `desenvolvedor`, `testador`, `revisor` |
| Bug | `investigador` diagnostica, aprovação, `testador` reproduz, `desenvolvedor`, `testador`, `revisor` |
| Trabalho pequeno | Aprovação, `desenvolvedor`, `revisor` |

O usuário aprova o plano antes de qualquer alteração e decide o que é dele: regra de negócio
ambígua, arquitetura, dependência nova e trade-off. A equipe faz commit local e nunca faz push.

## O que é comum e o que é do projeto

| Onde | O que guarda |
|---|---|
| Este repositório | Papéis e método: como investigar, planejar, desenvolver, testar, revisar e prototipar, e o processo da `/equipe`. Nada de linguagem, framework ou pasta de um projeto |
| `CLAUDE.md` do projeto | Fatos do projeto: linguagem, comandos, estrutura e convenções. Os agentes o seguem, e ele vale mais que a skill |
| `.claude/equipe.json` do projeto | O que as travas precisam saber: comandos de verificação e pastas de cada papel |
| Cérebro | O que a equipe aprendeu: uma ficha por projeto, lições que servem a mais de um, ideias e preferências do usuário |

Sem o `.claude/equipe.json`, os agentes da equipe não editam nenhum arquivo do projeto. A
`/equipe` cria esse arquivo no primeiro trabalho no projeto.

## Estrutura

| Pasta | Instalada em | Conteúdo |
|---|---|---|
| `skills/equipe` | `.claude\skills\equipe` | A skill `/equipe` |
| `agents` | `.claude\agents` | `investigador`, `planejador`, `designer`, `desenvolvedor`, `testador` e `revisor` |
| `equipe` | `.claude\equipe` | Travas, captura de tela e o modelo de `equipe.json` |
| `cerebro` | pasta do cérebro | O `LEIA-ME.md` e o `.gitattributes` do cérebro, e o `preferencias.md` inicial |
| `testes` | não é instalada | Teste das travas |

O `investigador`, o `planejador` e o `revisor` não têm ferramenta de edição. Os outros três têm
travas, declaradas no próprio agente (campo `hooks` do cabeçalho), que só rodam enquanto ele
trabalha:

| Trava | Agentes | O que faz |
|---|---|---|
| `guardar-papeis.ps1` | desenvolvedor, testador, designer | Antes de cada edição, recusa o que não cabe ao papel |
| `verificar-entrega.ps1` | desenvolvedor, testador | No encerramento, roda a verificação do projeto e devolve o trabalho se ela falhar. Libera depois de 3 devoluções |

## O cérebro

Uma pasta de Markdown fora dos projetos, que o orquestrador lê antes de cada trabalho e
atualiza no fim. O caminho dela fica em `.claude\equipe\cerebro.txt`. As regras e os modelos de
nota estão no `LEIA-ME.md` da própria pasta, cuja origem é `cerebro/LEIA-ME.md` deste
repositório.

| Onde | Conteúdo |
|---|---|
| `projetos/` | Uma ficha por projeto: o que é, tecnologia, comandos, armadilhas e histórico |
| `licoes/` | Lição que serve a mais de um projeto |
| `ideias/` | Conversa ou ideia que ainda não virou trabalho |
| `arquivo/` | O que deixou de valer. Nada é apagado |
| `preferencias.md` | Como o usuário costuma decidir |

Só o orquestrador grava no cérebro. O plano e o resultado de cada demanda continuam no projeto,
na pasta de demandas; a ficha só aponta para eles.

Em outro projeto, o Claude Code pede permissão para ler e gravar na pasta do cérebro. Para
liberar de uma vez, o usuário inclui a pasta em `permissions.additionalDirectories` do
`.claude\settings.json` dele.

## Instalar e conferir

```powershell
.\instalar.ps1
```

```powershell
.\instalar.ps1 -Conferir
```

```powershell
.\instalar.ps1 -Cerebro D:\Notas\Cerebro
```

O primeiro comando copia os arquivos para `.claude`, remove o que versões anteriores
instalaram e deixou de existir, e prepara o cérebro. O segundo só compara e sai com 1 se a
instalação estiver diferente do repositório, o que acontece quando alguém edita direto em
`.claude`. O terceiro instala e passa a usar outra pasta como cérebro; sem ele, vale a pasta já
registrada ou, na primeira vez, `Cerebro` ao lado deste repositório.

No cérebro, a instalação cria as pastas e o `preferencias.md` que faltarem, sobrescreve só o
`LEIA-ME.md` e o `.gitattributes`, e inicia um repositório Git, se ainda não houver. As notas
nunca são alteradas.

O `.gitattributes` mantém os arquivos do cérebro com LF na pasta de trabalho. Sem ele, um Git
com `core.autocrlf=true` regrava o `LEIA-ME.md` com CRLF ao trocar de branch ou clonar, e a
conferência, que compara por hash, acusa diferença só por fim de linha.

Sessões do Claude Code já abertas podem continuar com a versão anterior: abra uma sessão nova
depois de instalar.

## Preparar um projeto

A `/equipe` prepara o projeto no primeiro trabalho nele: o `investigador` mapeia o projeto, o
usuário confere a proposta e o orquestrador grava o `.claude/equipe.json` e a ficha no cérebro.
Em projeto novo, o arquivo nasce junto com o `CLAUDE.md`, depois de aprovada a tecnologia.

O arquivo também pode ser escrito à mão, a partir de `equipe/equipe.exemplo.json`:

| Chave | Significado |
|---|---|
| `verificacao.compilar` | Comando que o testador precisa ver passar antes de encerrar |
| `verificacao.testar` | Comando que o desenvolvedor precisa ver passar antes de encerrar |
| `pastas.demandas` | Onde a `/equipe` grava o plano de cada demanda. Só o orquestrador edita |
| `pastas.testes` | Lista das pastas que o testador pode alterar |
| `pastas.prototipos` | Pasta que só o designer altera. Sem ela, a `/equipe` não faz protótipo |
| `pastas.capturas` | Onde ficam as imagens de conferência do designer. Deve estar no `.gitignore` |
| `reservado` | Arquivos e pastas que nenhum agente da equipe altera, além de `.claude/` e `.git/` |

Regras do arquivo:

- Os comandos rodam no PowerShell, a partir da raiz do projeto. Escreva-os de um jeito que
  também funcione no Bash, como `./build.cmd test`, porque os agentes rodam o mesmo comando.
- Pasta termina com `/`. Sem a barra, a entrada é um arquivo na raiz do projeto.
- Toda chave é opcional. Sem um comando, aquela verificação não acontece. Sem `pastas.testes`
  ou `pastas.prototipos`, o testador ou o designer não conseguem editar nada.
- Projeto que só compila na IDE fica sem `verificacao`: a equipe edita, entrega o roteiro de
  validação manual e espera o resultado do usuário antes do commit.
- Arquivo que não pode ser editado por ferramenta, por exemplo por causa da codificação, entra
  em `reservado`: o `desenvolvedor` entrega a alteração no relatório e o usuário a aplica.

Não crie em `.claude/agents` do projeto um agente com nome da equipe: ele substitui o comum
inteiro, inclusive as travas. Agentes com outros nomes, próprios do projeto, podem existir.

## Mudar a equipe

1. Edite aqui, nunca em `.claude`.
2. Rode o teste das travas:

```powershell
powershell -NoProfile -File testes\testar-travas.ps1
```

3. Instale com `.\instalar.ps1` e faça um trabalho pequeno em um projeto para conferir.

Mudança que vem de um problema real em um projeto entra aqui só se valer para qualquer projeto.
O que for daquele projeto vai para o `CLAUDE.md` dele.

## Limites conhecidos

- As travas só veem as ferramentas de edição. Um agente que escreva arquivos pelo Bash não é
  barrado. Isso vale também para o `investigador` e o `revisor`, que têm Bash só para consultar.
- Só os agentes da equipe têm travas. Outros subagentes, como os de uso geral, não passam por
  elas.
- O caminho das travas e do cérebro usa `%USERPROFILE%\.claude`. Não funciona com a pasta de
  configuração em outro lugar (`CLAUDE_CONFIG_DIR`).
- Depende do Windows: PowerShell 5.1 e, para a captura de tela, o Edge.
- A equipe gasta mais do que uma sessão sozinha, porque cada agente lê o projeto de novo. Por
  isso o trabalho pequeno tem caminho curto.
- O diagnóstico do `investigador` e os testes do `testador` podem estar errados. O usuário
  aprova o plano e valida a entrega: ele é a última conferência.

## Decisões

Tomadas em 2026-12-29, ao separar a equipe do projeto LabAgentes, onde ela nasceu:

| Decisão | Escolha | Alternativa recusada |
|---|---|---|
| Onde ficam as travas | No cabeçalho de cada agente | No `settings.json` do usuário: rodariam em toda edição de todo projeto. Em cada projeto: as cópias divergem |
| Projeto sem `equipe.json` | Bloquear as edições dos agentes | Liberar: os agentes rodariam sem barreira em projetos com regras próprias |
| Designer | Parte comum | No projeto: cada projeto com tela teria de copiá-lo |
| Versão oficial | Este repositório, com instalador | Direto em `.claude`: sem histórico nem como desfazer |

Tomadas em 2026-12-30, ao trocar a `/demanda` pela `/equipe`:

| Decisão | Escolha | Alternativa recusada |
|---|---|---|
| Entrada | Uma skill, `/equipe`, que classifica o pedido e escolhe o caminho | Uma skill por tipo de trabalho (`/demanda`, `/projeto`): o usuário teria de saber qual chamar, e a conversa não teria caminho |
| Projeto não preparado | A equipe o prepara no primeiro trabalho, com a confirmação do usuário | Parar e pedir a preparação à mão: era o que impedia o uso em projeto novo e em legado |
| Quem entende código existente | Agente próprio, o `investigador`, com Bash só para consultar | O `planejador`: sem terminal, não reproduz defeito nem confere comando |
| Esqueleto de projeto novo | O `desenvolvedor`, depois de o orquestrador criar o `equipe.json` | O orquestrador: seria exceção à regra de que ele não escreve código |
| Forma da equipe | Subagentes chamados em sequência | Agent teams: recurso experimental, e a documentação indica subagentes para trabalho em sequência |
| Memória | Um cérebro único em Markdown, gravado só pelo orquestrador | Memória nativa por agente (campo `memory`): dá ferramenta de escrita ao agente e espalha o conhecimento em várias pastas |
| Onde fica cada conhecimento | Demanda no projeto; o que serve a mais de um projeto, no cérebro | Tudo no cérebro: a memória técnica sairia do repositório do projeto |

O histórico anterior da equipe (criação, inclusão do designer e lições da tela de categorias)
está nos commits do LabAgentes até `0fc0c37`. A `/demanda` está neste repositório até o commit
`d1f0e7c`.
