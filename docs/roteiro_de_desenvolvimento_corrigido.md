# Roteiro Corrigido de Desenvolvimento — Agente Inteligente Local para Bancos de Dados Relacionais

## 1. Finalidade e limitações do protótipo

Este documento corrige e complementa o roteiro original. O objetivo é desenvolver um protótipo acadêmico funcional para consulta em linguagem natural de um banco de dados relacional, com proteção de dados e validação experimental reproduzível.

Escopo: o protótipo é avaliado sobre bases de teste com dados fictícios (`belezanegocios` e uma base maior, prevista para os testes finais), e sob um conjunto documentado de dialetos e tipos de consulta. O esquema autorizado é enviado inteiro ao modelo, então o tamanho da base é limitado pela janela de contexto. Bancos legados extensos (centenas de tabelas, sem documentação nem chaves declaradas) ficam fora do escopo e são tratados como trabalho futuro.

Deve-se evitar apresentar o sistema como universal ou plenamente autônomo sobre qualquer banco de dados.

Resultados ruins ainda são resultados. Em caso de resultados não satisfatórios, considerá-los um marco e definir trabalhos futuros para melhorar a precisão e a robustez do sistema.

---

## 2. Diretrizes técnicas

- **Linguagem:** Python 3.11+.
- **ORM e conexão:** SQLAlchemy.
- **LLM local padrão:** Ollama com `qwen2.5-coder:7b` em quantização `Q4_K_M`.
- **SGBDs-alvo:** MariaDB/MySQL (base de teste), com suporte a PostgreSQL e SQLite; adicionar outros dialetos somente após definir compatibilidade e testes específicos.
- **Temperatura:** configurar como `0.0`, mas tratá-la como redução da aleatoriedade, não como garantia de resposta correta.
- **Arquitetura:** um único agente centralizado com ferramentas explícitas. Não utilizar multiagentes ou enxame.
- **Configuração:** provedores selecionados por `.env`, sem credenciais armazenadas no repositório.
- **Dependência de nuvem:** desabilitar chamadas externas no modo local. APIs comerciais poderão ser usadas apenas em benchmark, mediante autorização e com dados anonimizados.

---

## 3. Limitação de contexto e seleção de esquema

No `belezanegocios` (12 tabelas), todo o esquema autorizado cabe no prompt (cerca de 2.100 tokens, ou 3.200 com o dicionário, numa janela de 8.192), então o protótipo não faz seleção de esquema. Ele mede o tamanho do prompt e se recusa a enviar um esquema que não caiba na janela.

Para bancos com centenas de tabelas, fora do escopo deste trabalho, todo o DDL não deve ser enviado ao modelo. O fluxo abaixo fica registrado como trabalho futuro:

1. Introspectar tabelas, colunas, tipos, restrições e comentários disponíveis.
2. Normalizar nomes técnicos e remover artefatos que não sejam necessários.
3. Identificar os candidatos por similaridade entre termos da pergunta e metadados.
4. Consultar o dicionário semântico persistente antes da geração.
5. Incluir tabelas diretamente relacionadas a esses candidatos por chaves declaradas ou relações aprendidas.
6. Restringir o contexto por profundidade de relacionamento e limite de tamanho.
7. Quando o conjunto candidato continuar ambíguo, solicitar esclarecimento HITL ou pedir que o usuário selecione as entidades relevantes.
8. Registrar os identificadores das tabelas efetivamente usadas no prompt.

Boas práticas:

- criar índices locais em nomes de tabelas e colunas normalizados;
- usar filtros por palavra-chave, metadados e embeddings apenas como candidatos, não como fonte única de verdade;
- manter um orçamento máximo de tokens para o esquema;
- adicionar ao prompt somente exemplos pertinentes;
- registrar quais tabelas foram selecionadas e rejeitadas em logs técnicos;
- evitar enviar dados completos ou amostras livres em tabelas com dados sensíveis.

No protótipo, a precisão e a cobertura de tabelas e colunas são medidas sobre o SQL gerado, separadas da precisão do resultado. O sistema deverá ser considerado incorreto quando usar tabelas erradas mesmo que o SQL esteja sintaticamente válido.

---

## 4. Introspecção semântica e persistência HITL

O agente deve obter:

- tabelas e vistas;
- nomes e tipos de coluna;
- nulabilidade;
- chaves primárias;
- chaves estrangeiras declaradas;
- comentários do catálogo, quando existirem;
- relacionamentos não declarados, quando confirmados por uma pessoa (registrados no dicionário como colunas equivalentes);
- amostras limitadas e somente quando autorizadas.

O dicionário persistente deve conter, por banco:

```text
identificador técnico
rótulo humano
significado
sinônimos
tipo ou unidade
valores de domínio conhecidos
relacionamentos conhecidos
fonte da interpretação
status da validação
data da última atualização
```

A pergunta humana deve ser realizada somente após evidências suficientes. Não usar o HITL para repetições de dúvidas já registradas.

O agente deve armazenar imediatamente uma resposta humana validada e reutilizá-la nas consultas futuras.

O usuário humano deve poder corrigir o significado de um termo já aprendido. A última correção validada deve substituir a versão anterior sem apagar o histórico técnico.

---

## 5. Critérios para intervenção humana

Solicitar esclarecimento quando houver:

- tabela ou coluna sem nome semântico conhecido;
- nomes claramente ambiguos, como siglas ou códigos genéricos;
- ausência de chave declarada entre tabelas candidatas;
- dois significados válidos para o mesmo termo;
- relações entre campos que dependem de contexto de negócio;
- unidade de medida ou período temporal ambíguos;
- intenção que poderia causar resultado incorreto sem uma definição adicional.

Não solicitar esclarecimento para:

- erros puramente sintáticos;
- tabelas já presentes no dicionário validado;
- relacionamentos explícitos já confirmados;
- ambiguidade que possa ser resolvida pelo contexto imediato da consulta;
- dados que o usuário não esteja autorizado a acessar.

Toda intervenção deve ser registrada em uma estrutura como:

```json
{
  "table": "nome_tecnico",
  "question": "pergunta feita",
  "human_response": "resposta validada",
  "context": "tabelas ou termos relacionados",
  "validated": true
}
```

---

## 6. Amostragem segura

A amostragem é complementar e deve ser desativada por padrão em dados pessoais ou sensíveis.

Antes de executar uma amostra:

1. verificar o tipo da coluna;
2. considerar apenas colunas categóricas ou de baixa cardinalidade;
3. impedir amostragem de identificadores pessoais, documentos, textos livres e campos de segredo;
4. aplicar mascaramento em dados sensíveis;
5. limitar a cinco valores distintos;
6. usar `DISTINCT` com `LIMIT`;
7. registrar cada consulta de amostragem;
8. impedir acesso a linhas ou amostras não autorizadas pelo usuário.

Exemplo de regra:

- permitido: estado, situação, tipo de produto ou categoria com baixa cardinalidade;
- não permitido por padrão: CPF, e-mail, telefone, nome, endereço, texto livre, senha ou token;
- requisição especial: amostragem apenas mediante autorização explícita e com mascaramento.

O LLM não deve receber amostras brutas quando metadados e dicionários forem suficientes.

---

## 7. Segurança read-only

A execução deve ser protegida por pelo menos três camadas independentes.

### Camada 1 — instrução ao modelo

Instruir o modelo a produzir exclusivamente consultas de leitura, preferencialmente `SELECT` e `WITH` que não contenham operações modificadoras.

Isso é uma orientação, não uma barreira de segurança.

### Camada 2 — validação estrutural

Antes da execução:

- analisar a sintaxe do dialeto;
- rejeitar comentários maliciosos ou texto escondido;
- rejeitar múltiplas instruções;
- rejeitar DML: `INSERT`, `UPDATE`, `DELETE`, `MERGE`, `UPSERT`, `CALL`;
- rejeitar DDL: `CREATE`, `ALTER`, `DROP`, `TRUNCATE`, `RENAME`;
- rejeitar DCL e comandos administrativos;
- rejeitar funções perigosas ou específicas do banco, como escrita em arquivo, acesso externo ou execução arbitrária;
- validar que todas as tabelas e colunas pertencem ao conjunto autorizado;
- aplicar limite máximo de registros;
- evitar subconsultas ou CTEs modificadoras.

Dependendo do dialeto, o analisador deve utilizar uma biblioteca sintática ou o parseador nativo do próprio SGBD. Regex isolada não é suficiente.

### Camada 3 — trava no banco

Criar uma conta técnica exclusiva de leitura com:

- permissões apenas `SELECT` nas tabelas autorizadas;
- proibição explícita de DDL e DML;
- acesso negado a catálogos administrativos ou a tabelas fora do conjunto;
- `READ ONLY` configurado pela sessão, transação ou recurso do banco;
- senha armazenada somente em variável de ambiente;
- timeout de execução;
- limite de linhas;
- conexão separada por banco ativo.

A trava no banco deve funcionar mesmo que o prompt ou o validador sejam burlados.

### Timeout e limites

- timeout máximo de consulta, por exemplo 30 segundos;
- limite padrão de 1000 linhas;
- limite por tamanho da resposta;
- cancelamento da transação em caso de exceção;
- tratamento separado para timeout, sintaxe, autorização e indisponibilidade.

---

## 8. Geração e execução NL2SQL

O fluxo de geração deve:

1. receber a pergunta do usuário;
2. recuperar o contexto semântico;
3. montar a descrição do esquema autorizado (sem seleção de subconjunto, ver seção 3);
4. consultar relações e dicionários validados;
5. solicitar HITL quando necessário;
6. gerar SQL em um formato marcado;
7. remover apenas artefatos de representação conhecidos;
8. validar sintaxe e operações;
9. aplicar dialeto;
10. injetar o limite padrão se não houver limite seguro explícito;
11. apresentar ou registrar o SQL antes da execução;
12. executar em modo read-only;
13. padronizar o resultado em JSON.

O agente deve poder rejeitar uma pergunta em vez de inventar uma consulta. Uma resposta de rejeição também deve ser um resultado estruturado.

Aliases, nomes de funções e formatos de data devem ser adaptados ao dialeto ativo.

---

## 9. Determinismo e variabilidade

Configuração:

- `temperature = 0.0`;
- seed fixa, quando o backend suportar;
- mensagens de sistema estáveis;
- ordem determinística de tabelas e colunas;
- serialização JSON consistente;
- prompt versionado;
- modelo e quantização registrados nos logs.

Mesmo assim, executar pelo menos três vezes perguntas representativas para medir estabilidade. Ocorrências com SQL diferente mas resultado equivalente devem ser analisadas separadamente.

Não registrar uma consulta como determinística apenas pela igualdade textual. A classificação deve considerar:

- igualdade estrutural do SQL;
- conjunto de tabelas e colunas;
- igualdade dos resultados;
- estabilidade da latência dentro de variação aceitável.

O campo `confidence_score` deve ser retirado ou definido como métrica composta documentada. Uma opção é combinar:

- presença de termos esperados;
- cobertura de tabelas relevantes;
- resultado da validação sintática;
- presença de ambiguidade;
- confirmação HITL;
- resultado da execução.

Ele não deve ser apresentado como probabilidade produzida pelo modelo.

---

## 10. Saída padrão JSON

```json
{
  "status": "success",
  "generated_sql": "SELECT ...",
  "schema_mapping": {
    "tables_used": ["nome_tecnico"],
    "columns_used": ["nome_coluna"]
  },
  "confidence_score": null,
  "natural_language_explanation": "Explicação em português.",
  "hitl_interventions": [],
  "results": [],
  "metadata": {
    "dialect": "postgresql",
    "model": "qwen2.5-coder:7b",
    "row_count": 0,
    "truncated": false,
    "latency_ms": 0
  }
}
```

Em caso de rejeição ou erro, manter o mesmo formato com `status`, mensagem segura e metadados técnicos internos sem exposição de dados.

---

## 11. Avaliação do protótipo

A avaliação deve combinar correção técnica e usabilidade por métodos observáveis:

- precisão do esquema usado no SQL gerado;
- acerto da sintaxe;
- acerto do resultado;
- taxa de execução bem-sucedida;
- taxa de consultas bloqueadas;
- taxa de intervenção HITL necessária;
- taxa de reutilização do dicionário;
- latência;
- uso de memória;
- taxa de vazamento de dados em casos de teste negativos;
- estabilidade em execuções repetidas.

O plano detalhado de benchmarks está em `docs/plano_benchmarks_tcc.md`.
