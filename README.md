# SQL Agent

Protótipo acadêmico de agente NL2SQL local.

Estado atual: conexão com o LLM local (Ollama + Qwen), conexão somente leitura com o banco e introspecção de metadados. Ainda não há geração de SQL nem validação estrutural.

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

Limitações conhecidas desta etapa:

- `ReadOnlyDatabase.execute_readonly` **não valida o SQL** (isso é a Camada 2, ainda não implementada).
- A proteção completa exige também uma conta de banco com apenas `SELECT`, criada por você no SGBD.
- O limite de linhas é aplicado na leitura do cursor, sem reescrever o SQL. A injeção de `LIMIT` virá com o validador.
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
