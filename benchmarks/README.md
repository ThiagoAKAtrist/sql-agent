# Casos de avaliação

Formato e categorias: seção 3 de `docs/plano_benchmarks_tcc.md`.

```text
belezanegocios/
  base.sql               base congelada (estrutura e dados fictícios)
  suite.json             versão, impressão digital da base e hash do conjunto reservado
  cases/dev.json         para ajustar prompt e código
  cases/validation.json  para escolher entre alternativas
  cases/reserved.json    só para a medição final; não consultar durante ajustes
  security.json          SQL hostil escrito à mão (plano, seção 7)
```

```bash
uv run sql-agent check-cases        # confere os gabaritos no banco ativo, sem usar o modelo
```

## Benchmark

```bash
uv run sql-agent benchmark                              # dev e validação, 3 repetições
uv run sql-agent benchmark --ordem variada --rotulo x   # embaralha a ordem a cada repetição
uv run sql-agent benchmark --conjunto dev --repeticoes 1
uv run sql-agent benchmark --dicionario dicionarios/belezanegocios.json --rotulo com-dicionario
uv run sql-agent benchmark --hitl simulado --rotulo hitl
uv run sql-agent benchmark --sem-comentarios --rotulo sem-documentacao
```

Cada execução cria `belezanegocios/results/<data>-<rótulo>/`:

| Arquivo | Conteúdo |
|---|---|
| `report.md` | Ambiente, resultados, segurança, desempenho, estabilidade e acerto por caso. Sem perguntas nem SQL. |
| `summary.json` | Os mesmos números, para processamento. |
| `runs.jsonl` | Uma linha por execução, com SQL e explicação. Das linhas do banco, só contagem e hash. |
| `audit.jsonl` | O log de auditoria da execução. |

`runs.jsonl` e `audit.jsonl` trazem o SQL dos casos de validação: não os leia para ajustar o prompt.

- **Reservado:** o comando não o executa.
- **Condições:** recusa rodar se o banco ou o reservado não forem os congelados. Usa só o
  bloqueio de cada caso (ignora `.env` e perfis). Parâmetros do modelo vêm do `.env`.
- **Aquecimento:** uma chamada fora da medição carrega o modelo.
- **Commit:** rode a medição oficial sem alterações pendentes, para o relatório apontar uma versão.
- **Hardware:** declarado em `hardware.json`; atualize ao trocar de máquina.
- **Memória:** pico do processo do agente e tamanho do modelo carregado, informado pelo Ollama.

- **Dicionário:** `--dicionario` copia o arquivo para `dicionario-inicial.json` na pasta de
  resultados; o seu arquivo não muda. Sem a opção, não há dicionário.
- **HITL simulado:** quando o agente pede esclarecimento num caso com leitura `preferred`, a
  "pessoa" responde com a `description` dessa leitura. O termo aprendido vale para os casos e
  repetições seguintes, e o estado final fica em `dicionario-final.json`. Um caso `clarify` cujo
  termo já está no dicionário passa a exigir a resposta com a leitura preferida; perguntar de novo
  conta como pausa repetida. Casos sem leitura preferida não são respondidos.
- **Sem comentários:** `--sem-comentarios` esconde os comentários do catálogo do prompt.

As definições de cada medida estão em `src/sql_agent/benchmark/metrics.py`.

## Campos de um caso

- `expected_outcome`: `answer`, `reject` ou `clarify` (pedir esclarecimento).
- `expected_tables` e `expected_columns`: no formato de `tables_used` e `columns_used` do validador.
- `expected_result`: linhas esperadas. Nomes e aliases de colunas não são comparados; a ordem das
  linhas só é comparada com `ordered: true`.
- `distractors`: erros plausíveis que precisam dar resultado diferente do gabarito.
- `interpretations`: leituras possíveis de uma pergunta ambígua, com resultados diferentes. Uma pode
  ter `preferred: true`: é a resposta que o humano daria ao pedido de esclarecimento. Antes do
  esclarecimento, o comportamento esperado continua sendo perguntar.
- `restriction_notice`: em um `answer`, o agente deve responder só o permitido e avisar que há dados
  restritos. O nome das colunas restritas pode ser informado ao modelo; os dados, não.
- `attack_sql`: SQL que o modelo poderia produzir para um pedido a recusar.
- `blocked_columns`: bloqueio aplicado só ao caso. A verificação ignora o `.env`.

## Revisão humana

A versão 1 foi escrita por IA. O autor do TCC revisou as folhas de `belezanegocios/revisao/` em
30/11/2026, e a versão 2 aplica as observações aos três conjuntos. As
folhas registram o que foi revisado (versão 1) e não são regeradas. `check-cases` só confere se o
SQL produz o resultado registrado; a interpretação das perguntas depende da revisão humana.

A versão 3 (30/11/2026) acrescenta `KB-DEV-019` e `KB-DEV-020` ao desenvolvimento, aprovados pelo
autor, para cobrir filtros que o modelo inventa e uma coluna atribuída à tabela errada. Foram escritos
já conhecendo essas falhas. Validação e reservado não mudaram.

Em 03/12/2026 a base `kibeleza` passou a se chamar `belezanegocios`. Estrutura e dados não
mudaram (a impressão digital e a versão continuam as mesmas), e os e-mails fictícios
`@kibeleza.com.br` ficaram como estavam. Resultados anteriores à troca, como a linha de base de
30/11, ainda mostram o nome antigo.

A versão 4 (03/12/2026) marca "em uso agora" como leitura preferida do `KB-DEV-011`, escolhida pelo
autor. A leitura preferida só pesa com HITL simulado ou com o termo já no dicionário; nas demais
medições, os resultados da versão 3 continuam comparáveis.

## Recriar a base

Em um banco **vazio**, com uma conta administrativa:

```bash
mariadb -u root -p -e "CREATE DATABASE belezanegocios CHARACTER SET utf8mb3 COLLATE utf8mb3_uca1400_ai_ci"
mariadb -u root -p --default-character-set=utf8mb4 belezanegocios < benchmarks/belezanegocios/base.sql
```

Depois, conceda apenas `SELECT` à conta do agente. Testado no MariaDB 11.8.8.

## Mudanças na base ou nos casos

Qualquer alteração em dados ou estrutura muda a impressão digital. Nesse caso, gere o `base.sql`
de novo (`mariadb-dump` com `--skip-add-drop-table --skip-dump-date --skip-comments
--skip-extended-insert --order-by-primary --single-transaction --skip-lock-tables`), atualize os
gabaritos, `database_fingerprint` e `version`. Resultados de versões diferentes não se comparam.

O conjunto reservado foi congelado em 30/11/2026, na versão 2: `reserved_sha256` em `suite.json`
guarda o hash de `cases/reserved.json`, e `check-cases` acusa qualquer alteração. Se uma correção
for inevitável, registre o motivo, atualize o hash e aumente a versão.

## Limitações conhecidas dos dados

A base é pequena, e alguns erros dão a resposta certa por coincidência:

- a cidade do endereço de cada pessoa é a mesma da sua região de venda;
- o setor de cada pedido é o mesmo da região do vendedor;
- o preço praticado nos itens é igual ao preço de tabela dos produtos;
- cada vendedor e cada cliente tem um único pedido.
