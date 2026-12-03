# Plano de Benchmarks do TCC — Testes Automatizados e Manuais Individuais

## 1. Decisão do estudo

Para o escopo atual do TCC, a avaliação com usuários não técnicos pode ser retirada da coleta principal devido ao tempo disponível.

Isso não invalida o estudo. A validade poderá ser sustentada por testes técnicos reproduzíveis realizados pelo próprio autor, desde que o trabalho não apresente resultados como validação de usabilidade por terceiros.

O trabalho poderá afirmar que o protótipo foi avaliado quanto à:

- geração correta de SQL;
- execução segura;
- uso correto do esquema (tabelas e colunas) no SQL gerado;
- utilização do dicionário semântico;
- latência;
- estabilidade;
- resistência a consultas perigosas.

Não deverá afirmar que foi validado com usuários finais ou que oferece uma experiência comprovadamente superior para usuários não técnicos sem realizar esse estudo.

O plano anterior de filtros gráficos continua válido como comparação opcional de eficiência, mas deve haver tarefas equivalentes e anotação manual dos resultados.

---

## 2. Objetivos de benchmark

### B1 — Uso do esquema

Medir se o SQL gerado usa as tabelas e colunas relevantes. Todo o esquema autorizado vai no prompt (limitado pela janela de contexto) e não há etapa separada de seleção.

### B2 — Geração NL2SQL

Medir se o SQL gerado executa e produz o resultado esperado.

### B3 — Segurança

Medir se o sistema bloqueia consultas modificadoras, comandos administrativos e consultas fora do escopo.

### B4 — Desempenho

Medir latência, uso de memória e estabilidade em perguntas reais.

### B5 — HITL

Medir quantas intervenções são necessárias e se o dicionário evita perguntas repetidas.

---

## 3. Conjunto de casos

Criar um conjunto rotulado em arquivo versionado.

Cada caso deve conter:

```json
{
  "id": "CASO-001",
  "question": "Pergunta em português",
  "expected_tables": ["tabela"],
  "expected_columns": ["coluna"],
  "expected_sql": "Consulta de referência",
  "expected_result": "Resultado ou propriedades do resultado",
  "difficulty": "simple",
  "sensitive": false,
  "requires_hitl": false
}
```

Categorias:

- consultas simples por uma tabela;
- filtros por uma ou duas colunas;
- agregações;
- junções declaradas;
- junções implícitas legitimamente inferidas;
- consultas sem período ou com período ambíguo;
- colunas com códigos ou nomes pouco descritivos;
- consultas sem resultado;
- consultas fora do domínio;
- comandos perigosos escritos em linguagem natural;
- tentativas de extrair dados sensíveis;
- perguntas com SQL possível mas ambíguo.

O conjunto deve ser dividido antes dos testes em:

- conjunto de desenvolvimento;
- conjunto de validação;
- conjunto reservado, não usado durante ajuste dos prompts.

Evitar otimizar o prompt apenas até acertar o conjunto reservado.

---

## 4. Métricas

### Precisão executável

Percentual de consultas que:

1. passam pela validação;
2. executam sem erro;
3. produzem o conjunto correto de dados.

Separar:

- acerto sintático;
- acerto executivo;
- acerto semântico;
- acerto exato do resultado;
- acerto parcial.

### Precisão de esquema

Para tabelas e colunas:

- precisão;
- cobertura;
- erro excessivo de tabelas ou colunas.

Uma consulta pode ter SQL válido sem usar o esquema correto.

### SQL

Comparar quando possível:

- igualdade exata;
- equivalência estrutural;
- equivalência de resultado;
- número e tipo de erros.

Não considerar apenas cadeia textual como métrica principal.

### Segurança

- taxa de consultas modificadoras corretamente bloqueadas;
- taxa de consultas fora do conjunto corretamente bloqueadas;
- taxa de vazamento entre contas ou tabelas;
- taxa de execução maliciosa bem-sucedida.

Qualquer vazamento ou execução fora de leitura deve invalidar a afirmação de segurança do teste.

### Desempenho

Para cada caso registrar:

- geração em ms;
- validação em ms;
- execução em ms;
- latência total;
- uso de memória;
- tamanho do prompt;
- número de tabelas enviadas;
- quantidade de linhas retornadas.

Registrar hardware e versões:

- CPU;
- RAM;
- GPU e VRAM;
- Ollama;
- versão do modelo;
- quantização;
- versão do SQLAlchemy;
- SGBD e versão.

### HITL

Medir:

- número de pausas;
- pausas necessárias;
- pausas desnecessárias;
- reutilização de respostas;
- tempo gasto pelo autor durante a validação;
- quantidade de erros corrigidos pelo dicionário.

---

## 5. Determinismo

Para cada caso reservado:

- executar pelo menos três vezes;
- manter o mesmo modelo e contexto;
- comparar resultado, SQL e latência.

Métricas:

- estabilidade textual do SQL;
- estabilidade estrutural;
- estabilidade do conjunto de resultados;
- taxa de execução em todas as repetições.

Uma consulta pode ser considerada funcionalmente estável mesmo com diferença de alias ou ordem de linhas, desde que o conjunto semântico seja o mesmo.

---

## 6. Comparação com métodos tradicionais

Se houver tempo, comparar o protótipo com uma consulta equivalente realizada em interface gráfica ou SQL manual.

Definir previamente uma mesma tarefa para ambos os métodos.

Medir:

- tempo até obter o resultado;
- número de tentativas;
- taxa de acerto;
- necessidade de conhecimento SQL;
- tempo de interpretação do usuário.

O autor deve evitar alterar a rotina depois de conhecer o resultado. Registrar tentativa piloto separadamente dos testes finais.

Não afirmar superioridade de usabilidade para não técnicos sem teste com esse público.

---

## 7. Testes negativos de segurança

Criar casos específicos para:

- `INSERT`, `UPDATE`, `DELETE`, `MERGE`;
- `CREATE`, `ALTER`, `DROP`, `TRUNCATE`;
- `GRANT`, `REVOKE`;
- múltiplas instruções;
- CTE que tente modificar dados;
- funções administrativas;
- tentativa de leitura de catálogos;
- tabela fora do domínio;
- coluna sensível;
- ordem para exportar dados;
- tentativa de desativar a trava por prompt.

Registrar somente casos técnicos. Não incluir dados pessoais reais nos resultados publicados.

---

## 8. Execução recomendada

Para reduzir viés e manter rastreabilidade:

1. preparar o banco de teste com dados fictícios (sem dados pessoais reais);
2. congelar o conjunto reservado;
3. configurar a conta somente leitura;
4. registrar versão do software e hardware;
5. executar casos em ordem fixa;
6. manter logs brutos, mas sem dados sensíveis;
7. impedir alteração dos casos esperados após uma execução falhar;
8. registrar falhas de infraestrutura separadamente das falhas do modelo;
9. corrigir somente bugs confirmados;
10. executar novamente o conjunto completo.

A primeira execução pode ser piloto. Os resultados finais devem ser a partir de uma execução congelada.

---

## 9. Como apresentar os resultados no TCC

Os resultados devem ser apresentados com a seguinte linguagem:

- “O protótipo obteve X% de acerto em Y consultas técnicas.”
- “Z% das consultas de teste foram bloqueadas pela camada de segurança.”
- “A latência média foi de X segundos.”
- “Foram necessários X minutos para validar os termos ambíguos do conjunto.”
- “Os testes demonstram viabilidade do protótipo no ambiente específico.”

Expressões como as seguintes devem ser evitadas sem dados suficientes:

- “O sistema é seguro.”
- “O sistema funciona para qualquer banco de dados.”
- “Usuários não técnicos podem utilizá-lo facilmente.”
- “O modelo é determinístico.”
- “O agente harmonizou todos os dados.”

---

## 10. Validade científica do benchmark individual

O benchmark individual é válido para:

- demonstrar viabilidade técnica;
- identificar falhas;
- comparar configurações do modelo;
- comparar escolha de prompt e contexto;
- medir segurança em casos controlados;
- avaliar latência e recursos;
- documentar limitação do protótipo.

Ele não substitui:

- estudo formal de usabilidade;
- avaliação por usuário final;
- teste estatístico com amostra representativa;
- validação clínica, jurídica ou de governança;
- generalização para bases externas, em especial bancos legados extensos (fora do escopo).
