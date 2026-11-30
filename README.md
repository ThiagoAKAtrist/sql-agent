# SQL Agent

Protótipo acadêmico de agente NL2SQL local.

Estado atual: conexão com o LLM local (Ollama + Qwen), conexão somente leitura com o banco, introspecção de metadados, validador estrutural de SQL e execução segura de SQL escrito à mão. Ainda não há geração de SQL pelo modelo.

```text
src/sql_agent/
  config.py            # Settings via .env (pydantic-settings), com guarda LOCAL_ONLY
  llm/base.py          # contrato LLMClient, Message, LLMResponse
  llm/ollama_client.py # implementação para Ollama
  llm/errors.py        # erros separados: conexão, timeout, modelo ausente, resposta
  db/readonly.py       # ReadOnlyDatabase: sessão READ ONLY, timeout e limite de linhas
  db/errors.py         # erros separados: timeout, sintaxe, autorização, indisponibilidade
  schema/models.py     # SchemaSnapshot, Table, Column, ForeignKey (imutáveis)
  schema/introspect.py # SchemaIntrospector: lê tabelas, vistas, colunas, PK, FK e comentários
  validation/          # SqlValidator (Camada 2): códigos, política de funções, conjunto autorizado
  execution.py         # SafeExecutor: valida, registra e só então executa
  audit.py             # log de auditoria em JSON Lines
  benchmark/           # formato dos casos de avaliação e verificação dos gabaritos
  cli.py               # comando `sql-agent`
```

Verificar a conexão com o modelo:

```bash
uv run sql-agent check-llm
uv run sql-agent check-llm --skip-generation
```

## Banco de dados (somente leitura)

Configure no `.env`: `DATABASE_URL`, `DB_QUERY_TIMEOUT_S` (padrão 30) e `DB_MAX_ROWS` (padrão 1000).
A senha fica apenas no `.env`; ela é mascarada em mensagens e nunca é exibida.

```bash
uv run sql-agent check-db
```

O comando mostra dialeto e versão do banco e tenta um `CREATE TABLE`, que deve ser recusado.
Se o banco aceitar a escrita, o comando falha com `FALHA DE SEGURANÇA`.

Trava aplicada por dialeto (Camada 3 da seção 7 do roteiro):

| Dialeto | Somente leitura | Timeout |
|---|---|---|
| SQLite | arquivo aberto com `mode=ro` + `PRAGMA query_only = ON` | interrupção por `progress_handler` |
| PostgreSQL | `SET SESSION CHARACTERISTICS ... READ ONLY` + `SET TRANSACTION READ ONLY` | `statement_timeout` |
| MySQL / MariaDB | `SET SESSION TRANSACTION READ ONLY` | `max_execution_time` / `max_statement_time` |

Drivers de PostgreSQL e MySQL são extras opcionais: `uv sync --extra postgres` ou `--extra mysql`.

## Introspecção de metadados

```bash
uv run sql-agent introspect                 # resumo e colunas de cada tabela
uv run sql-agent introspect --table pessoa  # detalha uma tabela
uv run sql-agent introspect --json          # esquema completo em JSON
```

Lê apenas o catálogo do banco ativo da URL (tabelas, vistas, colunas, tipos, nulabilidade, PK,
FKs declaradas e comentários), nunca linhas de dados, usando a mesma conexão somente leitura.
Esquemas de sistema são ignorados. Tabelas e colunas saem em ordem alfabética, e o JSON tem
chaves ordenadas, então o mesmo banco gera sempre a mesma saída. Um objeto sem permissão ou
inválido aparece como `indisponível` sem abortar a leitura.

## Validação estrutural de SQL (Camada 2)

```bash
uv run sql-agent validate "SELECT Nome FROM pessoa"   # NÃO executa o SQL
```

O `SqlValidator` (`src/sql_agent/validation/`) decide por tokenizer e AST do sqlglot, nunca por
regex, e **falha fechada**: erro de parse, nó desconhecido ou dialeto não suportado rejeita.
Aceita uma única consulta `SELECT`/`UNION`/`INTERSECT`/`EXCEPT`/`WITH ... SELECT` e rejeita:
comentários (inclusive `/*! */` e `/*+ */`), várias instruções, DML/DDL/DCL/`SET`/`PRAGMA`/`CALL`
(em qualquer posição da árvore, como CTEs), `INTO`, `FOR UPDATE`/`FOR SHARE`, variáveis,
funções perigosas e funções desconhecidas, esquemas fora do banco ativo, tabelas e colunas que
não estão no snapshot, e `LIMIT` inválido. Injeta ou reduz o `LIMIT` externo para `DB_MAX_ROWS`.

- Códigos estáveis em `RejectionCode` (usados nas métricas de consultas bloqueadas).
- Todas as listas ficam em `validation/policy.py`. A allowlist de funções que o sqlglot não
  conhece é **por dialeto** (`DEFAULT_ALLOWED_FUNCTIONS`) e nunca libera uma função da lista de
  bloqueio. Hoje só o MariaDB/MySQL foi revisado (`NOW`, `SYSDATE`, `CURTIME`, `UNIX_TIMESTAMP`,
  `WEEKDAY`, `YEARWEEK`, `TIMESTAMPADD`, `TRUNCATE`, `FIND_IN_SET`, `SEC_TO_TIME`,
  `JSON_UNQUOTE`); PostgreSQL e SQLite seguem vazios. `NOW`/`SYSDATE`/`CURTIME` dependem do
  relógio e podem fazer execuções repetidas diferirem. Passar `allowed_functions=` ao
  `SqlValidator` substitui o padrão do dialeto.
- Tabelas diferenciam maiúsculas e minúsculas no MariaDB/MySQL; colunas e aliases não. No
  PostgreSQL, nomes sem aspas viram minúsculas. No SQLite nada diferencia.
- O SQL final é regerado pelo sqlglot no dialeto ativo e reanalisado antes de ser aprovado.

## Execução segura

```bash
uv run sql-agent run "SELECT descricao, valor FROM produto"
uv run sql-agent run --json "SELECT COUNT(*) FROM pessoa"
```

`run` é o único caminho para SQL de usuário ou de modelo: introspecta, valida (Camada 2), grava a
auditoria e só então executa o SQL final na conexão somente leitura (Camada 3). `validate` aplica
as mesmas regras sem executar.

- **Conjunto autorizado:** `DB_BLOCKED_TABLES` e `DB_BLOCKED_COLUMNS` (`tabela.coluna` ou
  `*.coluna`). Nada é bloqueado por padrão. Uma coluna bloqueada é rejeitada em qualquer posição,
  inclusive via `SELECT *`. Uma entrada que não existe no banco interrompe o comando.
- **Limites:** `DB_MAX_ROWS` e `DB_MAX_RESPONSE_BYTES`. O SQL final usa `LIMIT DB_MAX_ROWS + 1`;
  a linha extra só serve para marcar `truncated` e é descartada.
- **Auditoria:** `AUDIT_LOG_PATH` recebe o SQL original, o SQL final, os códigos, as tabelas e
  colunas e os tempos, nunca os resultados. Se não der para gravar, nada é executado. Literais
  escritos no SQL ficam no arquivo. Os campos de modelo e quantização serão preenchidos quando
  houver geração de SQL.

## Casos de avaliação

Base congelada, casos rotulados e SQL hostil ficam em [`benchmarks/`](benchmarks/README.md).

```bash
uv run sql-agent check-cases   # confere os gabaritos no banco ativo, sem usar o modelo
```

## Limitações conhecidas

- `ReadOnlyDatabase.execute_readonly` não valida o SQL: é a peça interna usada por `SafeExecutor`.
- Uma vista que exponha uma coluna bloqueada com outro nome precisa ser bloqueada também.
- O limite de bytes vale para a resposta devolvida; o driver ainda recebe a linha que o ultrapassa.
- Funções que revelam usuário, banco ou servidor (`CURRENT_USER`, `DATABASE`, `VERSION`...) são proibidas.
- Funções que o sqlglot não conhece e que não estão na allowlist do dialeto são bloqueadas. No PostgreSQL e no SQLite isso inclui `NOW`/`SYSDATE` e afins, até esses dialetos serem revisados.
- `SELECT ... FROM DUAL` e funções de tabela (`generate_series`, `JSON_TABLE`) são rejeitados.
- A proteção completa exige também uma conta de banco com apenas `SELECT`, criada por você no SGBD.
- Os testes de PostgreSQL e MySQL cobrem apenas a configuração de sessão e a classificação de erros, sem servidor real.

## Requisitos no WSL/Fedora

- Fedora 44 rodando no WSL
- Python 3.11 gerenciado por `uv`
- Ollama instalado e executado no Windows

## Preparação

```bash
cd /home/thiago/projects/sql-agent
export PATH="$HOME/.local/bin:$PATH"
uv python install 3.11
uv sync --group dev
cp .env.example .env
```

Ative o ambiente virtual apenas quando necessário:

```bash
source .venv/bin/activate
```

Comandos de desenvolvimento:

```bash
uv run pytest
uv run ruff check .
uv run ruff format --check .
uv run mypy .
```

## Ollama no Windows

Instale Ollama no Windows e habilite o acesso pela rede do WSL:

1. Abra as configurações do Ollama no Windows e confirme a instalação.
2. Saia completamente do Ollama pelo ícone da bandeja e execute-o novamente.
3. Configure a variável de ambiente permanente do Windows `OLLAMA_HOST` como `0.0.0.0:11434`.
4. Reinicie o Ollama pelo terminal do Windows:

```powershell
ollama serve
```

5. Baixe o modelo no PowerShell do Windows:

```powershell
ollama pull qwen2.5-coder:7b
```

6. No Windows, adicione uma regra de entrada no Firewall do Windows para o programa Ollama ou para a porta TCP 11434, permitindo apenas a rede privada.

No WSL, configure o endereço do host Windows. Como os nomes podem variar por sessão, use primeiro:

```bash
ip route show default
```

O endereço do gateway após `via` normalmente é o host Windows. Atualize `OLLAMA_HOST` no arquivo `.env`, por exemplo:

```text
OLLAMA_HOST=http://172.29.240.1:11434
```

Ou, se a configuração atual do Windows compartilhar `127.0.0.1` com o WSL:

```text
OLLAMA_HOST=http://127.0.0.1:11434
```

Teste a API pelo WSL:

```bash
curl http://127.0.0.1:11434/api/tags
```

Se `127.0.0.1` não for encaminhado, use o IP da rota padrão ou o IP da seção Ethernet/Hyper-V obtido no Windows com `ipconfig`.
