/*M!999999\- enable the sandbox mode */ 

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cidadeuf` (
  `idCidadeUF` int(11) NOT NULL AUTO_INCREMENT,
  `cidade` varchar(160) DEFAULT NULL,
  `uf` varchar(2) DEFAULT NULL,
  `codigoUsuario` int(11) DEFAULT NULL,
  `dataAlteracao` datetime DEFAULT NULL,
  PRIMARY KEY (`idCidadeUF`),
  UNIQUE KEY `cidadeUnico` (`cidade`,`uf`)
) ENGINE=InnoDB AUTO_INCREMENT=184 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
/*!40000 ALTER TABLE `cidadeuf` DISABLE KEYS */;
INSERT INTO `cidadeuf` VALUES (1,'Jataí','GO',1,'2026-11-30 16:39:32');
INSERT INTO `cidadeuf` VALUES (2,'Goiânia','GO',1,'2026-11-30 16:39:32');
INSERT INTO `cidadeuf` VALUES (3,'Uberlândia','MG',1,'2026-11-30 16:39:32');
INSERT INTO `cidadeuf` VALUES (4,'Ribeirão Preto','SP',1,'2026-11-30 16:39:32');
/*!40000 ALTER TABLE `cidadeuf` ENABLE KEYS */;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `endereco` (
  `idEndereco` int(11) NOT NULL AUTO_INCREMENT,
  `tipologradouro` varchar(45) DEFAULT NULL COMMENT 'Para diferenciar Avenida, Rua, Praça, Alameda...',
  `logradouro` varchar(45) NOT NULL,
  `CEP` varchar(9) NOT NULL,
  `bairro` varchar(80) DEFAULT NULL,
  `idCidadeUF` int(11) NOT NULL,
  `codigoUsuario` int(11) DEFAULT NULL,
  `dataAlteracao` datetime DEFAULT NULL,
  PRIMARY KEY (`idEndereco`),
  KEY `fk_Endereco_CidadeUF1_idx` (`idCidadeUF`),
  CONSTRAINT `fk_Endereco_CidadeUF1` FOREIGN KEY (`idCidadeUF`) REFERENCES `cidadeuf` (`idCidadeUF`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB AUTO_INCREMENT=111 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
/*!40000 ALTER TABLE `endereco` DISABLE KEYS */;
INSERT INTO `endereco` VALUES (1,'Avenida','Goiás','75800-000','Centro',1,1,'2026-11-30 16:39:32');
INSERT INTO `endereco` VALUES (2,'Rua','José Manoel Vilela','75804-020','Setor Epaminondas',1,1,'2026-11-30 16:39:32');
INSERT INTO `endereco` VALUES (3,'Avenida','T-63','74230-100','Setor Bueno',2,1,'2026-11-30 16:39:32');
INSERT INTO `endereco` VALUES (4,'Avenida','Rondon Pacheco','38408-100','Saraiva',3,1,'2026-11-30 16:39:32');
INSERT INTO `endereco` VALUES (5,'Avenida','Presidente Vargas','14020-260','Jardim América',4,1,'2026-11-30 16:39:32');
/*!40000 ALTER TABLE `endereco` ENABLE KEYS */;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `enderecopessoa` (
  `idenderecopessoa` int(11) NOT NULL AUTO_INCREMENT,
  `idPessoa` int(11) NOT NULL,
  `idEndereco` int(11) NOT NULL,
  `tipo` enum('1','2','3') DEFAULT NULL COMMENT 'Identifica o tipo de endereço da pessoa, sendo:\n1 - Cobrança\n2 - Entrega\n3 - Ambos',
  `numero` varchar(25) DEFAULT NULL,
  `complemento` varchar(60) DEFAULT NULL,
  `codigoUsuario` int(11) DEFAULT NULL,
  `dataAlteracao` datetime DEFAULT NULL,
  PRIMARY KEY (`idenderecopessoa`),
  KEY `fk_enderecopessoa_pessoa1_idx` (`idPessoa`),
  KEY `fk_enderecopessoa_endereco1_idx` (`idEndereco`),
  CONSTRAINT `fk_enderecopessoa_endereco1` FOREIGN KEY (`idEndereco`) REFERENCES `endereco` (`idEndereco`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_enderecopessoa_pessoa1` FOREIGN KEY (`idPessoa`) REFERENCES `pessoa` (`idPessoa`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB AUTO_INCREMENT=52 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
/*!40000 ALTER TABLE `enderecopessoa` DISABLE KEYS */;
INSERT INTO `enderecopessoa` VALUES (1,1,1,'3','1020','Sala 02',1,'2026-11-30 16:39:32');
INSERT INTO `enderecopessoa` VALUES (2,2,2,'3','455','Apto 101',1,'2026-11-30 16:39:32');
INSERT INTO `enderecopessoa` VALUES (3,4,1,'3','1500','Loja Térrea',1,'2026-11-30 16:39:32');
INSERT INTO `enderecopessoa` VALUES (4,5,3,'2','890','Galeria Sul',1,'2026-11-30 16:39:32');
INSERT INTO `enderecopessoa` VALUES (5,6,4,'3','2100',NULL,1,'2026-11-30 16:39:32');
/*!40000 ALTER TABLE `enderecopessoa` ENABLE KEYS */;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `funcionarioveiculo` (
  `idFuncionarioveiculo` int(11) NOT NULL AUTO_INCREMENT,
  `idPessoa` int(11) NOT NULL,
  `idVeiculo` int(11) NOT NULL,
  `inicio_uso` datetime DEFAULT NULL,
  `termino_uso` datetime DEFAULT NULL,
  `codigoUsuario` int(11) DEFAULT NULL,
  `dataAlteracao` datetime DEFAULT NULL,
  PRIMARY KEY (`idFuncionarioveiculo`),
  KEY `fk_Funcionario_veiculo_Pessoa1_idx` (`idPessoa`),
  KEY `fk_funcionarioveiculo_veiculo1_idx` (`idVeiculo`),
  CONSTRAINT `fk_Funcionario_veiculo_Pessoa1` FOREIGN KEY (`idPessoa`) REFERENCES `pessoa` (`idPessoa`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_funcionarioveiculo_veiculo1` FOREIGN KEY (`idVeiculo`) REFERENCES `veiculo` (`idVeiculo`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
/*!40000 ALTER TABLE `funcionarioveiculo` DISABLE KEYS */;
INSERT INTO `funcionarioveiculo` VALUES (1,2,1,'2026-11-25 08:00:00',NULL,1,'2026-11-30 16:39:32');
INSERT INTO `funcionarioveiculo` VALUES (2,3,2,'2026-11-10 08:00:00','2026-11-20 18:00:00',1,'2026-11-30 16:39:32');
/*!40000 ALTER TABLE `funcionarioveiculo` ENABLE KEYS */;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `negociacao` (
  `idPedido` int(11) NOT NULL AUTO_INCREMENT,
  `idSetor` int(11) NOT NULL,
  `idPessoaVendedor` int(11) NOT NULL,
  `idPessoaCliente` int(11) NOT NULL,
  `prazoentrega` date NOT NULL,
  `idtipopagamento` int(11) NOT NULL,
  `valortotal` decimal(12,2) NOT NULL DEFAULT 0.00,
  `codigoUsuario` int(11) DEFAULT NULL,
  `dataAlteracao` datetime DEFAULT NULL,
  PRIMARY KEY (`idPedido`),
  KEY `fk_Pedidos_Vendas_Pessoa1_idx` (`idPessoaCliente`),
  KEY `fk_Pedidos_Vendas_Pessoa2_idx` (`idPessoaVendedor`),
  KEY `fk_Pedidos_Vendas_regiaosetor1_idx` (`idSetor`),
  KEY `fk_pedido_tipopagamento1_idx` (`idtipopagamento`),
  CONSTRAINT `fk_Pedidos_Vendas_Pessoa1` FOREIGN KEY (`idPessoaCliente`) REFERENCES `pessoa` (`idPessoa`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_Pedidos_Vendas_Pessoa2` FOREIGN KEY (`idPessoaVendedor`) REFERENCES `pessoa` (`idPessoa`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_Pedidos_Vendas_regiaosetor1` FOREIGN KEY (`idSetor`) REFERENCES `setor` (`idSetor`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_pedido_tipopagamento1` FOREIGN KEY (`idtipopagamento`) REFERENCES `tipopagamento` (`idtipopagamento`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB AUTO_INCREMENT=182 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
/*!40000 ALTER TABLE `negociacao` DISABLE KEYS */;
INSERT INTO `negociacao` VALUES (1,1,2,4,'2026-12-05',1,281.10,1,'2026-11-30 16:39:32');
INSERT INTO `negociacao` VALUES (2,1,1,5,'2026-12-08',3,339.00,1,'2026-11-30 16:39:32');
INSERT INTO `negociacao` VALUES (3,2,3,6,'2026-12-10',2,380.00,1,'2026-11-30 16:39:32');
/*!40000 ALTER TABLE `negociacao` ENABLE KEYS */;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `negociacaoproduto` (
  `idPedidoProduto` int(11) NOT NULL AUTO_INCREMENT,
  `idPedido` int(11) NOT NULL,
  `idProduto` int(11) NOT NULL,
  `quantidade` decimal(11,4) DEFAULT NULL,
  `valorunitario` decimal(11,3) DEFAULT NULL,
  `totalproduto` decimal(11,2) NOT NULL,
  `codigoUsuario` int(11) DEFAULT NULL,
  `dataAlteracao` datetime DEFAULT NULL,
  PRIMARY KEY (`idPedidoProduto`),
  KEY `fk_ProdutoVendas_produto1_idx` (`idProduto`),
  KEY `fk_pedidoproduto_pedido1_idx` (`idPedido`),
  CONSTRAINT `fk_ProdutoVendas_produto1` FOREIGN KEY (`idProduto`) REFERENCES `produto` (`idProduto`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_pedidoproduto_pedido1` FOREIGN KEY (`idPedido`) REFERENCES `negociacao` (`idPedido`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB AUTO_INCREMENT=801 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
/*!40000 ALTER TABLE `negociacaoproduto` DISABLE KEYS */;
INSERT INTO `negociacaoproduto` VALUES (1,1,1,2.0000,45.900,91.80,1,'2026-11-30 16:39:37');
INSERT INTO `negociacaoproduto` VALUES (2,1,2,2.0000,49.900,99.80,1,'2026-11-30 16:39:37');
INSERT INTO `negociacaoproduto` VALUES (3,1,3,1.0000,89.500,89.50,1,'2026-11-30 16:39:37');
INSERT INTO `negociacaoproduto` VALUES (4,2,4,3.0000,75.000,225.00,1,'2026-11-30 16:39:37');
INSERT INTO `negociacaoproduto` VALUES (5,2,5,3.0000,38.000,114.00,1,'2026-11-30 16:39:37');
INSERT INTO `negociacaoproduto` VALUES (6,3,5,10.0000,38.000,380.00,1,'2026-11-30 16:39:37');
/*!40000 ALTER TABLE `negociacaoproduto` ENABLE KEYS */;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pessoa` (
  `idPessoa` int(11) NOT NULL AUTO_INCREMENT,
  `Nome` varchar(240) DEFAULT NULL,
  `tipo` enum('1','2') DEFAULT NULL COMMENT 'Identifica qual é o tipo do cadastro da pessoa, sendo:\n1 - Funcionário\n2 - Clientes',
  `idRegiaoSetor` int(11) NOT NULL,
  `gerenteRegional` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'Identifica se a Pessoa é o gerente da região a qual está vinculado, sendo:\n\n0 - FALSE (Padrão)\n1 - TRUE (se gerente)',
  `telefone` varchar(15) DEFAULT NULL,
  `email` varchar(200) DEFAULT NULL,
  `dataAlteracao` datetime DEFAULT NULL,
  `quantidadePedidoEmetido` int(11) DEFAULT NULL COMMENT 'Identifica a quantidade de pedido que o Vendedor já realizou no sistema.',
  PRIMARY KEY (`idPessoa`),
  KEY `fk_Pessoa_Regioes1_idx2` (`idRegiaoSetor`) USING BTREE,
  CONSTRAINT `chavecomSetorRegiao` FOREIGN KEY (`idRegiaoSetor`) REFERENCES `regiaosetor` (`idRegiaoSetor`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=110 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
/*!40000 ALTER TABLE `pessoa` DISABLE KEYS */;
INSERT INTO `pessoa` VALUES (1,'Carlos Eduardo Silva','1',1,1,'(64) 99911-1111','carlos.gerente@kibeleza.com.br','2026-11-30 16:39:32',45);
INSERT INTO `pessoa` VALUES (2,'Mariana Costa Oliveira','1',1,0,'(64) 99922-2222','mariana.vendas@kibeleza.com.br','2026-11-30 16:39:32',32);
INSERT INTO `pessoa` VALUES (3,'Roberto Almeida Santos','1',3,1,'(34) 99933-3333','roberto.vendas@kibeleza.com.br','2026-11-30 16:39:32',28);
INSERT INTO `pessoa` VALUES (4,'Salão Beleza Pura Ltda','2',1,0,'(64) 3631-4444','contato@belezapura.com.br','2026-11-30 16:39:32',NULL);
INSERT INTO `pessoa` VALUES (5,'Studio Hair & Estética Fernanda','2',2,0,'(62) 3251-5555','fernanda@studiohair.com.br','2026-11-30 16:39:32',NULL);
INSERT INTO `pessoa` VALUES (6,'Perfumaria & Cosméticos Bem Estar','2',3,0,'(34) 3236-6666','compras@bemestar.com.br','2026-11-30 16:39:32',NULL);
/*!40000 ALTER TABLE `pessoa` ENABLE KEYS */;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `produto` (
  `idProduto` int(11) NOT NULL AUTO_INCREMENT,
  `descricao` varchar(240) NOT NULL,
  `valor` decimal(11,2) NOT NULL,
  `codigoUsuario` int(11) DEFAULT NULL,
  `dataAlteracao` datetime DEFAULT NULL,
  `quantidadeVendida` int(11) DEFAULT NULL,
  PRIMARY KEY (`idProduto`),
  UNIQUE KEY `Nome_produto_UNIQUE` (`descricao`)
) ENGINE=InnoDB AUTO_INCREMENT=228 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
/*!40000 ALTER TABLE `produto` DISABLE KEYS */;
INSERT INTO `produto` VALUES (1,'Shampoo Hidratante Argan 500ml',45.90,1,'2026-11-30 16:39:32',120);
INSERT INTO `produto` VALUES (2,'Condicionador Reconstrutor 500ml',49.90,1,'2026-11-30 16:39:32',110);
INSERT INTO `produto` VALUES (3,'Máscara Capilar Nutrição Intensa 1kg',89.50,1,'2026-11-30 16:39:32',65);
INSERT INTO `produto` VALUES (4,'Sérum Facial Vitamina C 30ml',75.00,1,'2026-11-30 16:39:32',90);
INSERT INTO `produto` VALUES (5,'Creme Hidratante Corporal Karité 400g',38.00,1,'2026-11-30 16:39:32',150);
/*!40000 ALTER TABLE `produto` ENABLE KEYS */;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `regiaosetor` (
  `idRegiaoSetor` int(11) NOT NULL AUTO_INCREMENT,
  `idCidadeUF` int(11) NOT NULL,
  `idSetor` int(11) NOT NULL,
  `codigoUsuario` int(11) DEFAULT NULL,
  `dataAlteracao` datetime DEFAULT NULL,
  PRIMARY KEY (`idRegiaoSetor`),
  KEY `fk_regiaoSetor_cidadeuf1_idx` (`idCidadeUF`),
  KEY `fk_regiaoSetor_setor1_idx` (`idSetor`),
  CONSTRAINT `fk_regiaoSetor_cidadeuf1` FOREIGN KEY (`idCidadeUF`) REFERENCES `cidadeuf` (`idCidadeUF`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_regiaoSetor_setor1` FOREIGN KEY (`idSetor`) REFERENCES `setor` (`idSetor`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=279 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
/*!40000 ALTER TABLE `regiaosetor` DISABLE KEYS */;
INSERT INTO `regiaosetor` VALUES (1,1,1,1,'2026-11-30 16:39:32');
INSERT INTO `regiaosetor` VALUES (2,2,1,1,'2026-11-30 16:39:32');
INSERT INTO `regiaosetor` VALUES (3,3,2,1,'2026-11-30 16:39:32');
INSERT INTO `regiaosetor` VALUES (4,4,2,1,'2026-11-30 16:39:32');
/*!40000 ALTER TABLE `regiaosetor` ENABLE KEYS */;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `setor` (
  `idSetor` int(11) NOT NULL AUTO_INCREMENT,
  `descricao` varchar(80) DEFAULT NULL,
  `codigoUsuario` int(11) DEFAULT NULL,
  `dataAlteracao` datetime DEFAULT NULL,
  PRIMARY KEY (`idSetor`),
  UNIQUE KEY `nomeSetorUnico` (`descricao`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
/*!40000 ALTER TABLE `setor` DISABLE KEYS */;
INSERT INTO `setor` VALUES (1,'Centro-Oeste',1,'2026-11-30 16:39:32');
INSERT INTO `setor` VALUES (2,'Sudeste',1,'2026-11-30 16:39:32');
/*!40000 ALTER TABLE `setor` ENABLE KEYS */;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tipopagamento` (
  `idtipopagamento` int(11) NOT NULL AUTO_INCREMENT,
  `descricao` varchar(45) DEFAULT NULL,
  `codigoUsuario` int(11) DEFAULT NULL,
  `dataAlteracao` datetime DEFAULT NULL,
  PRIMARY KEY (`idtipopagamento`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
/*!40000 ALTER TABLE `tipopagamento` DISABLE KEYS */;
INSERT INTO `tipopagamento` VALUES (1,'PIX',1,'2026-11-30 16:39:32');
INSERT INTO `tipopagamento` VALUES (2,'Cartão de Crédito 3x',1,'2026-11-30 16:39:32');
INSERT INTO `tipopagamento` VALUES (3,'Boleto 30 dias',1,'2026-11-30 16:39:32');
INSERT INTO `tipopagamento` VALUES (4,'Dinheiro',1,'2026-11-30 16:39:32');
/*!40000 ALTER TABLE `tipopagamento` ENABLE KEYS */;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `veiculo` (
  `idVeiculo` int(11) NOT NULL AUTO_INCREMENT,
  `placa` varchar(10) NOT NULL,
  `descricao` varchar(120) DEFAULT NULL,
  `codigoUsuario` int(11) DEFAULT NULL,
  `dataAlteracao` datetime DEFAULT NULL,
  `disponivel` enum('0','1') DEFAULT '0' COMMENT 'Identifica se o veículo está disponível para alocação, sendo:\n0 - Sim (Sem vinculo ativo)\n1 - Não (encontra-se com vinculo ativo)',
  `numeroVezesAlocado` int(11) DEFAULT NULL,
  PRIMARY KEY (`idVeiculo`),
  UNIQUE KEY `placaUnica` (`placa`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
/*!40000 ALTER TABLE `veiculo` DISABLE KEYS */;
INSERT INTO `veiculo` VALUES (1,'ABC1D23','Fiat Strada Endurance 1.4',1,'2026-11-30 16:39:32','1',5);
INSERT INTO `veiculo` VALUES (2,'XYZ9K88','Volkswagen Saveiro Robust 1.6',1,'2026-11-30 16:39:32','0',3);
INSERT INTO `veiculo` VALUES (3,'JAT2026','Renault Kangoo Express',1,'2026-11-30 16:39:32','0',1);
/*!40000 ALTER TABLE `veiculo` ENABLE KEYS */;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*M!100616 SET NOTE_VERBOSITY=@OLD_NOTE_VERBOSITY */;

