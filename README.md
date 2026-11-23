# SQL Agent

Ambiente de desenvolvimento preparado para o protótipo acadêmico de agente NL2SQL local.
Este diretório não contém ainda o agente nem sua implementação funcional.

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
