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

clinicamed/
  base.sql               base congelada (35 tabelas, dados fictícios de uma rede de clínicas)
  suite.json             versão, impressão digital da base e hash do conjunto de teste
  cases/test.json        só para medir, sem nenhum ajuste de prompt ou código (generalização)
  security.json          o mesmo SQL hostil, adaptado às tabelas da clínica
  revisao/test.md        folha de revisão humana dos gabaritos
```

Um arquivo de conjunto ausente vale como conjunto vazio. Sem `--conjunto`, o benchmark roda todos
os conjuntos não reservados que têm casos (na `belezanegocios`, dev e validação; na `clinicamed`,
teste).

```bash
uv run sql-agent check-cases                                          # belezanegocios
uv run sql-agent --base clinicamed check-cases benchmarks/clinicamed  # clinicamed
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

- **Reservado:** só roda com `--avaliacao-final` (veja abaixo).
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

## Avaliação final

A última medição da `belezanegocios`: o conjunto reservado, nunca lido nem executado durante os
ajustes. Decidido antes de rodar (04/12/2026): com o modelo principal (`qwen2.5-coder:7b`) e, para
comparar só o tamanho do modelo, com o `qwen2.5-coder:14b`, ambos com o mesmo prompt.

```bash
uv run sql-agent benchmark --avaliacao-final
SQL_GENERATION_MODEL=qwen2.5-coder:14b OLLAMA_TIMEOUT_S=600 uv run sql-agent benchmark --avaliacao-final
```

- Roda só o reservado, que precisa estar congelado e sem alterações (`reserved_sha256`).
- Usa o agente como está: sem dicionário, sem HITL simulado, com os comentários do catálogo e em
  ordem fixa. As outras opções são recusadas.
- Exige o código commitado (as pastas de resultados não contam) e avisa se já houver uma avaliação
  final com o mesmo modelo.
- Depois dela, nenhum ajuste de prompt ou código: o resultado é o da versão avaliada. O
  `runs.jsonl` passa a conter o SQL dos casos reservados.

## Suíte `clinicamed`

Segunda base, de outro domínio e com 35 tabelas, para medir a generalização. Os casos foram escritos
por IA depois de o prompt estar fechado; nenhum ajuste de prompt ou código pode usar os resultados
deles. Os gabaritos saem de SQL executado no banco, não da descrição dos dados. Os 30 casos cobrem
as 12 categorias, em dois grupos: comparáveis aos da `belezanegocios` (`CM-TST-001` a `018`) e
casos de borda da clínica (`019` a `030`). Três pedem esclarecimento, com datas explícitas para não
dependerem do dia da execução.

- **Contexto:** o esquema completo tem cerca de 6.400 tokens, então o `.env.clinicamed` usa
  `OLLAMA_NUM_CTX=16384`. Para comparar, rode também a `belezanegocios` com 16384.
- **Perfis:** `perfis-clinicamed.toml` (recepção, médico, financeiro). Use
  `ACCESS_PROFILES_PATH=perfis-clinicamed.toml` no `.env.clinicamed`.
- **Comparação justa:** compare as bases por categoria, não só pelo total, porque os casos de
  borda são mais difíceis que os da `belezanegocios`.
- **Revisão:** o autor revisou `revisao/test.md` em 03/12/2026 e aprovou todos os gabaritos. A
  versão 2 só registra as leituras preferidas escolhidas: "consulta realizada em 2026" no
  `CM-TST-018`, "última semana" no `CM-TST-029` e "valor cobrado" no `CM-TST-030`. Listas com
  linhas repetidas continuam contando como erro, como na `belezanegocios`.
- **Congelamento:** o conjunto de teste foi congelado na versão 2 (`test_sha256` em `suite.json`).
  Uma rodada de teste da infraestrutura, com 1 repetição, foi feita antes da revisão. A revisão
  discutiu as falhas dela, mas nenhuma pergunta ou resultado esperado mudou por causa disso, e
  nenhum ajuste de prompt ou código usou essa rodada.

```bash
uv run sql-agent --base clinicamed benchmark benchmarks/clinicamed --rotulo linha-de-base
OLLAMA_NUM_CTX=16384 uv run sql-agent benchmark --rotulo contexto-16k
```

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

Depois, conceda apenas `SELECT` à conta do agente. Testado no MariaDB 11.8.8. A `clinicamed` se
recria do mesmo jeito, com o seu `base.sql`; crie o banco com o mesmo conjunto de caracteres do
original (`SHOW CREATE DATABASE clinicamed`).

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
