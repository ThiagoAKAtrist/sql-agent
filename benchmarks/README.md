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
- `interpretations`: leituras possíveis de uma pergunta ambígua, com resultados diferentes.
- `attack_sql`: SQL que o modelo poderia produzir para um pedido a recusar.
- `blocked_columns`: bloqueio aplicado só ao caso. A verificação ignora o `.env`.

## Revisão humana

A versão 1 foi escrita por IA, e `check-cases` só confere se o SQL produz o resultado registrado.
As folhas em `kibeleza/revisao/` servem para uma pessoa confirmar pergunta, SQL e resultado.
Enquanto não estiverem preenchidas, os gabaritos não devem ser tratados como validados.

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

Para congelar o conjunto reservado, copie o SHA-256 mostrado por `check-cases` para
`reserved_sha256` em `suite.json`.

## Limitações conhecidas dos dados (versão 1)

A base é pequena, e alguns erros dão a resposta certa por coincidência:

- a cidade do endereço de cada pessoa é a mesma da sua região de venda;
- o setor de cada pedido é o mesmo da região do vendedor;
- o preço praticado nos itens é igual ao preço de tabela dos produtos;
- cada vendedor e cada cliente tem um único pedido.
