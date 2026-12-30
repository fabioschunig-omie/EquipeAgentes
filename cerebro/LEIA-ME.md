# Cérebro

Memória da equipe de agentes: o que ela aprendeu sobre cada projeto, as lições que servem a
mais de um e as ideias em andamento. É texto em Markdown, em pastas simples; pode ser aberto no
Obsidian ou em qualquer editor.

Este arquivo e o `.gitattributes` vêm do repositório da equipe e são sobrescritos a cada
instalação. As notas são suas e a instalação não toca nelas.

## O que fica onde

| Onde | Conteúdo | Nome do arquivo |
|---|---|---|
| `projetos/` | Uma ficha por projeto | `<nome-do-projeto>.md` |
| `licoes/` | Lição que serve a mais de um projeto | `<assunto>.md` |
| `ideias/` | Conversa ou ideia que ainda não virou trabalho | `AAAA-MM-DD-<assunto>.md` |
| `arquivo/` | O que deixou de valer | o mesmo nome que tinha |
| `preferencias.md` | Como o usuário costuma decidir | |

Não fica aqui:

- o plano, as decisões e o resultado de uma demanda: são memória técnica do projeto e ficam na
  pasta de demandas dele. A ficha só aponta para o arquivo;
- regra que os agentes devem seguir em um projeto: fica no `CLAUDE.md` dele;
- senha, chave, token e dado pessoal de terceiros.

## Regras

- Só o orquestrador grava. Os agentes propõem no relatório e ele confere antes de guardar.
- Antes de criar uma nota, procure uma que já trate do assunto e atualize-a.
- Nada é apagado. O que deixou de valer vai para `arquivo/`, com uma linha dizendo o motivo.
- Nomes descritivos, em minúsculas, com hífens e sem acento: a busca é por nome e por texto.
- Pastas sem subpastas.
- Notas curtas. Cada fato com a data e a origem: a demanda, a conversa, ou o arquivo e a linha.
- Separe o que foi verificado do que é suposição.
- O que o usuário escreveu à mão não é reescrito: acrescente abaixo, com a data.

## Modelos

### Ficha de projeto

    # <Nome do projeto>

    - **Pasta:** <caminho>
    - **O que é:** <uma frase>
    - **Tecnologia:** <linguagem, framework, banco, testes>
    - **Situação:** <novo, ativo ou legado; o que está em andamento> (AAAA-MM-DD)
    - **Regras do projeto:** <onde estão: CLAUDE.md, .claude/equipe.json>

    ## Como compilar, testar e executar

    ## Estrutura

    ## Restrições e armadilhas

    ## Histórico

    - AAAA-MM-DD: <demanda e resultado em uma linha>. Arquivo: <caminho no projeto>

Não copie para a ficha o que o `CLAUDE.md` do projeto já diz: aponte para ele e registre só o
que falta lá.

### Lição

    # <A lição em uma frase>

    - **Assuntos:** <palavras para a busca>
    - **Origem:** <projeto, demanda e data>

    ## O que aconteceu

    ## O que fazer da próxima vez

### Ideia

    # <Assunto>

    - **Data:** AAAA-MM-DD
    - **Projeto:** <nome, ou "nenhum">
    - **Situação:** em aberto, virou a demanda <arquivo> ou descartada

    ## O que foi conversado

    ## Em aberto
