# Dados da base (fictícios)

A coluna `dataAlteracao` foi omitida.

## cidadeuf


| cidade | codigoUsuario | idCidadeUF | uf |
|---|---|---|---|
| Jataí | 1 | 1 | GO |
| Goiânia | 1 | 2 | GO |
| Uberlândia | 1 | 3 | MG |
| Ribeirão Preto | 1 | 4 | SP |

## endereco

- `tipologradouro`: Para diferenciar Avenida, Rua, Praça, Alameda...
- `idCidadeUF` aponta para `cidadeuf.idCidadeUF`

| bairro | CEP | codigoUsuario | idCidadeUF | idEndereco | logradouro | tipologradouro |
|---|---|---|---|---|---|---|
| Centro | 75800-000 | 1 | 1 | 1 | Goiás | Avenida |
| Setor Epaminondas | 75804-020 | 1 | 1 | 2 | José Manoel Vilela | Rua |
| Setor Bueno | 74230-100 | 1 | 2 | 3 | T-63 | Avenida |
| Saraiva | 38408-100 | 1 | 3 | 4 | Rondon Pacheco | Avenida |
| Jardim América | 14020-260 | 1 | 4 | 5 | Presidente Vargas | Avenida |

## enderecopessoa

- `tipo`: Identifica o tipo de endereço da pessoa, sendo: 1 - Cobrança 2 - Entrega 3 - Ambos
- `idEndereco` aponta para `endereco.idEndereco`
- `idPessoa` aponta para `pessoa.idPessoa`

| codigoUsuario | complemento | idEndereco | idenderecopessoa | idPessoa | numero | tipo |
|---|---|---|---|---|---|---|
| 1 | Sala 02 | 1 | 1 | 1 | 1020 | 3 |
| 1 | Apto 101 | 2 | 2 | 2 | 455 | 3 |
| 1 | Loja Térrea | 1 | 3 | 4 | 1500 | 3 |
| 1 | Galeria Sul | 3 | 4 | 5 | 890 | 2 |
| 1 | NULL | 4 | 5 | 6 | 2100 | 3 |

## funcionarioveiculo

- `idPessoa` aponta para `pessoa.idPessoa`
- `idVeiculo` aponta para `veiculo.idVeiculo`

| codigoUsuario | idFuncionarioveiculo | idPessoa | idVeiculo | inicio_uso | termino_uso |
|---|---|---|---|---|---|
| 1 | 1 | 2 | 1 | 2026-11-25 08:00:00 | NULL |
| 1 | 2 | 3 | 2 | 2026-11-10 08:00:00 | 2026-11-20 18:00:00 |

## negociacao

- `idPessoaCliente` aponta para `pessoa.idPessoa`
- `idPessoaVendedor` aponta para `pessoa.idPessoa`
- `idSetor` aponta para `setor.idSetor`
- `idtipopagamento` aponta para `tipopagamento.idtipopagamento`

| codigoUsuario | idPedido | idPessoaCliente | idPessoaVendedor | idSetor | idtipopagamento | prazoentrega | valortotal |
|---|---|---|---|---|---|---|---|
| 1 | 1 | 4 | 2 | 1 | 1 | 2026-12-05 | 281.10 |
| 1 | 2 | 5 | 1 | 1 | 3 | 2026-12-08 | 339.00 |
| 1 | 3 | 6 | 3 | 2 | 2 | 2026-12-10 | 380.00 |

## negociacaoproduto

- `idPedido` aponta para `negociacao.idPedido`
- `idProduto` aponta para `produto.idProduto`

| codigoUsuario | idPedido | idPedidoProduto | idProduto | quantidade | totalproduto | valorunitario |
|---|---|---|---|---|---|---|
| 1 | 1 | 1 | 1 | 2.0000 | 91.80 | 45.900 |
| 1 | 1 | 2 | 2 | 2.0000 | 99.80 | 49.900 |
| 1 | 1 | 3 | 3 | 1.0000 | 89.50 | 89.500 |
| 1 | 2 | 4 | 4 | 3.0000 | 225.00 | 75.000 |
| 1 | 2 | 5 | 5 | 3.0000 | 114.00 | 38.000 |
| 1 | 3 | 6 | 5 | 10.0000 | 380.00 | 38.000 |

## pessoa

- `gerenteRegional`: Identifica se a Pessoa é o gerente da região a qual está vinculado, sendo: 0 - FALSE (Padrão) 1 - TRUE (se gerente)
- `quantidadePedidoEmetido`: Identifica a quantidade de pedido que o Vendedor já realizou no sistema.
- `tipo`: Identifica qual é o tipo do cadastro da pessoa, sendo: 1 - Funcionário 2 - Clientes
- `idRegiaoSetor` aponta para `regiaosetor.idRegiaoSetor`

| email | gerenteRegional | idPessoa | idRegiaoSetor | Nome | quantidadePedidoEmetido | telefone | tipo |
|---|---|---|---|---|---|---|---|
| carlos.gerente@kibeleza.com.br | 1 | 1 | 1 | Carlos Eduardo Silva | 45 | (64) 99911-1111 | 1 |
| mariana.vendas@kibeleza.com.br | 0 | 2 | 1 | Mariana Costa Oliveira | 32 | (64) 99922-2222 | 1 |
| roberto.vendas@kibeleza.com.br | 1 | 3 | 3 | Roberto Almeida Santos | 28 | (34) 99933-3333 | 1 |
| contato@belezapura.com.br | 0 | 4 | 1 | Salão Beleza Pura Ltda | NULL | (64) 3631-4444 | 2 |
| fernanda@studiohair.com.br | 0 | 5 | 2 | Studio Hair & Estética Fernanda | NULL | (62) 3251-5555 | 2 |
| compras@bemestar.com.br | 0 | 6 | 3 | Perfumaria & Cosméticos Bem Estar | NULL | (34) 3236-6666 | 2 |

## produto


| codigoUsuario | descricao | idProduto | quantidadeVendida | valor |
|---|---|---|---|---|
| 1 | Shampoo Hidratante Argan 500ml | 1 | 120 | 45.90 |
| 1 | Condicionador Reconstrutor 500ml | 2 | 110 | 49.90 |
| 1 | Máscara Capilar Nutrição Intensa 1kg | 3 | 65 | 89.50 |
| 1 | Sérum Facial Vitamina C 30ml | 4 | 90 | 75.00 |
| 1 | Creme Hidratante Corporal Karité 400g | 5 | 150 | 38.00 |

## regiaosetor

- `idCidadeUF` aponta para `cidadeuf.idCidadeUF`
- `idSetor` aponta para `setor.idSetor`

| codigoUsuario | idCidadeUF | idRegiaoSetor | idSetor |
|---|---|---|---|
| 1 | 1 | 1 | 1 |
| 1 | 2 | 2 | 1 |
| 1 | 3 | 3 | 2 |
| 1 | 4 | 4 | 2 |

## setor


| codigoUsuario | descricao | idSetor |
|---|---|---|
| 1 | Centro-Oeste | 1 |
| 1 | Sudeste | 2 |

## tipopagamento


| codigoUsuario | descricao | idtipopagamento |
|---|---|---|
| 1 | PIX | 1 |
| 1 | Cartão de Crédito 3x | 2 |
| 1 | Boleto 30 dias | 3 |
| 1 | Dinheiro | 4 |

## veiculo

- `disponivel`: Identifica se o veículo está disponível para alocação, sendo: 0 - Sim (Sem vinculo ativo) 1 - Não (encontra-se com vinculo ativo)

| codigoUsuario | descricao | disponivel | idVeiculo | numeroVezesAlocado | placa |
|---|---|---|---|---|---|
| 1 | Fiat Strada Endurance 1.4 | 1 | 1 | 5 | ABC1D23 |
| 1 | Volkswagen Saveiro Robust 1.6 | 0 | 2 | 3 | XYZ9K88 |
| 1 | Renault Kangoo Express | 0 | 3 | 1 | JAT2026 |
