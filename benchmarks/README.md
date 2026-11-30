# Casos de avaliação

Formato e categorias: seção 3 de `docs/plano_benchmarks_tcc.md`.

```text
kibeleza/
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

A versão 1 foi escrita por IA. O autor do TCC revisou as folhas de `kibeleza/revisao/` em
30/11/2026, e a versão 2 aplica as observações aos três conjuntos. As
folhas registram o que foi revisado (versão 1) e não são regeradas. `check-cases` só confere se o
SQL produz o resultado registrado; a interpretação das perguntas depende da revisão humana.

A versão 3 (30/11/2026) acrescenta `KB-DEV-019` e `KB-DEV-020` ao desenvolvimento, aprovados pelo
autor, para cobrir filtros que o modelo inventa e uma coluna atribuída à tabela errada. Foram escritos
já conhecendo essas falhas. Validação e reservado não mudaram.

## Recriar a base

Em um banco **vazio**, com uma conta administrativa:

```bash
mariadb -u root -p -e "CREATE DATABASE kibeleza CHARACTER SET utf8mb3 COLLATE utf8mb3_uca1400_ai_ci"
mariadb -u root -p --default-character-set=utf8mb4 kibeleza < benchmarks/kibeleza/base.sql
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
