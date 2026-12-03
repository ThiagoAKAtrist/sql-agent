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
CREATE TABLE `alergia` (
  `idalergia` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(120) NOT NULL,
  `categoria` enum('Medicamentosa','Alimentar','Ambiental','Contato','Outra') NOT NULL,
  `medicacao_idmedicacao` int(11) DEFAULT NULL COMMENT 'Preenchido quando a alergia é a uma medicação cadastrada.',
  PRIMARY KEY (`idalergia`),
  UNIQUE KEY `idalergia_UNIQUE` (`idalergia`),
  KEY `fk_alergia_medicacao1_idx` (`medicacao_idmedicacao`),
  CONSTRAINT `fk_alergia_medicacao1` FOREIGN KEY (`medicacao_idmedicacao`) REFERENCES `medicacao` (`idmedicacao`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Catálogo de alergias.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `alergia` WRITE;
/*!40000 ALTER TABLE `alergia` DISABLE KEYS */;
INSERT INTO `alergia` VALUES (1,'Dipirona','Medicamentosa',10);
INSERT INTO `alergia` VALUES (2,'Penicilinas (amoxicilina)','Medicamentosa',7);
INSERT INTO `alergia` VALUES (3,'Ibuprofeno e outros AINEs','Medicamentosa',12);
INSERT INTO `alergia` VALUES (4,'Sulfas','Medicamentosa',NULL);
INSERT INTO `alergia` VALUES (5,'Látex','Contato',NULL);
INSERT INTO `alergia` VALUES (6,'Amendoim','Alimentar',NULL);
INSERT INTO `alergia` VALUES (7,'Frutos do mar','Alimentar',NULL);
INSERT INTO `alergia` VALUES (8,'Ácaros','Ambiental',NULL);
INSERT INTO `alergia` VALUES (9,'Pólen','Ambiental',NULL);
INSERT INTO `alergia` VALUES (10,'Picada de abelha','Outra',NULL);
/*!40000 ALTER TABLE `alergia` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `atestado` (
  `idatestado` int(11) NOT NULL AUTO_INCREMENT,
  `consulta_idconsulta` int(11) NOT NULL,
  `tipoAtestado` enum('Afastamento','Comparecimento','Aptidão Física','Acompanhante') NOT NULL,
  `dataEmissao` date NOT NULL,
  `diasAfastamento` smallint(6) DEFAULT NULL COMMENT 'Usado apenas em atestados de afastamento.',
  `cid_idcid` int(11) DEFAULT NULL COMMENT 'Opcional: o CID só é impresso com autorização do paciente.',
  `descricao` mediumtext DEFAULT NULL,
  PRIMARY KEY (`idatestado`),
  UNIQUE KEY `idatestado_UNIQUE` (`idatestado`),
  KEY `fk_atestado_consulta1_idx` (`consulta_idconsulta`),
  KEY `fk_atestado_cid1_idx` (`cid_idcid`),
  CONSTRAINT `fk_atestado_cid1` FOREIGN KEY (`cid_idcid`) REFERENCES `cid` (`idcid`) ON UPDATE CASCADE,
  CONSTRAINT `fk_atestado_consulta1` FOREIGN KEY (`consulta_idconsulta`) REFERENCES `consulta` (`idconsulta`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=52 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Atestados emitidos nas consultas.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `atestado` WRITE;
/*!40000 ALTER TABLE `atestado` DISABLE KEYS */;
INSERT INTO `atestado` VALUES (1,3,'Acompanhante','2026-01-06',NULL,NULL,'Atesto que o(a) responsável legal acompanhou o(a) paciente menor em consulta médica nesta data.');
INSERT INTO `atestado` VALUES (2,7,'Afastamento','2026-01-14',1,13,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 1 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (3,9,'Comparecimento','2026-01-16',NULL,NULL,'Atesto que o(a) paciente compareceu a consulta médica nesta data, das 09:00 às 09:50.');
INSERT INTO `atestado` VALUES (4,25,'Afastamento','2026-02-09',2,27,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 2 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (5,27,'Afastamento','2026-02-09',1,34,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 1 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (6,34,'Afastamento','2026-02-16',14,NULL,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 14 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (7,40,'Afastamento','2026-02-27',4,12,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 4 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (8,42,'Afastamento','2026-03-02',3,NULL,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 3 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (9,43,'Afastamento','2026-03-03',7,23,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 7 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (10,46,'Afastamento','2026-03-06',1,NULL,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 1 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (11,51,'Acompanhante','2026-03-13',NULL,NULL,'Atesto que o(a) responsável legal acompanhou o(a) paciente menor em consulta médica nesta data.');
INSERT INTO `atestado` VALUES (12,52,'Comparecimento','2026-03-16',NULL,NULL,'Atesto que o(a) paciente compareceu a consulta médica nesta data, das 10:30 às 11:20.');
INSERT INTO `atestado` VALUES (13,55,'Afastamento','2026-03-19',2,32,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 2 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (14,59,'Comparecimento','2026-03-23',NULL,NULL,'Atesto que o(a) paciente compareceu a consulta médica nesta data, das 15:00 às 15:50.');
INSERT INTO `atestado` VALUES (15,61,'Comparecimento','2026-03-25',NULL,NULL,'Atesto que o(a) paciente compareceu a consulta médica nesta data, das 14:40 às 15:30.');
INSERT INTO `atestado` VALUES (16,80,'Afastamento','2026-04-22',3,26,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 3 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (17,90,'Comparecimento','2026-05-05',NULL,NULL,'Atesto que o(a) paciente compareceu a consulta médica nesta data, das 11:00 às 11:50.');
INSERT INTO `atestado` VALUES (18,96,'Comparecimento','2026-05-14',NULL,NULL,'Atesto que o(a) paciente compareceu a consulta médica nesta data, das 11:30 às 12:20.');
INSERT INTO `atestado` VALUES (19,98,'Comparecimento','2026-05-18',NULL,NULL,'Atesto que o(a) paciente compareceu a consulta médica nesta data, das 08:00 às 08:50.');
INSERT INTO `atestado` VALUES (20,99,'Acompanhante','2026-05-19',NULL,NULL,'Atesto que o(a) responsável legal acompanhou o(a) paciente menor em consulta médica nesta data.');
INSERT INTO `atestado` VALUES (21,104,'Acompanhante','2026-05-27',NULL,NULL,'Atesto que o(a) responsável legal acompanhou o(a) paciente menor em consulta médica nesta data.');
INSERT INTO `atestado` VALUES (22,115,'Acompanhante','2026-06-18',NULL,NULL,'Atesto que o(a) responsável legal acompanhou o(a) paciente menor em consulta médica nesta data.');
INSERT INTO `atestado` VALUES (23,118,'Afastamento','2026-06-19',1,34,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 1 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (24,124,'Afastamento','2026-07-01',4,26,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 4 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (25,134,'Afastamento','2026-07-15',9,NULL,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 9 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (26,147,'Aptidão Física','2026-07-29',NULL,NULL,'Atesto que o(a) paciente encontra-se apto(a) para a prática de atividades físicas.');
INSERT INTO `atestado` VALUES (27,151,'Afastamento','2026-08-07',1,NULL,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 1 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (28,154,'Comparecimento','2026-08-10',NULL,NULL,'Atesto que o(a) paciente compareceu a consulta médica nesta data, das 10:30 às 11:20.');
INSERT INTO `atestado` VALUES (29,159,'Comparecimento','2026-08-14',NULL,NULL,'Atesto que o(a) paciente compareceu a consulta médica nesta data, das 13:00 às 13:50.');
INSERT INTO `atestado` VALUES (30,160,'Afastamento','2026-08-14',1,32,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 1 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (31,168,'Afastamento','2026-08-27',2,NULL,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 2 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (32,171,'Comparecimento','2026-08-28',NULL,NULL,'Atesto que o(a) paciente compareceu a consulta médica nesta data, das 15:30 às 16:20.');
INSERT INTO `atestado` VALUES (33,172,'Afastamento','2026-08-31',1,NULL,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 1 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (34,175,'Afastamento','2026-09-01',4,NULL,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 4 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (35,178,'Afastamento','2026-09-03',5,23,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 5 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (36,182,'Acompanhante','2026-09-11',NULL,NULL,'Atesto que o(a) responsável legal acompanhou o(a) paciente menor em consulta médica nesta data.');
INSERT INTO `atestado` VALUES (37,183,'Acompanhante','2026-09-14',NULL,NULL,'Atesto que o(a) responsável legal acompanhou o(a) paciente menor em consulta médica nesta data.');
INSERT INTO `atestado` VALUES (38,189,'Acompanhante','2026-09-18',NULL,NULL,'Atesto que o(a) responsável legal acompanhou o(a) paciente menor em consulta médica nesta data.');
INSERT INTO `atestado` VALUES (39,199,'Aptidão Física','2026-10-05',NULL,NULL,'Atesto que o(a) paciente encontra-se apto(a) para a prática de atividades físicas.');
INSERT INTO `atestado` VALUES (40,200,'Comparecimento','2026-10-06',NULL,NULL,'Atesto que o(a) paciente compareceu a consulta médica nesta data, das 08:30 às 09:20.');
INSERT INTO `atestado` VALUES (41,204,'Comparecimento','2026-10-13',NULL,NULL,'Atesto que o(a) paciente compareceu a consulta médica nesta data, das 11:00 às 11:50.');
INSERT INTO `atestado` VALUES (42,205,'Afastamento','2026-10-14',11,NULL,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 11 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (43,211,'Afastamento','2026-10-19',3,12,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 3 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (44,212,'Acompanhante','2026-10-19',NULL,NULL,'Atesto que o(a) responsável legal acompanhou o(a) paciente menor em consulta médica nesta data.');
INSERT INTO `atestado` VALUES (45,213,'Afastamento','2026-10-20',4,NULL,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 4 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (46,220,'Comparecimento','2026-10-30',NULL,NULL,'Atesto que o(a) paciente compareceu a consulta médica nesta data, das 08:30 às 09:20.');
INSERT INTO `atestado` VALUES (47,224,'Afastamento','2026-11-05',1,NULL,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 1 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (48,232,'Afastamento','2026-11-12',1,34,'Atesto para os devidos fins que o(a) paciente esteve sob cuidados médicos nesta data, necessitando de 1 dia(s) de afastamento de suas atividades.');
INSERT INTO `atestado` VALUES (49,240,'Acompanhante','2026-11-19',NULL,NULL,'Atesto que o(a) responsável legal acompanhou o(a) paciente menor em consulta médica nesta data.');
INSERT INTO `atestado` VALUES (50,242,'Aptidão Física','2026-11-23',NULL,NULL,'Atesto que o(a) paciente encontra-se apto(a) para a prática de atividades físicas.');
INSERT INTO `atestado` VALUES (51,243,'Comparecimento','2026-11-24',NULL,NULL,'Atesto que o(a) paciente compareceu a consulta médica nesta data, das 14:00 às 14:50.');
/*!40000 ALTER TABLE `atestado` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cid` (
  `idcid` int(11) NOT NULL AUTO_INCREMENT,
  `codigo` varchar(7) NOT NULL COMMENT 'Código CID-10. Ex.: J45.0',
  `descricao` varchar(255) NOT NULL,
  `capitulo` varchar(5) NOT NULL COMMENT 'Capítulo em algarismos romanos. Ex.: X (doenças do aparelho respiratório).',
  PRIMARY KEY (`idcid`),
  UNIQUE KEY `idcid_UNIQUE` (`idcid`),
  UNIQUE KEY `codigo_UNIQUE` (`codigo`)
) ENGINE=InnoDB AUTO_INCREMENT=36 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Classificação Internacional de Doenças (CID-10).';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `cid` WRITE;
/*!40000 ALTER TABLE `cid` DISABLE KEYS */;
INSERT INTO `cid` VALUES (1,'I10','Hipertensão essencial (primária)','IX');
INSERT INTO `cid` VALUES (2,'I48','Flutter e fibrilação atrial','IX');
INSERT INTO `cid` VALUES (3,'I25.1','Doença aterosclerótica do coração','IX');
INSERT INTO `cid` VALUES (4,'R07.4','Dor torácica, não especificada','XVIII');
INSERT INTO `cid` VALUES (5,'E78.0','Hipercolesterolemia pura','IV');
INSERT INTO `cid` VALUES (6,'E11.9','Diabetes mellitus não-insulino-dependente - sem complicações','IV');
INSERT INTO `cid` VALUES (7,'E03.9','Hipotireoidismo não especificado','IV');
INSERT INTO `cid` VALUES (8,'E05.9','Tireotoxicose não especificada','IV');
INSERT INTO `cid` VALUES (9,'E66.9','Obesidade não especificada','IV');
INSERT INTO `cid` VALUES (10,'J06.9','Infecção aguda das vias aéreas superiores não especificada','X');
INSERT INTO `cid` VALUES (11,'J45.9','Asma não especificada','X');
INSERT INTO `cid` VALUES (12,'J02.9','Faringite aguda não especificada','X');
INSERT INTO `cid` VALUES (13,'A09','Diarréia e gastroenterite de origem infecciosa presumível','I');
INSERT INTO `cid` VALUES (14,'L20.9','Dermatite atópica não especificada','XII');
INSERT INTO `cid` VALUES (15,'L70.0','Acne vulgar','XII');
INSERT INTO `cid` VALUES (16,'B35.1','Tinha das unhas','I');
INSERT INTO `cid` VALUES (17,'H10.9','Conjuntivite não especificada','VII');
INSERT INTO `cid` VALUES (18,'K21.9','Doença de refluxo gastroesofágico sem esofagite','XI');
INSERT INTO `cid` VALUES (19,'N39.0','Infecção do trato urinário de localização não especificada','XIV');
INSERT INTO `cid` VALUES (20,'N76.0','Vaginite aguda','XIV');
INSERT INTO `cid` VALUES (21,'Z01.4','Exame ginecológico (geral) (de rotina)','XXI');
INSERT INTO `cid` VALUES (22,'Z34.9','Supervisão de gravidez normal, não especificada','XXI');
INSERT INTO `cid` VALUES (23,'M54.5','Dor lombar baixa','XIII');
INSERT INTO `cid` VALUES (24,'M17.9','Gonartrose não especificada','XIII');
INSERT INTO `cid` VALUES (25,'M75.1','Síndrome do manguito rotador','XIII');
INSERT INTO `cid` VALUES (26,'S93.4','Entorse e distensão do tornozelo','XIX');
INSERT INTO `cid` VALUES (27,'T14.1','Ferimento de região não especificada do corpo','XIX');
INSERT INTO `cid` VALUES (28,'L02.4','Abscesso cutâneo, furúnculo e antraz de membros','XII');
INSERT INTO `cid` VALUES (29,'F41.1','Ansiedade generalizada','V');
INSERT INTO `cid` VALUES (30,'F32.9','Episódio depressivo não especificado','V');
INSERT INTO `cid` VALUES (31,'F51.0','Insônia não-orgânica','V');
INSERT INTO `cid` VALUES (32,'G43.9','Enxaqueca, sem especificação','VI');
INSERT INTO `cid` VALUES (33,'G40.9','Epilepsia, não especificada','VI');
INSERT INTO `cid` VALUES (34,'R51','Cefaléia','XVIII');
INSERT INTO `cid` VALUES (35,'Z00.0','Exame médico geral','XXI');
/*!40000 ALTER TABLE `cid` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `clinica` (
  `idclinica` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(120) NOT NULL,
  `razaoSocial` varchar(180) NOT NULL,
  `CNPJ` varchar(14) NOT NULL,
  `CNES` varchar(7) DEFAULT NULL COMMENT 'Cadastro Nacional de Estabelecimentos de Saúde.',
  `telefone` varchar(11) NOT NULL,
  `email` varchar(120) DEFAULT NULL,
  `numeroEndereco` varchar(45) NOT NULL,
  `complemento` varchar(45) DEFAULT NULL,
  `endereco_idendereco` int(11) NOT NULL,
  `dataInauguracao` date DEFAULT NULL,
  `ativa` tinyint(4) NOT NULL DEFAULT 1 COMMENT '1 = unidade em funcionamento; 0 = desativada.',
  PRIMARY KEY (`idclinica`),
  UNIQUE KEY `idclinica_UNIQUE` (`idclinica`),
  UNIQUE KEY `CNPJ_UNIQUE` (`CNPJ`),
  KEY `fk_clinica_endereco1_idx` (`endereco_idendereco`),
  CONSTRAINT `fk_clinica_endereco1` FOREIGN KEY (`endereco_idendereco`) REFERENCES `endereco` (`idendereco`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Unidades físicas da rede de clínicas.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `clinica` WRITE;
/*!40000 ALTER TABLE `clinica` DISABLE KEYS */;
INSERT INTO `clinica` VALUES (1,'Clínica Bem Viver - Paulista','Bem Viver Serviços Médicos Ltda','27481935000193','0949309','1138203377','unidade1@clinicabemviver.com.br','1578','Conjunto 81',5,'2016-03-14',1);
INSERT INTO `clinica` VALUES (2,'Clínica Bem Viver - Cambuí','Bem Viver Serviços Médicos Ltda','27481935000274','6376012','1938160247','unidade2@clinicabemviver.com.br','640','Térreo',6,'2019-08-05',1);
INSERT INTO `clinica` VALUES (3,'Clínica Bem Viver - Gonzaga','Bem Viver Serviços Médicos Ltda','27481935000355','3310532','1339225935','unidade3@clinicabemviver.com.br','411',NULL,7,'2021-02-01',1);
INSERT INTO `clinica` VALUES (4,'Clínica Bem Viver - Tatuapé','Bem Viver Serviços Médicos Ltda','27481935000436','4665253','1132710097','unidade4@clinicabemviver.com.br','2210','Sala 4',8,'2018-06-11',0);
/*!40000 ALTER TABLE `clinica` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cobranca` (
  `idcobranca` int(11) NOT NULL AUTO_INCREMENT,
  `consulta_idconsulta` int(11) NOT NULL,
  `pacientePlano_idpacientePlano` int(11) DEFAULT NULL COMMENT 'Preenchido quando tipoCobranca = Convênio.',
  `tipoCobranca` enum('Particular','Convênio') NOT NULL,
  `numeroGuia` varchar(30) DEFAULT NULL COMMENT 'Número da guia TISS enviada ao convênio.',
  `valorBruto` decimal(10,2) NOT NULL,
  `valorDesconto` decimal(10,2) NOT NULL DEFAULT 0.00,
  `valorGlosado` decimal(10,2) NOT NULL DEFAULT 0.00 COMMENT 'Valor recusado pelo convênio.',
  `dataEmissao` date NOT NULL,
  `dataVencimento` date NOT NULL,
  `situacao` enum('Pendente','Parcialmente paga','Paga','Glosada','Cancelada') NOT NULL DEFAULT 'Pendente',
  PRIMARY KEY (`idcobranca`),
  UNIQUE KEY `idcobranca_UNIQUE` (`idcobranca`),
  KEY `fk_cobranca_consulta1_idx` (`consulta_idconsulta`),
  KEY `fk_cobranca_pacientePlano1_idx` (`pacientePlano_idpacientePlano`),
  CONSTRAINT `fk_cobranca_consulta1` FOREIGN KEY (`consulta_idconsulta`) REFERENCES `consulta` (`idconsulta`) ON UPDATE CASCADE,
  CONSTRAINT `fk_cobranca_pacientePlano1` FOREIGN KEY (`pacientePlano_idpacientePlano`) REFERENCES `pacientePlano` (`idpacientePlano`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=222 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Cobrança gerada por uma consulta (ao paciente ou ao convênio).';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `cobranca` WRITE;
/*!40000 ALTER TABLE `cobranca` DISABLE KEYS */;
INSERT INTO `cobranca` VALUES (1,1,27,'Convênio','958339360310',175.00,0.00,0.00,'2026-01-05','2026-03-06','Paga');
INSERT INTO `cobranca` VALUES (2,3,1,'Convênio','921534783257',204.00,0.00,204.00,'2026-01-06','2026-02-20','Glosada');
INSERT INTO `cobranca` VALUES (3,4,NULL,'Particular',NULL,280.00,0.00,0.00,'2026-01-07','2026-01-07','Paga');
INSERT INTO `cobranca` VALUES (4,5,NULL,'Particular',NULL,330.00,0.00,0.00,'2026-01-13','2026-01-13','Paga');
INSERT INTO `cobranca` VALUES (5,6,NULL,'Particular',NULL,380.00,0.00,0.00,'2026-01-14','2026-01-29','Pendente');
INSERT INTO `cobranca` VALUES (6,7,26,'Convênio','948529861046',140.00,0.00,0.00,'2026-01-14','2026-03-15','Paga');
INSERT INTO `cobranca` VALUES (7,8,11,'Convênio','124524435318',247.50,0.00,0.00,'2026-01-14','2026-02-13','Paga');
INSERT INTO `cobranca` VALUES (8,9,1,'Convênio','293966901296',180.00,0.00,180.00,'2026-01-16','2026-03-02','Glosada');
INSERT INTO `cobranca` VALUES (9,10,NULL,'Particular',NULL,435.00,0.00,0.00,'2026-01-16','2026-01-16','Paga');
INSERT INTO `cobranca` VALUES (10,11,15,'Convênio','763932920503',210.00,0.00,210.00,'2026-01-20','2026-03-06','Glosada');
INSERT INTO `cobranca` VALUES (11,12,NULL,'Particular',NULL,280.00,0.00,0.00,'2026-01-26','2026-01-26','Paga');
INSERT INTO `cobranca` VALUES (12,14,22,'Convênio','443355591625',181.50,0.00,0.00,'2026-01-27','2026-02-26','Paga');
INSERT INTO `cobranca` VALUES (13,15,NULL,'Particular',NULL,380.00,0.00,0.00,'2026-01-28','2026-01-28','Paga');
INSERT INTO `cobranca` VALUES (14,16,28,'Convênio','084585065762',210.00,0.00,210.00,'2026-01-28','2026-03-14','Glosada');
INSERT INTO `cobranca` VALUES (15,17,18,'Convênio','525242491969',140.00,0.00,56.00,'2026-01-29','2026-03-30','Paga');
INSERT INTO `cobranca` VALUES (16,19,35,'Convênio','896680952857',140.00,0.00,140.00,'2026-02-03','2026-04-04','Glosada');
INSERT INTO `cobranca` VALUES (17,20,24,'Convênio','771700306863',192.50,0.00,0.00,'2026-02-03','2026-03-05','Paga');
INSERT INTO `cobranca` VALUES (18,21,2,'Convênio','931415847411',159.00,0.00,0.00,'2026-02-05','2026-03-07','Paga');
INSERT INTO `cobranca` VALUES (19,22,NULL,'Particular',NULL,330.00,0.00,0.00,'2026-02-05','2026-02-05','Paga');
INSERT INTO `cobranca` VALUES (20,23,29,'Convênio','228734957302',140.00,0.00,0.00,'2026-02-06','2026-03-08','Paga');
INSERT INTO `cobranca` VALUES (21,24,9,'Convênio','552452216361',200.00,0.00,0.00,'2026-02-06','2026-04-07','Paga');
INSERT INTO `cobranca` VALUES (22,25,17,'Convênio','487518064022',298.00,0.00,0.00,'2026-02-09','2026-03-11','Paga');
INSERT INTO `cobranca` VALUES (23,26,3,'Convênio','009016333770',180.00,0.00,0.00,'2026-02-09','2026-03-26','Paga');
INSERT INTO `cobranca` VALUES (24,27,NULL,'Particular',NULL,280.00,0.00,0.00,'2026-02-09','2026-02-09','Paga');
INSERT INTO `cobranca` VALUES (25,28,NULL,'Particular',NULL,330.00,0.00,0.00,'2026-02-10','2026-02-10','Paga');
INSERT INTO `cobranca` VALUES (26,29,NULL,'Particular',NULL,350.00,0.00,0.00,'2026-02-10','2026-02-10','Paga');
INSERT INTO `cobranca` VALUES (27,30,NULL,'Particular',NULL,340.00,0.00,0.00,'2026-02-11','2026-03-13','Parcialmente paga');
INSERT INTO `cobranca` VALUES (28,32,32,'Convênio','968602088245',228.00,0.00,0.00,'2026-02-12','2026-03-29','Paga');
INSERT INTO `cobranca` VALUES (29,33,41,'Convênio','542700696779',140.00,0.00,0.00,'2026-02-13','2026-04-14','Paga');
INSERT INTO `cobranca` VALUES (30,34,NULL,'Particular',NULL,450.00,0.00,0.00,'2026-02-16','2026-02-16','Paga');
INSERT INTO `cobranca` VALUES (31,35,NULL,'Particular',NULL,350.00,35.00,0.00,'2026-02-23','2026-02-23','Paga');
INSERT INTO `cobranca` VALUES (32,36,27,'Convênio','342333480826',225.00,0.00,0.00,'2026-02-23','2026-04-24','Paga');
INSERT INTO `cobranca` VALUES (33,37,9,'Convênio','307826375402',165.00,0.00,0.00,'2026-02-24','2026-04-25','Paga');
INSERT INTO `cobranca` VALUES (34,38,NULL,'Particular',NULL,280.00,0.00,0.00,'2026-02-24','2026-02-24','Paga');
INSERT INTO `cobranca` VALUES (35,39,7,'Convênio','562911636915',180.00,0.00,27.00,'2026-02-26','2026-04-12','Paga');
INSERT INTO `cobranca` VALUES (36,40,NULL,'Particular',NULL,280.00,28.00,0.00,'2026-02-27','2026-02-27','Paga');
INSERT INTO `cobranca` VALUES (37,41,15,'Convênio','319601173268',198.00,0.00,198.00,'2026-03-02','2026-04-16','Glosada');
INSERT INTO `cobranca` VALUES (38,42,22,'Convênio','521780295500',340.00,0.00,0.00,'2026-03-02','2026-04-01','Paga');
INSERT INTO `cobranca` VALUES (39,43,34,'Convênio','461014650417',178.50,0.00,26.78,'2026-03-03','2026-04-02','Paga');
INSERT INTO `cobranca` VALUES (40,44,11,'Convênio','871880747594',247.50,0.00,0.00,'2026-03-04','2026-04-03','Paga');
INSERT INTO `cobranca` VALUES (41,45,21,'Convênio','241766422543',190.00,0.00,76.00,'2026-03-04','2026-05-03','Paga');
INSERT INTO `cobranca` VALUES (42,46,NULL,'Particular',NULL,400.00,0.00,0.00,'2026-03-06','2026-03-06','Paga');
INSERT INTO `cobranca` VALUES (43,47,37,'Convênio','801307041275',265.00,0.00,0.00,'2026-03-10','2026-05-09','Paga');
INSERT INTO `cobranca` VALUES (44,48,NULL,'Particular',NULL,350.00,0.00,0.00,'2026-03-11','2026-03-11','Paga');
INSERT INTO `cobranca` VALUES (45,49,32,'Convênio','129995955168',228.00,0.00,0.00,'2026-03-12','2026-04-26','Paga');
INSERT INTO `cobranca` VALUES (46,50,NULL,'Particular',NULL,300.00,0.00,0.00,'2026-03-13','2026-03-13','Paga');
INSERT INTO `cobranca` VALUES (47,51,NULL,'Particular',NULL,300.00,30.00,0.00,'2026-03-13','2026-03-13','Paga');
INSERT INTO `cobranca` VALUES (48,52,39,'Convênio','453152257890',140.00,0.00,0.00,'2026-03-16','2026-05-15','Paga');
INSERT INTO `cobranca` VALUES (49,53,25,'Convênio','156751894563',190.00,0.00,0.00,'2026-03-17','2026-04-16','Paga');
INSERT INTO `cobranca` VALUES (50,55,NULL,'Particular',NULL,400.00,0.00,0.00,'2026-03-19','2026-03-19','Paga');
INSERT INTO `cobranca` VALUES (51,56,9,'Convênio','172854241545',165.00,0.00,0.00,'2026-03-20','2026-05-19','Paga');
INSERT INTO `cobranca` VALUES (52,57,NULL,'Particular',NULL,380.00,0.00,0.00,'2026-03-20','2026-04-19','Parcialmente paga');
INSERT INTO `cobranca` VALUES (53,58,17,'Convênio','200763222850',209.00,0.00,0.00,'2026-03-20','2026-04-19','Paga');
INSERT INTO `cobranca` VALUES (54,59,31,'Convênio','158981950999',270.00,0.00,0.00,'2026-03-23','2026-04-22','Paga');
INSERT INTO `cobranca` VALUES (55,61,16,'Convênio','280242774250',300.00,0.00,0.00,'2026-03-25','2026-05-09','Paga');
INSERT INTO `cobranca` VALUES (56,63,NULL,'Particular',NULL,280.00,0.00,0.00,'2026-03-31','2026-03-31','Paga');
INSERT INTO `cobranca` VALUES (57,64,33,'Convênio','138320548000',192.50,0.00,0.00,'2026-04-01','2026-05-01','Paga');
INSERT INTO `cobranca` VALUES (58,66,NULL,'Particular',NULL,380.00,0.00,0.00,'2026-04-02','2026-04-02','Paga');
INSERT INTO `cobranca` VALUES (59,67,27,'Convênio','959600032079',161.00,0.00,0.00,'2026-04-06','2026-06-05','Paga');
INSERT INTO `cobranca` VALUES (60,68,41,'Convênio','007178789142',140.00,0.00,0.00,'2026-04-06','2026-06-05','Paga');
INSERT INTO `cobranca` VALUES (61,69,12,'Convênio','287529351248',210.00,0.00,0.00,'2026-04-08','2026-05-23','Paga');
INSERT INTO `cobranca` VALUES (62,70,NULL,'Particular',NULL,350.00,0.00,0.00,'2026-04-08','2026-04-08','Paga');
INSERT INTO `cobranca` VALUES (63,71,1,'Convênio','526244943988',204.00,0.00,0.00,'2026-04-13','2026-05-28','Paga');
INSERT INTO `cobranca` VALUES (64,72,2,'Convênio','119533049772',135.00,0.00,0.00,'2026-04-14','2026-05-14','Paga');
INSERT INTO `cobranca` VALUES (65,75,NULL,'Particular',NULL,300.00,30.00,0.00,'2026-04-15','2026-04-15','Paga');
INSERT INTO `cobranca` VALUES (66,77,NULL,'Particular',NULL,340.00,0.00,0.00,'2026-04-17','2026-05-17','Parcialmente paga');
INSERT INTO `cobranca` VALUES (67,78,14,'Convênio','160754185266',192.50,0.00,0.00,'2026-04-20','2026-05-20','Paga');
INSERT INTO `cobranca` VALUES (68,79,34,'Convênio','420525125382',157.50,0.00,0.00,'2026-04-20','2026-05-20','Paga');
INSERT INTO `cobranca` VALUES (69,80,NULL,'Particular',NULL,500.00,0.00,0.00,'2026-04-22','2026-04-22','Paga');
INSERT INTO `cobranca` VALUES (70,81,NULL,'Particular',NULL,350.00,0.00,0.00,'2026-04-22','2026-04-22','Paga');
INSERT INTO `cobranca` VALUES (71,82,NULL,'Particular',NULL,340.00,0.00,0.00,'2026-04-23','2026-04-23','Paga');
INSERT INTO `cobranca` VALUES (72,83,17,'Convênio','896019330174',209.00,0.00,0.00,'2026-04-24','2026-05-24','Paga');
INSERT INTO `cobranca` VALUES (73,84,NULL,'Particular',NULL,330.00,33.00,0.00,'2026-04-24','2026-04-24','Paga');
INSERT INTO `cobranca` VALUES (74,85,16,'Convênio','154947426917',168.00,0.00,0.00,'2026-04-29','2026-06-13','Paga');
INSERT INTO `cobranca` VALUES (75,86,37,'Convênio','537608346032',165.00,0.00,0.00,'2026-04-30','2026-06-29','Paga');
INSERT INTO `cobranca` VALUES (76,87,NULL,'Particular',NULL,350.00,35.00,0.00,'2026-05-04','2026-05-04','Paga');
INSERT INTO `cobranca` VALUES (77,88,NULL,'Particular',NULL,280.00,0.00,0.00,'2026-05-04','2026-05-04','Paga');
INSERT INTO `cobranca` VALUES (78,89,12,'Convênio','160948465815',168.00,0.00,0.00,'2026-05-05','2026-06-19','Paga');
INSERT INTO `cobranca` VALUES (79,90,NULL,'Particular',NULL,330.00,0.00,0.00,'2026-05-05','2026-05-05','Paga');
INSERT INTO `cobranca` VALUES (80,91,NULL,'Particular',NULL,450.00,0.00,0.00,'2026-05-06','2026-05-06','Paga');
INSERT INTO `cobranca` VALUES (81,92,NULL,'Particular',NULL,380.00,38.00,0.00,'2026-05-07','2026-05-07','Paga');
INSERT INTO `cobranca` VALUES (82,93,NULL,'Particular',NULL,435.00,0.00,0.00,'2026-05-08','2026-05-08','Paga');
INSERT INTO `cobranca` VALUES (83,94,38,'Convênio','777277529868',140.00,0.00,0.00,'2026-05-11','2026-07-10','Paga');
INSERT INTO `cobranca` VALUES (84,95,NULL,'Particular',NULL,350.00,0.00,0.00,'2026-05-13','2026-05-13','Paga');
INSERT INTO `cobranca` VALUES (85,96,8,'Convênio','991407630403',180.00,0.00,0.00,'2026-05-14','2026-06-28','Paga');
INSERT INTO `cobranca` VALUES (86,98,NULL,'Particular',NULL,450.00,0.00,0.00,'2026-05-18','2026-06-02','Pendente');
INSERT INTO `cobranca` VALUES (87,99,NULL,'Particular',NULL,300.00,0.00,0.00,'2026-05-19','2026-05-19','Paga');
INSERT INTO `cobranca` VALUES (88,100,19,'Convênio','748162686370',210.00,0.00,0.00,'2026-05-20','2026-07-04','Paga');
INSERT INTO `cobranca` VALUES (89,101,9,'Convênio','035907780415',175.00,0.00,52.50,'2026-05-20','2026-07-19','Paga');
INSERT INTO `cobranca` VALUES (90,102,32,'Convênio','570434888716',228.00,0.00,0.00,'2026-05-21','2026-07-05','Paga');
INSERT INTO `cobranca` VALUES (91,103,20,'Convênio','038868624417',126.00,0.00,0.00,'2026-05-25','2026-06-24','Paga');
INSERT INTO `cobranca` VALUES (92,104,3,'Convênio','114738346052',180.00,0.00,0.00,'2026-05-27','2026-07-11','Paga');
INSERT INTO `cobranca` VALUES (93,105,NULL,'Particular',NULL,380.00,0.00,0.00,'2026-05-28','2026-05-28','Paga');
INSERT INTO `cobranca` VALUES (94,106,NULL,'Particular',NULL,350.00,0.00,0.00,'2026-06-01','2026-06-01','Paga');
INSERT INTO `cobranca` VALUES (95,107,NULL,'Particular',NULL,280.00,0.00,0.00,'2026-06-01','2026-06-01','Paga');
INSERT INTO `cobranca` VALUES (96,108,33,'Convênio','104240807512',192.50,0.00,0.00,'2026-06-03','2026-07-03','Paga');
INSERT INTO `cobranca` VALUES (97,109,35,'Convênio','695036192730',225.00,0.00,0.00,'2026-06-10','2026-08-09','Paga');
INSERT INTO `cobranca` VALUES (98,110,30,'Convênio','334923511138',157.50,0.00,0.00,'2026-06-10','2026-07-10','Paga');
INSERT INTO `cobranca` VALUES (99,111,NULL,'Particular',NULL,350.00,35.00,0.00,'2026-06-10','2026-06-10','Paga');
INSERT INTO `cobranca` VALUES (100,112,NULL,'Particular',NULL,450.00,0.00,0.00,'2026-06-15','2026-06-15','Paga');
INSERT INTO `cobranca` VALUES (101,113,39,'Convênio','959364423966',140.00,0.00,0.00,'2026-06-15','2026-08-14','Paga');
INSERT INTO `cobranca` VALUES (102,114,14,'Convênio','891499410713',209.00,0.00,0.00,'2026-06-16','2026-07-16','Paga');
INSERT INTO `cobranca` VALUES (103,115,8,'Convênio','306866604239',180.00,0.00,72.00,'2026-06-18','2026-08-02','Paga');
INSERT INTO `cobranca` VALUES (104,116,NULL,'Particular',NULL,380.00,38.00,0.00,'2026-06-18','2026-06-18','Paga');
INSERT INTO `cobranca` VALUES (105,117,NULL,'Particular',NULL,380.00,0.00,0.00,'2026-06-18','2026-07-03','Pendente');
INSERT INTO `cobranca` VALUES (106,118,NULL,'Particular',NULL,435.00,0.00,0.00,'2026-06-19','2026-06-19','Paga');
INSERT INTO `cobranca` VALUES (107,119,12,'Convênio','923408747557',168.00,0.00,0.00,'2026-06-23','2026-08-07','Paga');
INSERT INTO `cobranca` VALUES (108,120,21,'Convênio','396531146456',175.00,0.00,26.25,'2026-06-23','2026-08-22','Paga');
INSERT INTO `cobranca` VALUES (109,122,NULL,'Particular',NULL,380.00,0.00,0.00,'2026-06-25','2026-07-25','Parcialmente paga');
INSERT INTO `cobranca` VALUES (110,123,NULL,'Particular',NULL,280.00,28.00,0.00,'2026-06-26','2026-06-26','Paga');
INSERT INTO `cobranca` VALUES (111,124,33,'Convênio','422630455171',192.50,0.00,192.50,'2026-07-01','2026-07-31','Glosada');
INSERT INTO `cobranca` VALUES (112,125,14,'Convênio','225947595725',192.50,0.00,28.88,'2026-07-01','2026-07-31','Paga');
INSERT INTO `cobranca` VALUES (113,126,NULL,'Particular',NULL,380.00,0.00,0.00,'2026-07-02','2026-08-01','Parcialmente paga');
INSERT INTO `cobranca` VALUES (114,127,NULL,'Particular',NULL,380.00,0.00,0.00,'2026-07-03','2026-07-03','Paga');
INSERT INTO `cobranca` VALUES (115,131,9,'Convênio','947175145600',165.00,0.00,0.00,'2026-07-14','2026-09-12','Paga');
INSERT INTO `cobranca` VALUES (116,133,NULL,'Particular',NULL,350.00,0.00,0.00,'2026-07-15','2026-08-14','Parcialmente paga');
INSERT INTO `cobranca` VALUES (117,134,34,'Convênio','940714307102',247.50,0.00,0.00,'2026-07-15','2026-08-14','Paga');
INSERT INTO `cobranca` VALUES (118,135,10,'Convênio','359906537014',165.00,0.00,0.00,'2026-07-16','2026-09-14','Paga');
INSERT INTO `cobranca` VALUES (119,136,13,'Convênio','764804178537',209.00,0.00,41.80,'2026-07-17','2026-08-16','Paga');
INSERT INTO `cobranca` VALUES (120,138,NULL,'Particular',NULL,450.00,0.00,0.00,'2026-07-20','2026-07-20','Paga');
INSERT INTO `cobranca` VALUES (121,139,11,'Convênio','266660208371',247.50,0.00,0.00,'2026-07-20','2026-08-19','Paga');
INSERT INTO `cobranca` VALUES (122,140,38,'Convênio','451419843515',161.00,0.00,0.00,'2026-07-20','2026-09-18','Paga');
INSERT INTO `cobranca` VALUES (123,141,3,'Convênio','963432812842',180.00,0.00,0.00,'2026-07-21','2026-09-04','Paga');
INSERT INTO `cobranca` VALUES (124,142,35,'Convênio','799476201805',140.00,0.00,0.00,'2026-07-22','2026-09-20','Paga');
INSERT INTO `cobranca` VALUES (125,143,38,'Convênio','496542692613',225.00,0.00,0.00,'2026-07-22','2026-09-20','Paga');
INSERT INTO `cobranca` VALUES (126,144,7,'Convênio','860188046132',180.00,0.00,0.00,'2026-07-23','2026-09-06','Paga');
INSERT INTO `cobranca` VALUES (127,145,2,'Convênio','501973864683',135.00,0.00,40.50,'2026-07-27','2026-08-26','Paga');
INSERT INTO `cobranca` VALUES (128,146,NULL,'Particular',NULL,380.00,0.00,0.00,'2026-07-28','2026-07-28','Paga');
INSERT INTO `cobranca` VALUES (129,147,NULL,'Particular',NULL,300.00,0.00,0.00,'2026-07-29','2026-07-29','Paga');
INSERT INTO `cobranca` VALUES (130,148,12,'Convênio','721308781471',228.00,0.00,91.20,'2026-07-31','2026-09-14','Paga');
INSERT INTO `cobranca` VALUES (131,149,39,'Convênio','213251196485',140.00,0.00,0.00,'2026-08-03','2026-10-02','Paga');
INSERT INTO `cobranca` VALUES (132,151,NULL,'Particular',NULL,400.00,0.00,0.00,'2026-08-07','2026-08-07','Paga');
INSERT INTO `cobranca` VALUES (133,152,NULL,'Particular',NULL,280.00,0.00,0.00,'2026-08-07','2026-08-22','Pendente');
INSERT INTO `cobranca` VALUES (134,154,NULL,'Particular',NULL,280.00,28.00,0.00,'2026-08-10','2026-08-10','Paga');
INSERT INTO `cobranca` VALUES (135,156,9,'Convênio','747658747618',165.00,0.00,0.00,'2026-08-11','2026-10-10','Paga');
INSERT INTO `cobranca` VALUES (136,157,11,'Convênio','611781094512',192.50,0.00,0.00,'2026-08-12','2026-09-11','Paga');
INSERT INTO `cobranca` VALUES (137,158,9,'Convênio','970847485372',165.00,0.00,0.00,'2026-08-14','2026-10-13','Paga');
INSERT INTO `cobranca` VALUES (138,159,30,'Convênio','706628037625',126.00,0.00,0.00,'2026-08-14','2026-09-13','Paga');
INSERT INTO `cobranca` VALUES (139,160,NULL,'Particular',NULL,400.00,40.00,0.00,'2026-08-14','2026-08-14','Paga');
INSERT INTO `cobranca` VALUES (140,161,NULL,'Particular',NULL,280.00,0.00,0.00,'2026-08-18','2026-08-18','Paga');
INSERT INTO `cobranca` VALUES (141,162,20,'Convênio','382821370484',126.00,0.00,0.00,'2026-08-20','2026-09-19','Paga');
INSERT INTO `cobranca` VALUES (142,163,1,'Convênio','673301376863',180.00,0.00,72.00,'2026-08-21','2026-10-05','Paga');
INSERT INTO `cobranca` VALUES (143,164,NULL,'Particular',NULL,350.00,0.00,0.00,'2026-08-24','2026-08-24','Paga');
INSERT INTO `cobranca` VALUES (144,165,3,'Convênio','137854122423',180.00,0.00,0.00,'2026-08-24','2026-10-08','Paga');
INSERT INTO `cobranca` VALUES (145,166,NULL,'Particular',NULL,330.00,0.00,0.00,'2026-08-25','2026-08-25','Paga');
INSERT INTO `cobranca` VALUES (146,167,NULL,'Particular',NULL,350.00,0.00,0.00,'2026-08-26','2026-08-26','Paga');
INSERT INTO `cobranca` VALUES (147,168,NULL,'Particular',NULL,400.00,0.00,0.00,'2026-08-27','2026-08-27','Paga');
INSERT INTO `cobranca` VALUES (148,170,6,'Convênio','181488314106',180.00,0.00,0.00,'2026-08-28','2026-10-12','Paga');
INSERT INTO `cobranca` VALUES (149,171,NULL,'Particular',NULL,435.00,0.00,0.00,'2026-08-28','2026-08-28','Paga');
INSERT INTO `cobranca` VALUES (150,172,30,'Convênio','481063074357',312.00,0.00,312.00,'2026-08-31','2026-09-30','Glosada');
INSERT INTO `cobranca` VALUES (151,174,NULL,'Particular',NULL,330.00,0.00,0.00,'2026-09-01','2026-09-01','Paga');
INSERT INTO `cobranca` VALUES (152,175,20,'Convênio','459305615648',157.50,0.00,0.00,'2026-09-01','2026-10-01','Paga');
INSERT INTO `cobranca` VALUES (153,176,NULL,'Particular',NULL,280.00,0.00,0.00,'2026-09-02','2026-09-02','Paga');
INSERT INTO `cobranca` VALUES (154,177,NULL,'Particular',NULL,350.00,0.00,0.00,'2026-09-02','2026-09-02','Paga');
INSERT INTO `cobranca` VALUES (155,178,NULL,'Particular',NULL,315.00,0.00,0.00,'2026-09-03','2026-09-03','Paga');
INSERT INTO `cobranca` VALUES (156,179,NULL,'Particular',NULL,380.00,38.00,0.00,'2026-09-09','2026-09-09','Paga');
INSERT INTO `cobranca` VALUES (157,180,NULL,'Particular',NULL,350.00,0.00,0.00,'2026-09-09','2026-09-09','Paga');
INSERT INTO `cobranca` VALUES (158,181,11,'Convênio','097134565359',192.50,0.00,0.00,'2026-09-09','2026-10-09','Paga');
INSERT INTO `cobranca` VALUES (159,182,NULL,'Particular',NULL,340.00,0.00,0.00,'2026-09-11','2026-09-11','Paga');
INSERT INTO `cobranca` VALUES (160,183,1,'Convênio','224598754703',204.00,0.00,0.00,'2026-09-14','2026-10-29','Paga');
INSERT INTO `cobranca` VALUES (161,184,NULL,'Particular',NULL,280.00,0.00,0.00,'2026-09-15','2026-09-15','Paga');
INSERT INTO `cobranca` VALUES (162,185,35,'Convênio','386553511295',140.00,0.00,0.00,'2026-09-16','2026-11-15','Paga');
INSERT INTO `cobranca` VALUES (163,187,19,'Convênio','889490591772',228.00,0.00,0.00,'2026-09-17','2026-11-01','Paga');
INSERT INTO `cobranca` VALUES (164,188,NULL,'Particular',NULL,300.00,0.00,0.00,'2026-09-18','2026-09-18','Paga');
INSERT INTO `cobranca` VALUES (165,189,NULL,'Particular',NULL,300.00,0.00,0.00,'2026-09-18','2026-09-18','Paga');
INSERT INTO `cobranca` VALUES (166,190,NULL,'Particular',NULL,350.00,0.00,0.00,'2026-09-23','2026-09-23','Paga');
INSERT INTO `cobranca` VALUES (167,191,17,'Convênio','567658027108',154.00,0.00,0.00,'2026-09-24','2026-10-24','Paga');
INSERT INTO `cobranca` VALUES (168,192,NULL,'Particular',NULL,380.00,38.00,0.00,'2026-09-25','2026-09-25','Paga');
INSERT INTO `cobranca` VALUES (169,193,10,'Convênio','807592065736',165.00,0.00,0.00,'2026-09-25','2026-11-24','Paga');
INSERT INTO `cobranca` VALUES (170,195,19,'Convênio','567031044789',168.00,0.00,0.00,'2026-09-30','2026-11-14','Paga');
INSERT INTO `cobranca` VALUES (171,196,31,'Convênio','036451919303',126.00,0.00,0.00,'2026-10-01','2026-10-31','Paga');
INSERT INTO `cobranca` VALUES (172,197,NULL,'Particular',NULL,380.00,0.00,0.00,'2026-10-02','2026-10-02','Paga');
INSERT INTO `cobranca` VALUES (173,198,NULL,'Particular',NULL,350.00,0.00,0.00,'2026-10-05','2026-10-05','Paga');
INSERT INTO `cobranca` VALUES (174,199,NULL,'Particular',NULL,280.00,0.00,0.00,'2026-10-05','2026-10-05','Paga');
INSERT INTO `cobranca` VALUES (175,200,NULL,'Particular',NULL,330.00,0.00,0.00,'2026-10-06','2026-11-05','Parcialmente paga');
INSERT INTO `cobranca` VALUES (176,201,39,'Convênio','396554457076',140.00,0.00,0.00,'2026-10-07','2026-12-06','Pendente');
INSERT INTO `cobranca` VALUES (177,202,11,'Convênio','603937546938',192.50,0.00,0.00,'2026-10-07','2026-11-06','Paga');
INSERT INTO `cobranca` VALUES (178,204,2,'Convênio','413923942892',159.00,0.00,0.00,'2026-10-13','2026-11-12','Paga');
INSERT INTO `cobranca` VALUES (179,205,NULL,'Particular',NULL,450.00,0.00,0.00,'2026-10-14','2026-10-14','Paga');
INSERT INTO `cobranca` VALUES (180,206,NULL,'Particular',NULL,280.00,0.00,0.00,'2026-10-15','2026-10-15','Paga');
INSERT INTO `cobranca` VALUES (181,207,NULL,'Particular',NULL,340.00,34.00,0.00,'2026-10-15','2026-10-15','Paga');
INSERT INTO `cobranca` VALUES (182,208,NULL,'Particular',NULL,380.00,0.00,0.00,'2026-10-15','2026-10-15','Paga');
INSERT INTO `cobranca` VALUES (183,209,NULL,'Particular',NULL,280.00,0.00,0.00,'2026-10-16','2026-10-16','Paga');
INSERT INTO `cobranca` VALUES (184,210,NULL,'Particular',NULL,450.00,0.00,0.00,'2026-10-19','2026-10-19','Paga');
INSERT INTO `cobranca` VALUES (185,211,28,'Convênio','899977867511',168.00,0.00,0.00,'2026-10-19','2026-12-03','Pendente');
INSERT INTO `cobranca` VALUES (186,212,1,'Convênio','352450195206',180.00,0.00,0.00,'2026-10-19','2026-12-03','Pendente');
INSERT INTO `cobranca` VALUES (187,213,36,'Convênio','666301502507',213.50,0.00,0.00,'2026-10-20','2026-11-19','Paga');
INSERT INTO `cobranca` VALUES (188,214,NULL,'Particular',NULL,350.00,35.00,0.00,'2026-10-21','2026-10-21','Paga');
INSERT INTO `cobranca` VALUES (189,215,NULL,'Particular',NULL,280.00,28.00,0.00,'2026-10-22','2026-10-22','Paga');
INSERT INTO `cobranca` VALUES (190,216,31,'Convênio','656361664480',247.50,0.00,0.00,'2026-10-27','2026-11-26','Paga');
INSERT INTO `cobranca` VALUES (191,217,37,'Convênio','696318323877',284.00,0.00,0.00,'2026-10-29','2026-12-28','Pendente');
INSERT INTO `cobranca` VALUES (192,218,NULL,'Particular',NULL,380.00,0.00,0.00,'2026-10-29','2026-11-28','Parcialmente paga');
INSERT INTO `cobranca` VALUES (193,219,9,'Convênio','606492317448',165.00,0.00,0.00,'2026-10-29','2026-12-28','Pendente');
INSERT INTO `cobranca` VALUES (194,220,NULL,'Particular',NULL,300.00,0.00,0.00,'2026-10-30','2026-10-30','Paga');
INSERT INTO `cobranca` VALUES (195,221,27,'Convênio','785900562170',140.00,0.00,0.00,'2026-10-30','2026-12-29','Pendente');
INSERT INTO `cobranca` VALUES (196,222,NULL,'Particular',NULL,400.00,0.00,0.00,'2026-10-30','2026-10-30','Paga');
INSERT INTO `cobranca` VALUES (197,224,NULL,'Particular',NULL,435.00,0.00,0.00,'2026-11-05','2026-11-05','Paga');
INSERT INTO `cobranca` VALUES (198,226,NULL,'Particular',NULL,380.00,0.00,0.00,'2026-11-05','2026-11-05','Paga');
INSERT INTO `cobranca` VALUES (199,227,NULL,'Particular',NULL,280.00,0.00,0.00,'2026-11-09','2026-11-09','Paga');
INSERT INTO `cobranca` VALUES (200,228,27,'Convênio','664482252965',175.00,0.00,0.00,'2026-11-10','2027-01-09','Pendente');
INSERT INTO `cobranca` VALUES (201,229,35,'Convênio','963401406351',190.00,0.00,0.00,'2026-11-10','2027-01-09','Pendente');
INSERT INTO `cobranca` VALUES (202,230,18,'Convênio','559005996273',225.00,0.00,0.00,'2026-11-11','2027-01-10','Pendente');
INSERT INTO `cobranca` VALUES (203,231,NULL,'Particular',NULL,350.00,0.00,0.00,'2026-11-11','2026-11-11','Paga');
INSERT INTO `cobranca` VALUES (204,232,NULL,'Particular',NULL,400.00,0.00,0.00,'2026-11-12','2026-12-12','Parcialmente paga');
INSERT INTO `cobranca` VALUES (205,233,NULL,'Particular',NULL,380.00,0.00,0.00,'2026-11-12','2026-11-12','Paga');
INSERT INTO `cobranca` VALUES (206,234,NULL,'Particular',NULL,330.00,0.00,0.00,'2026-11-13','2026-12-13','Parcialmente paga');
INSERT INTO `cobranca` VALUES (207,235,35,'Convênio','887864895862',200.00,0.00,0.00,'2026-11-13','2027-01-12','Pendente');
INSERT INTO `cobranca` VALUES (208,236,NULL,'Particular',NULL,330.00,0.00,0.00,'2026-11-16','2026-11-16','Paga');
INSERT INTO `cobranca` VALUES (209,237,18,'Convênio','725376486309',140.00,0.00,0.00,'2026-11-17','2027-01-16','Pendente');
INSERT INTO `cobranca` VALUES (210,239,12,'Convênio','782376433934',210.00,0.00,0.00,'2026-11-18','2027-01-02','Pendente');
INSERT INTO `cobranca` VALUES (211,240,1,'Convênio','485732202348',204.00,0.00,0.00,'2026-11-19','2027-01-03','Pendente');
INSERT INTO `cobranca` VALUES (212,241,NULL,'Particular',NULL,350.00,0.00,0.00,'2026-11-23','2026-11-23','Paga');
INSERT INTO `cobranca` VALUES (213,242,22,'Convênio','256919565986',154.00,0.00,0.00,'2026-11-23','2026-12-23','Pendente');
INSERT INTO `cobranca` VALUES (214,243,NULL,'Particular',NULL,350.00,0.00,0.00,'2026-11-24','2026-12-09','Pendente');
INSERT INTO `cobranca` VALUES (215,245,NULL,'Particular',NULL,380.00,0.00,0.00,'2026-11-25','2026-11-25','Paga');
INSERT INTO `cobranca` VALUES (216,246,33,'Convênio','789471372365',209.00,0.00,0.00,'2026-11-27','2026-12-27','Pendente');
INSERT INTO `cobranca` VALUES (217,248,18,'Convênio','658045786893',175.00,0.00,0.00,'2026-11-30','2027-01-29','Pendente');
INSERT INTO `cobranca` VALUES (218,250,18,'Convênio','957492955075',190.00,0.00,0.00,'2026-12-02','2027-01-31','Pendente');
INSERT INTO `cobranca` VALUES (219,251,NULL,'Particular',NULL,350.00,0.00,0.00,'2026-12-02','2026-12-02','Paga');
INSERT INTO `cobranca` VALUES (220,252,NULL,'Particular',NULL,300.00,30.00,0.00,'2026-12-02','2026-12-02','Paga');
INSERT INTO `cobranca` VALUES (221,253,NULL,'Particular',NULL,280.00,0.00,0.00,'2026-12-03','2026-12-18','Pendente');
/*!40000 ALTER TABLE `cobranca` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `consulta` (
  `idconsulta` int(11) NOT NULL AUTO_INCREMENT,
  `dataConsulta` datetime NOT NULL,
  `situacao` enum('Agendada','Cancelada','Realizada') NOT NULL,
  `relato` mediumtext NOT NULL,
  `paciente_idpessoa` int(11) NOT NULL,
  `responsavelmedico_idpessoa` int(11) NOT NULL,
  `colaborador_idpessoa` int(11) NOT NULL,
  `sala_idsala` int(11) DEFAULT NULL COMMENT 'Sala onde a consulta ocorre. A unidade (clinica) é obtida pela sala.',
  PRIMARY KEY (`idconsulta`),
  UNIQUE KEY `idconsulta_UNIQUE` (`idconsulta`),
  KEY `fk_consulta_pessoa1_idx` (`paciente_idpessoa`),
  KEY `fk_consulta_pessoa2_idx` (`responsavelmedico_idpessoa`),
  KEY `fk_consulta_pessoa3_idx` (`colaborador_idpessoa`),
  KEY `fk_consulta_sala1_idx` (`sala_idsala`),
  CONSTRAINT `fk_consulta_pessoa1` FOREIGN KEY (`paciente_idpessoa`) REFERENCES `pessoa` (`idpessoa`) ON UPDATE CASCADE,
  CONSTRAINT `fk_consulta_pessoa2` FOREIGN KEY (`responsavelmedico_idpessoa`) REFERENCES `pessoa` (`idpessoa`) ON UPDATE CASCADE,
  CONSTRAINT `fk_consulta_pessoa3` FOREIGN KEY (`colaborador_idpessoa`) REFERENCES `pessoa` (`idpessoa`) ON UPDATE CASCADE,
  CONSTRAINT `fk_consulta_sala1` FOREIGN KEY (`sala_idsala`) REFERENCES `sala` (`idsala`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=301 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `consulta` WRITE;
/*!40000 ALTER TABLE `consulta` DISABLE KEYS */;
INSERT INTO `consulta` VALUES (1,'2026-01-05 08:00:00','Realizada','Lesões eczematosas em dobras de braços e pernas, com prurido intenso. Orientados cuidados com a pele e hidratação.',63,8,25,8);
INSERT INTO `consulta` VALUES (2,'2026-01-05 11:00:00','Cancelada','Cancelada e reagendada pelo paciente. Motivo do agendamento: corte na pele.',79,1,22,NULL);
INSERT INTO `consulta` VALUES (3,'2026-01-06 11:30:00','Realizada','Paciente asmático(a) com piora do chiado após mudança de tempo. Sibilos esparsos à ausculta. Reforçado uso correto do inalador.',29,7,26,15);
INSERT INTO `consulta` VALUES (4,'2026-01-07 09:00:00','Realizada','Paciente em acompanhamento de hipertensão arterial. Refere cefaleia occipital ocasional. Nega dor torácica. Orientado(a) sobre redução de sal e atividade física.',68,1,23,1);
INSERT INTO `consulta` VALUES (5,'2026-01-13 11:30:00','Realizada','Corrimento vaginal com odor e prurido há 1 semana. Exame especular compatível com vaginose.',59,9,23,1);
INSERT INTO `consulta` VALUES (6,'2026-01-14 08:30:00','Realizada','Paciente em acompanhamento de hipertensão arterial. Refere cefaleia occipital ocasional. Nega dor torácica. Orientado(a) sobre redução de sal e atividade física.',42,5,24,8);
INSERT INTO `consulta` VALUES (7,'2026-01-14 11:00:00','Realizada','Diarreia líquida, cerca de 5 episódios por dia, com vômitos desde ontem. Mucosas levemente secas. Orientada hidratação oral.',62,1,23,1);
INSERT INTO `consulta` VALUES (8,'2026-01-14 11:00:00','Realizada','Paciente relata preocupação excessiva, tensão muscular e dificuldade para dormir há meses. Discutidos tratamento farmacológico e psicoterapia.',41,13,23,2);
INSERT INTO `consulta` VALUES (9,'2026-01-16 09:00:00','Realizada','Retorno. Paciente asmático(a) com piora do chiado após mudança de tempo. Sibilos esparsos à ausculta. Reforçado uso correto do inalador.',29,7,25,8);
INSERT INTO `consulta` VALUES (10,'2026-01-16 15:30:00','Realizada','Cefaleia holocraniana há 2 dias, sem sinais de alarme. Exame neurológico normal.',70,14,22,2);
INSERT INTO `consulta` VALUES (11,'2026-01-20 14:00:00','Realizada','Dor em ombro ao elevar o braço, com piora noturna. Teste de Neer positivo.',47,11,26,15);
INSERT INTO `consulta` VALUES (12,'2026-01-26 11:00:00','Realizada','Disúria e polaciúria há 2 dias, sem febre. Punho-percussão lombar negativa.',54,1,23,1);
INSERT INTO `consulta` VALUES (13,'2026-01-27 11:00:00','Cancelada','Cancelada e reagendada pelo paciente. Motivo do agendamento: pressão alta em medidas domiciliares.',3,2,25,8);
INSERT INTO `consulta` VALUES (14,'2026-01-27 11:30:00','Realizada','Disúria e polaciúria há 2 dias, sem febre. Punho-percussão lombar negativa.',57,9,23,1);
INSERT INTO `consulta` VALUES (15,'2026-01-28 09:00:00','Realizada','Dor torácica em aperto, sem irradiação, iniciada há 3 dias, com piora aos esforços moderados. Solicitada investigação complementar.',56,5,25,8);
INSERT INTO `consulta` VALUES (16,'2026-01-28 13:20:00','Realizada','Dor em ombro ao elevar o braço, com piora noturna. Teste de Neer positivo.',65,11,24,8);
INSERT INTO `consulta` VALUES (17,'2026-01-29 09:30:00','Realizada','Paciente traz exames com LDL elevado. Orientada dieta com redução de gorduras saturadas e uso de estatina.',50,3,26,15);
INSERT INTO `consulta` VALUES (18,'2026-02-03 08:30:00','Cancelada','Cancelada a pedido do paciente. Motivo do agendamento: acompanhamento pré-natal.',39,9,22,1);
INSERT INTO `consulta` VALUES (19,'2026-02-03 09:30:00','Realizada','Paciente deseja orientação para perda de peso. IMC acima de 30. Discutidas mudanças de estilo de vida e acompanhamento nutricional.',75,2,25,8);
INSERT INTO `consulta` VALUES (20,'2026-02-03 14:20:00','Realizada','Entorse de tornozelo durante atividade esportiva. Edema e dor à palpação do ligamento talofibular anterior.',60,11,27,15);
INSERT INTO `consulta` VALUES (21,'2026-02-05 11:00:00','Realizada','Paciente asmático(a) com piora do chiado após mudança de tempo. Sibilos esparsos à ausculta. Reforçado uso correto do inalador.',31,6,23,1);
INSERT INTO `consulta` VALUES (22,'2026-02-05 13:30:00','Realizada','Consulta de rotina, sem queixas. Exame físico e especular sem alterações. Coletada citologia oncótica.',71,10,26,15);
INSERT INTO `consulta` VALUES (23,'2026-02-06 14:30:00','Realizada','Paciente em acompanhamento de hipertensão arterial. Refere cefaleia occipital ocasional. Nega dor torácica. Orientado(a) sobre redução de sal e atividade física.',67,1,22,1);
INSERT INTO `consulta` VALUES (24,'2026-02-06 15:00:00','Realizada','Cefaleia holocraniana há 2 dias, sem sinais de alarme. Exame neurológico normal.',39,14,22,2);
INSERT INTO `consulta` VALUES (25,'2026-02-09 13:30:00','Realizada','Ferimento corto-contuso de cerca de 3 cm, bordas regulares, sem sinais de infecção. Realizada sutura.',49,3,26,15);
INSERT INTO `consulta` VALUES (26,'2026-02-09 14:30:00','Realizada','Lesões eczematosas em dobras de braços e pernas, com prurido intenso. Orientados cuidados com a pele e hidratação.',33,6,22,1);
INSERT INTO `consulta` VALUES (27,'2026-02-09 15:30:00','Realizada','Cefaleia holocraniana há 2 dias, sem sinais de alarme. Exame neurológico normal.',44,3,27,15);
INSERT INTO `consulta` VALUES (28,'2026-02-10 10:30:00','Realizada','Consulta de pré-natal. Gestação sem intercorrências, movimentos fetais presentes. Pressão arterial normal.',39,9,23,1);
INSERT INTO `consulta` VALUES (29,'2026-02-10 13:00:00','Realizada','Dor em joelho com piora ao subir escadas e rigidez matinal curta. Crepitação à mobilização.',56,11,26,15);
INSERT INTO `consulta` VALUES (30,'2026-02-11 16:00:00','Realizada','Paciente asmático(a) com piora do chiado após mudança de tempo. Sibilos esparsos à ausculta. Reforçado uso correto do inalador.',30,7,26,15);
INSERT INTO `consulta` VALUES (31,'2026-02-12 09:00:00','Cancelada','Paciente não compareceu; consulta cancelada. Motivo do agendamento: chiado no peito e falta de ar.',31,6,22,NULL);
INSERT INTO `consulta` VALUES (32,'2026-02-12 15:00:00','Realizada','Paciente deseja orientação para perda de peso. IMC acima de 30. Discutidas mudanças de estilo de vida e acompanhamento nutricional.',72,12,22,1);
INSERT INTO `consulta` VALUES (33,'2026-02-13 14:30:00','Realizada','Queixa de pirose pós-prandial e regurgitação. Orientadas medidas comportamentais e uso de inibidor de bomba de prótons.',21,1,23,1);
INSERT INTO `consulta` VALUES (34,'2026-02-16 10:00:00','Realizada','Humor deprimido, perda de interesse e alteração do sono há cerca de 2 meses. Sem sinais de risco no momento. Iniciado acompanhamento.',54,13,22,2);
INSERT INTO `consulta` VALUES (35,'2026-02-23 09:40:00','Realizada','Comedões e pápulas inflamatórias em face e dorso. Orientada rotina de higiene e iniciado tratamento tópico.',70,8,24,8);
INSERT INTO `consulta` VALUES (36,'2026-02-23 10:00:00','Realizada','Humor deprimido, perda de interesse e alteração do sono há cerca de 2 meses. Sem sinais de risco no momento. Iniciado acompanhamento.',63,13,23,2);
INSERT INTO `consulta` VALUES (37,'2026-02-24 09:30:00','Realizada','Retorno. Consulta de pré-natal. Gestação sem intercorrências, movimentos fetais presentes. Pressão arterial normal.',39,9,23,1);
INSERT INTO `consulta` VALUES (38,'2026-02-24 10:00:00','Realizada','Paciente deseja orientação para perda de peso. IMC acima de 30. Discutidas mudanças de estilo de vida e acompanhamento nutricional.',45,2,24,8);
INSERT INTO `consulta` VALUES (39,'2026-02-26 09:30:00','Realizada','Lesões eczematosas em dobras de braços e pernas, com prurido intenso. Orientados cuidados com a pele e hidratação.',36,6,23,1);
INSERT INTO `consulta` VALUES (40,'2026-02-27 16:30:00','Realizada','Odinofagia intensa e febre há 3 dias. Amígdalas hiperemiadas com exsudato. Sem sinais de complicação.',44,1,22,1);
INSERT INTO `consulta` VALUES (41,'2026-03-02 11:30:00','Realizada','Consulta de rotina, sem queixas. Exame físico e especular sem alterações. Coletada citologia oncótica.',47,10,26,15);
INSERT INTO `consulta` VALUES (42,'2026-03-02 14:30:00','Realizada','Nódulo eritematoso, quente e flutuante em membro inferior. Indicada drenagem.',57,3,27,15);
INSERT INTO `consulta` VALUES (43,'2026-03-03 13:20:00','Realizada','Dor lombar há 5 dias após esforço físico, sem irradiação para membros inferiores. Contratura paravertebral à palpação.',74,11,26,15);
INSERT INTO `consulta` VALUES (44,'2026-03-04 08:00:00','Realizada','Retorno. Paciente relata preocupação excessiva, tensão muscular e dificuldade para dormir há meses. Discutidos tratamento farmacológico e psicoterapia.',41,13,22,2);
INSERT INTO `consulta` VALUES (45,'2026-03-04 08:30:00','Realizada','Dor torácica em aperto, sem irradiação, iniciada há 3 dias, com piora aos esforços moderados. Solicitada investigação complementar.',55,5,25,8);
INSERT INTO `consulta` VALUES (46,'2026-03-06 14:30:00','Realizada','Cefaleia holocraniana há 2 dias, sem sinais de alarme. Exame neurológico normal.',54,14,22,2);
INSERT INTO `consulta` VALUES (47,'2026-03-10 15:20:00','Realizada','Entorse de tornozelo durante atividade esportiva. Edema e dor à palpação do ligamento talofibular anterior.',77,11,27,15);
INSERT INTO `consulta` VALUES (48,'2026-03-11 14:20:00','Realizada','Unhas dos hálux espessadas e amareladas há meses. Solicitado exame micológico para confirmação.',73,8,23,1);
INSERT INTO `consulta` VALUES (49,'2026-03-12 13:00:00','Realizada','Retorno. Paciente deseja orientação para perda de peso. IMC acima de 30. Discutidas mudanças de estilo de vida e acompanhamento nutricional.',72,2,24,8);
INSERT INTO `consulta` VALUES (50,'2026-03-13 08:30:00','Realizada','Odinofagia intensa e febre há 3 dias. Amígdalas hiperemiadas com exsudato. Sem sinais de complicação.',32,7,25,8);
INSERT INTO `consulta` VALUES (51,'2026-03-13 10:30:00','Realizada','Odinofagia intensa e febre há 3 dias. Amígdalas hiperemiadas com exsudato. Sem sinais de complicação.',30,7,24,8);
INSERT INTO `consulta` VALUES (52,'2026-03-16 10:30:00','Realizada','Queixa de pirose pós-prandial e regurgitação. Orientadas medidas comportamentais e uso de inibidor de bomba de prótons.',79,1,28,1);
INSERT INTO `consulta` VALUES (53,'2026-03-17 16:30:00','Realizada','Paciente em acompanhamento de hipertensão arterial. Refere cefaleia occipital ocasional. Nega dor torácica. Orientado(a) sobre redução de sal e atividade física.',61,4,23,1);
INSERT INTO `consulta` VALUES (54,'2026-03-18 14:20:00','Cancelada','Paciente não compareceu; consulta cancelada. Motivo do agendamento: dor nas costas.',66,11,25,8);
INSERT INTO `consulta` VALUES (55,'2026-03-19 11:30:00','Realizada','Cefaleia pulsátil unilateral com fotofobia e náuseas, 3 a 4 crises por mês. Discutida profilaxia.',42,14,25,8);
INSERT INTO `consulta` VALUES (56,'2026-03-20 08:00:00','Realizada','Retorno. Consulta de pré-natal. Gestação sem intercorrências, movimentos fetais presentes. Pressão arterial normal.',39,9,28,2);
INSERT INTO `consulta` VALUES (57,'2026-03-20 08:30:00','Realizada','Paciente traz exames com LDL elevado. Orientada dieta com redução de gorduras saturadas e uso de estatina.',44,4,26,15);
INSERT INTO `consulta` VALUES (58,'2026-03-20 11:30:00','Realizada','Paciente com doença arterial coronariana em seguimento. Nega angina no período. Mantém antiagregante e estatina.',49,4,26,15);
INSERT INTO `consulta` VALUES (59,'2026-03-23 15:00:00','Realizada','Ferimento corto-contuso de cerca de 3 cm, bordas regulares, sem sinais de infecção. Realizada sutura.',69,3,27,15);
INSERT INTO `consulta` VALUES (60,'2026-03-24 14:20:00','Cancelada','Cancelada a pedido do paciente. Motivo do agendamento: dor no ombro.',62,11,26,15);
INSERT INTO `consulta` VALUES (61,'2026-03-25 14:40:00','Realizada','Entorse de tornozelo durante atividade esportiva. Edema e dor à palpação do ligamento talofibular anterior.',48,11,25,8);
INSERT INTO `consulta` VALUES (62,'2026-03-30 08:00:00','Cancelada','Cancelada a pedido do paciente. Motivo do agendamento: unhas dos pés amareladas.',74,8,24,8);
INSERT INTO `consulta` VALUES (63,'2026-03-31 11:00:00','Realizada','Paciente em acompanhamento de hipertensão arterial. Refere cefaleia occipital ocasional. Nega dor torácica. Orientado(a) sobre redução de sal e atividade física.',70,2,25,8);
INSERT INTO `consulta` VALUES (64,'2026-04-01 13:20:00','Realizada','Retorno. Unhas dos hálux espessadas e amareladas há meses. Solicitado exame micológico para confirmação.',73,8,23,1);
INSERT INTO `consulta` VALUES (65,'2026-04-02 09:30:00','Cancelada','Cancelada por indisponibilidade do médico. Motivo do agendamento: olho vermelho com secreção.',33,6,23,1);
INSERT INTO `consulta` VALUES (66,'2026-04-02 15:30:00','Realizada','Paciente refere cansaço, intolerância ao frio e ganho de peso. Dose de levotiroxina ajustada conforme TSH.',54,12,28,1);
INSERT INTO `consulta` VALUES (67,'2026-04-06 13:00:00','Realizada','Cefaleia holocraniana há 2 dias, sem sinais de alarme. Exame neurológico normal.',63,3,27,15);
INSERT INTO `consulta` VALUES (68,'2026-04-06 16:00:00','Realizada','Retorno. Queixa de pirose pós-prandial e regurgitação. Orientadas medidas comportamentais e uso de inibidor de bomba de prótons.',21,3,27,15);
INSERT INTO `consulta` VALUES (69,'2026-04-08 15:40:00','Realizada','Dor em joelho com piora ao subir escadas e rigidez matinal curta. Crepitação à mobilização.',42,11,24,8);
INSERT INTO `consulta` VALUES (70,'2026-04-08 16:20:00','Realizada','Comedões e pápulas inflamatórias em face e dorso. Orientada rotina de higiene e iniciado tratamento tópico.',54,8,28,1);
INSERT INTO `consulta` VALUES (71,'2026-04-13 13:00:00','Realizada','Retorno. Paciente asmático(a) com piora do chiado após mudança de tempo. Sibilos esparsos à ausculta. Reforçado uso correto do inalador.',29,6,28,1);
INSERT INTO `consulta` VALUES (72,'2026-04-14 11:00:00','Realizada','Diarreia líquida, cerca de 5 episódios por dia, com vômitos desde ontem. Mucosas levemente secas. Orientada hidratação oral.',31,7,26,15);
INSERT INTO `consulta` VALUES (73,'2026-04-14 11:30:00','Cancelada','Cancelada a pedido do paciente. Motivo do agendamento: acompanhamento pré-natal.',39,9,23,1);
INSERT INTO `consulta` VALUES (74,'2026-04-15 08:00:00','Cancelada','Cancelada por indisponibilidade do médico. Motivo do agendamento: dificuldade para dormir.',45,13,28,2);
INSERT INTO `consulta` VALUES (75,'2026-04-15 14:00:00','Realizada','Odinofagia intensa e febre há 3 dias. Amígdalas hiperemiadas com exsudato. Sem sinais de complicação.',34,7,27,15);
INSERT INTO `consulta` VALUES (76,'2026-04-15 15:00:00','Cancelada','Cancelada a pedido do paciente. Motivo do agendamento: dor nas costas.',62,11,25,8);
INSERT INTO `consulta` VALUES (77,'2026-04-17 11:00:00','Realizada','Retorno. Paciente asmático(a) com piora do chiado após mudança de tempo. Sibilos esparsos à ausculta. Reforçado uso correto do inalador.',30,7,25,8);
INSERT INTO `consulta` VALUES (78,'2026-04-20 09:20:00','Realizada','Comedões e pápulas inflamatórias em face e dorso. Orientada rotina de higiene e iniciado tratamento tópico.',46,8,24,8);
INSERT INTO `consulta` VALUES (79,'2026-04-20 10:20:00','Realizada','Lesões eczematosas em dobras de braços e pernas, com prurido intenso. Orientados cuidados com a pele e hidratação.',74,8,25,8);
INSERT INTO `consulta` VALUES (80,'2026-04-22 13:20:00','Realizada','Entorse de tornozelo durante atividade esportiva. Edema e dor à palpação do ligamento talofibular anterior.',56,11,24,8);
INSERT INTO `consulta` VALUES (81,'2026-04-22 15:40:00','Realizada','Comedões e pápulas inflamatórias em face e dorso. Orientada rotina de higiene e iniciado tratamento tópico.',44,8,23,1);
INSERT INTO `consulta` VALUES (82,'2026-04-23 10:30:00','Realizada','Retorno. Paciente asmático(a) com piora do chiado após mudança de tempo. Sibilos esparsos à ausculta. Reforçado uso correto do inalador.',29,6,23,1);
INSERT INTO `consulta` VALUES (83,'2026-04-24 09:00:00','Realizada','Paciente refere episódios de palpitação e cansaço aos esforços. Ritmo cardíaco irregular ao exame. Discutido risco tromboembólico e anticoagulação.',49,4,26,15);
INSERT INTO `consulta` VALUES (84,'2026-04-24 11:30:00','Realizada','Corrimento vaginal com odor e prurido há 1 semana. Exame especular compatível com vaginose.',64,9,28,2);
INSERT INTO `consulta` VALUES (85,'2026-04-29 09:30:00','Realizada','Paciente diabético(a) em uso de metformina. Refere boa adesão à medicação, porém dieta irregular. Sem poliúria ou polidipsia no momento.',48,1,28,1);
INSERT INTO `consulta` VALUES (86,'2026-04-30 13:00:00','Realizada','Disúria e polaciúria há 2 dias, sem febre. Punho-percussão lombar negativa.',77,10,27,15);
INSERT INTO `consulta` VALUES (87,'2026-05-04 08:20:00','Realizada','Comedões e pápulas inflamatórias em face e dorso. Orientada rotina de higiene e iniciado tratamento tópico.',53,8,24,8);
INSERT INTO `consulta` VALUES (88,'2026-05-04 13:00:00','Realizada','Paciente diabético(a) em uso de metformina. Refere boa adesão à medicação, porém dieta irregular. Sem poliúria ou polidipsia no momento.',44,3,27,15);
INSERT INTO `consulta` VALUES (89,'2026-05-05 09:00:00','Realizada','Queixa de pirose pós-prandial e regurgitação. Orientadas medidas comportamentais e uso de inibidor de bomba de prótons.',42,2,24,8);
INSERT INTO `consulta` VALUES (90,'2026-05-05 11:00:00','Realizada','Consulta de rotina, sem queixas. Exame físico e especular sem alterações. Coletada citologia oncótica.',56,9,28,1);
INSERT INTO `consulta` VALUES (91,'2026-05-06 11:00:00','Realizada','Paciente relata preocupação excessiva, tensão muscular e dificuldade para dormir há meses. Discutidos tratamento farmacológico e psicoterapia.',64,13,23,2);
INSERT INTO `consulta` VALUES (92,'2026-05-07 15:00:00','Realizada','Paciente deseja orientação para perda de peso. IMC acima de 30. Discutidas mudanças de estilo de vida e acompanhamento nutricional.',54,12,23,1);
INSERT INTO `consulta` VALUES (93,'2026-05-08 13:30:00','Realizada','Cefaleia holocraniana há 2 dias, sem sinais de alarme. Exame neurológico normal.',68,14,28,2);
INSERT INTO `consulta` VALUES (94,'2026-05-11 08:00:00','Realizada','Queixa de pirose pós-prandial e regurgitação. Orientadas medidas comportamentais e uso de inibidor de bomba de prótons.',78,1,28,1);
INSERT INTO `consulta` VALUES (95,'2026-05-13 15:20:00','Realizada','Retorno. Dor em joelho com piora ao subir escadas e rigidez matinal curta. Crepitação à mobilização.',56,11,24,8);
INSERT INTO `consulta` VALUES (96,'2026-05-14 11:30:00','Realizada','Odinofagia intensa e febre há 3 dias. Amígdalas hiperemiadas com exsudato. Sem sinais de complicação.',37,6,28,1);
INSERT INTO `consulta` VALUES (97,'2026-05-14 16:00:00','Cancelada','Cancelada a pedido do paciente. Motivo do agendamento: colesterol alto em exame.',55,2,25,8);
INSERT INTO `consulta` VALUES (98,'2026-05-18 08:00:00','Realizada','Paciente relata preocupação excessiva, tensão muscular e dificuldade para dormir há meses. Discutidos tratamento farmacológico e psicoterapia.',59,13,23,2);
INSERT INTO `consulta` VALUES (99,'2026-05-19 09:00:00','Realizada','Hiperemia conjuntival bilateral com secreção. Acuidade visual preservada. Orientada higiene ocular com soro fisiológico.',30,7,27,15);
INSERT INTO `consulta` VALUES (100,'2026-05-20 15:40:00','Realizada','Comedões e pápulas inflamatórias em face e dorso. Orientada rotina de higiene e iniciado tratamento tópico.',51,8,28,1);
INSERT INTO `consulta` VALUES (101,'2026-05-20 16:20:00','Realizada','Unhas dos hálux espessadas e amareladas há meses. Solicitado exame micológico para confirmação.',39,8,23,1);
INSERT INTO `consulta` VALUES (102,'2026-05-21 14:00:00','Realizada','Retorno. Paciente deseja orientação para perda de peso. IMC acima de 30. Discutidas mudanças de estilo de vida e acompanhamento nutricional.',72,12,23,1);
INSERT INTO `consulta` VALUES (103,'2026-05-25 13:30:00','Realizada','Paciente em acompanhamento de hipertensão arterial. Refere cefaleia occipital ocasional. Nega dor torácica. Orientado(a) sobre redução de sal e atividade física.',52,3,27,15);
INSERT INTO `consulta` VALUES (104,'2026-05-27 16:30:00','Realizada','Retorno. Lesões eczematosas em dobras de braços e pernas, com prurido intenso. Orientados cuidados com a pele e hidratação.',33,7,26,15);
INSERT INTO `consulta` VALUES (105,'2026-05-28 14:00:00','Realizada','Retorno. Paciente refere cansaço, intolerância ao frio e ganho de peso. Dose de levotiroxina ajustada conforme TSH.',54,12,23,1);
INSERT INTO `consulta` VALUES (106,'2026-06-01 08:00:00','Realizada','Comedões e pápulas inflamatórias em face e dorso. Orientada rotina de higiene e iniciado tratamento tópico.',66,8,24,8);
INSERT INTO `consulta` VALUES (107,'2026-06-01 13:30:00','Realizada','Paciente diabético(a) em uso de metformina. Refere boa adesão à medicação, porém dieta irregular. Sem poliúria ou polidipsia no momento.',71,3,26,15);
INSERT INTO `consulta` VALUES (108,'2026-06-03 15:20:00','Realizada','Retorno. Unhas dos hálux espessadas e amareladas há meses. Solicitado exame micológico para confirmação.',73,8,28,1);
INSERT INTO `consulta` VALUES (109,'2026-06-10 08:00:00','Realizada','Paciente relata preocupação excessiva, tensão muscular e dificuldade para dormir há meses. Discutidos tratamento farmacológico e psicoterapia.',75,13,28,2);
INSERT INTO `consulta` VALUES (110,'2026-06-10 13:20:00','Realizada','Unhas dos hálux espessadas e amareladas há meses. Solicitado exame micológico para confirmação.',67,8,28,1);
INSERT INTO `consulta` VALUES (111,'2026-06-10 13:20:00','Realizada','Dor em ombro ao elevar o braço, com piora noturna. Teste de Neer positivo.',45,11,25,8);
INSERT INTO `consulta` VALUES (112,'2026-06-15 08:00:00','Realizada','Retorno. Paciente relata preocupação excessiva, tensão muscular e dificuldade para dormir há meses. Discutidos tratamento farmacológico e psicoterapia.',64,13,28,2);
INSERT INTO `consulta` VALUES (113,'2026-06-15 11:30:00','Realizada','Retorno. Queixa de pirose pós-prandial e regurgitação. Orientadas medidas comportamentais e uso de inibidor de bomba de prótons.',79,1,23,1);
INSERT INTO `consulta` VALUES (114,'2026-06-16 14:00:00','Realizada','Paciente traz exames com LDL elevado. Orientada dieta com redução de gorduras saturadas e uso de estatina.',46,4,28,1);
INSERT INTO `consulta` VALUES (115,'2026-06-18 09:00:00','Realizada','Consulta de check-up sem queixas. Exame físico normal. Solicitados exames de rotina.',37,6,23,1);
INSERT INTO `consulta` VALUES (116,'2026-06-18 13:00:00','Realizada','Perda de peso não intencional, tremores finos e palpitações. Solicitada dosagem hormonal para investigação.',70,2,24,8);
INSERT INTO `consulta` VALUES (117,'2026-06-18 15:30:00','Realizada','Paciente traz exames com LDL elevado. Orientada dieta com redução de gorduras saturadas e uso de estatina.',45,2,25,8);
INSERT INTO `consulta` VALUES (118,'2026-06-19 14:00:00','Realizada','Cefaleia holocraniana há 2 dias, sem sinais de alarme. Exame neurológico normal.',77,14,23,2);
INSERT INTO `consulta` VALUES (119,'2026-06-23 08:00:00','Realizada','Retorno. Queixa de pirose pós-prandial e regurgitação. Orientadas medidas comportamentais e uso de inibidor de bomba de prótons.',42,2,25,8);
INSERT INTO `consulta` VALUES (120,'2026-06-23 13:40:00','Realizada','Dor em ombro ao elevar o braço, com piora noturna. Teste de Neer positivo.',55,11,26,15);
INSERT INTO `consulta` VALUES (121,'2026-06-25 11:30:00','Cancelada','Cancelada por indisponibilidade do médico. Motivo do agendamento: olho vermelho com secreção.',36,6,23,1);
INSERT INTO `consulta` VALUES (122,'2026-06-25 16:00:00','Realizada','Paciente traz exames com LDL elevado. Orientada dieta com redução de gorduras saturadas e uso de estatina.',53,2,25,8);
INSERT INTO `consulta` VALUES (123,'2026-06-26 16:30:00','Realizada','Odinofagia intensa e febre há 3 dias. Amígdalas hiperemiadas com exsudato. Sem sinais de complicação.',66,1,28,1);
INSERT INTO `consulta` VALUES (124,'2026-07-01 14:20:00','Realizada','Entorse de tornozelo durante atividade esportiva. Edema e dor à palpação do ligamento talofibular anterior.',73,11,24,8);
INSERT INTO `consulta` VALUES (125,'2026-07-01 16:20:00','Realizada','Retorno. Comedões e pápulas inflamatórias em face e dorso. Orientada rotina de higiene e iniciado tratamento tópico.',46,8,28,1);
INSERT INTO `consulta` VALUES (126,'2026-07-02 13:00:00','Realizada','Paciente diabético(a) em uso de metformina. Refere boa adesão à medicação, porém dieta irregular. Sem poliúria ou polidipsia no momento.',54,2,25,8);
INSERT INTO `consulta` VALUES (127,'2026-07-03 08:00:00','Realizada','Retorno. Paciente em acompanhamento de hipertensão arterial. Refere cefaleia occipital ocasional. Nega dor torácica. Orientado(a) sobre redução de sal e atividade física.',52,4,27,15);
INSERT INTO `consulta` VALUES (128,'2026-07-03 10:00:00','Cancelada','Cancelada e reagendada pelo paciente. Motivo do agendamento: diarreia e vômitos.',35,7,25,8);
INSERT INTO `consulta` VALUES (129,'2026-07-07 08:30:00','Cancelada','Cancelada por indisponibilidade do médico. Motivo do agendamento: pressão alta em medidas domiciliares.',3,2,25,8);
INSERT INTO `consulta` VALUES (130,'2026-07-10 15:30:00','Cancelada','Cancelada e reagendada pelo paciente. Motivo do agendamento: azia e queimação.',78,1,23,1);
INSERT INTO `consulta` VALUES (131,'2026-07-14 10:30:00','Realizada','Retorno. Consulta de pré-natal. Gestação sem intercorrências, movimentos fetais presentes. Pressão arterial normal.',39,9,28,1);
INSERT INTO `consulta` VALUES (132,'2026-07-15 09:30:00','Cancelada','Cancelada e reagendada pelo paciente. Motivo do agendamento: pressão alta em medidas domiciliares.',63,5,24,8);
INSERT INTO `consulta` VALUES (133,'2026-07-15 13:00:00','Realizada','Retorno. Dor em joelho com piora ao subir escadas e rigidez matinal curta. Crepitação à mobilização.',56,11,25,8);
INSERT INTO `consulta` VALUES (134,'2026-07-15 14:40:00','Realizada','Entorse de tornozelo durante atividade esportiva. Edema e dor à palpação do ligamento talofibular anterior.',74,11,24,8);
INSERT INTO `consulta` VALUES (135,'2026-07-16 16:30:00','Realizada','Consulta de pré-natal. Gestação sem intercorrências, movimentos fetais presentes. Pressão arterial normal.',40,10,26,15);
INSERT INTO `consulta` VALUES (136,'2026-07-17 11:00:00','Realizada','Dor torácica em aperto, sem irradiação, iniciada há 3 dias, com piora aos esforços moderados. Solicitada investigação complementar.',43,4,26,15);
INSERT INTO `consulta` VALUES (137,'2026-07-17 11:30:00','Cancelada','Paciente não compareceu; consulta cancelada. Motivo do agendamento: pressão alta em medidas domiciliares.',69,4,26,15);
INSERT INTO `consulta` VALUES (138,'2026-07-20 08:00:00','Realizada','Paciente relata preocupação excessiva, tensão muscular e dificuldade para dormir há meses. Discutidos tratamento farmacológico e psicoterapia.',66,13,28,2);
INSERT INTO `consulta` VALUES (139,'2026-07-20 09:00:00','Realizada','Retorno. Paciente relata preocupação excessiva, tensão muscular e dificuldade para dormir há meses. Discutidos tratamento farmacológico e psicoterapia.',41,13,23,2);
INSERT INTO `consulta` VALUES (140,'2026-07-20 10:30:00','Realizada','Cefaleia holocraniana há 2 dias, sem sinais de alarme. Exame neurológico normal.',78,1,23,1);
INSERT INTO `consulta` VALUES (141,'2026-07-21 11:30:00','Realizada','Retorno. Lesões eczematosas em dobras de braços e pernas, com prurido intenso. Orientados cuidados com a pele e hidratação.',33,7,27,15);
INSERT INTO `consulta` VALUES (142,'2026-07-22 08:00:00','Realizada','Retorno. Paciente deseja orientação para perda de peso. IMC acima de 30. Discutidas mudanças de estilo de vida e acompanhamento nutricional.',75,1,28,1);
INSERT INTO `consulta` VALUES (143,'2026-07-22 11:00:00','Realizada','Humor deprimido, perda de interesse e alteração do sono há cerca de 2 meses. Sem sinais de risco no momento. Iniciado acompanhamento.',78,13,23,2);
INSERT INTO `consulta` VALUES (144,'2026-07-23 10:30:00','Realizada','Retorno. Lesões eczematosas em dobras de braços e pernas, com prurido intenso. Orientados cuidados com a pele e hidratação.',36,6,23,1);
INSERT INTO `consulta` VALUES (145,'2026-07-27 13:00:00','Realizada','Odinofagia intensa e febre há 3 dias. Amígdalas hiperemiadas com exsudato. Sem sinais de complicação.',31,6,28,1);
INSERT INTO `consulta` VALUES (146,'2026-07-28 15:30:00','Realizada','Retorno. Paciente em acompanhamento de hipertensão arterial. Refere cefaleia occipital ocasional. Nega dor torácica. Orientado(a) sobre redução de sal e atividade física.',61,4,23,1);
INSERT INTO `consulta` VALUES (147,'2026-07-29 14:30:00','Realizada','Consulta de check-up sem queixas. Exame físico normal. Solicitados exames de rotina.',32,7,26,15);
INSERT INTO `consulta` VALUES (148,'2026-07-31 09:30:00','Realizada','Retorno. Paciente em acompanhamento de hipertensão arterial. Refere cefaleia occipital ocasional. Nega dor torácica. Orientado(a) sobre redução de sal e atividade física.',42,4,26,15);
INSERT INTO `consulta` VALUES (149,'2026-08-03 09:00:00','Realizada','Retorno. Queixa de pirose pós-prandial e regurgitação. Orientadas medidas comportamentais e uso de inibidor de bomba de prótons.',79,1,28,1);
INSERT INTO `consulta` VALUES (150,'2026-08-03 11:30:00','Cancelada','Cancelada por indisponibilidade do médico. Motivo do agendamento: dor nas costas.',68,1,28,1);
INSERT INTO `consulta` VALUES (151,'2026-08-07 14:00:00','Realizada','Cefaleia holocraniana há 2 dias, sem sinais de alarme. Exame neurológico normal.',59,14,23,2);
INSERT INTO `consulta` VALUES (152,'2026-08-07 15:00:00','Realizada','Retorno. Paciente em acompanhamento de hipertensão arterial. Refere cefaleia occipital ocasional. Nega dor torácica. Orientado(a) sobre redução de sal e atividade física.',68,1,28,1);
INSERT INTO `consulta` VALUES (153,'2026-08-07 16:30:00','Cancelada','Cancelada por indisponibilidade do médico. Motivo do agendamento: controle do diabetes.',61,1,23,1);
INSERT INTO `consulta` VALUES (154,'2026-08-10 10:30:00','Realizada','Retorno. Paciente traz exames com LDL elevado. Orientada dieta com redução de gorduras saturadas e uso de estatina.',53,1,23,1);
INSERT INTO `consulta` VALUES (155,'2026-08-10 15:30:00','Cancelada','Cancelada e reagendada pelo paciente. Motivo do agendamento: chiado no peito e falta de ar.',31,6,28,1);
INSERT INTO `consulta` VALUES (156,'2026-08-11 10:00:00','Realizada','Retorno. Consulta de pré-natal. Gestação sem intercorrências, movimentos fetais presentes. Pressão arterial normal.',39,9,23,1);
INSERT INTO `consulta` VALUES (157,'2026-08-12 16:40:00','Realizada','Comedões e pápulas inflamatórias em face e dorso. Orientada rotina de higiene e iniciado tratamento tópico.',41,8,28,1);
INSERT INTO `consulta` VALUES (158,'2026-08-14 11:30:00','Realizada','Retorno. Consulta de pré-natal. Gestação sem intercorrências, movimentos fetais presentes. Pressão arterial normal.',39,9,23,2);
INSERT INTO `consulta` VALUES (159,'2026-08-14 13:00:00','Realizada','Paciente traz exames com LDL elevado. Orientada dieta com redução de gorduras saturadas e uso de estatina.',67,1,23,1);
INSERT INTO `consulta` VALUES (160,'2026-08-14 15:00:00','Realizada','Cefaleia pulsátil unilateral com fotofobia e náuseas, 3 a 4 crises por mês. Discutida profilaxia.',63,14,28,2);
INSERT INTO `consulta` VALUES (161,'2026-08-18 11:00:00','Realizada','Retorno. Paciente em acompanhamento de hipertensão arterial. Refere cefaleia occipital ocasional. Nega dor torácica. Orientado(a) sobre redução de sal e atividade física.',70,2,25,8);
INSERT INTO `consulta` VALUES (162,'2026-08-20 10:00:00','Realizada','Retorno. Paciente em acompanhamento de hipertensão arterial. Refere cefaleia occipital ocasional. Nega dor torácica. Orientado(a) sobre redução de sal e atividade física.',52,3,26,15);
INSERT INTO `consulta` VALUES (163,'2026-08-21 09:00:00','Realizada','Retorno. Paciente asmático(a) com piora do chiado após mudança de tempo. Sibilos esparsos à ausculta. Reforçado uso correto do inalador.',29,7,24,8);
INSERT INTO `consulta` VALUES (164,'2026-08-24 10:40:00','Realizada','Unhas dos hálux espessadas e amareladas há meses. Solicitado exame micológico para confirmação.',80,8,24,8);
INSERT INTO `consulta` VALUES (165,'2026-08-24 14:30:00','Realizada','Odinofagia intensa e febre há 3 dias. Amígdalas hiperemiadas com exsudato. Sem sinais de complicação.',33,6,28,1);
INSERT INTO `consulta` VALUES (166,'2026-08-25 09:30:00','Realizada','Consulta de rotina, sem queixas. Exame físico e especular sem alterações. Coletada citologia oncótica.',45,9,23,1);
INSERT INTO `consulta` VALUES (167,'2026-08-26 13:20:00','Realizada','Dor em ombro ao elevar o braço, com piora noturna. Teste de Neer positivo.',53,11,24,8);
INSERT INTO `consulta` VALUES (168,'2026-08-27 09:30:00','Realizada','Cefaleia pulsátil unilateral com fotofobia e náuseas, 3 a 4 crises por mês. Discutida profilaxia.',80,14,24,8);
INSERT INTO `consulta` VALUES (169,'2026-08-28 08:00:00','Cancelada','Cancelada por indisponibilidade do médico. Motivo do agendamento: ardência ao urinar.',41,9,23,2);
INSERT INTO `consulta` VALUES (170,'2026-08-28 08:30:00','Realizada','Consulta de check-up sem queixas. Exame físico normal. Solicitados exames de rotina.',35,7,25,8);
INSERT INTO `consulta` VALUES (171,'2026-08-28 15:30:00','Realizada','Cefaleia holocraniana há 2 dias, sem sinais de alarme. Exame neurológico normal.',66,14,23,2);
INSERT INTO `consulta` VALUES (172,'2026-08-31 08:00:00','Realizada','Nódulo eritematoso, quente e flutuante em membro inferior. Indicada drenagem.',67,1,23,1);
INSERT INTO `consulta` VALUES (173,'2026-08-31 08:00:00','Cancelada','Paciente não compareceu; consulta cancelada. Motivo do agendamento: acompanhamento pré-natal.',40,10,27,15);
INSERT INTO `consulta` VALUES (174,'2026-09-01 08:00:00','Realizada','Corrimento vaginal com odor e prurido há 1 semana. Exame especular compatível com vaginose.',54,9,23,1);
INSERT INTO `consulta` VALUES (175,'2026-09-01 13:00:00','Realizada','Entorse de tornozelo durante atividade esportiva. Edema e dor à palpação do ligamento talofibular anterior.',52,11,27,15);
INSERT INTO `consulta` VALUES (176,'2026-09-02 09:30:00','Realizada','Paciente traz exames com LDL elevado. Orientada dieta com redução de gorduras saturadas e uso de estatina.',62,1,23,1);
INSERT INTO `consulta` VALUES (177,'2026-09-02 16:20:00','Realizada','Comedões e pápulas inflamatórias em face e dorso. Orientada rotina de higiene e iniciado tratamento tópico.',47,8,23,1);
INSERT INTO `consulta` VALUES (178,'2026-09-03 10:30:00','Realizada','Dor lombar há 5 dias após esforço físico, sem irradiação para membros inferiores. Contratura paravertebral à palpação.',47,3,27,15);
INSERT INTO `consulta` VALUES (179,'2026-09-09 08:30:00','Realizada','Retorno. Paciente em acompanhamento de hipertensão arterial. Refere cefaleia occipital ocasional. Nega dor torácica. Orientado(a) sobre redução de sal e atividade física.',70,5,25,8);
INSERT INTO `consulta` VALUES (180,'2026-09-09 15:40:00','Realizada','Dor em ombro ao elevar o braço, com piora noturna. Teste de Neer positivo.',71,11,24,8);
INSERT INTO `consulta` VALUES (181,'2026-09-09 16:20:00','Realizada','Retorno. Comedões e pápulas inflamatórias em face e dorso. Orientada rotina de higiene e iniciado tratamento tópico.',41,8,28,1);
INSERT INTO `consulta` VALUES (182,'2026-09-11 08:30:00','Realizada','Retorno. Paciente asmático(a) com piora do chiado após mudança de tempo. Sibilos esparsos à ausculta. Reforçado uso correto do inalador.',30,7,25,8);
INSERT INTO `consulta` VALUES (183,'2026-09-14 13:30:00','Realizada','Retorno. Paciente asmático(a) com piora do chiado após mudança de tempo. Sibilos esparsos à ausculta. Reforçado uso correto do inalador.',29,6,23,1);
INSERT INTO `consulta` VALUES (184,'2026-09-15 08:30:00','Realizada','Dor lombar há 5 dias após esforço físico, sem irradiação para membros inferiores. Contratura paravertebral à palpação.',70,2,24,8);
INSERT INTO `consulta` VALUES (185,'2026-09-16 08:30:00','Realizada','Paciente traz exames com LDL elevado. Orientada dieta com redução de gorduras saturadas e uso de estatina.',75,1,23,1);
INSERT INTO `consulta` VALUES (186,'2026-09-16 14:40:00','Cancelada','Paciente não compareceu; consulta cancelada. Motivo do agendamento: espinhas no rosto.',65,8,28,1);
INSERT INTO `consulta` VALUES (187,'2026-09-17 13:30:00','Realizada','Paciente deseja orientação para perda de peso. IMC acima de 30. Discutidas mudanças de estilo de vida e acompanhamento nutricional.',51,15,23,2);
INSERT INTO `consulta` VALUES (188,'2026-09-18 08:00:00','Realizada','Hiperemia conjuntival bilateral com secreção. Acuidade visual preservada. Orientada higiene ocular com soro fisiológico.',38,7,24,8);
INSERT INTO `consulta` VALUES (189,'2026-09-18 09:30:00','Realizada','Lesões eczematosas em dobras de braços e pernas, com prurido intenso. Orientados cuidados com a pele e hidratação.',32,7,24,8);
INSERT INTO `consulta` VALUES (190,'2026-09-23 13:40:00','Realizada','Dor em ombro ao elevar o braço, com piora noturna. Teste de Neer positivo.',66,11,25,8);
INSERT INTO `consulta` VALUES (191,'2026-09-24 11:00:00','Realizada','Paciente deseja orientação para perda de peso. IMC acima de 30. Discutidas mudanças de estilo de vida e acompanhamento nutricional.',49,3,27,15);
INSERT INTO `consulta` VALUES (192,'2026-09-25 09:00:00','Realizada','Dor torácica em aperto, sem irradiação, iniciada há 3 dias, com piora aos esforços moderados. Solicitada investigação complementar.',52,4,26,15);
INSERT INTO `consulta` VALUES (193,'2026-09-25 11:30:00','Realizada','Retorno. Consulta de pré-natal. Gestação sem intercorrências, movimentos fetais presentes. Pressão arterial normal.',40,9,28,2);
INSERT INTO `consulta` VALUES (194,'2026-09-28 08:00:00','Cancelada','Cancelada a pedido do paciente. Motivo do agendamento: acompanhamento pré-natal.',40,10,26,15);
INSERT INTO `consulta` VALUES (195,'2026-09-30 08:30:00','Realizada','Paciente traz exames com LDL elevado. Orientada dieta com redução de gorduras saturadas e uso de estatina.',51,1,23,1);
INSERT INTO `consulta` VALUES (196,'2026-10-01 09:00:00','Realizada','Paciente em acompanhamento de hipertensão arterial. Refere cefaleia occipital ocasional. Nega dor torácica. Orientado(a) sobre redução de sal e atividade física.',69,3,27,15);
INSERT INTO `consulta` VALUES (197,'2026-10-02 09:30:00','Realizada','Dor torácica em aperto, sem irradiação, iniciada há 3 dias, com piora aos esforços moderados. Solicitada investigação complementar.',47,4,26,15);
INSERT INTO `consulta` VALUES (198,'2026-10-05 09:40:00','Realizada','Unhas dos hálux espessadas e amareladas há meses. Solicitado exame micológico para confirmação.',69,8,24,8);
INSERT INTO `consulta` VALUES (199,'2026-10-05 10:00:00','Realizada','Consulta de check-up sem queixas. Exame físico normal. Solicitados exames de rotina.',54,1,23,1);
INSERT INTO `consulta` VALUES (200,'2026-10-06 08:30:00','Realizada','Disúria e polaciúria há 2 dias, sem febre. Punho-percussão lombar negativa.',61,9,23,1);
INSERT INTO `consulta` VALUES (201,'2026-10-07 10:30:00','Realizada','Retorno. Queixa de pirose pós-prandial e regurgitação. Orientadas medidas comportamentais e uso de inibidor de bomba de prótons.',79,1,28,1);
INSERT INTO `consulta` VALUES (202,'2026-10-07 15:40:00','Realizada','Unhas dos hálux espessadas e amareladas há meses. Solicitado exame micológico para confirmação.',41,8,28,1);
INSERT INTO `consulta` VALUES (203,'2026-10-08 09:00:00','Cancelada','Cancelada a pedido do paciente. Motivo do agendamento: acompanhamento de epilepsia.',42,14,24,8);
INSERT INTO `consulta` VALUES (204,'2026-10-13 11:00:00','Realizada','Retorno. Paciente asmático(a) com piora do chiado após mudança de tempo. Sibilos esparsos à ausculta. Reforçado uso correto do inalador.',31,7,27,15);
INSERT INTO `consulta` VALUES (205,'2026-10-14 10:00:00','Realizada','Humor deprimido, perda de interesse e alteração do sono há cerca de 2 meses. Sem sinais de risco no momento. Iniciado acompanhamento.',64,13,28,2);
INSERT INTO `consulta` VALUES (206,'2026-10-15 10:30:00','Realizada','Paciente diabético(a) em uso de metformina. Refere boa adesão à medicação, porém dieta irregular. Sem poliúria ou polidipsia no momento.',47,3,26,15);
INSERT INTO `consulta` VALUES (207,'2026-10-15 11:30:00','Realizada','Retorno. Paciente asmático(a) com piora do chiado após mudança de tempo. Sibilos esparsos à ausculta. Reforçado uso correto do inalador.',31,6,28,1);
INSERT INTO `consulta` VALUES (208,'2026-10-15 15:00:00','Realizada','Perda de peso não intencional, tremores finos e palpitações. Solicitada dosagem hormonal para investigação.',60,2,24,8);
INSERT INTO `consulta` VALUES (209,'2026-10-16 08:30:00','Realizada','Disúria e polaciúria há 2 dias, sem febre. Punho-percussão lombar negativa.',64,1,23,1);
INSERT INTO `consulta` VALUES (210,'2026-10-19 09:00:00','Realizada','Retorno. Paciente relata preocupação excessiva, tensão muscular e dificuldade para dormir há meses. Discutidos tratamento farmacológico e psicoterapia.',59,13,28,2);
INSERT INTO `consulta` VALUES (211,'2026-10-19 16:00:00','Realizada','Odinofagia intensa e febre há 3 dias. Amígdalas hiperemiadas com exsudato. Sem sinais de complicação.',65,3,26,15);
INSERT INTO `consulta` VALUES (212,'2026-10-19 16:30:00','Realizada','Diarreia líquida, cerca de 5 episódios por dia, com vômitos desde ontem. Mucosas levemente secas. Orientada hidratação oral.',29,6,23,1);
INSERT INTO `consulta` VALUES (213,'2026-10-20 16:00:00','Realizada','Dor lombar há 5 dias após esforço físico, sem irradiação para membros inferiores. Contratura paravertebral à palpação.',76,11,27,15);
INSERT INTO `consulta` VALUES (214,'2026-10-21 15:00:00','Realizada','Unhas dos hálux espessadas e amareladas há meses. Solicitado exame micológico para confirmação.',68,8,28,1);
INSERT INTO `consulta` VALUES (215,'2026-10-22 09:30:00','Realizada','Retorno. Paciente diabético(a) em uso de metformina. Refere boa adesão à medicação, porém dieta irregular. Sem poliúria ou polidipsia no momento.',71,3,27,15);
INSERT INTO `consulta` VALUES (216,'2026-10-27 16:40:00','Realizada','Entorse de tornozelo durante atividade esportiva. Edema e dor à palpação do ligamento talofibular anterior.',69,11,27,15);
INSERT INTO `consulta` VALUES (217,'2026-10-29 11:30:00','Realizada','Ferimento corto-contuso de cerca de 3 cm, bordas regulares, sem sinais de infecção. Realizada sutura.',77,3,26,15);
INSERT INTO `consulta` VALUES (218,'2026-10-29 13:30:00','Realizada','Retorno. Paciente traz exames com LDL elevado. Orientada dieta com redução de gorduras saturadas e uso de estatina.',53,2,25,8);
INSERT INTO `consulta` VALUES (219,'2026-10-29 15:00:00','Realizada','Retorno. Consulta de pré-natal. Gestação sem intercorrências, movimentos fetais presentes. Pressão arterial normal.',39,10,27,15);
INSERT INTO `consulta` VALUES (220,'2026-10-30 08:30:00','Realizada','Quadro de coriza, tosse seca e febre baixa há 2 dias. Orofaringe levemente hiperemiada. Ausculta pulmonar sem alterações.',32,7,25,8);
INSERT INTO `consulta` VALUES (221,'2026-10-30 11:30:00','Realizada','Paciente em acompanhamento de hipertensão arterial. Refere cefaleia occipital ocasional. Nega dor torácica. Orientado(a) sobre redução de sal e atividade física.',63,1,23,1);
INSERT INTO `consulta` VALUES (222,'2026-10-30 13:30:00','Realizada','Paciente com epilepsia em seguimento. Última crise há 4 meses. Mantida medicação.',74,14,23,2);
INSERT INTO `consulta` VALUES (223,'2026-10-30 14:30:00','Cancelada','Paciente não compareceu; consulta cancelada. Motivo do agendamento: dor de cabeça.',44,14,28,2);
INSERT INTO `consulta` VALUES (224,'2026-11-05 08:30:00','Realizada','Cefaleia holocraniana há 2 dias, sem sinais de alarme. Exame neurológico normal.',55,14,25,8);
INSERT INTO `consulta` VALUES (225,'2026-11-05 13:00:00','Cancelada','Cancelada e reagendada pelo paciente. Motivo do agendamento: cansaço e ganho de peso.',51,15,23,2);
INSERT INTO `consulta` VALUES (226,'2026-11-05 16:30:00','Realizada','Paciente diabético(a) em uso de metformina. Refere boa adesão à medicação, porém dieta irregular. Sem poliúria ou polidipsia no momento.',61,15,23,2);
INSERT INTO `consulta` VALUES (227,'2026-11-09 08:30:00','Realizada','Paciente em acompanhamento de hipertensão arterial. Refere cefaleia occipital ocasional. Nega dor torácica. Orientado(a) sobre redução de sal e atividade física.',3,1,23,1);
INSERT INTO `consulta` VALUES (228,'2026-11-10 15:40:00','Realizada','Dor em ombro ao elevar o braço, com piora noturna. Teste de Neer positivo.',63,11,27,15);
INSERT INTO `consulta` VALUES (229,'2026-11-10 16:30:00','Realizada','Dor torácica em aperto, sem irradiação, iniciada há 3 dias, com piora aos esforços moderados. Solicitada investigação complementar.',75,4,23,1);
INSERT INTO `consulta` VALUES (230,'2026-11-11 10:00:00','Realizada','Paciente relata preocupação excessiva, tensão muscular e dificuldade para dormir há meses. Discutidos tratamento farmacológico e psicoterapia.',50,13,28,2);
INSERT INTO `consulta` VALUES (231,'2026-11-11 15:00:00','Realizada','Unhas dos hálux espessadas e amareladas há meses. Solicitado exame micológico para confirmação.',64,8,23,1);
INSERT INTO `consulta` VALUES (232,'2026-11-12 08:30:00','Realizada','Retorno. Cefaleia holocraniana há 2 dias, sem sinais de alarme. Exame neurológico normal.',55,14,25,8);
INSERT INTO `consulta` VALUES (233,'2026-11-12 16:30:00','Realizada','Retorno. Paciente deseja orientação para perda de peso. IMC acima de 30. Discutidas mudanças de estilo de vida e acompanhamento nutricional.',45,2,24,8);
INSERT INTO `consulta` VALUES (234,'2026-11-13 09:30:00','Realizada','Corrimento vaginal com odor e prurido há 1 semana. Exame especular compatível com vaginose.',68,9,28,2);
INSERT INTO `consulta` VALUES (235,'2026-11-13 15:00:00','Realizada','Cefaleia holocraniana há 2 dias, sem sinais de alarme. Exame neurológico normal.',75,14,23,2);
INSERT INTO `consulta` VALUES (236,'2026-11-16 09:00:00','Realizada','Corrimento vaginal com odor e prurido há 1 semana. Exame especular compatível com vaginose.',60,10,26,15);
INSERT INTO `consulta` VALUES (237,'2026-11-17 11:00:00','Realizada','Cefaleia holocraniana há 2 dias, sem sinais de alarme. Exame neurológico normal.',50,2,25,8);
INSERT INTO `consulta` VALUES (238,'2026-11-17 13:20:00','Cancelada','Cancelada e reagendada pelo paciente. Motivo do agendamento: dor no ombro.',58,11,26,15);
INSERT INTO `consulta` VALUES (239,'2026-11-18 15:00:00','Realizada','Dor em ombro ao elevar o braço, com piora noturna. Teste de Neer positivo.',42,11,25,8);
INSERT INTO `consulta` VALUES (240,'2026-11-19 11:30:00','Realizada','Retorno. Paciente asmático(a) com piora do chiado após mudança de tempo. Sibilos esparsos à ausculta. Reforçado uso correto do inalador.',29,6,23,1);
INSERT INTO `consulta` VALUES (241,'2026-11-23 10:00:00','Realizada','Unhas dos hálux espessadas e amareladas há meses. Solicitado exame micológico para confirmação.',55,8,25,8);
INSERT INTO `consulta` VALUES (242,'2026-11-23 15:30:00','Realizada','Consulta de check-up sem queixas. Exame físico normal. Solicitados exames de rotina.',57,3,27,15);
INSERT INTO `consulta` VALUES (243,'2026-11-24 14:00:00','Realizada','Dor em ombro ao elevar o braço, com piora noturna. Teste de Neer positivo.',60,11,26,15);
INSERT INTO `consulta` VALUES (244,'2026-11-24 16:40:00','Cancelada','Cancelada por indisponibilidade do médico. Motivo do agendamento: dor no ombro.',54,11,27,15);
INSERT INTO `consulta` VALUES (245,'2026-11-25 08:30:00','Realizada','Paciente refere episódios de palpitação e cansaço aos esforços. Ritmo cardíaco irregular ao exame. Discutido risco tromboembólico e anticoagulação.',48,5,24,8);
INSERT INTO `consulta` VALUES (246,'2026-11-27 10:30:00','Realizada','Dor torácica em aperto, sem irradiação, iniciada há 3 dias, com piora aos esforços moderados. Solicitada investigação complementar.',73,4,26,15);
INSERT INTO `consulta` VALUES (247,'2026-11-27 10:30:00','Cancelada','Cancelada a pedido do paciente. Motivo do agendamento: dificuldade para perder peso.',72,1,23,1);
INSERT INTO `consulta` VALUES (248,'2026-11-30 09:40:00','Realizada','Comedões e pápulas inflamatórias em face e dorso. Orientada rotina de higiene e iniciado tratamento tópico.',50,8,24,8);
INSERT INTO `consulta` VALUES (249,'2026-12-01 08:30:00','Cancelada','Cancelada e reagendada pelo paciente. Motivo do agendamento: consulta ginecológica de rotina.',21,9,28,1);
INSERT INTO `consulta` VALUES (250,'2026-12-02 10:00:00','Realizada','Dor torácica em aperto, sem irradiação, iniciada há 3 dias, com piora aos esforços moderados. Solicitada investigação complementar.',50,5,24,8);
INSERT INTO `consulta` VALUES (251,'2026-12-02 14:40:00','Realizada','Comedões e pápulas inflamatórias em face e dorso. Orientada rotina de higiene e iniciado tratamento tópico.',68,8,23,1);
INSERT INTO `consulta` VALUES (252,'2026-12-02 16:00:00','Realizada','Diarreia líquida, cerca de 5 episódios por dia, com vômitos desde ontem. Mucosas levemente secas. Orientada hidratação oral.',30,7,27,15);
INSERT INTO `consulta` VALUES (253,'2026-12-03 11:00:00','Realizada','Cefaleia holocraniana há 2 dias, sem sinais de alarme. Exame neurológico normal.',71,3,27,15);
INSERT INTO `consulta` VALUES (254,'2026-12-04 10:00:00','Agendada','Consulta agendada. Motivo informado no agendamento: palpitações.',48,4,26,15);
INSERT INTO `consulta` VALUES (255,'2026-12-04 11:00:00','Agendada','Consulta agendada. Motivo informado no agendamento: corte na pele.',46,1,23,1);
INSERT INTO `consulta` VALUES (256,'2026-12-04 11:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: chiado no peito e falta de ar.',30,7,24,8);
INSERT INTO `consulta` VALUES (257,'2026-12-07 15:00:00','Agendada','Consulta agendada. Motivo informado no agendamento: coceira e manchas na pele.',33,6,23,1);
INSERT INTO `consulta` VALUES (258,'2026-12-08 08:00:00','Agendada','Consulta agendada. Motivo informado no agendamento: chiado no peito e falta de ar.',31,7,27,15);
INSERT INTO `consulta` VALUES (259,'2026-12-09 16:40:00','Agendada','Consulta agendada. Motivo informado no agendamento: torção no tornozelo.',74,11,25,8);
INSERT INTO `consulta` VALUES (260,'2026-12-10 10:00:00','Agendada','Consulta agendada. Motivo informado no agendamento: febre, coriza e dor de garganta.',60,3,26,15);
INSERT INTO `consulta` VALUES (261,'2026-12-10 10:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: dor de cabeça forte.',70,14,25,8);
INSERT INTO `consulta` VALUES (262,'2026-12-10 15:00:00','Agendada','Consulta agendada. Motivo informado no agendamento: controle do diabetes.',71,2,25,8);
INSERT INTO `consulta` VALUES (263,'2026-12-11 11:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: coceira e manchas na pele.',32,7,24,8);
INSERT INTO `consulta` VALUES (264,'2026-12-14 13:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: chiado no peito e falta de ar.',31,6,23,1);
INSERT INTO `consulta` VALUES (265,'2026-12-15 08:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: corrimento vaginal.',78,9,23,1);
INSERT INTO `consulta` VALUES (266,'2026-12-16 16:00:00','Agendada','Consulta agendada. Motivo informado no agendamento: dor no ombro.',21,11,25,8);
INSERT INTO `consulta` VALUES (267,'2026-12-17 11:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: pressão alta em medidas domiciliares.',63,3,27,15);
INSERT INTO `consulta` VALUES (268,'2026-12-17 15:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: consulta ginecológica de rotina.',21,10,27,15);
INSERT INTO `consulta` VALUES (269,'2026-12-18 10:00:00','Agendada','Consulta agendada. Motivo informado no agendamento: acompanhamento cardiológico.',43,4,26,15);
INSERT INTO `consulta` VALUES (270,'2026-12-21 08:00:00','Cancelada','Cancelada por indisponibilidade do médico. Motivo do agendamento: check-up.',75,1,23,1);
INSERT INTO `consulta` VALUES (271,'2026-12-21 08:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: corrimento vaginal.',61,10,27,15);
INSERT INTO `consulta` VALUES (272,'2026-12-21 09:00:00','Agendada','Consulta agendada. Motivo informado no agendamento: acompanhamento pré-natal.',40,10,27,15);
INSERT INTO `consulta` VALUES (273,'2026-12-22 16:40:00','Agendada','Consulta agendada. Motivo informado no agendamento: dor no ombro.',69,11,26,15);
INSERT INTO `consulta` VALUES (274,'2026-12-23 09:00:00','Agendada','Consulta agendada. Motivo informado no agendamento: palpitações.',48,5,25,8);
INSERT INTO `consulta` VALUES (275,'2026-12-23 09:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: acompanhamento cardiológico.',70,5,25,8);
INSERT INTO `consulta` VALUES (276,'2026-12-30 09:30:00','Cancelada','Cancelada a pedido do paciente. Motivo do agendamento: pressão alta em medidas domiciliares.',56,5,24,8);
INSERT INTO `consulta` VALUES (277,'2026-12-30 14:40:00','Agendada','Consulta agendada. Motivo informado no agendamento: espinhas no rosto.',75,8,23,1);
INSERT INTO `consulta` VALUES (278,'2026-12-31 08:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: dor de garganta e febre.',33,6,23,1);
INSERT INTO `consulta` VALUES (279,'2026-12-31 11:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: dor de cabeça forte.',48,14,25,8);
INSERT INTO `consulta` VALUES (280,'2027-01-05 10:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: azia e queimação.',79,2,24,8);
INSERT INTO `consulta` VALUES (281,'2027-01-06 10:00:00','Agendada','Consulta agendada. Motivo informado no agendamento: colesterol alto em exame.',53,5,24,8);
INSERT INTO `consulta` VALUES (282,'2027-01-06 11:00:00','Agendada','Consulta agendada. Motivo informado no agendamento: dor de garganta e febre.',61,1,28,1);
INSERT INTO `consulta` VALUES (283,'2027-01-06 13:40:00','Agendada','Consulta agendada. Motivo informado no agendamento: dor nas costas.',80,11,24,8);
INSERT INTO `consulta` VALUES (284,'2027-01-07 16:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: acompanhamento pré-natal.',40,10,27,15);
INSERT INTO `consulta` VALUES (285,'2027-01-08 09:00:00','Agendada','Consulta agendada. Motivo informado no agendamento: colesterol alto em exame.',62,4,27,15);
INSERT INTO `consulta` VALUES (286,'2027-01-08 10:00:00','Agendada','Consulta agendada. Motivo informado no agendamento: consulta ginecológica de rotina.',41,9,28,2);
INSERT INTO `consulta` VALUES (287,'2027-01-08 10:00:00','Agendada','Consulta agendada. Motivo informado no agendamento: dor de garganta e febre.',46,1,28,1);
INSERT INTO `consulta` VALUES (288,'2027-01-08 10:00:00','Agendada','Consulta agendada. Motivo informado no agendamento: dor no peito.',77,4,27,15);
INSERT INTO `consulta` VALUES (289,'2027-01-08 11:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: check-up.',61,1,28,1);
INSERT INTO `consulta` VALUES (290,'2027-01-12 11:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: dor de cabeça.',39,2,25,8);
INSERT INTO `consulta` VALUES (291,'2027-01-12 14:20:00','Cancelada','Paciente não compareceu; consulta cancelada. Motivo do agendamento: dor nas costas.',76,11,27,15);
INSERT INTO `consulta` VALUES (292,'2027-01-13 10:00:00','Agendada','Consulta agendada. Motivo informado no agendamento: ansiedade e dificuldade para dormir.',61,13,23,2);
INSERT INTO `consulta` VALUES (293,'2027-01-14 16:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: ardência ao urinar.',21,10,27,15);
INSERT INTO `consulta` VALUES (294,'2027-01-19 09:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: corte na pele.',74,2,25,8);
INSERT INTO `consulta` VALUES (295,'2027-01-20 13:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: chiado no peito e falta de ar.',29,7,27,15);
INSERT INTO `consulta` VALUES (296,'2027-01-21 15:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: corrimento vaginal.',64,10,27,15);
INSERT INTO `consulta` VALUES (297,'2027-01-26 16:40:00','Agendada','Consulta agendada. Motivo informado no agendamento: dor no ombro.',3,11,27,15);
INSERT INTO `consulta` VALUES (298,'2027-01-28 10:00:00','Agendada','Consulta agendada. Motivo informado no agendamento: dor de cabeça.',53,14,24,8);
INSERT INTO `consulta` VALUES (299,'2027-01-28 13:30:00','Agendada','Consulta agendada. Motivo informado no agendamento: controle do diabetes.',46,15,28,2);
INSERT INTO `consulta` VALUES (300,'2027-01-28 14:00:00','Agendada','Consulta agendada. Motivo informado no agendamento: colesterol alto em exame.',56,2,25,8);
/*!40000 ALTER TABLE `consulta` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `consultaCid` (
  `idconsultaCid` int(11) NOT NULL AUTO_INCREMENT,
  `consulta_idconsulta` int(11) NOT NULL,
  `cid_idcid` int(11) NOT NULL,
  `tipoDiagnostico` enum('Principal','Secundário') NOT NULL,
  `situacao` enum('Suspeito','Confirmado','Descartado') NOT NULL,
  `observacao` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`idconsultaCid`),
  UNIQUE KEY `idconsultaCid_UNIQUE` (`idconsultaCid`),
  KEY `fk_consultaCid_consulta1_idx` (`consulta_idconsulta`),
  KEY `fk_consultaCid_cid1_idx` (`cid_idcid`),
  CONSTRAINT `fk_consultaCid_cid1` FOREIGN KEY (`cid_idcid`) REFERENCES `cid` (`idcid`) ON UPDATE CASCADE,
  CONSTRAINT `fk_consultaCid_consulta1` FOREIGN KEY (`consulta_idconsulta`) REFERENCES `consulta` (`idconsulta`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=266 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Diagnósticos (CID) atribuídos em cada consulta.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `consultaCid` WRITE;
/*!40000 ALTER TABLE `consultaCid` DISABLE KEYS */;
INSERT INTO `consultaCid` VALUES (1,1,14,'Principal','Suspeito','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (2,1,32,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (3,3,11,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (4,4,1,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (5,5,20,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (6,5,29,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (7,6,1,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (8,7,13,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (9,8,29,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (10,9,11,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (11,10,34,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (12,10,1,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (13,11,25,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (14,11,6,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (15,12,19,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (16,14,19,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (17,14,29,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (18,15,4,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (19,15,1,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (20,16,25,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (21,17,5,'Principal','Confirmado','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (22,19,9,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (23,19,11,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (24,20,26,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (25,21,11,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (26,22,21,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (27,22,29,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (28,23,1,'Principal','Confirmado','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (29,24,34,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (30,25,27,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (31,26,14,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (32,27,34,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (33,27,29,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (34,28,22,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (35,29,24,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (36,30,11,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (37,32,9,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (38,33,18,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (39,34,30,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (40,34,7,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (41,35,15,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (42,36,30,'Principal','Confirmado','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (43,37,22,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (44,38,9,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (45,39,14,'Principal','Confirmado','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (46,40,12,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (47,41,21,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (48,42,28,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (49,43,23,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (50,44,29,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (51,45,4,'Principal','Suspeito',NULL);
INSERT INTO `consultaCid` VALUES (52,46,34,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (53,47,26,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (54,48,16,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (55,49,9,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (56,50,12,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (57,51,12,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (58,52,18,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (59,53,1,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (60,55,32,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (61,56,22,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (62,57,5,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (63,57,6,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (64,58,3,'Principal','Confirmado','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (65,59,27,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (66,61,26,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (67,61,2,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (68,63,1,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (69,64,16,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (70,66,7,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (71,67,34,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (72,67,1,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (73,68,18,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (74,69,24,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (75,69,33,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (76,70,15,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (77,71,11,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (78,72,13,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (79,75,12,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (80,77,11,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (81,78,15,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (82,79,14,'Principal','Confirmado','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (83,80,26,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (84,81,15,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (85,82,11,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (86,83,2,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (87,84,20,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (88,85,6,'Principal','Confirmado','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (89,86,19,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (90,87,15,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (91,87,5,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (92,88,6,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (93,89,18,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (94,90,21,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (95,91,29,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (96,92,9,'Principal','Confirmado','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (97,93,34,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (98,94,18,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (99,95,24,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (100,95,1,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (101,96,12,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (102,98,29,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (103,99,17,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (104,100,15,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (105,100,7,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (106,101,16,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (107,102,9,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (108,103,1,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (109,104,14,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (110,105,7,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (111,106,15,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (112,107,6,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (113,108,16,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (114,108,5,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (115,109,29,'Principal','Suspeito','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (116,110,16,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (117,110,1,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (118,111,25,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (119,112,29,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (120,113,18,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (121,114,5,'Principal','Suspeito','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (122,115,35,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (123,116,8,'Principal','Suspeito','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (124,116,1,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (125,117,5,'Principal','Suspeito','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (126,118,34,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (127,119,18,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (128,120,25,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (129,120,29,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (130,122,5,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (131,123,12,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (132,124,26,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (133,125,15,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (134,126,6,'Principal','Suspeito','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (135,127,1,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (136,131,22,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (137,133,24,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (138,134,26,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (139,135,22,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (140,136,4,'Principal','Suspeito',NULL);
INSERT INTO `consultaCid` VALUES (141,138,29,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (142,139,29,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (143,140,34,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (144,141,14,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (145,142,9,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (146,143,30,'Principal','Suspeito','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (147,144,14,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (148,145,12,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (149,146,1,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (150,147,35,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (151,147,14,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (152,148,1,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (153,149,18,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (154,151,34,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (155,152,1,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (156,152,24,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (157,154,5,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (158,156,22,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (159,157,15,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (160,157,29,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (161,158,22,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (162,159,5,'Principal','Suspeito','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (163,160,32,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (164,160,30,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (165,161,1,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (166,162,1,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (167,163,11,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (168,164,16,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (169,165,12,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (170,166,21,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (171,167,25,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (172,167,5,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (173,168,32,'Principal','Confirmado','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (174,170,35,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (175,171,34,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (176,172,28,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (177,174,20,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (178,174,7,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (179,175,26,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (180,176,5,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (181,177,15,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (182,178,23,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (183,178,6,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (184,179,1,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (185,180,25,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (186,181,15,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (187,181,29,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (188,182,11,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (189,183,11,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (190,184,23,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (191,185,5,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (192,185,9,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (193,187,9,'Principal','Suspeito','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (194,187,7,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (195,188,17,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (196,189,14,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (197,190,25,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (198,190,29,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (199,191,9,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (200,191,2,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (201,192,4,'Principal','Suspeito',NULL);
INSERT INTO `consultaCid` VALUES (202,193,22,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (203,195,5,'Principal','Suspeito','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (204,195,7,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (205,196,1,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (206,197,4,'Principal','Suspeito',NULL);
INSERT INTO `consultaCid` VALUES (207,198,16,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (208,199,35,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (209,200,19,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (210,201,18,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (211,202,16,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (212,204,11,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (213,205,30,'Principal','Suspeito','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (214,206,6,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (215,207,11,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (216,208,8,'Principal','Confirmado','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (217,208,7,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (218,209,19,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (219,210,29,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (220,211,12,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (221,212,13,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (222,213,23,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (223,214,16,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (224,214,24,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (225,215,6,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (226,216,26,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (227,217,27,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (228,218,5,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (229,219,22,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (230,220,10,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (231,221,1,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (232,221,30,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (233,222,33,'Principal','Suspeito','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (234,224,34,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (235,226,6,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (236,226,7,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (237,227,1,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (238,228,25,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (239,229,4,'Principal','Suspeito',NULL);
INSERT INTO `consultaCid` VALUES (240,229,5,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (241,230,29,'Principal','Confirmado','Primeiro registro do diagnóstico.');
INSERT INTO `consultaCid` VALUES (242,231,16,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (243,232,34,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (244,232,29,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (245,233,9,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (246,234,20,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (247,235,34,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (248,236,20,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (249,237,34,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (250,237,5,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (251,239,25,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (252,239,24,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (253,240,11,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (254,241,16,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (255,242,35,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (256,243,25,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (257,245,2,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (258,246,4,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (259,248,15,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (260,250,4,'Principal','Suspeito',NULL);
INSERT INTO `consultaCid` VALUES (261,250,29,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (262,251,15,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (263,251,1,'Secundário','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (264,252,13,'Principal','Confirmado',NULL);
INSERT INTO `consultaCid` VALUES (265,253,34,'Principal','Confirmado',NULL);
/*!40000 ALTER TABLE `consultaCid` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `consultaProcedimento` (
  `idconsultaProcedimento` int(11) NOT NULL AUTO_INCREMENT,
  `consulta_idconsulta` int(11) NOT NULL,
  `procedimento_idprocedimento` int(11) NOT NULL,
  `executor_idpessoa` int(11) NOT NULL COMMENT 'Profissional que realizou o procedimento.',
  `sala_idsala` int(11) DEFAULT NULL,
  `dataHora` datetime NOT NULL,
  `quantidade` tinyint(4) NOT NULL DEFAULT 1,
  `valorCobrado` decimal(10,2) NOT NULL,
  `observacao` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`idconsultaProcedimento`),
  UNIQUE KEY `idconsultaProcedimento_UNIQUE` (`idconsultaProcedimento`),
  KEY `fk_consultaProcedimento_consulta1_idx` (`consulta_idconsulta`),
  KEY `fk_consultaProcedimento_procedimento1_idx` (`procedimento_idprocedimento`),
  KEY `fk_consultaProcedimento_pessoa1_idx` (`executor_idpessoa`),
  KEY `fk_consultaProcedimento_sala1_idx` (`sala_idsala`),
  CONSTRAINT `fk_consultaProcedimento_consulta1` FOREIGN KEY (`consulta_idconsulta`) REFERENCES `consulta` (`idconsulta`) ON UPDATE CASCADE,
  CONSTRAINT `fk_consultaProcedimento_pessoa1` FOREIGN KEY (`executor_idpessoa`) REFERENCES `pessoa` (`idpessoa`) ON UPDATE CASCADE,
  CONSTRAINT `fk_consultaProcedimento_procedimento1` FOREIGN KEY (`procedimento_idprocedimento`) REFERENCES `procedimento` (`idprocedimento`) ON UPDATE CASCADE,
  CONSTRAINT `fk_consultaProcedimento_sala1` FOREIGN KEY (`sala_idsala`) REFERENCES `sala` (`idsala`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=37 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Procedimentos executados em uma consulta.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `consultaProcedimento` WRITE;
/*!40000 ALTER TABLE `consultaProcedimento` DISABLE KEYS */;
INSERT INTO `consultaProcedimento` VALUES (1,3,6,20,20,'2026-01-06 11:48:00',1,24.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (2,10,5,17,6,'2026-01-16 16:01:00',1,35.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (3,21,6,17,6,'2026-02-05 11:17:00',1,24.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (4,25,2,3,20,'2026-02-09 13:45:00',1,108.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (5,25,1,20,20,'2026-02-09 14:00:00',1,36.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (6,30,6,21,20,'2026-02-11 16:23:00',1,40.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (7,42,4,3,20,'2026-03-02 15:03:00',1,150.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (8,42,1,21,20,'2026-03-02 14:46:00',1,36.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (9,43,5,20,20,'2026-03-03 13:46:00',1,21.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (10,47,8,11,20,'2026-03-10 15:58:00',1,90.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (11,59,2,3,20,'2026-03-23 15:39:00',1,108.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (12,59,1,20,20,'2026-03-23 15:39:00',1,36.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (13,61,8,11,13,'2026-03-25 15:16:00',1,90.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (14,67,5,21,20,'2026-04-06 13:27:00',1,21.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (15,71,6,17,6,'2026-04-13 13:28:00',1,24.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (16,77,6,18,13,'2026-04-17 11:27:00',1,40.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (17,80,8,11,13,'2026-04-22 13:50:00',1,150.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (18,82,6,17,6,'2026-04-23 11:05:00',1,40.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (19,93,5,17,6,'2026-05-08 13:58:00',1,35.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (20,118,5,16,6,'2026-06-19 14:17:00',1,35.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (21,134,8,11,13,'2026-07-15 15:20:00',1,90.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (22,140,5,17,6,'2026-07-20 10:46:00',1,21.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (23,171,5,17,6,'2026-08-28 15:45:00',1,35.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (24,172,4,1,6,'2026-08-31 08:40:00',1,150.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (25,172,1,16,6,'2026-08-31 08:40:00',1,36.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (26,178,5,20,20,'2026-09-03 10:59:00',1,35.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (27,182,6,19,13,'2026-09-11 09:09:00',1,40.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (28,183,6,17,6,'2026-09-14 13:58:00',1,24.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (29,204,6,20,20,'2026-10-13 11:21:00',1,24.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (30,207,6,16,6,'2026-10-15 12:05:00',1,40.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (31,213,5,21,20,'2026-10-20 16:29:00',1,21.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (32,216,8,11,20,'2026-10-27 16:59:00',1,90.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (33,217,2,3,20,'2026-10-29 11:56:00',1,108.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (34,217,1,20,20,'2026-10-29 12:01:00',1,36.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (35,224,5,19,13,'2026-11-05 08:58:00',1,35.00,NULL);
INSERT INTO `consultaProcedimento` VALUES (36,240,6,17,6,'2026-11-19 11:55:00',1,24.00,NULL);
/*!40000 ALTER TABLE `consultaProcedimento` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `consultaTriagem` (
  `idconsultaTriagem` int(11) NOT NULL AUTO_INCREMENT,
  `pessoa_idpessoa` int(11) NOT NULL,
  `consulta_idconsulta` int(11) NOT NULL,
  `datahora` datetime DEFAULT NULL,
  `descricao` longtext DEFAULT NULL,
  PRIMARY KEY (`idconsultaTriagem`),
  UNIQUE KEY `idconsultaTriagem_UNIQUE` (`idconsultaTriagem`),
  KEY `fk_consultaTriagem_pessoa1_idx` (`pessoa_idpessoa`),
  KEY `fk_consultaTriagem_consulta1_idx` (`consulta_idconsulta`),
  CONSTRAINT `fk_consultaTriagem_consulta1` FOREIGN KEY (`consulta_idconsulta`) REFERENCES `consulta` (`idconsulta`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_consultaTriagem_pessoa1` FOREIGN KEY (`pessoa_idpessoa`) REFERENCES `pessoa` (`idpessoa`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=203 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `consultaTriagem` WRITE;
/*!40000 ALTER TABLE `consultaTriagem` DISABLE KEYS */;
INSERT INTO `consultaTriagem` VALUES (1,18,1,'2026-01-05 07:25:00','Queixa principal: coceira e manchas na pele.');
INSERT INTO `consultaTriagem` VALUES (2,20,3,'2026-01-06 11:02:00','Queixa principal: chiado no peito e falta de ar. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (3,17,4,'2026-01-07 08:26:00','Queixa principal: pressão alta em medidas domiciliares. Refere alergia a: Ácaros, Pólen.');
INSERT INTO `consultaTriagem` VALUES (4,17,5,'2026-01-13 11:18:00','Queixa principal: corrimento vaginal.');
INSERT INTO `consultaTriagem` VALUES (5,19,6,'2026-01-14 08:16:00','Queixa principal: pressão alta em medidas domiciliares.');
INSERT INTO `consultaTriagem` VALUES (6,16,7,'2026-01-14 10:44:00','Queixa principal: diarreia e vômitos.');
INSERT INTO `consultaTriagem` VALUES (7,16,8,'2026-01-14 10:29:00','Queixa principal: ansiedade e dificuldade para dormir. Refere alergia a: Sulfas.');
INSERT INTO `consultaTriagem` VALUES (8,19,9,'2026-01-16 08:25:00','Queixa principal: chiado no peito e falta de ar. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (9,16,10,'2026-01-16 15:07:00','Queixa principal: dor de cabeça. Refere alergia a: Ibuprofeno e outros AINEs.');
INSERT INTO `consultaTriagem` VALUES (10,17,12,'2026-01-26 10:40:00','Queixa principal: ardência ao urinar. Refere alergia a: Penicilinas (amoxicilina).');
INSERT INTO `consultaTriagem` VALUES (11,17,14,'2026-01-27 11:03:00','Queixa principal: ardência ao urinar.');
INSERT INTO `consultaTriagem` VALUES (12,19,15,'2026-01-28 08:31:00','Queixa principal: dor no peito.');
INSERT INTO `consultaTriagem` VALUES (13,19,16,'2026-01-28 12:45:00','Queixa principal: dor no ombro.');
INSERT INTO `consultaTriagem` VALUES (14,21,17,'2026-01-29 09:16:00','Queixa principal: colesterol alto em exame. Refere alergia a: Ibuprofeno e outros AINEs.');
INSERT INTO `consultaTriagem` VALUES (15,18,19,'2026-02-03 09:11:00','Queixa principal: dificuldade para perder peso. Refere alergia a: Pólen.');
INSERT INTO `consultaTriagem` VALUES (16,17,21,'2026-02-05 10:48:00','Queixa principal: chiado no peito e falta de ar. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (17,20,22,'2026-02-05 12:59:00','Queixa principal: consulta ginecológica de rotina. Refere alergia a: Ácaros.');
INSERT INTO `consultaTriagem` VALUES (18,17,23,'2026-02-06 14:15:00','Queixa principal: pressão alta em medidas domiciliares.');
INSERT INTO `consultaTriagem` VALUES (19,16,24,'2026-02-06 14:46:00','Queixa principal: dor de cabeça.');
INSERT INTO `consultaTriagem` VALUES (20,16,26,'2026-02-09 13:57:00','Queixa principal: coceira e manchas na pele. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (21,21,27,'2026-02-09 14:59:00','Queixa principal: dor de cabeça.');
INSERT INTO `consultaTriagem` VALUES (22,17,28,'2026-02-10 10:00:00','Queixa principal: acompanhamento pré-natal.');
INSERT INTO `consultaTriagem` VALUES (23,20,29,'2026-02-10 12:29:00','Queixa principal: dor no joelho.');
INSERT INTO `consultaTriagem` VALUES (24,17,32,'2026-02-12 14:31:00','Queixa principal: dificuldade para perder peso.');
INSERT INTO `consultaTriagem` VALUES (25,17,33,'2026-02-13 14:11:00','Queixa principal: azia e queimação.');
INSERT INTO `consultaTriagem` VALUES (26,17,34,'2026-02-16 09:33:00','Queixa principal: desânimo e tristeza. Refere alergia a: Penicilinas (amoxicilina).');
INSERT INTO `consultaTriagem` VALUES (27,19,35,'2026-02-23 09:10:00','Queixa principal: espinhas no rosto. Refere alergia a: Ibuprofeno e outros AINEs.');
INSERT INTO `consultaTriagem` VALUES (28,17,36,'2026-02-23 09:29:00','Queixa principal: desânimo e tristeza.');
INSERT INTO `consultaTriagem` VALUES (29,17,37,'2026-02-24 09:09:00','Queixa principal: acompanhamento pré-natal.');
INSERT INTO `consultaTriagem` VALUES (30,18,38,'2026-02-24 09:34:00','Queixa principal: dificuldade para perder peso.');
INSERT INTO `consultaTriagem` VALUES (31,17,39,'2026-02-26 08:57:00','Queixa principal: coceira e manchas na pele. Acompanhado(a) pelo responsável. Refere alergia a: Picada de abelha.');
INSERT INTO `consultaTriagem` VALUES (32,17,40,'2026-02-27 16:10:00','Queixa principal: dor de garganta e febre.');
INSERT INTO `consultaTriagem` VALUES (33,20,41,'2026-03-02 11:12:00','Queixa principal: consulta ginecológica de rotina.');
INSERT INTO `consultaTriagem` VALUES (34,20,42,'2026-03-02 13:59:00','Queixa principal: caroço dolorido com pus.');
INSERT INTO `consultaTriagem` VALUES (35,21,43,'2026-03-03 13:06:00','Queixa principal: dor nas costas.');
INSERT INTO `consultaTriagem` VALUES (36,16,44,'2026-03-04 07:34:00','Queixa principal: ansiedade e dificuldade para dormir. Refere alergia a: Sulfas.');
INSERT INTO `consultaTriagem` VALUES (37,18,45,'2026-03-04 08:18:00','Queixa principal: dor no peito.');
INSERT INTO `consultaTriagem` VALUES (38,16,46,'2026-03-06 14:10:00','Queixa principal: dor de cabeça. Refere alergia a: Penicilinas (amoxicilina).');
INSERT INTO `consultaTriagem` VALUES (39,20,47,'2026-03-10 15:04:00','Queixa principal: torção no tornozelo.');
INSERT INTO `consultaTriagem` VALUES (40,17,48,'2026-03-11 14:03:00','Queixa principal: unhas dos pés amareladas. Refere alergia a: Látex, Amendoim.');
INSERT INTO `consultaTriagem` VALUES (41,18,49,'2026-03-12 12:27:00','Queixa principal: dificuldade para perder peso.');
INSERT INTO `consultaTriagem` VALUES (42,19,50,'2026-03-13 07:59:00','Queixa principal: dor de garganta e febre. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (43,19,51,'2026-03-13 10:04:00','Queixa principal: dor de garganta e febre. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (44,17,52,'2026-03-16 10:13:00','Queixa principal: azia e queimação.');
INSERT INTO `consultaTriagem` VALUES (45,16,53,'2026-03-17 16:07:00','Queixa principal: pressão alta em medidas domiciliares.');
INSERT INTO `consultaTriagem` VALUES (46,19,55,'2026-03-19 11:12:00','Queixa principal: dor de cabeça forte.');
INSERT INTO `consultaTriagem` VALUES (47,16,56,'2026-03-20 07:25:00','Queixa principal: acompanhamento pré-natal.');
INSERT INTO `consultaTriagem` VALUES (48,21,57,'2026-03-20 08:17:00','Queixa principal: colesterol alto em exame.');
INSERT INTO `consultaTriagem` VALUES (49,20,59,'2026-03-23 14:31:00','Queixa principal: corte na pele. Refere alergia a: Ibuprofeno e outros AINEs, Picada de abelha.');
INSERT INTO `consultaTriagem` VALUES (50,19,61,'2026-03-25 14:26:00','Queixa principal: torção no tornozelo.');
INSERT INTO `consultaTriagem` VALUES (51,19,63,'2026-03-31 10:26:00','Queixa principal: pressão alta em medidas domiciliares. Refere alergia a: Ibuprofeno e outros AINEs.');
INSERT INTO `consultaTriagem` VALUES (52,17,64,'2026-04-01 13:06:00','Queixa principal: unhas dos pés amareladas. Refere alergia a: Látex, Amendoim.');
INSERT INTO `consultaTriagem` VALUES (53,17,66,'2026-04-02 15:18:00','Queixa principal: cansaço e ganho de peso. Refere alergia a: Penicilinas (amoxicilina).');
INSERT INTO `consultaTriagem` VALUES (54,21,67,'2026-04-06 12:40:00','Queixa principal: dor de cabeça.');
INSERT INTO `consultaTriagem` VALUES (55,21,68,'2026-04-06 15:27:00','Queixa principal: azia e queimação.');
INSERT INTO `consultaTriagem` VALUES (56,19,69,'2026-04-08 15:09:00','Queixa principal: dor no joelho.');
INSERT INTO `consultaTriagem` VALUES (57,16,70,'2026-04-08 15:48:00','Queixa principal: espinhas no rosto. Refere alergia a: Penicilinas (amoxicilina).');
INSERT INTO `consultaTriagem` VALUES (58,17,71,'2026-04-13 12:33:00','Queixa principal: chiado no peito e falta de ar. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (59,21,75,'2026-04-15 13:42:00','Queixa principal: dor de garganta e febre. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (60,18,77,'2026-04-17 10:40:00','Queixa principal: chiado no peito e falta de ar. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (61,18,78,'2026-04-20 09:05:00','Queixa principal: espinhas no rosto.');
INSERT INTO `consultaTriagem` VALUES (62,18,79,'2026-04-20 10:01:00','Queixa principal: coceira e manchas na pele.');
INSERT INTO `consultaTriagem` VALUES (63,19,80,'2026-04-22 12:52:00','Queixa principal: torção no tornozelo.');
INSERT INTO `consultaTriagem` VALUES (64,16,82,'2026-04-23 10:16:00','Queixa principal: chiado no peito e falta de ar. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (65,21,83,'2026-04-24 08:36:00','Queixa principal: palpitações.');
INSERT INTO `consultaTriagem` VALUES (66,17,84,'2026-04-24 10:55:00','Queixa principal: corrimento vaginal. Refere alergia a: Ácaros, Picada de abelha.');
INSERT INTO `consultaTriagem` VALUES (67,17,85,'2026-04-29 09:12:00','Queixa principal: controle do diabetes.');
INSERT INTO `consultaTriagem` VALUES (68,21,86,'2026-04-30 12:31:00','Queixa principal: ardência ao urinar.');
INSERT INTO `consultaTriagem` VALUES (69,18,87,'2026-05-04 08:07:00','Queixa principal: espinhas no rosto. Refere alergia a: Pólen.');
INSERT INTO `consultaTriagem` VALUES (70,18,89,'2026-05-05 08:29:00','Queixa principal: azia e queimação.');
INSERT INTO `consultaTriagem` VALUES (71,17,90,'2026-05-05 10:28:00','Queixa principal: consulta ginecológica de rotina.');
INSERT INTO `consultaTriagem` VALUES (72,17,91,'2026-05-06 10:38:00','Queixa principal: ansiedade e dificuldade para dormir. Refere alergia a: Ácaros, Picada de abelha.');
INSERT INTO `consultaTriagem` VALUES (73,17,92,'2026-05-07 14:27:00','Queixa principal: dificuldade para perder peso. Refere alergia a: Penicilinas (amoxicilina).');
INSERT INTO `consultaTriagem` VALUES (74,16,93,'2026-05-08 13:03:00','Queixa principal: dor de cabeça. Refere alergia a: Ácaros, Pólen.');
INSERT INTO `consultaTriagem` VALUES (75,17,94,'2026-05-11 07:37:00','Queixa principal: azia e queimação. Refere alergia a: Látex.');
INSERT INTO `consultaTriagem` VALUES (76,18,95,'2026-05-13 15:01:00','Queixa principal: dor no joelho.');
INSERT INTO `consultaTriagem` VALUES (77,16,96,'2026-05-14 10:59:00','Queixa principal: dor de garganta e febre. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (78,16,98,'2026-05-18 07:41:00','Queixa principal: ansiedade e dificuldade para dormir.');
INSERT INTO `consultaTriagem` VALUES (79,21,99,'2026-05-19 08:46:00','Queixa principal: olho vermelho com secreção. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (80,16,100,'2026-05-20 15:28:00','Queixa principal: espinhas no rosto. Refere alergia a: Picada de abelha.');
INSERT INTO `consultaTriagem` VALUES (81,17,101,'2026-05-20 15:59:00','Queixa principal: unhas dos pés amareladas.');
INSERT INTO `consultaTriagem` VALUES (82,17,102,'2026-05-21 13:32:00','Queixa principal: dificuldade para perder peso.');
INSERT INTO `consultaTriagem` VALUES (83,20,103,'2026-05-25 13:16:00','Queixa principal: pressão alta em medidas domiciliares.');
INSERT INTO `consultaTriagem` VALUES (84,20,104,'2026-05-27 15:58:00','Queixa principal: coceira e manchas na pele. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (85,17,105,'2026-05-28 13:33:00','Queixa principal: cansaço e ganho de peso. Refere alergia a: Penicilinas (amoxicilina).');
INSERT INTO `consultaTriagem` VALUES (86,18,106,'2026-06-01 07:39:00','Queixa principal: espinhas no rosto.');
INSERT INTO `consultaTriagem` VALUES (87,21,107,'2026-06-01 13:12:00','Queixa principal: controle do diabetes. Refere alergia a: Ácaros.');
INSERT INTO `consultaTriagem` VALUES (88,17,108,'2026-06-03 14:47:00','Queixa principal: unhas dos pés amareladas. Refere alergia a: Látex, Amendoim.');
INSERT INTO `consultaTriagem` VALUES (89,17,110,'2026-06-10 12:50:00','Queixa principal: unhas dos pés amareladas.');
INSERT INTO `consultaTriagem` VALUES (90,19,111,'2026-06-10 13:02:00','Queixa principal: dor no ombro.');
INSERT INTO `consultaTriagem` VALUES (91,16,112,'2026-06-15 07:45:00','Queixa principal: ansiedade e dificuldade para dormir. Refere alergia a: Ácaros, Picada de abelha.');
INSERT INTO `consultaTriagem` VALUES (92,16,113,'2026-06-15 11:05:00','Queixa principal: azia e queimação.');
INSERT INTO `consultaTriagem` VALUES (93,16,114,'2026-06-16 13:32:00','Queixa principal: colesterol alto em exame.');
INSERT INTO `consultaTriagem` VALUES (94,16,115,'2026-06-18 08:28:00','Queixa principal: check-up. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (95,18,116,'2026-06-18 12:29:00','Queixa principal: palpitações e perda de peso. Refere alergia a: Ibuprofeno e outros AINEs.');
INSERT INTO `consultaTriagem` VALUES (96,19,117,'2026-06-18 15:07:00','Queixa principal: colesterol alto em exame.');
INSERT INTO `consultaTriagem` VALUES (97,17,118,'2026-06-19 13:38:00','Queixa principal: dor de cabeça.');
INSERT INTO `consultaTriagem` VALUES (98,18,119,'2026-06-23 07:42:00','Queixa principal: azia e queimação.');
INSERT INTO `consultaTriagem` VALUES (99,21,120,'2026-06-23 13:25:00','Queixa principal: dor no ombro.');
INSERT INTO `consultaTriagem` VALUES (100,19,122,'2026-06-25 15:39:00','Queixa principal: colesterol alto em exame. Refere alergia a: Pólen.');
INSERT INTO `consultaTriagem` VALUES (101,16,123,'2026-06-26 16:10:00','Queixa principal: dor de garganta e febre.');
INSERT INTO `consultaTriagem` VALUES (102,19,124,'2026-07-01 13:45:00','Queixa principal: torção no tornozelo. Refere alergia a: Látex, Amendoim.');
INSERT INTO `consultaTriagem` VALUES (103,17,125,'2026-07-01 16:05:00','Queixa principal: espinhas no rosto.');
INSERT INTO `consultaTriagem` VALUES (104,18,126,'2026-07-02 12:48:00','Queixa principal: controle do diabetes. Refere alergia a: Penicilinas (amoxicilina).');
INSERT INTO `consultaTriagem` VALUES (105,21,127,'2026-07-03 07:36:00','Queixa principal: pressão alta em medidas domiciliares.');
INSERT INTO `consultaTriagem` VALUES (106,19,133,'2026-07-15 12:38:00','Queixa principal: dor no joelho.');
INSERT INTO `consultaTriagem` VALUES (107,19,134,'2026-07-15 14:24:00','Queixa principal: torção no tornozelo.');
INSERT INTO `consultaTriagem` VALUES (108,21,135,'2026-07-16 15:57:00','Queixa principal: acompanhamento pré-natal.');
INSERT INTO `consultaTriagem` VALUES (109,20,136,'2026-07-17 10:43:00','Queixa principal: dor no peito. Refere alergia a: Ácaros.');
INSERT INTO `consultaTriagem` VALUES (110,17,138,'2026-07-20 07:42:00','Queixa principal: ansiedade e dificuldade para dormir.');
INSERT INTO `consultaTriagem` VALUES (111,17,139,'2026-07-20 08:30:00','Queixa principal: ansiedade e dificuldade para dormir. Refere alergia a: Sulfas.');
INSERT INTO `consultaTriagem` VALUES (112,17,140,'2026-07-20 10:17:00','Queixa principal: dor de cabeça. Refere alergia a: Látex.');
INSERT INTO `consultaTriagem` VALUES (113,21,141,'2026-07-21 11:11:00','Queixa principal: coceira e manchas na pele. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (114,16,142,'2026-07-22 07:43:00','Queixa principal: dificuldade para perder peso. Refere alergia a: Pólen.');
INSERT INTO `consultaTriagem` VALUES (115,16,143,'2026-07-22 10:42:00','Queixa principal: desânimo e tristeza. Refere alergia a: Látex.');
INSERT INTO `consultaTriagem` VALUES (116,16,145,'2026-07-27 12:36:00','Queixa principal: dor de garganta e febre. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (117,17,146,'2026-07-28 14:56:00','Queixa principal: pressão alta em medidas domiciliares.');
INSERT INTO `consultaTriagem` VALUES (118,21,147,'2026-07-29 14:14:00','Queixa principal: check-up. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (119,20,148,'2026-07-31 09:17:00','Queixa principal: pressão alta em medidas domiciliares.');
INSERT INTO `consultaTriagem` VALUES (120,17,149,'2026-08-03 08:29:00','Queixa principal: azia e queimação.');
INSERT INTO `consultaTriagem` VALUES (121,17,151,'2026-08-07 13:25:00','Queixa principal: dor de cabeça.');
INSERT INTO `consultaTriagem` VALUES (122,17,152,'2026-08-07 14:36:00','Queixa principal: pressão alta em medidas domiciliares. Refere alergia a: Ácaros, Pólen.');
INSERT INTO `consultaTriagem` VALUES (123,17,154,'2026-08-10 10:13:00','Queixa principal: colesterol alto em exame. Refere alergia a: Pólen.');
INSERT INTO `consultaTriagem` VALUES (124,16,157,'2026-08-12 16:17:00','Queixa principal: espinhas no rosto. Refere alergia a: Sulfas.');
INSERT INTO `consultaTriagem` VALUES (125,16,158,'2026-08-14 11:10:00','Queixa principal: acompanhamento pré-natal.');
INSERT INTO `consultaTriagem` VALUES (126,16,159,'2026-08-14 12:34:00','Queixa principal: colesterol alto em exame.');
INSERT INTO `consultaTriagem` VALUES (127,16,160,'2026-08-14 14:35:00','Queixa principal: dor de cabeça forte.');
INSERT INTO `consultaTriagem` VALUES (128,20,162,'2026-08-20 09:39:00','Queixa principal: pressão alta em medidas domiciliares.');
INSERT INTO `consultaTriagem` VALUES (129,18,163,'2026-08-21 08:44:00','Queixa principal: chiado no peito e falta de ar. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (130,19,164,'2026-08-24 10:07:00','Queixa principal: unhas dos pés amareladas. Refere alergia a: Amendoim.');
INSERT INTO `consultaTriagem` VALUES (131,17,165,'2026-08-24 14:03:00','Queixa principal: dor de garganta e febre. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (132,17,166,'2026-08-25 09:06:00','Queixa principal: consulta ginecológica de rotina.');
INSERT INTO `consultaTriagem` VALUES (133,18,167,'2026-08-26 12:56:00','Queixa principal: dor no ombro. Refere alergia a: Pólen.');
INSERT INTO `consultaTriagem` VALUES (134,19,168,'2026-08-27 08:57:00','Queixa principal: dor de cabeça forte. Refere alergia a: Amendoim.');
INSERT INTO `consultaTriagem` VALUES (135,18,170,'2026-08-28 08:05:00','Queixa principal: check-up. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (136,16,171,'2026-08-28 14:55:00','Queixa principal: dor de cabeça.');
INSERT INTO `consultaTriagem` VALUES (137,17,172,'2026-08-31 07:28:00','Queixa principal: caroço dolorido com pus.');
INSERT INTO `consultaTriagem` VALUES (138,17,174,'2026-09-01 07:35:00','Queixa principal: corrimento vaginal. Refere alergia a: Penicilinas (amoxicilina).');
INSERT INTO `consultaTriagem` VALUES (139,21,175,'2026-09-01 12:26:00','Queixa principal: torção no tornozelo.');
INSERT INTO `consultaTriagem` VALUES (140,17,176,'2026-09-02 09:04:00','Queixa principal: colesterol alto em exame.');
INSERT INTO `consultaTriagem` VALUES (141,16,177,'2026-09-02 16:02:00','Queixa principal: espinhas no rosto.');
INSERT INTO `consultaTriagem` VALUES (142,20,178,'2026-09-03 10:11:00','Queixa principal: dor nas costas.');
INSERT INTO `consultaTriagem` VALUES (143,18,179,'2026-09-09 07:55:00','Queixa principal: pressão alta em medidas domiciliares. Refere alergia a: Ibuprofeno e outros AINEs.');
INSERT INTO `consultaTriagem` VALUES (144,18,180,'2026-09-09 15:20:00','Queixa principal: dor no ombro. Refere alergia a: Ácaros.');
INSERT INTO `consultaTriagem` VALUES (145,16,181,'2026-09-09 15:57:00','Queixa principal: espinhas no rosto. Refere alergia a: Sulfas.');
INSERT INTO `consultaTriagem` VALUES (146,18,182,'2026-09-11 08:04:00','Queixa principal: chiado no peito e falta de ar. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (147,16,183,'2026-09-14 13:12:00','Queixa principal: chiado no peito e falta de ar. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (148,18,184,'2026-09-15 08:18:00','Queixa principal: dor nas costas. Refere alergia a: Ibuprofeno e outros AINEs.');
INSERT INTO `consultaTriagem` VALUES (149,16,185,'2026-09-16 08:06:00','Queixa principal: colesterol alto em exame. Refere alergia a: Pólen.');
INSERT INTO `consultaTriagem` VALUES (150,17,187,'2026-09-17 12:58:00','Queixa principal: dificuldade para perder peso. Refere alergia a: Picada de abelha.');
INSERT INTO `consultaTriagem` VALUES (151,19,188,'2026-09-18 07:37:00','Queixa principal: olho vermelho com secreção. Acompanhado(a) pelo responsável. Refere alergia a: Dipirona, Picada de abelha.');
INSERT INTO `consultaTriagem` VALUES (152,19,189,'2026-09-18 09:17:00','Queixa principal: coceira e manchas na pele. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (153,19,190,'2026-09-23 13:27:00','Queixa principal: dor no ombro.');
INSERT INTO `consultaTriagem` VALUES (154,20,191,'2026-09-24 10:33:00','Queixa principal: dificuldade para perder peso.');
INSERT INTO `consultaTriagem` VALUES (155,20,192,'2026-09-25 08:48:00','Queixa principal: dor no peito.');
INSERT INTO `consultaTriagem` VALUES (156,17,193,'2026-09-25 10:55:00','Queixa principal: acompanhamento pré-natal.');
INSERT INTO `consultaTriagem` VALUES (157,21,197,'2026-10-02 09:12:00','Queixa principal: dor no peito.');
INSERT INTO `consultaTriagem` VALUES (158,19,198,'2026-10-05 09:25:00','Queixa principal: unhas dos pés amareladas. Refere alergia a: Ibuprofeno e outros AINEs, Picada de abelha.');
INSERT INTO `consultaTriagem` VALUES (159,17,199,'2026-10-05 09:36:00','Queixa principal: check-up. Refere alergia a: Penicilinas (amoxicilina).');
INSERT INTO `consultaTriagem` VALUES (160,17,200,'2026-10-06 08:02:00','Queixa principal: ardência ao urinar.');
INSERT INTO `consultaTriagem` VALUES (161,17,201,'2026-10-07 10:09:00','Queixa principal: azia e queimação.');
INSERT INTO `consultaTriagem` VALUES (162,16,202,'2026-10-07 15:11:00','Queixa principal: unhas dos pés amareladas. Refere alergia a: Sulfas.');
INSERT INTO `consultaTriagem` VALUES (163,20,204,'2026-10-13 10:35:00','Queixa principal: chiado no peito e falta de ar. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (164,20,206,'2026-10-15 09:59:00','Queixa principal: controle do diabetes.');
INSERT INTO `consultaTriagem` VALUES (165,17,207,'2026-10-15 10:55:00','Queixa principal: chiado no peito e falta de ar. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (166,19,208,'2026-10-15 14:31:00','Queixa principal: palpitações e perda de peso.');
INSERT INTO `consultaTriagem` VALUES (167,20,211,'2026-10-19 15:33:00','Queixa principal: dor de garganta e febre.');
INSERT INTO `consultaTriagem` VALUES (168,17,212,'2026-10-19 15:59:00','Queixa principal: diarreia e vômitos. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (169,21,213,'2026-10-20 15:31:00','Queixa principal: dor nas costas.');
INSERT INTO `consultaTriagem` VALUES (170,16,214,'2026-10-21 14:38:00','Queixa principal: unhas dos pés amareladas. Refere alergia a: Ácaros, Pólen.');
INSERT INTO `consultaTriagem` VALUES (171,20,215,'2026-10-22 09:08:00','Queixa principal: controle do diabetes. Refere alergia a: Ácaros.');
INSERT INTO `consultaTriagem` VALUES (172,21,216,'2026-10-27 16:06:00','Queixa principal: torção no tornozelo. Refere alergia a: Ibuprofeno e outros AINEs, Picada de abelha.');
INSERT INTO `consultaTriagem` VALUES (173,20,217,'2026-10-29 11:00:00','Queixa principal: corte na pele.');
INSERT INTO `consultaTriagem` VALUES (174,19,218,'2026-10-29 12:57:00','Queixa principal: colesterol alto em exame. Refere alergia a: Pólen.');
INSERT INTO `consultaTriagem` VALUES (175,21,219,'2026-10-29 14:44:00','Queixa principal: acompanhamento pré-natal.');
INSERT INTO `consultaTriagem` VALUES (176,19,220,'2026-10-30 08:02:00','Queixa principal: febre, coriza e dor de garganta. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (177,17,221,'2026-10-30 11:12:00','Queixa principal: pressão alta em medidas domiciliares.');
INSERT INTO `consultaTriagem` VALUES (178,17,222,'2026-10-30 13:16:00','Queixa principal: acompanhamento de epilepsia.');
INSERT INTO `consultaTriagem` VALUES (179,19,224,'2026-11-05 08:11:00','Queixa principal: dor de cabeça.');
INSERT INTO `consultaTriagem` VALUES (180,17,226,'2026-11-05 15:56:00','Queixa principal: controle do diabetes.');
INSERT INTO `consultaTriagem` VALUES (181,16,227,'2026-11-09 08:11:00','Queixa principal: pressão alta em medidas domiciliares.');
INSERT INTO `consultaTriagem` VALUES (182,16,229,'2026-11-10 15:56:00','Queixa principal: dor no peito. Refere alergia a: Pólen.');
INSERT INTO `consultaTriagem` VALUES (183,17,230,'2026-11-11 09:47:00','Queixa principal: ansiedade e dificuldade para dormir. Refere alergia a: Ibuprofeno e outros AINEs.');
INSERT INTO `consultaTriagem` VALUES (184,17,231,'2026-11-11 14:29:00','Queixa principal: unhas dos pés amareladas. Refere alergia a: Ácaros, Picada de abelha.');
INSERT INTO `consultaTriagem` VALUES (185,19,232,'2026-11-12 08:00:00','Queixa principal: dor de cabeça.');
INSERT INTO `consultaTriagem` VALUES (186,19,233,'2026-11-12 16:03:00','Queixa principal: dificuldade para perder peso.');
INSERT INTO `consultaTriagem` VALUES (187,16,234,'2026-11-13 09:11:00','Queixa principal: corrimento vaginal. Refere alergia a: Ácaros, Pólen.');
INSERT INTO `consultaTriagem` VALUES (188,17,235,'2026-11-13 14:47:00','Queixa principal: dor de cabeça. Refere alergia a: Pólen.');
INSERT INTO `consultaTriagem` VALUES (189,20,236,'2026-11-16 08:30:00','Queixa principal: corrimento vaginal.');
INSERT INTO `consultaTriagem` VALUES (190,18,237,'2026-11-17 10:28:00','Queixa principal: dor de cabeça. Refere alergia a: Ibuprofeno e outros AINEs.');
INSERT INTO `consultaTriagem` VALUES (191,19,239,'2026-11-18 14:47:00','Queixa principal: dor no ombro.');
INSERT INTO `consultaTriagem` VALUES (192,16,240,'2026-11-19 11:08:00','Queixa principal: chiado no peito e falta de ar. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (193,19,241,'2026-11-23 09:36:00','Queixa principal: unhas dos pés amareladas.');
INSERT INTO `consultaTriagem` VALUES (194,21,242,'2026-11-23 15:07:00','Queixa principal: check-up.');
INSERT INTO `consultaTriagem` VALUES (195,21,243,'2026-11-24 13:30:00','Queixa principal: dor no ombro.');
INSERT INTO `consultaTriagem` VALUES (196,18,245,'2026-11-25 08:15:00','Queixa principal: palpitações.');
INSERT INTO `consultaTriagem` VALUES (197,21,246,'2026-11-27 09:57:00','Queixa principal: dor no peito. Refere alergia a: Látex, Amendoim.');
INSERT INTO `consultaTriagem` VALUES (198,19,248,'2026-11-30 09:14:00','Queixa principal: espinhas no rosto. Refere alergia a: Ibuprofeno e outros AINEs.');
INSERT INTO `consultaTriagem` VALUES (199,18,250,'2026-12-02 09:25:00','Queixa principal: dor no peito. Refere alergia a: Ibuprofeno e outros AINEs.');
INSERT INTO `consultaTriagem` VALUES (200,17,251,'2026-12-02 14:13:00','Queixa principal: espinhas no rosto. Refere alergia a: Ácaros, Pólen.');
INSERT INTO `consultaTriagem` VALUES (201,20,252,'2026-12-02 15:37:00','Queixa principal: diarreia e vômitos. Acompanhado(a) pelo responsável.');
INSERT INTO `consultaTriagem` VALUES (202,21,253,'2026-12-03 10:30:00','Queixa principal: dor de cabeça. Refere alergia a: Ácaros.');
/*!40000 ALTER TABLE `consultaTriagem` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `convenio` (
  `idconvenio` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(120) NOT NULL,
  `razaoSocial` varchar(180) NOT NULL,
  `CNPJ` varchar(14) NOT NULL,
  `registroANS` varchar(6) NOT NULL,
  `telefone` varchar(11) DEFAULT NULL,
  `email` varchar(120) DEFAULT NULL,
  `prazoPagamentoDias` smallint(6) NOT NULL DEFAULT 30 COMMENT 'Prazo para repasse após o faturamento.',
  `ativo` tinyint(4) NOT NULL DEFAULT 1,
  PRIMARY KEY (`idconvenio`),
  UNIQUE KEY `idconvenio_UNIQUE` (`idconvenio`),
  UNIQUE KEY `CNPJ_UNIQUE` (`CNPJ`),
  UNIQUE KEY `registroANS_UNIQUE` (`registroANS`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Operadoras de planos de saúde credenciadas.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `convenio` WRITE;
/*!40000 ALTER TABLE `convenio` DISABLE KEYS */;
INSERT INTO `convenio` VALUES (1,'Vida Plena Saúde','Vida Plena Operadora de Planos de Saúde S.A.','85981565000150','412345','08007091961','credenciamento@vidaplenasaude.com.br',30,1);
INSERT INTO `convenio` VALUES (2,'Horizonte Assistência Médica','Horizonte Assistência Médica Ltda','36133427000105','398765','08002051782','credenciamento@horizonteassistenciamdica.com.br',45,1);
INSERT INTO `convenio` VALUES (3,'SaúdeMais','SaúdeMais Cooperativa de Saúde','92327916000179','354210','08008712772','credenciamento@saudemais.com.br',60,1);
INSERT INTO `convenio` VALUES (4,'Cuidar Bem','Cuidar Bem Administradora de Benefícios Ltda','35296877000156','421987','08005996818','credenciamento@cuidarbem.com.br',30,1);
INSERT INTO `convenio` VALUES (5,'MedPrime Saúde','MedPrime Saúde Suplementar Ltda','95539109000108','367045','08002160192','credenciamento@medprimesaude.com.br',30,0);
/*!40000 ALTER TABLE `convenio` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `diagnosticoConsulta` (
  `idremedioConsulta` int(11) NOT NULL AUTO_INCREMENT,
  `prescricao` longtext NOT NULL,
  `medicacao_idmedicacao` int(11) NOT NULL,
  `consulta_idconsulta` int(11) NOT NULL,
  PRIMARY KEY (`idremedioConsulta`),
  UNIQUE KEY `idremedioConsulta_UNIQUE` (`idremedioConsulta`),
  KEY `fk_remedioConsulta_remedio1_idx` (`medicacao_idmedicacao`),
  KEY `fk_remedioConsulta_consulta1_idx` (`consulta_idconsulta`),
  CONSTRAINT `fk_remedioConsulta_consulta1` FOREIGN KEY (`consulta_idconsulta`) REFERENCES `consulta` (`idconsulta`) ON UPDATE CASCADE,
  CONSTRAINT `fk_remedioConsulta_remedio1` FOREIGN KEY (`medicacao_idmedicacao`) REFERENCES `medicacao` (`idmedicacao`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=227 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `diagnosticoConsulta` WRITE;
/*!40000 ALTER TABLE `diagnosticoConsulta` DISABLE KEYS */;
INSERT INTO `diagnosticoConsulta` VALUES (1,'Salbutamol (Aerossol 100 mcg/dose): Inalar 2 jatos com espaçador a cada 6 horas se falta de ar ou chiado.',16,3);
INSERT INTO `diagnosticoConsulta` VALUES (2,'Prednisolona (Solução oral 3 mg/mL): Administrar 1 mg/kg por via oral, 1 vez ao dia, por 5 dias.',17,3);
INSERT INTO `diagnosticoConsulta` VALUES (3,'Losartana potássica (Comprimido 50 mg): Tomar 1 comprimido por via oral a cada 24 horas. Uso contínuo.',1,4);
INSERT INTO `diagnosticoConsulta` VALUES (4,'Metronidazol (Gel vaginal 100 mg/g): Aplicar 1 aplicador cheio por via vaginal ao deitar, por 7 noites.',26,5);
INSERT INTO `diagnosticoConsulta` VALUES (5,'Losartana potássica (Comprimido 50 mg): Tomar 1 comprimido por via oral a cada 24 horas. Uso contínuo.',1,6);
INSERT INTO `diagnosticoConsulta` VALUES (6,'Paracetamol (Comprimido 750 mg): Tomar 1 comprimido por via oral a cada 8 horas se dor ou febre.',11,7);
INSERT INTO `diagnosticoConsulta` VALUES (7,'Escitalopram (Comprimido 10 mg): Tomar 1 comprimido por via oral pela manhã. Reavaliar em 30 dias.',15,8);
INSERT INTO `diagnosticoConsulta` VALUES (8,'Salbutamol (Aerossol 100 mcg/dose): Manter uso. Inalar 2 jatos com espaçador a cada 6 horas se falta de ar ou chiado.',16,9);
INSERT INTO `diagnosticoConsulta` VALUES (9,'Prednisolona (Solução oral 3 mg/mL): Manter uso. Administrar 1 mg/kg por via oral, 1 vez ao dia, por 5 dias.',17,9);
INSERT INTO `diagnosticoConsulta` VALUES (10,'Dipirona sódica (Comprimido 500 mg): Tomar 1 comprimido por via oral a cada 6 horas se dor ou febre.',10,10);
INSERT INTO `diagnosticoConsulta` VALUES (11,'Dipirona sódica injetável (Ampola 1 g/2 mL): Aplicar 1 ampola por via intramuscular, dose única, na clínica.',28,10);
INSERT INTO `diagnosticoConsulta` VALUES (12,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,11);
INSERT INTO `diagnosticoConsulta` VALUES (13,'Nitrofurantoína (Cápsula 100 mg): Tomar 1 cápsula por via oral a cada 6 horas por 7 dias.',9,12);
INSERT INTO `diagnosticoConsulta` VALUES (14,'Nitrofurantoína (Cápsula 100 mg): Tomar 1 cápsula por via oral a cada 6 horas por 7 dias.',9,14);
INSERT INTO `diagnosticoConsulta` VALUES (15,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,16);
INSERT INTO `diagnosticoConsulta` VALUES (16,'Sinvastatina (Comprimido 20 mg): Tomar 1 comprimido por via oral à noite. Uso contínuo.',5,17);
INSERT INTO `diagnosticoConsulta` VALUES (17,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,20);
INSERT INTO `diagnosticoConsulta` VALUES (18,'Salbutamol (Aerossol 100 mcg/dose): Inalar 2 jatos com espaçador a cada 6 horas se falta de ar ou chiado.',16,21);
INSERT INTO `diagnosticoConsulta` VALUES (19,'Prednisolona (Solução oral 3 mg/mL): Administrar 1 mg/kg por via oral, 1 vez ao dia, por 5 dias.',17,21);
INSERT INTO `diagnosticoConsulta` VALUES (20,'Losartana potássica (Comprimido 50 mg): Tomar 1 comprimido por via oral a cada 24 horas. Uso contínuo.',1,23);
INSERT INTO `diagnosticoConsulta` VALUES (21,'Hidroclorotiazida (Comprimido 25 mg): Tomar 1 comprimido por via oral pela manhã. Uso contínuo.',2,23);
INSERT INTO `diagnosticoConsulta` VALUES (22,'Dipirona sódica (Comprimido 500 mg): Tomar 1 comprimido por via oral a cada 6 horas se dor ou febre.',10,24);
INSERT INTO `diagnosticoConsulta` VALUES (23,'Paracetamol (Comprimido 750 mg): Tomar 1 comprimido por via oral a cada 8 horas se dor ou febre.',11,25);
INSERT INTO `diagnosticoConsulta` VALUES (24,'Hidrocortisona (Creme 1%): Aplicar nas lesões 2 vezes ao dia por 7 dias.',20,26);
INSERT INTO `diagnosticoConsulta` VALUES (25,'Dipirona sódica (Comprimido 500 mg): Tomar 1 comprimido por via oral a cada 6 horas se dor ou febre.',10,27);
INSERT INTO `diagnosticoConsulta` VALUES (26,'Ácido fólico (Comprimido 5 mg): Tomar 1 comprimido por via oral ao dia até o fim do primeiro trimestre.',25,28);
INSERT INTO `diagnosticoConsulta` VALUES (27,'Paracetamol (Comprimido 750 mg): Tomar 1 comprimido por via oral a cada 8 horas se dor ou febre.',11,29);
INSERT INTO `diagnosticoConsulta` VALUES (28,'Salbutamol (Aerossol 100 mcg/dose): Inalar 2 jatos com espaçador a cada 6 horas se falta de ar ou chiado.',16,30);
INSERT INTO `diagnosticoConsulta` VALUES (29,'Prednisolona (Solução oral 3 mg/mL): Administrar 1 mg/kg por via oral, 1 vez ao dia, por 5 dias.',17,30);
INSERT INTO `diagnosticoConsulta` VALUES (30,'Omeprazol (Cápsula 20 mg): Tomar 1 cápsula em jejum, 30 minutos antes do café da manhã, por 8 semanas.',13,33);
INSERT INTO `diagnosticoConsulta` VALUES (31,'Escitalopram (Comprimido 10 mg): Tomar 1 comprimido por via oral pela manhã. Reavaliar em 30 dias.',15,34);
INSERT INTO `diagnosticoConsulta` VALUES (32,'Adapaleno (Gel 0,1%): Aplicar fina camada no rosto à noite, após higienização.',19,35);
INSERT INTO `diagnosticoConsulta` VALUES (33,'Escitalopram (Comprimido 10 mg): Tomar 1 comprimido por via oral pela manhã. Reavaliar em 30 dias.',15,36);
INSERT INTO `diagnosticoConsulta` VALUES (34,'Ácido fólico (Comprimido 5 mg): Tomar 1 comprimido por via oral ao dia até o fim do primeiro trimestre.',25,37);
INSERT INTO `diagnosticoConsulta` VALUES (35,'Hidrocortisona (Creme 1%): Aplicar nas lesões 2 vezes ao dia por 7 dias.',20,39);
INSERT INTO `diagnosticoConsulta` VALUES (36,'Azitromicina (Comprimido 500 mg): Tomar 1 comprimido por via oral a cada 24 horas por 3 dias.',8,40);
INSERT INTO `diagnosticoConsulta` VALUES (37,'Paracetamol (Comprimido 750 mg): Tomar 1 comprimido por via oral a cada 8 horas se dor ou febre.',11,40);
INSERT INTO `diagnosticoConsulta` VALUES (38,'Amoxicilina (Cápsula 500 mg): Tomar 1 cápsula por via oral a cada 8 horas por 7 dias.',7,42);
INSERT INTO `diagnosticoConsulta` VALUES (39,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,43);
INSERT INTO `diagnosticoConsulta` VALUES (40,'Dipirona sódica (Comprimido 500 mg): Tomar 1 comprimido por via oral a cada 6 horas se dor ou febre.',10,43);
INSERT INTO `diagnosticoConsulta` VALUES (41,'Diclofenaco sódico injetável (Ampola 75 mg/3 mL): Aplicar 1 ampola por via intramuscular, dose única, na clínica.',27,43);
INSERT INTO `diagnosticoConsulta` VALUES (42,'Escitalopram (Comprimido 10 mg): Manter uso. Tomar 1 comprimido por via oral pela manhã. Reavaliar em 30 dias.',15,44);
INSERT INTO `diagnosticoConsulta` VALUES (43,'Paracetamol (Comprimido 750 mg): Tomar 1 comprimido por via oral a cada 8 horas se dor ou febre.',11,46);
INSERT INTO `diagnosticoConsulta` VALUES (44,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,47);
INSERT INTO `diagnosticoConsulta` VALUES (45,'Ciclopirox olamina (Esmalte 8%): Aplicar nas unhas afetadas em dias alternados.',21,48);
INSERT INTO `diagnosticoConsulta` VALUES (46,'Amoxicilina suspensão (Suspensão oral 250 mg/5 mL): Administrar a dose calculada pelo peso a cada 8 horas por 7 dias.',34,50);
INSERT INTO `diagnosticoConsulta` VALUES (47,'Paracetamol gotas (Solução oral 200 mg/mL): Administrar 1 gota por kg por via oral a cada 6 horas se dor ou febre.',33,50);
INSERT INTO `diagnosticoConsulta` VALUES (48,'Amoxicilina suspensão (Suspensão oral 250 mg/5 mL): Administrar a dose calculada pelo peso a cada 8 horas por 7 dias.',34,51);
INSERT INTO `diagnosticoConsulta` VALUES (49,'Paracetamol gotas (Solução oral 200 mg/mL): Administrar 1 gota por kg por via oral a cada 6 horas se dor ou febre.',33,51);
INSERT INTO `diagnosticoConsulta` VALUES (50,'Omeprazol (Cápsula 20 mg): Tomar 1 cápsula em jejum, 30 minutos antes do café da manhã, por 8 semanas.',13,52);
INSERT INTO `diagnosticoConsulta` VALUES (51,'Losartana potássica (Comprimido 50 mg): Tomar 1 comprimido por via oral a cada 24 horas. Uso contínuo.',1,53);
INSERT INTO `diagnosticoConsulta` VALUES (52,'Hidroclorotiazida (Comprimido 25 mg): Tomar 1 comprimido por via oral pela manhã. Uso contínuo.',2,53);
INSERT INTO `diagnosticoConsulta` VALUES (53,'Topiramato (Comprimido 25 mg): Tomar 1 comprimido por via oral à noite. Uso contínuo.',22,55);
INSERT INTO `diagnosticoConsulta` VALUES (54,'Dipirona sódica (Comprimido 500 mg): Tomar 1 comprimido por via oral a cada 6 horas se dor ou febre.',10,55);
INSERT INTO `diagnosticoConsulta` VALUES (55,'Ácido fólico (Comprimido 5 mg): Tomar 1 comprimido por via oral ao dia até o fim do primeiro trimestre.',25,56);
INSERT INTO `diagnosticoConsulta` VALUES (56,'Sinvastatina (Comprimido 20 mg): Tomar 1 comprimido por via oral à noite. Uso contínuo.',5,57);
INSERT INTO `diagnosticoConsulta` VALUES (57,'Ácido acetilsalicílico (Comprimido 100 mg): Tomar 1 comprimido por via oral após o almoço. Uso contínuo.',24,58);
INSERT INTO `diagnosticoConsulta` VALUES (58,'Sinvastatina (Comprimido 20 mg): Tomar 1 comprimido por via oral à noite. Uso contínuo.',5,58);
INSERT INTO `diagnosticoConsulta` VALUES (59,'Paracetamol (Comprimido 750 mg): Tomar 1 comprimido por via oral a cada 8 horas se dor ou febre.',11,59);
INSERT INTO `diagnosticoConsulta` VALUES (60,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,61);
INSERT INTO `diagnosticoConsulta` VALUES (61,'Losartana potássica (Comprimido 50 mg): Tomar 1 comprimido por via oral a cada 24 horas. Uso contínuo.',1,63);
INSERT INTO `diagnosticoConsulta` VALUES (62,'Hidroclorotiazida (Comprimido 25 mg): Tomar 1 comprimido por via oral pela manhã. Uso contínuo.',2,63);
INSERT INTO `diagnosticoConsulta` VALUES (63,'Ciclopirox olamina (Esmalte 8%): Aplicar nas unhas afetadas em dias alternados.',21,64);
INSERT INTO `diagnosticoConsulta` VALUES (64,'Levotiroxina sódica (Comprimido 50 mcg): Tomar 1 comprimido em jejum, 30 minutos antes do café da manhã. Uso contínuo.',6,66);
INSERT INTO `diagnosticoConsulta` VALUES (65,'Dipirona sódica (Comprimido 500 mg): Tomar 1 comprimido por via oral a cada 6 horas se dor ou febre.',10,67);
INSERT INTO `diagnosticoConsulta` VALUES (66,'Dipirona sódica injetável (Ampola 1 g/2 mL): Aplicar 1 ampola por via intramuscular, dose única, na clínica.',28,67);
INSERT INTO `diagnosticoConsulta` VALUES (67,'Omeprazol (Cápsula 20 mg): Manter uso. Tomar 1 cápsula em jejum, 30 minutos antes do café da manhã, por 8 semanas.',13,68);
INSERT INTO `diagnosticoConsulta` VALUES (68,'Paracetamol (Comprimido 750 mg): Tomar 1 comprimido por via oral a cada 8 horas se dor ou febre.',11,69);
INSERT INTO `diagnosticoConsulta` VALUES (69,'Adapaleno (Gel 0,1%): Aplicar fina camada no rosto à noite, após higienização.',19,70);
INSERT INTO `diagnosticoConsulta` VALUES (70,'Salbutamol (Aerossol 100 mcg/dose): Manter uso. Inalar 2 jatos com espaçador a cada 6 horas se falta de ar ou chiado.',16,71);
INSERT INTO `diagnosticoConsulta` VALUES (71,'Prednisolona (Solução oral 3 mg/mL): Manter uso. Administrar 1 mg/kg por via oral, 1 vez ao dia, por 5 dias.',17,71);
INSERT INTO `diagnosticoConsulta` VALUES (72,'Paracetamol gotas (Solução oral 200 mg/mL): Administrar 1 gota por kg por via oral a cada 6 horas se dor ou febre.',33,72);
INSERT INTO `diagnosticoConsulta` VALUES (73,'Amoxicilina suspensão (Suspensão oral 250 mg/5 mL): Administrar a dose calculada pelo peso a cada 8 horas por 7 dias.',34,75);
INSERT INTO `diagnosticoConsulta` VALUES (74,'Paracetamol gotas (Solução oral 200 mg/mL): Administrar 1 gota por kg por via oral a cada 6 horas se dor ou febre.',33,75);
INSERT INTO `diagnosticoConsulta` VALUES (75,'Salbutamol (Aerossol 100 mcg/dose): Manter uso. Inalar 2 jatos com espaçador a cada 6 horas se falta de ar ou chiado.',16,77);
INSERT INTO `diagnosticoConsulta` VALUES (76,'Prednisolona (Solução oral 3 mg/mL): Manter uso. Administrar 1 mg/kg por via oral, 1 vez ao dia, por 5 dias.',17,77);
INSERT INTO `diagnosticoConsulta` VALUES (77,'Adapaleno (Gel 0,1%): Aplicar fina camada no rosto à noite, após higienização.',19,78);
INSERT INTO `diagnosticoConsulta` VALUES (78,'Hidrocortisona (Creme 1%): Aplicar nas lesões 2 vezes ao dia por 7 dias.',20,79);
INSERT INTO `diagnosticoConsulta` VALUES (79,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,80);
INSERT INTO `diagnosticoConsulta` VALUES (80,'Adapaleno (Gel 0,1%): Aplicar fina camada no rosto à noite, após higienização.',19,81);
INSERT INTO `diagnosticoConsulta` VALUES (81,'Salbutamol (Aerossol 100 mcg/dose): Manter uso. Inalar 2 jatos com espaçador a cada 6 horas se falta de ar ou chiado.',16,82);
INSERT INTO `diagnosticoConsulta` VALUES (82,'Prednisolona (Solução oral 3 mg/mL): Manter uso. Administrar 1 mg/kg por via oral, 1 vez ao dia, por 5 dias.',17,82);
INSERT INTO `diagnosticoConsulta` VALUES (83,'Apixabana (Comprimido 5 mg): Tomar 1 comprimido por via oral a cada 12 horas. Uso contínuo.',23,83);
INSERT INTO `diagnosticoConsulta` VALUES (84,'Metronidazol (Gel vaginal 100 mg/g): Aplicar 1 aplicador cheio por via vaginal ao deitar, por 7 noites.',26,84);
INSERT INTO `diagnosticoConsulta` VALUES (85,'Metformina (Comprimido 850 mg): Tomar 1 comprimido por via oral após o almoço e após o jantar. Uso contínuo.',4,85);
INSERT INTO `diagnosticoConsulta` VALUES (86,'Nitrofurantoína (Cápsula 100 mg): Tomar 1 cápsula por via oral a cada 6 horas por 7 dias.',9,86);
INSERT INTO `diagnosticoConsulta` VALUES (87,'Adapaleno (Gel 0,1%): Aplicar fina camada no rosto à noite, após higienização.',19,87);
INSERT INTO `diagnosticoConsulta` VALUES (88,'Metformina (Comprimido 850 mg): Tomar 1 comprimido por via oral após o almoço e após o jantar. Uso contínuo.',4,88);
INSERT INTO `diagnosticoConsulta` VALUES (89,'Omeprazol (Cápsula 20 mg): Tomar 1 cápsula em jejum, 30 minutos antes do café da manhã, por 8 semanas.',13,89);
INSERT INTO `diagnosticoConsulta` VALUES (90,'Sertralina (Comprimido 50 mg): Tomar 1 comprimido por via oral pela manhã. Reavaliar em 30 dias.',14,91);
INSERT INTO `diagnosticoConsulta` VALUES (91,'Dipirona sódica (Comprimido 500 mg): Tomar 1 comprimido por via oral a cada 6 horas se dor ou febre.',10,93);
INSERT INTO `diagnosticoConsulta` VALUES (92,'Dipirona sódica injetável (Ampola 1 g/2 mL): Aplicar 1 ampola por via intramuscular, dose única, na clínica.',28,93);
INSERT INTO `diagnosticoConsulta` VALUES (93,'Omeprazol (Cápsula 20 mg): Tomar 1 cápsula em jejum, 30 minutos antes do café da manhã, por 8 semanas.',13,94);
INSERT INTO `diagnosticoConsulta` VALUES (94,'Paracetamol (Comprimido 750 mg): Manter uso. Tomar 1 comprimido por via oral a cada 8 horas se dor ou febre.',11,95);
INSERT INTO `diagnosticoConsulta` VALUES (95,'Amoxicilina suspensão (Suspensão oral 250 mg/5 mL): Administrar a dose calculada pelo peso a cada 8 horas por 7 dias.',34,96);
INSERT INTO `diagnosticoConsulta` VALUES (96,'Paracetamol gotas (Solução oral 200 mg/mL): Administrar 1 gota por kg por via oral a cada 6 horas se dor ou febre.',33,96);
INSERT INTO `diagnosticoConsulta` VALUES (97,'Escitalopram (Comprimido 10 mg): Tomar 1 comprimido por via oral pela manhã. Reavaliar em 30 dias.',15,98);
INSERT INTO `diagnosticoConsulta` VALUES (98,'Adapaleno (Gel 0,1%): Aplicar fina camada no rosto à noite, após higienização.',19,100);
INSERT INTO `diagnosticoConsulta` VALUES (99,'Ciclopirox olamina (Esmalte 8%): Aplicar nas unhas afetadas em dias alternados.',21,101);
INSERT INTO `diagnosticoConsulta` VALUES (100,'Losartana potássica (Comprimido 50 mg): Tomar 1 comprimido por via oral a cada 24 horas. Uso contínuo.',1,103);
INSERT INTO `diagnosticoConsulta` VALUES (101,'Hidrocortisona (Creme 1%): Manter uso. Aplicar nas lesões 2 vezes ao dia por 7 dias.',20,104);
INSERT INTO `diagnosticoConsulta` VALUES (102,'Levotiroxina sódica (Comprimido 50 mcg): Manter uso. Tomar 1 comprimido em jejum, 30 minutos antes do café da manhã. Uso contínuo.',6,105);
INSERT INTO `diagnosticoConsulta` VALUES (103,'Adapaleno (Gel 0,1%): Aplicar fina camada no rosto à noite, após higienização.',19,106);
INSERT INTO `diagnosticoConsulta` VALUES (104,'Metformina (Comprimido 850 mg): Tomar 1 comprimido por via oral após o almoço e após o jantar. Uso contínuo.',4,107);
INSERT INTO `diagnosticoConsulta` VALUES (105,'Ciclopirox olamina (Esmalte 8%): Aplicar nas unhas afetadas em dias alternados.',21,108);
INSERT INTO `diagnosticoConsulta` VALUES (106,'Ciclopirox olamina (Esmalte 8%): Aplicar nas unhas afetadas em dias alternados.',21,110);
INSERT INTO `diagnosticoConsulta` VALUES (107,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,111);
INSERT INTO `diagnosticoConsulta` VALUES (108,'Sertralina (Comprimido 50 mg): Manter uso. Tomar 1 comprimido por via oral pela manhã. Reavaliar em 30 dias.',14,112);
INSERT INTO `diagnosticoConsulta` VALUES (109,'Omeprazol (Cápsula 20 mg): Manter uso. Tomar 1 cápsula em jejum, 30 minutos antes do café da manhã, por 8 semanas.',13,113);
INSERT INTO `diagnosticoConsulta` VALUES (110,'Dipirona sódica (Comprimido 500 mg): Tomar 1 comprimido por via oral a cada 6 horas se dor ou febre.',10,118);
INSERT INTO `diagnosticoConsulta` VALUES (111,'Dipirona sódica injetável (Ampola 1 g/2 mL): Aplicar 1 ampola por via intramuscular, dose única, na clínica.',28,118);
INSERT INTO `diagnosticoConsulta` VALUES (112,'Omeprazol (Cápsula 20 mg): Manter uso. Tomar 1 cápsula em jejum, 30 minutos antes do café da manhã, por 8 semanas.',13,119);
INSERT INTO `diagnosticoConsulta` VALUES (113,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,120);
INSERT INTO `diagnosticoConsulta` VALUES (114,'Sinvastatina (Comprimido 20 mg): Tomar 1 comprimido por via oral à noite. Uso contínuo.',5,122);
INSERT INTO `diagnosticoConsulta` VALUES (115,'Amoxicilina (Cápsula 500 mg): Tomar 1 cápsula por via oral a cada 8 horas por 7 dias.',7,123);
INSERT INTO `diagnosticoConsulta` VALUES (116,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,123);
INSERT INTO `diagnosticoConsulta` VALUES (117,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,124);
INSERT INTO `diagnosticoConsulta` VALUES (118,'Adapaleno (Gel 0,1%): Aplicar fina camada no rosto à noite, após higienização.',19,125);
INSERT INTO `diagnosticoConsulta` VALUES (119,'Losartana potássica (Comprimido 50 mg): Manter uso. Tomar 1 comprimido por via oral a cada 24 horas. Uso contínuo.',1,127);
INSERT INTO `diagnosticoConsulta` VALUES (120,'Ácido fólico (Comprimido 5 mg): Tomar 1 comprimido por via oral ao dia até o fim do primeiro trimestre.',25,131);
INSERT INTO `diagnosticoConsulta` VALUES (121,'Paracetamol (Comprimido 750 mg): Manter uso. Tomar 1 comprimido por via oral a cada 8 horas se dor ou febre.',11,133);
INSERT INTO `diagnosticoConsulta` VALUES (122,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,134);
INSERT INTO `diagnosticoConsulta` VALUES (123,'Ácido fólico (Comprimido 5 mg): Tomar 1 comprimido por via oral ao dia até o fim do primeiro trimestre.',25,135);
INSERT INTO `diagnosticoConsulta` VALUES (124,'Sertralina (Comprimido 50 mg): Tomar 1 comprimido por via oral pela manhã. Reavaliar em 30 dias.',14,138);
INSERT INTO `diagnosticoConsulta` VALUES (125,'Escitalopram (Comprimido 10 mg): Manter uso. Tomar 1 comprimido por via oral pela manhã. Reavaliar em 30 dias.',15,139);
INSERT INTO `diagnosticoConsulta` VALUES (126,'Paracetamol (Comprimido 750 mg): Tomar 1 comprimido por via oral a cada 8 horas se dor ou febre.',11,140);
INSERT INTO `diagnosticoConsulta` VALUES (127,'Dipirona sódica injetável (Ampola 1 g/2 mL): Aplicar 1 ampola por via intramuscular, dose única, na clínica.',28,140);
INSERT INTO `diagnosticoConsulta` VALUES (128,'Hidrocortisona (Creme 1%): Manter uso. Aplicar nas lesões 2 vezes ao dia por 7 dias.',20,141);
INSERT INTO `diagnosticoConsulta` VALUES (129,'Escitalopram (Comprimido 10 mg): Tomar 1 comprimido por via oral pela manhã. Reavaliar em 30 dias.',15,143);
INSERT INTO `diagnosticoConsulta` VALUES (130,'Hidrocortisona (Creme 1%): Manter uso. Aplicar nas lesões 2 vezes ao dia por 7 dias.',20,144);
INSERT INTO `diagnosticoConsulta` VALUES (131,'Amoxicilina suspensão (Suspensão oral 250 mg/5 mL): Administrar a dose calculada pelo peso a cada 8 horas por 7 dias.',34,145);
INSERT INTO `diagnosticoConsulta` VALUES (132,'Paracetamol gotas (Solução oral 200 mg/mL): Administrar 1 gota por kg por via oral a cada 6 horas se dor ou febre.',33,145);
INSERT INTO `diagnosticoConsulta` VALUES (133,'Losartana potássica (Comprimido 50 mg): Manter uso. Tomar 1 comprimido por via oral a cada 24 horas. Uso contínuo.',1,146);
INSERT INTO `diagnosticoConsulta` VALUES (134,'Hidroclorotiazida (Comprimido 25 mg): Manter uso. Tomar 1 comprimido por via oral pela manhã. Uso contínuo.',2,146);
INSERT INTO `diagnosticoConsulta` VALUES (135,'Losartana potássica (Comprimido 50 mg): Manter uso. Tomar 1 comprimido por via oral a cada 24 horas. Uso contínuo.',1,148);
INSERT INTO `diagnosticoConsulta` VALUES (136,'Omeprazol (Cápsula 20 mg): Manter uso. Tomar 1 cápsula em jejum, 30 minutos antes do café da manhã, por 8 semanas.',13,149);
INSERT INTO `diagnosticoConsulta` VALUES (137,'Dipirona sódica (Comprimido 500 mg): Tomar 1 comprimido por via oral a cada 6 horas se dor ou febre.',10,151);
INSERT INTO `diagnosticoConsulta` VALUES (138,'Losartana potássica (Comprimido 50 mg): Manter uso. Tomar 1 comprimido por via oral a cada 24 horas. Uso contínuo.',1,152);
INSERT INTO `diagnosticoConsulta` VALUES (139,'Sinvastatina (Comprimido 20 mg): Manter uso. Tomar 1 comprimido por via oral à noite. Uso contínuo.',5,154);
INSERT INTO `diagnosticoConsulta` VALUES (140,'Ácido fólico (Comprimido 5 mg): Tomar 1 comprimido por via oral ao dia até o fim do primeiro trimestre.',25,156);
INSERT INTO `diagnosticoConsulta` VALUES (141,'Adapaleno (Gel 0,1%): Aplicar fina camada no rosto à noite, após higienização.',19,157);
INSERT INTO `diagnosticoConsulta` VALUES (142,'Ácido fólico (Comprimido 5 mg): Tomar 1 comprimido por via oral ao dia até o fim do primeiro trimestre.',25,158);
INSERT INTO `diagnosticoConsulta` VALUES (143,'Topiramato (Comprimido 25 mg): Tomar 1 comprimido por via oral à noite. Uso contínuo.',22,160);
INSERT INTO `diagnosticoConsulta` VALUES (144,'Dipirona sódica (Comprimido 500 mg): Tomar 1 comprimido por via oral a cada 6 horas se dor ou febre.',10,160);
INSERT INTO `diagnosticoConsulta` VALUES (145,'Losartana potássica (Comprimido 50 mg): Manter uso. Tomar 1 comprimido por via oral a cada 24 horas. Uso contínuo.',1,161);
INSERT INTO `diagnosticoConsulta` VALUES (146,'Hidroclorotiazida (Comprimido 25 mg): Manter uso. Tomar 1 comprimido por via oral pela manhã. Uso contínuo.',2,161);
INSERT INTO `diagnosticoConsulta` VALUES (147,'Losartana potássica (Comprimido 50 mg): Manter uso. Tomar 1 comprimido por via oral a cada 24 horas. Uso contínuo.',1,162);
INSERT INTO `diagnosticoConsulta` VALUES (148,'Salbutamol (Aerossol 100 mcg/dose): Manter uso. Inalar 2 jatos com espaçador a cada 6 horas se falta de ar ou chiado.',16,163);
INSERT INTO `diagnosticoConsulta` VALUES (149,'Prednisolona (Solução oral 3 mg/mL): Manter uso. Administrar 1 mg/kg por via oral, 1 vez ao dia, por 5 dias.',17,163);
INSERT INTO `diagnosticoConsulta` VALUES (150,'Ciclopirox olamina (Esmalte 8%): Aplicar nas unhas afetadas em dias alternados.',21,164);
INSERT INTO `diagnosticoConsulta` VALUES (151,'Amoxicilina suspensão (Suspensão oral 250 mg/5 mL): Administrar a dose calculada pelo peso a cada 8 horas por 7 dias.',34,165);
INSERT INTO `diagnosticoConsulta` VALUES (152,'Paracetamol gotas (Solução oral 200 mg/mL): Administrar 1 gota por kg por via oral a cada 6 horas se dor ou febre.',33,165);
INSERT INTO `diagnosticoConsulta` VALUES (153,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,167);
INSERT INTO `diagnosticoConsulta` VALUES (154,'Topiramato (Comprimido 25 mg): Tomar 1 comprimido por via oral à noite. Uso contínuo.',22,168);
INSERT INTO `diagnosticoConsulta` VALUES (155,'Dipirona sódica (Comprimido 500 mg): Tomar 1 comprimido por via oral a cada 6 horas se dor ou febre.',10,168);
INSERT INTO `diagnosticoConsulta` VALUES (156,'Paracetamol (Comprimido 750 mg): Tomar 1 comprimido por via oral a cada 8 horas se dor ou febre.',11,171);
INSERT INTO `diagnosticoConsulta` VALUES (157,'Dipirona sódica injetável (Ampola 1 g/2 mL): Aplicar 1 ampola por via intramuscular, dose única, na clínica.',28,171);
INSERT INTO `diagnosticoConsulta` VALUES (158,'Amoxicilina (Cápsula 500 mg): Tomar 1 cápsula por via oral a cada 8 horas por 7 dias.',7,172);
INSERT INTO `diagnosticoConsulta` VALUES (159,'Metronidazol (Gel vaginal 100 mg/g): Aplicar 1 aplicador cheio por via vaginal ao deitar, por 7 noites.',26,174);
INSERT INTO `diagnosticoConsulta` VALUES (160,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,175);
INSERT INTO `diagnosticoConsulta` VALUES (161,'Sinvastatina (Comprimido 20 mg): Tomar 1 comprimido por via oral à noite. Uso contínuo.',5,176);
INSERT INTO `diagnosticoConsulta` VALUES (162,'Adapaleno (Gel 0,1%): Aplicar fina camada no rosto à noite, após higienização.',19,177);
INSERT INTO `diagnosticoConsulta` VALUES (163,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,178);
INSERT INTO `diagnosticoConsulta` VALUES (164,'Diclofenaco sódico injetável (Ampola 75 mg/3 mL): Aplicar 1 ampola por via intramuscular, dose única, na clínica.',27,178);
INSERT INTO `diagnosticoConsulta` VALUES (165,'Losartana potássica (Comprimido 50 mg): Manter uso. Tomar 1 comprimido por via oral a cada 24 horas. Uso contínuo.',1,179);
INSERT INTO `diagnosticoConsulta` VALUES (166,'Hidroclorotiazida (Comprimido 25 mg): Manter uso. Tomar 1 comprimido por via oral pela manhã. Uso contínuo.',2,179);
INSERT INTO `diagnosticoConsulta` VALUES (167,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,180);
INSERT INTO `diagnosticoConsulta` VALUES (168,'Adapaleno (Gel 0,1%): Aplicar fina camada no rosto à noite, após higienização.',19,181);
INSERT INTO `diagnosticoConsulta` VALUES (169,'Salbutamol (Aerossol 100 mcg/dose): Manter uso. Inalar 2 jatos com espaçador a cada 6 horas se falta de ar ou chiado.',16,182);
INSERT INTO `diagnosticoConsulta` VALUES (170,'Prednisolona (Solução oral 3 mg/mL): Manter uso. Administrar 1 mg/kg por via oral, 1 vez ao dia, por 5 dias.',17,182);
INSERT INTO `diagnosticoConsulta` VALUES (171,'Salbutamol (Aerossol 100 mcg/dose): Manter uso. Inalar 2 jatos com espaçador a cada 6 horas se falta de ar ou chiado.',16,183);
INSERT INTO `diagnosticoConsulta` VALUES (172,'Prednisolona (Solução oral 3 mg/mL): Manter uso. Administrar 1 mg/kg por via oral, 1 vez ao dia, por 5 dias.',17,183);
INSERT INTO `diagnosticoConsulta` VALUES (173,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,184);
INSERT INTO `diagnosticoConsulta` VALUES (174,'Sinvastatina (Comprimido 20 mg): Tomar 1 comprimido por via oral à noite. Uso contínuo.',5,185);
INSERT INTO `diagnosticoConsulta` VALUES (175,'Hidrocortisona (Creme 1%): Aplicar nas lesões 2 vezes ao dia por 7 dias.',20,189);
INSERT INTO `diagnosticoConsulta` VALUES (176,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,190);
INSERT INTO `diagnosticoConsulta` VALUES (177,'Ácido fólico (Comprimido 5 mg): Tomar 1 comprimido por via oral ao dia até o fim do primeiro trimestre.',25,193);
INSERT INTO `diagnosticoConsulta` VALUES (178,'Losartana potássica (Comprimido 50 mg): Tomar 1 comprimido por via oral a cada 24 horas. Uso contínuo.',1,196);
INSERT INTO `diagnosticoConsulta` VALUES (179,'Hidroclorotiazida (Comprimido 25 mg): Tomar 1 comprimido por via oral pela manhã. Uso contínuo.',2,196);
INSERT INTO `diagnosticoConsulta` VALUES (180,'Ciclopirox olamina (Esmalte 8%): Aplicar nas unhas afetadas em dias alternados.',21,198);
INSERT INTO `diagnosticoConsulta` VALUES (181,'Nitrofurantoína (Cápsula 100 mg): Tomar 1 cápsula por via oral a cada 6 horas por 7 dias.',9,200);
INSERT INTO `diagnosticoConsulta` VALUES (182,'Omeprazol (Cápsula 20 mg): Manter uso. Tomar 1 cápsula em jejum, 30 minutos antes do café da manhã, por 8 semanas.',13,201);
INSERT INTO `diagnosticoConsulta` VALUES (183,'Ciclopirox olamina (Esmalte 8%): Aplicar nas unhas afetadas em dias alternados.',21,202);
INSERT INTO `diagnosticoConsulta` VALUES (184,'Salbutamol (Aerossol 100 mcg/dose): Manter uso. Inalar 2 jatos com espaçador a cada 6 horas se falta de ar ou chiado.',16,204);
INSERT INTO `diagnosticoConsulta` VALUES (185,'Prednisolona (Solução oral 3 mg/mL): Manter uso. Administrar 1 mg/kg por via oral, 1 vez ao dia, por 5 dias.',17,204);
INSERT INTO `diagnosticoConsulta` VALUES (186,'Sertralina (Comprimido 50 mg): Tomar 1 comprimido por via oral pela manhã. Reavaliar em 30 dias.',14,205);
INSERT INTO `diagnosticoConsulta` VALUES (187,'Metformina (Comprimido 850 mg): Tomar 1 comprimido por via oral após o almoço e após o jantar. Uso contínuo.',4,206);
INSERT INTO `diagnosticoConsulta` VALUES (188,'Salbutamol (Aerossol 100 mcg/dose): Manter uso. Inalar 2 jatos com espaçador a cada 6 horas se falta de ar ou chiado.',16,207);
INSERT INTO `diagnosticoConsulta` VALUES (189,'Prednisolona (Solução oral 3 mg/mL): Manter uso. Administrar 1 mg/kg por via oral, 1 vez ao dia, por 5 dias.',17,207);
INSERT INTO `diagnosticoConsulta` VALUES (190,'Nitrofurantoína (Cápsula 100 mg): Tomar 1 cápsula por via oral a cada 6 horas por 7 dias.',9,209);
INSERT INTO `diagnosticoConsulta` VALUES (191,'Escitalopram (Comprimido 10 mg): Manter uso. Tomar 1 comprimido por via oral pela manhã. Reavaliar em 30 dias.',15,210);
INSERT INTO `diagnosticoConsulta` VALUES (192,'Azitromicina (Comprimido 500 mg): Tomar 1 comprimido por via oral a cada 24 horas por 3 dias.',8,211);
INSERT INTO `diagnosticoConsulta` VALUES (193,'Paracetamol (Comprimido 750 mg): Tomar 1 comprimido por via oral a cada 8 horas se dor ou febre.',11,211);
INSERT INTO `diagnosticoConsulta` VALUES (194,'Paracetamol gotas (Solução oral 200 mg/mL): Administrar 1 gota por kg por via oral a cada 6 horas se dor ou febre.',33,212);
INSERT INTO `diagnosticoConsulta` VALUES (195,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,213);
INSERT INTO `diagnosticoConsulta` VALUES (196,'Diclofenaco sódico injetável (Ampola 75 mg/3 mL): Aplicar 1 ampola por via intramuscular, dose única, na clínica.',27,213);
INSERT INTO `diagnosticoConsulta` VALUES (197,'Ciclopirox olamina (Esmalte 8%): Aplicar nas unhas afetadas em dias alternados.',21,214);
INSERT INTO `diagnosticoConsulta` VALUES (198,'Metformina (Comprimido 850 mg): Manter uso. Tomar 1 comprimido por via oral após o almoço e após o jantar. Uso contínuo.',4,215);
INSERT INTO `diagnosticoConsulta` VALUES (199,'Paracetamol (Comprimido 750 mg): Tomar 1 comprimido por via oral a cada 8 horas se dor ou febre.',11,216);
INSERT INTO `diagnosticoConsulta` VALUES (200,'Paracetamol (Comprimido 750 mg): Tomar 1 comprimido por via oral a cada 8 horas se dor ou febre.',11,217);
INSERT INTO `diagnosticoConsulta` VALUES (201,'Sinvastatina (Comprimido 20 mg): Manter uso. Tomar 1 comprimido por via oral à noite. Uso contínuo.',5,218);
INSERT INTO `diagnosticoConsulta` VALUES (202,'Ácido fólico (Comprimido 5 mg): Tomar 1 comprimido por via oral ao dia até o fim do primeiro trimestre.',25,219);
INSERT INTO `diagnosticoConsulta` VALUES (203,'Paracetamol gotas (Solução oral 200 mg/mL): Administrar 1 gota por kg por via oral a cada 6 horas se dor ou febre.',33,220);
INSERT INTO `diagnosticoConsulta` VALUES (204,'Losartana potássica (Comprimido 50 mg): Tomar 1 comprimido por via oral a cada 24 horas. Uso contínuo.',1,221);
INSERT INTO `diagnosticoConsulta` VALUES (205,'Paracetamol (Comprimido 750 mg): Tomar 1 comprimido por via oral a cada 8 horas se dor ou febre.',11,224);
INSERT INTO `diagnosticoConsulta` VALUES (206,'Dipirona sódica injetável (Ampola 1 g/2 mL): Aplicar 1 ampola por via intramuscular, dose única, na clínica.',28,224);
INSERT INTO `diagnosticoConsulta` VALUES (207,'Metformina (Comprimido 850 mg): Tomar 1 comprimido por via oral após o almoço e após o jantar. Uso contínuo.',4,226);
INSERT INTO `diagnosticoConsulta` VALUES (208,'Anlodipino (Comprimido 5 mg): Tomar 1 comprimido por via oral a cada 24 horas. Uso contínuo.',3,227);
INSERT INTO `diagnosticoConsulta` VALUES (209,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,228);
INSERT INTO `diagnosticoConsulta` VALUES (210,'Sertralina (Comprimido 50 mg): Tomar 1 comprimido por via oral pela manhã. Reavaliar em 30 dias.',14,230);
INSERT INTO `diagnosticoConsulta` VALUES (211,'Ciclopirox olamina (Esmalte 8%): Aplicar nas unhas afetadas em dias alternados.',21,231);
INSERT INTO `diagnosticoConsulta` VALUES (212,'Paracetamol (Comprimido 750 mg): Tomar 1 comprimido por via oral a cada 8 horas se dor ou febre.',11,232);
INSERT INTO `diagnosticoConsulta` VALUES (213,'Metronidazol (Gel vaginal 100 mg/g): Aplicar 1 aplicador cheio por via vaginal ao deitar, por 7 noites.',26,234);
INSERT INTO `diagnosticoConsulta` VALUES (214,'Dipirona sódica (Comprimido 500 mg): Tomar 1 comprimido por via oral a cada 6 horas se dor ou febre.',10,235);
INSERT INTO `diagnosticoConsulta` VALUES (215,'Metronidazol (Gel vaginal 100 mg/g): Aplicar 1 aplicador cheio por via vaginal ao deitar, por 7 noites.',26,236);
INSERT INTO `diagnosticoConsulta` VALUES (216,'Dipirona sódica (Comprimido 500 mg): Tomar 1 comprimido por via oral a cada 6 horas se dor ou febre.',10,237);
INSERT INTO `diagnosticoConsulta` VALUES (217,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,239);
INSERT INTO `diagnosticoConsulta` VALUES (218,'Salbutamol (Aerossol 100 mcg/dose): Manter uso. Inalar 2 jatos com espaçador a cada 6 horas se falta de ar ou chiado.',16,240);
INSERT INTO `diagnosticoConsulta` VALUES (219,'Prednisolona (Solução oral 3 mg/mL): Manter uso. Administrar 1 mg/kg por via oral, 1 vez ao dia, por 5 dias.',17,240);
INSERT INTO `diagnosticoConsulta` VALUES (220,'Ciclopirox olamina (Esmalte 8%): Aplicar nas unhas afetadas em dias alternados.',21,241);
INSERT INTO `diagnosticoConsulta` VALUES (221,'Ibuprofeno (Comprimido 600 mg): Tomar 1 comprimido por via oral a cada 8 horas, após as refeições, por 5 dias.',12,243);
INSERT INTO `diagnosticoConsulta` VALUES (222,'Apixabana (Comprimido 5 mg): Tomar 1 comprimido por via oral a cada 12 horas. Uso contínuo.',23,245);
INSERT INTO `diagnosticoConsulta` VALUES (223,'Adapaleno (Gel 0,1%): Aplicar fina camada no rosto à noite, após higienização.',19,248);
INSERT INTO `diagnosticoConsulta` VALUES (224,'Adapaleno (Gel 0,1%): Aplicar fina camada no rosto à noite, após higienização.',19,251);
INSERT INTO `diagnosticoConsulta` VALUES (225,'Paracetamol gotas (Solução oral 200 mg/mL): Administrar 1 gota por kg por via oral a cada 6 horas se dor ou febre.',33,252);
INSERT INTO `diagnosticoConsulta` VALUES (226,'Paracetamol (Comprimido 750 mg): Tomar 1 comprimido por via oral a cada 8 horas se dor ou febre.',11,253);
/*!40000 ALTER TABLE `diagnosticoConsulta` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `documentoPessoa` (
  `iddocumentoPessoa` int(11) NOT NULL AUTO_INCREMENT,
  `pessoa_idpessoa` int(11) NOT NULL,
  `tipoDocumento` enum('CPF','RG','CNS','CNH','Passaporte') NOT NULL COMMENT 'CNS = Cartão Nacional de Saúde (SUS).',
  `numero` varchar(30) NOT NULL,
  `orgaoEmissor` varchar(20) DEFAULT NULL,
  `dataEmissao` date DEFAULT NULL,
  PRIMARY KEY (`iddocumentoPessoa`),
  UNIQUE KEY `iddocumentoPessoa_UNIQUE` (`iddocumentoPessoa`),
  UNIQUE KEY `tipoDocumento_numero_UNIQUE` (`tipoDocumento`,`numero`),
  KEY `fk_documentoPessoa_pessoa1_idx` (`pessoa_idpessoa`),
  CONSTRAINT `fk_documentoPessoa_pessoa1` FOREIGN KEY (`pessoa_idpessoa`) REFERENCES `pessoa` (`idpessoa`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=139 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Documentos de identificação de qualquer pessoa do sistema.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `documentoPessoa` WRITE;
/*!40000 ALTER TABLE `documentoPessoa` DISABLE KEYS */;
INSERT INTO `documentoPessoa` VALUES (1,1,'CPF','89923202305','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (2,2,'CPF','37792993051','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (3,2,'RG','49.219.001-7','SSP-SP','2013-03-19');
INSERT INTO `documentoPessoa` VALUES (4,3,'CPF','01236079736','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (5,3,'RG','34.539.913-0','SSP-SP','2012-02-14');
INSERT INTO `documentoPessoa` VALUES (6,4,'CPF','95865907476','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (7,4,'RG','00.092.321-2','SSP-SP','2000-08-05');
INSERT INTO `documentoPessoa` VALUES (8,5,'CPF','62449526340','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (9,5,'RG','31.322.755-5','SSP-SP','2019-03-05');
INSERT INTO `documentoPessoa` VALUES (10,6,'CPF','88339204963','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (11,7,'CPF','26052632402','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (12,8,'CPF','58170372623','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (13,9,'CPF','69705980209','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (14,10,'CPF','70660842688','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (15,11,'CPF','55438410607','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (16,11,'RG','17.440.699-0','SSP-SP','2018-01-02');
INSERT INTO `documentoPessoa` VALUES (17,12,'CPF','29925321697','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (18,12,'RG','62.736.153-8','SSP-SP','2009-06-07');
INSERT INTO `documentoPessoa` VALUES (19,13,'CPF','50112145400','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (20,14,'CPF','30881980412','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (21,14,'RG','26.447.685-7','SSP-SP','2016-02-12');
INSERT INTO `documentoPessoa` VALUES (22,15,'CPF','52549423712','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (23,16,'CPF','00960058230','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (24,17,'CPF','06021070593','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (25,17,'RG','01.887.043-7','SSP-SP','2021-09-05');
INSERT INTO `documentoPessoa` VALUES (26,18,'CPF','08451892809','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (27,19,'CPF','92509347500','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (28,20,'CPF','24518099303','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (29,20,'RG','81.891.794-4','SSP-SP','2011-01-03');
INSERT INTO `documentoPessoa` VALUES (30,21,'CPF','72773257294','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (31,22,'CPF','63527438203','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (32,23,'CPF','41936001900','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (33,23,'RG','98.732.393-7','SSP-SP','2025-04-11');
INSERT INTO `documentoPessoa` VALUES (34,24,'CPF','13971378277','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (35,24,'RG','10.497.808-6','SSP-SP','2009-02-06');
INSERT INTO `documentoPessoa` VALUES (36,25,'CPF','23495001107','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (37,25,'RG','14.494.594-9','SSP-SP','2022-10-21');
INSERT INTO `documentoPessoa` VALUES (38,26,'CPF','89656089456','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (39,26,'RG','84.266.607-9','SSP-SP','2015-06-07');
INSERT INTO `documentoPessoa` VALUES (40,27,'CPF','57282617520','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (41,28,'CPF','73410563806','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (42,28,'RG','77.247.151-5','SSP-SP','2002-01-26');
INSERT INTO `documentoPessoa` VALUES (43,29,'CPF','76690984060','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (44,30,'CPF','00470599316','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (45,31,'CPF','57633913223','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (46,32,'CPF','50880723920','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (47,33,'CPF','09646761410','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (48,34,'CPF','31458780422','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (49,35,'CPF','43182024108','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (50,36,'CPF','19182769605','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (51,37,'CPF','51310767734','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (52,38,'CPF','06198736121','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (53,39,'CPF','32908513706','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (54,39,'RG','38.700.901-2','SSP-SP','2018-08-23');
INSERT INTO `documentoPessoa` VALUES (55,40,'CPF','16185626578','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (56,40,'RG','46.706.760-4','SSP-SP','2020-10-27');
INSERT INTO `documentoPessoa` VALUES (57,41,'CPF','68564475820','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (58,41,'RG','40.606.572-4','SSP-MG','2024-03-02');
INSERT INTO `documentoPessoa` VALUES (59,42,'CPF','12979844632','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (60,42,'RG','52.239.811-3','SSP-SP','2024-12-25');
INSERT INTO `documentoPessoa` VALUES (61,43,'CPF','39828748150','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (62,44,'CPF','59653863541','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (63,45,'CPF','98412131096','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (64,45,'RG','00.486.001-5','SSP-SP','2021-09-09');
INSERT INTO `documentoPessoa` VALUES (65,46,'CPF','13756266559','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (66,47,'CPF','25629272497','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (67,48,'CPF','40495590568','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (68,49,'CPF','02512973069','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (69,50,'CPF','90041788648','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (70,50,'RG','77.757.934-2','SSP-SP','2024-01-11');
INSERT INTO `documentoPessoa` VALUES (71,51,'CPF','77970138535','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (72,52,'CPF','69936999401','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (73,53,'CPF','15198871672','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (74,54,'CPF','67444156387','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (75,54,'RG','70.805.925-6','SSP-SP','2013-10-14');
INSERT INTO `documentoPessoa` VALUES (76,55,'CPF','79100863505','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (77,55,'RG','16.830.157-3','SSP-SP','2024-05-20');
INSERT INTO `documentoPessoa` VALUES (78,56,'CPF','44726690809','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (79,56,'RG','10.263.011-0','SSP-SP','2002-07-19');
INSERT INTO `documentoPessoa` VALUES (80,57,'CPF','29097239419','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (81,58,'CPF','30184873207','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (82,58,'RG','20.862.744-3','SSP-SP','2009-01-20');
INSERT INTO `documentoPessoa` VALUES (83,59,'CPF','26789576916','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (84,60,'CPF','49964219164','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (85,60,'RG','05.073.913-9','SSP-SP','2011-06-16');
INSERT INTO `documentoPessoa` VALUES (86,61,'CPF','53191078975','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (87,62,'CPF','14712428970','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (88,62,'RG','49.048.621-9','SSP-SP','2000-07-28');
INSERT INTO `documentoPessoa` VALUES (89,63,'CPF','50814309518','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (90,64,'CPF','10790270765','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (91,65,'CPF','68858245342','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (92,66,'CPF','16193488103','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (93,67,'CPF','06421403085','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (94,67,'RG','25.728.053-0','SSP-SP','2023-06-28');
INSERT INTO `documentoPessoa` VALUES (95,68,'CPF','20555841383','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (96,68,'RG','43.127.836-7','SSP-SP','2007-01-11');
INSERT INTO `documentoPessoa` VALUES (97,69,'CPF','77354048160','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (98,69,'RG','81.435.064-0','SSP-SP','2006-04-04');
INSERT INTO `documentoPessoa` VALUES (99,70,'CPF','65617575481','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (100,70,'RG','11.115.615-1','SSP-SP','2009-01-11');
INSERT INTO `documentoPessoa` VALUES (101,71,'CPF','52324464799','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (102,72,'CPF','29040914087','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (103,72,'RG','73.471.696-8','SSP-SP','2020-04-19');
INSERT INTO `documentoPessoa` VALUES (104,73,'CPF','64305239000','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (105,73,'RG','49.861.011-8','SSP-SP','2006-10-23');
INSERT INTO `documentoPessoa` VALUES (106,74,'CPF','09458714141','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (107,75,'CPF','30306643502','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (108,76,'CPF','33313506569','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (109,77,'CPF','10828353581','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (110,77,'RG','88.371.855-5','SSP-SP','2021-10-23');
INSERT INTO `documentoPessoa` VALUES (111,78,'CPF','52461710198','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (112,78,'RG','44.724.813-1','SSP-SP','2025-07-08');
INSERT INTO `documentoPessoa` VALUES (113,79,'CPF','76718413828','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (114,79,'RG','30.440.540-8','SSP-SP','2025-07-30');
INSERT INTO `documentoPessoa` VALUES (115,80,'CPF','60467353433','Receita Federal',NULL);
INSERT INTO `documentoPessoa` VALUES (116,29,'CNS','254373123512720',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (117,32,'CNS','249388041188244',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (118,35,'CNS','274783443762680',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (119,41,'CNS','142912634056279',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (120,43,'CNS','226521190471731',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (121,44,'CNS','194569872202219',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (122,48,'CNS','179067223406939',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (123,49,'CNS','240025666326797',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (124,50,'CNS','709695900284702',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (125,51,'CNS','764859613521522',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (126,53,'CNS','290911932735089',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (127,55,'CNS','173562289043591',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (128,57,'CNS','715312190974953',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (129,58,'CNS','794346706401398',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (130,59,'CNS','146853156886727',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (131,62,'CNS','257802399022177',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (132,65,'CNS','774906262904249',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (133,70,'CNS','729508210289479',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (134,72,'CNS','276189289815200',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (135,73,'CNS','224364289246273',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (136,74,'CNS','205421879849521',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (137,79,'CNS','278989004995037',NULL,NULL);
INSERT INTO `documentoPessoa` VALUES (138,21,'CNS','255123651106553',NULL,NULL);
/*!40000 ALTER TABLE `documentoPessoa` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `endereco` (
  `idendereco` int(11) NOT NULL,
  `logradouro` varchar(120) NOT NULL,
  `bairro` varchar(100) NOT NULL,
  `CEP` varchar(8) NOT NULL,
  `cidade` varchar(160) NOT NULL,
  `estado` varchar(2) NOT NULL,
  PRIMARY KEY (`idendereco`),
  UNIQUE KEY `idendereco_UNIQUE` (`idendereco`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `endereco` WRITE;
/*!40000 ALTER TABLE `endereco` DISABLE KEYS */;
INSERT INTO `endereco` VALUES (1,'Rua São José','Mooca','03337322','São Paulo','SP');
INSERT INTO `endereco` VALUES (2,'Rua Marechal Deodoro','Barão Geraldo','13096803','Campinas','SP');
INSERT INTO `endereco` VALUES (3,'Rua Padre Anchieta','Centro','07144076','Guarulhos','SP');
INSERT INTO `endereco` VALUES (4,'Rua Monteiro Lobato','Vila Mariana','02806145','São Paulo','SP');
INSERT INTO `endereco` VALUES (5,'Avenida Paulista','Bela Vista','01310100','São Paulo','SP');
INSERT INTO `endereco` VALUES (6,'Rua Coronel Quirino','Cambuí','13025000','Campinas','SP');
INSERT INTO `endereco` VALUES (7,'Avenida Ana Costa','Gonzaga','11060000','Santos','SP');
INSERT INTO `endereco` VALUES (8,'Rua Tuiuti','Tatuapé','03081000','São Paulo','SP');
INSERT INTO `endereco` VALUES (9,'Rua Duque de Caxias','Ipiranga','01165466','São Paulo','SP');
INSERT INTO `endereco` VALUES (10,'Rua Monteiro Lobato','Guanabara','13043618','Campinas','SP');
INSERT INTO `endereco` VALUES (11,'Rua Dom Pedro II','Aparecida','11004949','Santos','SP');
INSERT INTO `endereco` VALUES (12,'Rua XV de Novembro','Butantã','02092239','São Paulo','SP');
INSERT INTO `endereco` VALUES (13,'Rua Tiradentes','Cambuí','13026686','Campinas','SP');
INSERT INTO `endereco` VALUES (14,'Avenida Independência','Butantã','01872485','São Paulo','SP');
INSERT INTO `endereco` VALUES (15,'Rua Duque de Caxias','Vila Mathias','11076634','Santos','SP');
INSERT INTO `endereco` VALUES (16,'Rua das Palmeiras','Butantã','05388518','São Paulo','SP');
INSERT INTO `endereco` VALUES (17,'Rua Visconde de Mauá','Butantã','02336834','São Paulo','SP');
INSERT INTO `endereco` VALUES (18,'Rua Sete de Setembro','Ponta da Praia','11067902','Santos','SP');
INSERT INTO `endereco` VALUES (19,'Rua Padre Anchieta','Botafogo','13026942','Campinas','SP');
INSERT INTO `endereco` VALUES (20,'Rua das Palmeiras','Mooca','04361346','São Paulo','SP');
INSERT INTO `endereco` VALUES (21,'Avenida Getúlio Vargas','Butantã','04091930','São Paulo','SP');
INSERT INTO `endereco` VALUES (22,'Avenida Independência','Botafogo','13010866','Campinas','SP');
INSERT INTO `endereco` VALUES (23,'Rua Duque de Caxias','Butantã','03133286','São Paulo','SP');
INSERT INTO `endereco` VALUES (24,'Avenida Independência','Mooca','04506019','São Paulo','SP');
INSERT INTO `endereco` VALUES (25,'Rua Carlos Gomes','Km 18','06038032','Osasco','SP');
INSERT INTO `endereco` VALUES (26,'Rua Marechal Deodoro','Barão Geraldo','13100847','Campinas','SP');
INSERT INTO `endereco` VALUES (27,'Rua das Palmeiras','Centro','13271444','Valinhos','SP');
INSERT INTO `endereco` VALUES (28,'Rua Cecília Meireles','Vila Mathias','11082126','Santos','SP');
INSERT INTO `endereco` VALUES (29,'Rua Monteiro Lobato','Itararé','11342289','São Vicente','SP');
INSERT INTO `endereco` VALUES (30,'Rua dos Ipês','Tatuapé','04761369','São Paulo','SP');
INSERT INTO `endereco` VALUES (31,'Avenida Brasil','Gopoúva','07364757','Guarulhos','SP');
INSERT INTO `endereco` VALUES (32,'Rua das Palmeiras','Guanabara','13124538','Campinas','SP');
INSERT INTO `endereco` VALUES (33,'Rua Cecília Meireles','Guanabara','13025940','Campinas','SP');
INSERT INTO `endereco` VALUES (34,'Rua Tiradentes','Embaré','11049249','Santos','SP');
INSERT INTO `endereco` VALUES (35,'Rua dos Ipês','Itararé','11397863','São Vicente','SP');
INSERT INTO `endereco` VALUES (36,'Rua Floriano Peixoto','Tatuapé','05855116','São Paulo','SP');
INSERT INTO `endereco` VALUES (37,'Rua Sete de Setembro','Ipiranga','04471691','São Paulo','SP');
INSERT INTO `endereco` VALUES (38,'Rua São José','Jardim Paiquerê','13274203','Valinhos','SP');
INSERT INTO `endereco` VALUES (39,'Rua José Bonifácio','Santana','02910734','São Paulo','SP');
INSERT INTO `endereco` VALUES (40,'Rua Monteiro Lobato','Vila Santana','13270424','Valinhos','SP');
INSERT INTO `endereco` VALUES (41,'Rua Padre Anchieta','Pinheiros','01026645','São Paulo','SP');
INSERT INTO `endereco` VALUES (42,'Rua Santos Dumont','Centro','07218036','Guarulhos','SP');
INSERT INTO `endereco` VALUES (43,'Rua Marechal Deodoro','Vila Santana','13277240','Valinhos','SP');
INSERT INTO `endereco` VALUES (44,'Rua Marechal Deodoro','Jardim Agu','06047746','Osasco','SP');
INSERT INTO `endereco` VALUES (45,'Rua Floriano Peixoto','Presidente Altino','06188830','Osasco','SP');
INSERT INTO `endereco` VALUES (46,'Rua José Bonifácio','Botafogo','13038705','Campinas','SP');
INSERT INTO `endereco` VALUES (47,'Rua das Flores','Vila Mariana','01554266','São Paulo','SP');
INSERT INTO `endereco` VALUES (48,'Rua Barão do Rio Branco','Boqueirão','11098664','Santos','SP');
INSERT INTO `endereco` VALUES (49,'Rua Santos Dumont','Savassi','30537314','Belo Horizonte','MG');
INSERT INTO `endereco` VALUES (50,'Rua Santos Dumont','Jardim Paiquerê','13270174','Valinhos','SP');
INSERT INTO `endereco` VALUES (51,'Rua XV de Novembro','Itararé','11326886','São Vicente','SP');
INSERT INTO `endereco` VALUES (52,'Rua Duque de Caxias','Aparecida','11045402','Santos','SP');
INSERT INTO `endereco` VALUES (53,'Rua Visconde de Mauá','Jardim Chapadão','13087463','Campinas','SP');
INSERT INTO `endereco` VALUES (54,'Avenida Independência','Bela Vista','03821614','São Paulo','SP');
INSERT INTO `endereco` VALUES (55,'Rua Dom Pedro II','Embaré','11014855','Santos','SP');
INSERT INTO `endereco` VALUES (56,'Rua José Bonifácio','Jardim Paiquerê','13278196','Valinhos','SP');
INSERT INTO `endereco` VALUES (57,'Rua dos Ipês','Centro','11361595','São Vicente','SP');
INSERT INTO `endereco` VALUES (58,'Rua Sete de Setembro','Taquaral','13080184','Campinas','SP');
INSERT INTO `endereco` VALUES (59,'Rua Cecília Meireles','Vila Mariana','02705105','São Paulo','SP');
INSERT INTO `endereco` VALUES (60,'Rua José Bonifácio','Vila Mathias','11013292','Santos','SP');
INSERT INTO `endereco` VALUES (61,'Rua Sete de Setembro','Centro','13274561','Valinhos','SP');
INSERT INTO `endereco` VALUES (62,'Rua Santos Dumont','Moema','05416308','São Paulo','SP');
INSERT INTO `endereco` VALUES (63,'Rua Carlos Gomes','Botafogo','13033179','Campinas','SP');
INSERT INTO `endereco` VALUES (64,'Rua das Flores','Guanabara','13011120','Campinas','SP');
INSERT INTO `endereco` VALUES (65,'Rua Monteiro Lobato','Centro','11375119','São Vicente','SP');
INSERT INTO `endereco` VALUES (66,'Rua Duque de Caxias','Ponta da Praia','11051697','Santos','SP');
INSERT INTO `endereco` VALUES (67,'Rua Barão do Rio Branco','Pinheiros','02904292','São Paulo','SP');
INSERT INTO `endereco` VALUES (68,'Rua Carlos Gomes','Embaré','11049845','Santos','SP');
INSERT INTO `endereco` VALUES (69,'Rua Barão do Rio Branco','Macedo','07222781','Guarulhos','SP');
INSERT INTO `endereco` VALUES (70,'Rua Benjamin Constant','Embaré','11063648','Santos','SP');
INSERT INTO `endereco` VALUES (71,'Rua Rui Barbosa','Perdizes','02396349','São Paulo','SP');
INSERT INTO `endereco` VALUES (72,'Rua Sete de Setembro','Vila Augusta','07018287','Guarulhos','SP');
INSERT INTO `endereco` VALUES (73,'Rua dos Ipês','Pinheiros','02167372','São Paulo','SP');
INSERT INTO `endereco` VALUES (74,'Rua das Flores','Cambuí','13001731','Campinas','SP');
INSERT INTO `endereco` VALUES (75,'Rua das Palmeiras','Santana','05193649','São Paulo','SP');
INSERT INTO `endereco` VALUES (76,'Rua Padre Anchieta','Vila Augusta','07068680','Guarulhos','SP');
INSERT INTO `endereco` VALUES (77,'Rua José Bonifácio','Vila Mathias','11011265','Santos','SP');
INSERT INTO `endereco` VALUES (78,'Rua Dom Pedro II','Taquaral','13040692','Campinas','SP');
INSERT INTO `endereco` VALUES (79,'Rua XV de Novembro','Ponta da Praia','11056093','Santos','SP');
INSERT INTO `endereco` VALUES (80,'Rua Monteiro Lobato','Presidente Altino','06080707','Osasco','SP');
INSERT INTO `endereco` VALUES (81,'Rua Monteiro Lobato','Jardim Agu','06057405','Osasco','SP');
INSERT INTO `endereco` VALUES (82,'Rua Barão do Rio Branco','Guanabara','13060911','Campinas','SP');
INSERT INTO `endereco` VALUES (83,'Rua Dom Pedro II','Bela Vista','04748368','São Paulo','SP');
INSERT INTO `endereco` VALUES (84,'Rua Santos Dumont','Boqueirão','11004708','Santos','SP');
INSERT INTO `endereco` VALUES (85,'Avenida Brasil','Boqueirão','11076630','Santos','SP');
INSERT INTO `endereco` VALUES (86,'Rua dos Ipês','Ponta da Praia','11067026','Santos','SP');
INSERT INTO `endereco` VALUES (87,'Rua XV de Novembro','Pinheiros','05765451','São Paulo','SP');
INSERT INTO `endereco` VALUES (88,'Rua Santos Dumont','Jardim Paiquerê','13274851','Valinhos','SP');
/*!40000 ALTER TABLE `endereco` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `escalaAtendimento` (
  `idescalaAtendimento` int(11) NOT NULL AUTO_INCREMENT,
  `medico_idpessoa` int(11) NOT NULL,
  `especialidade_idespecialidade` int(11) NOT NULL,
  `sala_idsala` int(11) NOT NULL,
  `diaSemana` tinyint(4) NOT NULL COMMENT 'Mesmo padrão de DAYOFWEEK(): 1 = Domingo, 2 = Segunda ... 7 = Sábado.',
  `horaInicio` time NOT NULL,
  `horaFim` time NOT NULL,
  `duracaoConsultaMinutos` smallint(6) NOT NULL DEFAULT 30,
  `vigenciaInicio` date NOT NULL,
  `vigenciaFim` date DEFAULT NULL COMMENT 'NULL = escala vigente sem data de término.',
  PRIMARY KEY (`idescalaAtendimento`),
  UNIQUE KEY `idescalaAtendimento_UNIQUE` (`idescalaAtendimento`),
  KEY `fk_escalaAtendimento_pessoa1_idx` (`medico_idpessoa`),
  KEY `fk_escalaAtendimento_especialidade1_idx` (`especialidade_idespecialidade`),
  KEY `fk_escalaAtendimento_sala1_idx` (`sala_idsala`),
  CONSTRAINT `fk_escalaAtendimento_especialidade1` FOREIGN KEY (`especialidade_idespecialidade`) REFERENCES `especialidade` (`idespecialidade`) ON UPDATE CASCADE,
  CONSTRAINT `fk_escalaAtendimento_pessoa1` FOREIGN KEY (`medico_idpessoa`) REFERENCES `pessoa` (`idpessoa`) ON UPDATE CASCADE,
  CONSTRAINT `fk_escalaAtendimento_sala1` FOREIGN KEY (`sala_idsala`) REFERENCES `sala` (`idsala`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Grade semanal de atendimento dos médicos por sala e especialidade.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `escalaAtendimento` WRITE;
/*!40000 ALTER TABLE `escalaAtendimento` DISABLE KEYS */;
INSERT INTO `escalaAtendimento` VALUES (1,1,1,1,2,'08:00:00','12:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (2,1,1,1,4,'08:00:00','12:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (3,1,1,1,6,'13:00:00','17:00:00',30,'2025-07-01','2026-08-31');
INSERT INTO `escalaAtendimento` VALUES (4,1,1,1,6,'08:00:00','12:00:00',30,'2026-09-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (5,2,1,8,3,'08:00:00','12:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (6,2,7,8,5,'13:00:00','17:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (7,3,1,15,2,'13:00:00','17:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (8,3,1,15,5,'08:00:00','12:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (9,4,2,1,3,'13:00:00','17:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (10,4,2,15,6,'08:00:00','12:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (11,5,2,8,4,'08:00:00','12:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (12,6,3,1,5,'08:00:00','12:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (13,6,3,1,2,'13:00:00','17:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (14,7,3,15,3,'08:00:00','12:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (15,7,3,15,4,'13:00:00','17:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (16,7,3,8,6,'08:00:00','12:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (17,8,4,1,4,'13:00:00','17:00:00',20,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (18,8,4,8,2,'08:00:00','12:00:00',20,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (19,9,5,2,6,'08:00:00','12:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (20,9,5,1,3,'08:00:00','12:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (21,10,5,15,2,'08:00:00','12:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (22,10,5,15,5,'13:00:00','17:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (23,11,6,8,4,'13:00:00','17:00:00',20,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (24,11,6,15,3,'13:00:00','17:00:00',20,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (25,12,7,1,5,'13:00:00','17:00:00',30,'2025-07-01','2026-06-30');
INSERT INTO `escalaAtendimento` VALUES (26,13,8,2,2,'08:00:00','12:00:00',60,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (27,13,8,2,4,'08:00:00','12:00:00',60,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (28,14,9,8,5,'08:00:00','12:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (29,14,9,2,6,'13:00:00','17:00:00',30,'2025-07-01',NULL);
INSERT INTO `escalaAtendimento` VALUES (30,15,7,2,5,'13:00:00','17:00:00',30,'2026-07-15',NULL);
/*!40000 ALTER TABLE `escalaAtendimento` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `especialidade` (
  `idespecialidade` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(120) NOT NULL,
  PRIMARY KEY (`idespecialidade`),
  UNIQUE KEY `idespecialidade_UNIQUE` (`idespecialidade`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `especialidade` WRITE;
/*!40000 ALTER TABLE `especialidade` DISABLE KEYS */;
INSERT INTO `especialidade` VALUES (1,'Clínica Médica');
INSERT INTO `especialidade` VALUES (2,'Cardiologia');
INSERT INTO `especialidade` VALUES (3,'Pediatria');
INSERT INTO `especialidade` VALUES (4,'Dermatologia');
INSERT INTO `especialidade` VALUES (5,'Ginecologia e Obstetrícia');
INSERT INTO `especialidade` VALUES (6,'Ortopedia e Traumatologia');
INSERT INTO `especialidade` VALUES (7,'Endocrinologia');
INSERT INTO `especialidade` VALUES (8,'Psiquiatria');
INSERT INTO `especialidade` VALUES (9,'Neurologia');
INSERT INTO `especialidade` VALUES (10,'Enfermagem');
/*!40000 ALTER TABLE `especialidade` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `exame` (
  `idexame` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(120) NOT NULL,
  `codigoTUSS` varchar(10) DEFAULT NULL COMMENT 'Terminologia Unificada da Saúde Suplementar (ANS).',
  `tipoExame` enum('Laboratorial','Imagem','Cardiológico','Funcional','Anatomopatológico','Outro') NOT NULL,
  `preparo` mediumtext DEFAULT NULL COMMENT 'Orientações ao paciente (jejum, suspensão de medicação etc.).',
  `prazoResultadoDias` tinyint(4) NOT NULL DEFAULT 1,
  `valorParticular` decimal(10,2) NOT NULL,
  PRIMARY KEY (`idexame`),
  UNIQUE KEY `idexame_UNIQUE` (`idexame`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Catálogo de exames oferecidos ou solicitados.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `exame` WRITE;
/*!40000 ALTER TABLE `exame` DISABLE KEYS */;
INSERT INTO `exame` VALUES (1,'Hemograma completo','42024441','Laboratorial',NULL,1,25.00);
INSERT INTO `exame` VALUES (2,'Glicose de jejum','48521867','Laboratorial','Jejum de 8 horas.',1,15.00);
INSERT INTO `exame` VALUES (3,'Hemoglobina glicada (HbA1c)','42642848','Laboratorial',NULL,2,40.00);
INSERT INTO `exame` VALUES (4,'Perfil lipídico','47826068','Laboratorial','Jejum de 12 horas.',2,45.00);
INSERT INTO `exame` VALUES (5,'TSH','47070972','Laboratorial',NULL,3,38.00);
INSERT INTO `exame` VALUES (6,'Creatinina','44494454','Laboratorial',NULL,1,15.00);
INSERT INTO `exame` VALUES (7,'Urina tipo 1 (EAS)','46116214','Laboratorial','Coletar a primeira urina da manhã.',1,20.00);
INSERT INTO `exame` VALUES (8,'Urocultura','41952449','Laboratorial','Coletar jato médio da primeira urina da manhã.',4,35.00);
INSERT INTO `exame` VALUES (9,'Eletrocardiograma','47901907','Cardiológico',NULL,1,80.00);
INSERT INTO `exame` VALUES (10,'Ecocardiograma transtorácico','46110396','Imagem',NULL,3,350.00);
INSERT INTO `exame` VALUES (11,'Teste ergométrico','47236699','Cardiológico','Usar roupa e calçado confortáveis.',2,280.00);
INSERT INTO `exame` VALUES (12,'Raio-X de tórax','42748312','Imagem',NULL,1,90.00);
INSERT INTO `exame` VALUES (13,'Raio-X de tornozelo','40822534','Imagem',NULL,1,85.00);
INSERT INTO `exame` VALUES (14,'Ultrassonografia obstétrica','43391209','Imagem','Bexiga cheia.',1,220.00);
INSERT INTO `exame` VALUES (15,'Ultrassonografia de ombro','42535498','Imagem',NULL,2,210.00);
INSERT INTO `exame` VALUES (16,'Ressonância magnética de joelho','46867525','Imagem','Retirar objetos metálicos.',5,900.00);
INSERT INTO `exame` VALUES (17,'Ressonância magnética de crânio','45399019','Imagem','Retirar objetos metálicos. Jejum de 4 horas se houver contraste.',5,1100.00);
INSERT INTO `exame` VALUES (18,'Eletroencefalograma','48702151','Funcional','Cabelos limpos e secos, sem creme.',3,250.00);
INSERT INTO `exame` VALUES (19,'Endoscopia digestiva alta','47029084','Funcional','Jejum de 8 horas. Necessário acompanhante.',3,450.00);
INSERT INTO `exame` VALUES (20,'Colpocitologia oncótica (Papanicolau)','47654802','Anatomopatológico','Evitar relações sexuais e duchas vaginais nas 48 horas anteriores.',10,70.00);
INSERT INTO `exame` VALUES (21,'Exame micológico direto','48022517','Laboratorial','Não usar antifúngico tópico nos 7 dias anteriores.',7,45.00);
/*!40000 ALTER TABLE `exame` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `fornecedor` (
  `idfornecedor` int(11) NOT NULL AUTO_INCREMENT,
  `razaoSocial` varchar(180) NOT NULL,
  `nomeFantasia` varchar(120) DEFAULT NULL,
  `CNPJ` varchar(14) NOT NULL,
  `telefone` varchar(11) DEFAULT NULL,
  `email` varchar(120) DEFAULT NULL,
  `numeroEndereco` varchar(45) NOT NULL,
  `complemento` varchar(45) DEFAULT NULL,
  `endereco_idendereco` int(11) NOT NULL,
  PRIMARY KEY (`idfornecedor`),
  UNIQUE KEY `idfornecedor_UNIQUE` (`idfornecedor`),
  UNIQUE KEY `CNPJ_UNIQUE` (`CNPJ`),
  KEY `fk_fornecedor_endereco1_idx` (`endereco_idendereco`),
  CONSTRAINT `fk_fornecedor_endereco1` FOREIGN KEY (`endereco_idendereco`) REFERENCES `endereco` (`idendereco`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Distribuidoras e laboratórios que fornecem medicações.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `fornecedor` WRITE;
/*!40000 ALTER TABLE `fornecedor` DISABLE KEYS */;
INSERT INTO `fornecedor` VALUES (1,'Distribuidora MedSul Ltda','MedSul','20747481000100','1138542565','vendas@medsul.com.br','2482',NULL,1);
INSERT INTO `fornecedor` VALUES (2,'Farmalog Distribuidora de Medicamentos Ltda','Farmalog','89254641000186','1923730218','vendas@farmalog.com.br','2429',NULL,2);
INSERT INTO `fornecedor` VALUES (3,'Hospitalar Brasil Comércio de Produtos Médicos Ltda','Hospitalar Brasil','86804420000146','1141525763','vendas@hospitalarbrasil.com.br','3105',NULL,3);
INSERT INTO `fornecedor` VALUES (4,'Laboratório Santa Clara Farmacêutica S.A.','Santa Clara','92295553000137','1152397531','vendas@santaclara.com.br','467','Bloco A',4);
/*!40000 ALTER TABLE `fornecedor` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `funcao` (
  `idfuncao` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(120) NOT NULL,
  PRIMARY KEY (`idfuncao`),
  UNIQUE KEY `idfuncao_UNIQUE` (`idfuncao`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `funcao` WRITE;
/*!40000 ALTER TABLE `funcao` DISABLE KEYS */;
INSERT INTO `funcao` VALUES (1,'Paciente');
INSERT INTO `funcao` VALUES (2,'Médico');
INSERT INTO `funcao` VALUES (3,'Técnico de Enfermagem');
INSERT INTO `funcao` VALUES (4,'Funcionário Administrativo');
/*!40000 ALTER TABLE `funcao` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `loteMedicacao` (
  `idloteMedicacao` int(11) NOT NULL AUTO_INCREMENT,
  `medicacao_idmedicacao` int(11) NOT NULL,
  `fornecedor_idfornecedor` int(11) NOT NULL,
  `clinica_idclinica` int(11) NOT NULL COMMENT 'Unidade onde o lote está armazenado.',
  `numeroLote` varchar(30) NOT NULL,
  `dataFabricacao` date DEFAULT NULL,
  `dataValidade` date NOT NULL,
  `dataEntrada` date NOT NULL,
  `quantidadeRecebida` int(11) NOT NULL,
  `quantidadeAtual` int(11) NOT NULL,
  `custoUnitario` decimal(10,2) NOT NULL,
  PRIMARY KEY (`idloteMedicacao`),
  UNIQUE KEY `idloteMedicacao_UNIQUE` (`idloteMedicacao`),
  KEY `fk_loteMedicacao_medicacao1_idx` (`medicacao_idmedicacao`),
  KEY `fk_loteMedicacao_fornecedor1_idx` (`fornecedor_idfornecedor`),
  KEY `fk_loteMedicacao_clinica1_idx` (`clinica_idclinica`),
  CONSTRAINT `fk_loteMedicacao_clinica1` FOREIGN KEY (`clinica_idclinica`) REFERENCES `clinica` (`idclinica`) ON UPDATE CASCADE,
  CONSTRAINT `fk_loteMedicacao_fornecedor1` FOREIGN KEY (`fornecedor_idfornecedor`) REFERENCES `fornecedor` (`idfornecedor`) ON UPDATE CASCADE,
  CONSTRAINT `fk_loteMedicacao_medicacao1` FOREIGN KEY (`medicacao_idmedicacao`) REFERENCES `medicacao` (`idmedicacao`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=43 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Lotes de medicação em estoque, por unidade.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `loteMedicacao` WRITE;
/*!40000 ALTER TABLE `loteMedicacao` DISABLE KEYS */;
INSERT INTO `loteMedicacao` VALUES (1,27,1,1,'TD450726','2026-08-15','2028-02-06','2026-03-06',41,39,2.48);
INSERT INTO `loteMedicacao` VALUES (2,27,4,1,'KB729798','2025-07-08','2027-06-28','2026-09-20',70,70,1.83);
INSERT INTO `loteMedicacao` VALUES (3,28,2,1,'DT479981','2026-07-15','2028-01-06','2025-12-01',68,48,1.36);
INSERT INTO `loteMedicacao` VALUES (4,28,2,1,'GK433563','2026-07-29','2028-07-18','2026-08-20',40,40,1.59);
INSERT INTO `loteMedicacao` VALUES (5,29,2,1,'PH958256','2024-07-21','2026-07-21','2026-01-10',29,0,7.77);
INSERT INTO `loteMedicacao` VALUES (6,29,4,1,'LC875224','2025-07-06','2026-12-28','2026-10-29',28,28,8.77);
INSERT INTO `loteMedicacao` VALUES (7,30,1,1,'CT529944','2026-09-18','2028-09-17','2025-12-21',15,15,33.59);
INSERT INTO `loteMedicacao` VALUES (8,31,2,1,'KH417771','2025-03-05','2026-08-27','2026-02-06',48,0,4.49);
INSERT INTO `loteMedicacao` VALUES (9,31,4,1,'FT351147','2026-02-09','2027-08-03','2026-06-11',47,40,3.88);
INSERT INTO `loteMedicacao` VALUES (10,10,1,1,'DE911730','2026-07-10','2028-07-09','2026-01-29',67,66,0.24);
INSERT INTO `loteMedicacao` VALUES (11,11,3,1,'CM326307','2024-10-21','2026-10-21','2026-03-28',79,0,0.29);
INSERT INTO `loteMedicacao` VALUES (12,11,2,1,'RR192117','2025-08-28','2027-08-18','2026-10-30',92,92,0.16);
INSERT INTO `loteMedicacao` VALUES (13,18,3,1,'NS622412','2026-03-09','2028-03-08','2026-02-27',42,42,0.61);
INSERT INTO `loteMedicacao` VALUES (14,33,3,1,'MB931809','2027-03-15','2028-09-05','2026-03-10',31,30,7.98);
INSERT INTO `loteMedicacao` VALUES (15,27,3,2,'DK113979','2025-12-03','2027-05-27','2025-12-14',61,60,2.19);
INSERT INTO `loteMedicacao` VALUES (16,28,2,2,'MH249243','2026-07-07','2028-06-26','2026-01-27',45,45,1.68);
INSERT INTO `loteMedicacao` VALUES (17,29,2,2,'AT242391','2025-03-25','2027-03-25','2025-12-23',24,24,7.77);
INSERT INTO `loteMedicacao` VALUES (18,30,2,2,'BK226955','2026-07-31','2028-07-20','2025-12-13',16,16,33.30);
INSERT INTO `loteMedicacao` VALUES (19,30,1,2,'BT497367','2027-06-05','2028-11-26','2026-06-21',20,20,34.90);
INSERT INTO `loteMedicacao` VALUES (20,31,2,2,'GD726548','2026-08-06','2028-07-26','2025-12-04',30,28,3.94);
INSERT INTO `loteMedicacao` VALUES (21,10,1,2,'FS600165','2025-11-17','2027-11-17','2026-01-30',62,60,0.32);
INSERT INTO `loteMedicacao` VALUES (22,10,3,2,'AK928766','2027-03-22','2028-09-12','2026-10-05',92,92,0.33);
INSERT INTO `loteMedicacao` VALUES (23,11,1,2,'RC777732','2027-05-22','2028-11-12','2026-02-07',108,107,0.26);
INSERT INTO `loteMedicacao` VALUES (24,18,2,2,'HM440002','2027-03-21','2028-09-11','2026-03-31',79,79,0.68);
INSERT INTO `loteMedicacao` VALUES (25,18,2,2,'FE599836','2025-01-09','2026-12-30','2026-08-07',45,45,0.46);
INSERT INTO `loteMedicacao` VALUES (26,33,4,2,'MP567300','2026-12-09','2028-11-28','2026-02-27',30,27,7.16);
INSERT INTO `loteMedicacao` VALUES (27,27,4,3,'CF772342','2025-07-20','2027-07-20','2026-01-31',44,40,1.98);
INSERT INTO `loteMedicacao` VALUES (28,28,1,3,'CC620906','2026-03-12','2028-03-11','2025-12-15',42,40,1.26);
INSERT INTO `loteMedicacao` VALUES (29,29,4,3,'FM942575','2026-09-04','2028-02-26','2026-03-13',22,21,6.72);
INSERT INTO `loteMedicacao` VALUES (30,29,4,3,'CH078347','2025-08-01','2027-01-23','2026-07-12',24,23,7.13);
INSERT INTO `loteMedicacao` VALUES (31,30,1,3,'TC948243','2025-09-11','2027-03-05','2026-03-28',12,12,29.57);
INSERT INTO `loteMedicacao` VALUES (32,30,1,3,'NC011802','2026-10-08','2028-09-27','2026-10-16',14,14,31.38);
INSERT INTO `loteMedicacao` VALUES (33,31,2,3,'KH556584','2026-07-15','2028-07-14','2026-02-17',60,52,4.36);
INSERT INTO `loteMedicacao` VALUES (34,10,4,3,'SC471195','2026-05-13','2027-11-04','2026-01-01',74,71,0.22);
INSERT INTO `loteMedicacao` VALUES (35,10,4,3,'FC141895','2026-12-16','2028-06-08','2026-07-19',72,72,0.27);
INSERT INTO `loteMedicacao` VALUES (36,11,4,3,'RS681968','2025-11-23','2027-11-13','2026-01-10',92,90,0.22);
INSERT INTO `loteMedicacao` VALUES (37,11,4,3,'HH583747','2026-08-18','2028-08-17','2026-07-29',118,118,0.16);
INSERT INTO `loteMedicacao` VALUES (38,18,4,3,'EE831149','2025-07-14','2027-07-14','2026-03-04',59,59,0.59);
INSERT INTO `loteMedicacao` VALUES (39,18,1,3,'NK195298','2025-12-11','2027-12-01','2026-08-26',46,46,0.70);
INSERT INTO `loteMedicacao` VALUES (40,33,2,3,'SM926544','2025-11-11','2027-05-05','2026-01-29',24,23,6.48);
INSERT INTO `loteMedicacao` VALUES (41,33,4,3,'RS541983','2026-07-11','2028-07-10','2026-09-28',24,24,5.84);
INSERT INTO `loteMedicacao` VALUES (42,28,2,2,'DT479981','2026-07-15','2028-01-06','2026-05-12',15,14,1.36);
/*!40000 ALTER TABLE `loteMedicacao` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `medicacao` (
  `idmedicacao` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(120) NOT NULL,
  `descricao` mediumtext NOT NULL,
  `dosagem` varchar(255) NOT NULL,
  `tratamento` varchar(255) NOT NULL,
  PRIMARY KEY (`idmedicacao`),
  UNIQUE KEY `idremedio_UNIQUE` (`idmedicacao`)
) ENGINE=InnoDB AUTO_INCREMENT=35 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `medicacao` WRITE;
/*!40000 ALTER TABLE `medicacao` DISABLE KEYS */;
INSERT INTO `medicacao` VALUES (1,'Losartana potássica','Antagonista do receptor da angiotensina II.','Comprimido 50 mg','Hipertensão arterial');
INSERT INTO `medicacao` VALUES (2,'Hidroclorotiazida','Diurético tiazídico.','Comprimido 25 mg','Hipertensão arterial');
INSERT INTO `medicacao` VALUES (3,'Anlodipino','Bloqueador dos canais de cálcio.','Comprimido 5 mg','Hipertensão arterial');
INSERT INTO `medicacao` VALUES (4,'Metformina','Biguanida antidiabética oral.','Comprimido 850 mg','Diabetes mellitus tipo 2');
INSERT INTO `medicacao` VALUES (5,'Sinvastatina','Estatina hipolipemiante.','Comprimido 20 mg','Dislipidemia');
INSERT INTO `medicacao` VALUES (6,'Levotiroxina sódica','Hormônio tireoidiano sintético.','Comprimido 50 mcg','Hipotireoidismo');
INSERT INTO `medicacao` VALUES (7,'Amoxicilina','Antibiótico betalactâmico do grupo das penicilinas.','Cápsula 500 mg','Infecções bacterianas');
INSERT INTO `medicacao` VALUES (8,'Azitromicina','Antibiótico macrolídeo.','Comprimido 500 mg','Infecções bacterianas');
INSERT INTO `medicacao` VALUES (9,'Nitrofurantoína','Antibacteriano urinário.','Cápsula 100 mg','Infecção do trato urinário');
INSERT INTO `medicacao` VALUES (10,'Dipirona sódica','Analgésico e antitérmico.','Comprimido 500 mg','Dor e febre');
INSERT INTO `medicacao` VALUES (11,'Paracetamol','Analgésico e antitérmico.','Comprimido 750 mg','Dor e febre');
INSERT INTO `medicacao` VALUES (12,'Ibuprofeno','Anti-inflamatório não esteroidal.','Comprimido 600 mg','Dor e inflamação');
INSERT INTO `medicacao` VALUES (13,'Omeprazol','Inibidor da bomba de prótons.','Cápsula 20 mg','Doença do refluxo gastroesofágico');
INSERT INTO `medicacao` VALUES (14,'Sertralina','Antidepressivo inibidor seletivo da recaptação de serotonina.','Comprimido 50 mg','Depressão e ansiedade');
INSERT INTO `medicacao` VALUES (15,'Escitalopram','Antidepressivo inibidor seletivo da recaptação de serotonina.','Comprimido 10 mg','Depressão e ansiedade');
INSERT INTO `medicacao` VALUES (16,'Salbutamol','Broncodilatador beta-2 agonista de curta ação.','Aerossol 100 mcg/dose','Asma e broncoespasmo');
INSERT INTO `medicacao` VALUES (17,'Prednisolona','Corticosteroide oral.','Solução oral 3 mg/mL','Processos inflamatórios e alérgicos');
INSERT INTO `medicacao` VALUES (18,'Loratadina','Anti-histamínico não sedante.','Comprimido 10 mg','Rinite e alergias');
INSERT INTO `medicacao` VALUES (19,'Adapaleno','Retinoide tópico.','Gel 0,1%','Acne');
INSERT INTO `medicacao` VALUES (20,'Hidrocortisona','Corticosteroide tópico de baixa potência.','Creme 1%','Dermatites');
INSERT INTO `medicacao` VALUES (21,'Ciclopirox olamina','Antifúngico tópico.','Esmalte 8%','Onicomicose');
INSERT INTO `medicacao` VALUES (22,'Topiramato','Anticonvulsivante.','Comprimido 25 mg','Epilepsia e profilaxia de enxaqueca');
INSERT INTO `medicacao` VALUES (23,'Apixabana','Anticoagulante oral inibidor do fator Xa.','Comprimido 5 mg','Prevenção de tromboembolismo');
INSERT INTO `medicacao` VALUES (24,'Ácido acetilsalicílico','Antiagregante plaquetário.','Comprimido 100 mg','Doença arterial coronariana');
INSERT INTO `medicacao` VALUES (25,'Ácido fólico','Vitamina do complexo B.','Comprimido 5 mg','Suplementação na gestação');
INSERT INTO `medicacao` VALUES (26,'Metronidazol','Antimicrobiano para uso vaginal.','Gel vaginal 100 mg/g','Vaginose bacteriana');
INSERT INTO `medicacao` VALUES (27,'Diclofenaco sódico injetável','Anti-inflamatório não esteroidal injetável.','Ampola 75 mg/3 mL','Dor aguda');
INSERT INTO `medicacao` VALUES (28,'Dipirona sódica injetável','Analgésico e antitérmico injetável.','Ampola 1 g/2 mL','Dor e febre');
INSERT INTO `medicacao` VALUES (29,'Lidocaína 2%','Anestésico local.','Frasco-ampola 20 mL','Anestesia local em procedimentos');
INSERT INTO `medicacao` VALUES (30,'Triancinolona acetonida injetável','Corticosteroide de depósito.','Frasco-ampola 40 mg/mL','Infiltração articular');
INSERT INTO `medicacao` VALUES (31,'Cloreto de sódio 0,9%','Solução fisiológica isotônica.','Frasco 250 mL','Curativos e nebulização');
INSERT INTO `medicacao` VALUES (32,'Trazodona','Antidepressivo com efeito sedativo.','Comprimido 50 mg','Insônia');
INSERT INTO `medicacao` VALUES (33,'Paracetamol gotas','Analgésico e antitérmico pediátrico.','Solução oral 200 mg/mL','Dor e febre');
INSERT INTO `medicacao` VALUES (34,'Amoxicilina suspensão','Antibiótico betalactâmico do grupo das penicilinas.','Suspensão oral 250 mg/5 mL','Infecções bacterianas');
/*!40000 ALTER TABLE `medicacao` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `movimentacaoEstoque` (
  `idmovimentacaoEstoque` int(11) NOT NULL AUTO_INCREMENT,
  `loteMedicacao_idloteMedicacao` int(11) NOT NULL,
  `tipoMovimentacao` enum('Entrada','Saída','Ajuste','Descarte','Transferência') NOT NULL,
  `quantidade` int(11) NOT NULL COMMENT 'Sempre positiva; o sentido é dado por tipoMovimentacao.',
  `dataHora` datetime NOT NULL,
  `motivo` varchar(255) DEFAULT NULL,
  `responsavel_idpessoa` int(11) NOT NULL,
  `consulta_idconsulta` int(11) DEFAULT NULL COMMENT 'Preenchido quando a saída foi aplicada/dispensada em uma consulta.',
  PRIMARY KEY (`idmovimentacaoEstoque`),
  UNIQUE KEY `idmovimentacaoEstoque_UNIQUE` (`idmovimentacaoEstoque`),
  KEY `fk_movimentacaoEstoque_loteMedicacao1_idx` (`loteMedicacao_idloteMedicacao`),
  KEY `fk_movimentacaoEstoque_pessoa1_idx` (`responsavel_idpessoa`),
  KEY `fk_movimentacaoEstoque_consulta1_idx` (`consulta_idconsulta`),
  CONSTRAINT `fk_movimentacaoEstoque_consulta1` FOREIGN KEY (`consulta_idconsulta`) REFERENCES `consulta` (`idconsulta`) ON UPDATE CASCADE,
  CONSTRAINT `fk_movimentacaoEstoque_loteMedicacao1` FOREIGN KEY (`loteMedicacao_idloteMedicacao`) REFERENCES `loteMedicacao` (`idloteMedicacao`) ON UPDATE CASCADE,
  CONSTRAINT `fk_movimentacaoEstoque_pessoa1` FOREIGN KEY (`responsavel_idpessoa`) REFERENCES `pessoa` (`idpessoa`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=93 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Histórico de entradas e saídas de cada lote.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `movimentacaoEstoque` WRITE;
/*!40000 ALTER TABLE `movimentacaoEstoque` DISABLE KEYS */;
INSERT INTO `movimentacaoEstoque` VALUES (1,3,'Entrada',68,'2025-12-01 12:45:00','Recebimento da nota fiscal nº 438112',22,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (2,20,'Entrada',30,'2025-12-04 13:40:00','Recebimento da nota fiscal nº 373146',24,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (3,18,'Entrada',16,'2025-12-13 10:30:00','Recebimento da nota fiscal nº 822521',24,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (4,15,'Entrada',61,'2025-12-14 15:00:00','Recebimento da nota fiscal nº 592723',25,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (5,28,'Entrada',42,'2025-12-15 15:15:00','Recebimento da nota fiscal nº 876803',27,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (6,7,'Entrada',15,'2025-12-21 11:10:00','Recebimento da nota fiscal nº 445620',23,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (7,17,'Entrada',24,'2025-12-23 10:00:00','Recebimento da nota fiscal nº 409032',24,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (8,34,'Entrada',74,'2026-01-01 14:10:00','Recebimento da nota fiscal nº 873832',27,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (9,36,'Entrada',92,'2026-01-10 12:00:00','Recebimento da nota fiscal nº 711884',26,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (10,5,'Entrada',29,'2026-01-10 15:30:00','Recebimento da nota fiscal nº 002170',22,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (11,3,'Saída',1,'2026-01-16 16:01:00','Utilizado em aplicação de medicação intramuscular',17,10);
INSERT INTO `movimentacaoEstoque` VALUES (12,16,'Entrada',45,'2026-01-27 13:15:00','Recebimento da nota fiscal nº 272703',25,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (13,40,'Entrada',24,'2026-01-29 11:20:00','Recebimento da nota fiscal nº 596799',26,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (14,10,'Entrada',67,'2026-01-29 12:10:00','Recebimento da nota fiscal nº 803982',22,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (15,21,'Entrada',62,'2026-01-30 09:15:00','Recebimento da nota fiscal nº 260549',24,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (16,27,'Entrada',44,'2026-01-31 11:10:00','Recebimento da nota fiscal nº 342260',27,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (17,8,'Entrada',48,'2026-02-06 12:15:00','Recebimento da nota fiscal nº 222229',22,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (18,23,'Entrada',108,'2026-02-07 15:45:00','Recebimento da nota fiscal nº 253798',24,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (19,36,'Saída',1,'2026-02-09 14:10:00','Amostra dispensada ao paciente',20,25);
INSERT INTO `movimentacaoEstoque` VALUES (20,34,'Saída',1,'2026-02-09 16:10:00','Amostra dispensada ao paciente',21,27);
INSERT INTO `movimentacaoEstoque` VALUES (21,36,'Saída',1,'2026-02-10 13:40:00','Amostra dispensada ao paciente',20,29);
INSERT INTO `movimentacaoEstoque` VALUES (22,33,'Entrada',60,'2026-02-17 11:10:00','Recebimento da nota fiscal nº 561934',27,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (23,13,'Entrada',42,'2026-02-27 11:50:00','Recebimento da nota fiscal nº 937608',23,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (24,26,'Entrada',30,'2026-02-27 12:10:00','Recebimento da nota fiscal nº 154586',25,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (25,33,'Saída',1,'2026-03-02 14:46:00','Utilizado em curativo simples',21,42);
INSERT INTO `movimentacaoEstoque` VALUES (26,33,'Saída',1,'2026-03-02 15:03:00','Utilizado em drenagem de abscesso',3,42);
INSERT INTO `movimentacaoEstoque` VALUES (27,27,'Saída',1,'2026-03-03 13:46:00','Utilizado em aplicação de medicação intramuscular',20,43);
INSERT INTO `movimentacaoEstoque` VALUES (28,38,'Entrada',59,'2026-03-04 14:10:00','Recebimento da nota fiscal nº 594979',27,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (29,1,'Entrada',41,'2026-03-06 10:15:00','Recebimento da nota fiscal nº 498767',22,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (30,14,'Entrada',31,'2026-03-10 11:45:00','Recebimento da nota fiscal nº 875026',23,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (31,26,'Saída',1,'2026-03-13 11:10:00','Amostra dispensada ao paciente',19,51);
INSERT INTO `movimentacaoEstoque` VALUES (32,29,'Entrada',22,'2026-03-13 15:15:00','Recebimento da nota fiscal nº 237008',26,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (33,21,'Saída',2,'2026-03-19 12:10:00','Amostra dispensada ao paciente',18,55);
INSERT INTO `movimentacaoEstoque` VALUES (34,29,'Saída',1,'2026-03-23 15:39:00','Utilizado em sutura simples',3,59);
INSERT INTO `movimentacaoEstoque` VALUES (35,33,'Saída',1,'2026-03-23 15:39:00','Utilizado em sutura simples',3,59);
INSERT INTO `movimentacaoEstoque` VALUES (36,33,'Saída',1,'2026-03-23 15:39:00','Utilizado em curativo simples',20,59);
INSERT INTO `movimentacaoEstoque` VALUES (37,11,'Entrada',79,'2026-03-28 09:50:00','Recebimento da nota fiscal nº 767363',28,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (38,31,'Entrada',12,'2026-03-28 10:40:00','Recebimento da nota fiscal nº 786383',26,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (39,27,'Saída',1,'2026-03-30 09:45:00','Uso em intercorrência sem consulta registrada',20,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (40,24,'Entrada',79,'2026-03-31 10:45:00','Recebimento da nota fiscal nº 196079',24,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (41,28,'Saída',1,'2026-04-06 13:27:00','Utilizado em aplicação de medicação intramuscular',21,67);
INSERT INTO `movimentacaoEstoque` VALUES (42,34,'Saída',2,'2026-04-06 13:40:00','Amostra dispensada ao paciente',21,67);
INSERT INTO `movimentacaoEstoque` VALUES (43,28,'Saída',1,'2026-04-13 12:00:00','Uso em intercorrência sem consulta registrada',21,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (44,8,'Saída',1,'2026-04-13 13:28:00','Utilizado em nebulização',17,71);
INSERT INTO `movimentacaoEstoque` VALUES (45,40,'Saída',1,'2026-04-15 14:40:00','Amostra dispensada ao paciente',21,75);
INSERT INTO `movimentacaoEstoque` VALUES (46,20,'Saída',1,'2026-04-17 11:27:00','Utilizado em nebulização',18,77);
INSERT INTO `movimentacaoEstoque` VALUES (47,8,'Saída',1,'2026-04-23 11:05:00','Utilizado em nebulização',17,82);
INSERT INTO `movimentacaoEstoque` VALUES (48,3,'Saída',1,'2026-05-08 13:58:00','Utilizado em aplicação de medicação intramuscular',17,93);
INSERT INTO `movimentacaoEstoque` VALUES (49,3,'Transferência',15,'2026-05-12 10:30:00','Transferência para Clínica Bem Viver - Cambuí',23,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (50,42,'Entrada',15,'2026-05-12 14:30:00','Recebido por transferência da Clínica Bem Viver - Paulista',24,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (51,15,'Saída',1,'2026-05-27 12:20:00','Uso em intercorrência sem consulta registrada',19,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (52,9,'Entrada',47,'2026-06-11 13:15:00','Recebimento da nota fiscal nº 882695',23,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (53,3,'Saída',1,'2026-06-19 14:17:00','Utilizado em aplicação de medicação intramuscular',16,118);
INSERT INTO `movimentacaoEstoque` VALUES (54,19,'Entrada',20,'2026-06-21 13:10:00','Recebimento da nota fiscal nº 263254',24,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (55,1,'Ajuste',1,'2026-07-06 15:40:00','Ajuste de inventário: unidade danificada (baixa)',16,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (56,30,'Entrada',24,'2026-07-12 12:45:00','Recebimento da nota fiscal nº 763997',27,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (57,1,'Saída',1,'2026-07-14 16:10:00','Uso em intercorrência sem consulta registrada',17,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (58,35,'Entrada',72,'2026-07-19 12:45:00','Recebimento da nota fiscal nº 531301',26,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (59,3,'Saída',1,'2026-07-20 10:46:00','Utilizado em aplicação de medicação intramuscular',17,140);
INSERT INTO `movimentacaoEstoque` VALUES (60,37,'Entrada',118,'2026-07-29 09:15:00','Recebimento da nota fiscal nº 176587',26,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (61,25,'Entrada',45,'2026-08-07 12:30:00','Recebimento da nota fiscal nº 995745',24,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (62,10,'Saída',1,'2026-08-07 14:40:00','Amostra dispensada ao paciente',17,151);
INSERT INTO `movimentacaoEstoque` VALUES (63,9,'Ajuste',2,'2026-08-13 09:30:00','Ajuste de inventário: unidade danificada (baixa)',16,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (64,4,'Entrada',40,'2026-08-20 12:45:00','Recebimento da nota fiscal nº 566958',28,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (65,33,'Ajuste',1,'2026-08-23 10:45:00','Ajuste de inventário: unidade danificada (baixa)',21,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (66,39,'Entrada',46,'2026-08-26 10:00:00','Recebimento da nota fiscal nº 047885',26,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (67,3,'Saída',1,'2026-08-28 15:45:00','Utilizado em aplicação de medicação intramuscular',17,171);
INSERT INTO `movimentacaoEstoque` VALUES (68,9,'Saída',1,'2026-08-31 08:40:00','Utilizado em drenagem de abscesso',1,172);
INSERT INTO `movimentacaoEstoque` VALUES (69,9,'Saída',1,'2026-08-31 08:40:00','Utilizado em curativo simples',16,172);
INSERT INTO `movimentacaoEstoque` VALUES (70,27,'Saída',1,'2026-09-03 10:59:00','Utilizado em aplicação de medicação intramuscular',20,178);
INSERT INTO `movimentacaoEstoque` VALUES (71,20,'Saída',1,'2026-09-11 09:09:00','Utilizado em nebulização',19,182);
INSERT INTO `movimentacaoEstoque` VALUES (72,9,'Saída',1,'2026-09-14 13:58:00','Utilizado em nebulização',17,183);
INSERT INTO `movimentacaoEstoque` VALUES (73,2,'Entrada',70,'2026-09-20 15:50:00','Recebimento da nota fiscal nº 305318',28,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (74,41,'Entrada',24,'2026-09-28 15:10:00','Recebimento da nota fiscal nº 761271',26,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (75,22,'Entrada',92,'2026-10-05 11:45:00','Recebimento da nota fiscal nº 125405',25,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (76,33,'Saída',1,'2026-10-13 11:21:00','Utilizado em nebulização',20,204);
INSERT INTO `movimentacaoEstoque` VALUES (77,9,'Saída',1,'2026-10-15 12:05:00','Utilizado em nebulização',16,207);
INSERT INTO `movimentacaoEstoque` VALUES (78,32,'Entrada',14,'2026-10-16 12:45:00','Recebimento da nota fiscal nº 304859',27,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (79,14,'Saída',1,'2026-10-19 17:10:00','Amostra dispensada ao paciente',17,212);
INSERT INTO `movimentacaoEstoque` VALUES (80,27,'Saída',1,'2026-10-20 16:29:00','Utilizado em aplicação de medicação intramuscular',21,213);
INSERT INTO `movimentacaoEstoque` VALUES (81,30,'Saída',1,'2026-10-29 11:56:00','Utilizado em sutura simples',3,217);
INSERT INTO `movimentacaoEstoque` VALUES (82,33,'Saída',1,'2026-10-29 11:56:00','Utilizado em sutura simples',3,217);
INSERT INTO `movimentacaoEstoque` VALUES (83,33,'Saída',1,'2026-10-29 12:01:00','Utilizado em curativo simples',20,217);
INSERT INTO `movimentacaoEstoque` VALUES (84,6,'Entrada',28,'2026-10-29 14:40:00','Recebimento da nota fiscal nº 362561',23,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (85,26,'Saída',2,'2026-10-30 09:10:00','Amostra dispensada ao paciente',18,220);
INSERT INTO `movimentacaoEstoque` VALUES (86,12,'Entrada',92,'2026-10-30 11:20:00','Recebimento da nota fiscal nº 991821',28,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (87,42,'Saída',1,'2026-11-05 08:58:00','Utilizado em aplicação de medicação intramuscular',19,224);
INSERT INTO `movimentacaoEstoque` VALUES (88,23,'Saída',1,'2026-11-12 09:10:00','Amostra dispensada ao paciente',19,232);
INSERT INTO `movimentacaoEstoque` VALUES (89,9,'Saída',1,'2026-11-19 11:55:00','Utilizado em nebulização',17,240);
INSERT INTO `movimentacaoEstoque` VALUES (90,5,'Descarte',29,'2026-07-24 09:00:00','Descarte por vencimento',16,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (91,8,'Descarte',46,'2026-08-30 09:00:00','Descarte por vencimento',17,NULL);
INSERT INTO `movimentacaoEstoque` VALUES (92,11,'Descarte',79,'2026-10-24 09:00:00','Descarte por vencimento',16,NULL);
/*!40000 ALTER TABLE `movimentacaoEstoque` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pacienteAlergia` (
  `idpacienteAlergia` int(11) NOT NULL AUTO_INCREMENT,
  `paciente_idpessoa` int(11) NOT NULL,
  `alergia_idalergia` int(11) NOT NULL,
  `gravidade` enum('Leve','Moderada','Grave','Anafilática') NOT NULL,
  `reacao` varchar(255) DEFAULT NULL,
  `dataRegistro` date NOT NULL,
  `responsavel_idpessoa` int(11) NOT NULL COMMENT 'Profissional que registrou a alergia.',
  PRIMARY KEY (`idpacienteAlergia`),
  UNIQUE KEY `idpacienteAlergia_UNIQUE` (`idpacienteAlergia`),
  UNIQUE KEY `paciente_alergia_UNIQUE` (`paciente_idpessoa`,`alergia_idalergia`),
  KEY `fk_pacienteAlergia_alergia1_idx` (`alergia_idalergia`),
  KEY `fk_pacienteAlergia_pessoa2_idx` (`responsavel_idpessoa`),
  CONSTRAINT `fk_pacienteAlergia_alergia1` FOREIGN KEY (`alergia_idalergia`) REFERENCES `alergia` (`idalergia`) ON UPDATE CASCADE,
  CONSTRAINT `fk_pacienteAlergia_pessoa1` FOREIGN KEY (`paciente_idpessoa`) REFERENCES `pessoa` (`idpessoa`) ON UPDATE CASCADE,
  CONSTRAINT `fk_pacienteAlergia_pessoa2` FOREIGN KEY (`responsavel_idpessoa`) REFERENCES `pessoa` (`idpessoa`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Alergias registradas para cada paciente.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `pacienteAlergia` WRITE;
/*!40000 ALTER TABLE `pacienteAlergia` DISABLE KEYS */;
INSERT INTO `pacienteAlergia` VALUES (1,68,9,'Grave','Rinite e conjuntivite','2022-09-01',2);
INSERT INTO `pacienteAlergia` VALUES (2,68,8,'Grave','Crises de chiado','2022-06-18',6);
INSERT INTO `pacienteAlergia` VALUES (3,71,8,'Leve','Crises de chiado','2025-03-12',2);
INSERT INTO `pacienteAlergia` VALUES (4,50,3,'Leve','Inchaço no rosto','2023-07-05',8);
INSERT INTO `pacienteAlergia` VALUES (5,78,5,'Leve','Vermelhidão e coceira no local de contato','2022-12-04',3);
INSERT INTO `pacienteAlergia` VALUES (6,69,3,'Grave','Inchaço no rosto','2023-04-12',3);
INSERT INTO `pacienteAlergia` VALUES (7,69,10,'Leve','Inchaço local extenso','2022-08-27',8);
INSERT INTO `pacienteAlergia` VALUES (8,43,8,'Leve','Crises de chiado','2024-02-27',10);
INSERT INTO `pacienteAlergia` VALUES (9,73,5,'Leve','Vermelhidão e coceira no local de contato','2023-07-08',10);
INSERT INTO `pacienteAlergia` VALUES (10,73,6,'Leve','Inchaço na boca e falta de ar','2022-10-19',5);
INSERT INTO `pacienteAlergia` VALUES (11,41,4,'Moderada','Erupção cutânea','2025-01-01',2);
INSERT INTO `pacienteAlergia` VALUES (12,51,10,'Moderada','Inchaço local extenso','2025-05-10',2);
INSERT INTO `pacienteAlergia` VALUES (13,36,10,'Leve','Reação sistêmica com falta de ar','2022-01-24',9);
INSERT INTO `pacienteAlergia` VALUES (14,58,6,'Leve','Inchaço na boca e falta de ar','2022-01-19',1);
INSERT INTO `pacienteAlergia` VALUES (15,53,9,'Leve','Rinite e conjuntivite','2022-02-07',7);
INSERT INTO `pacienteAlergia` VALUES (16,80,6,'Moderada','Inchaço na boca e falta de ar','2025-10-20',8);
INSERT INTO `pacienteAlergia` VALUES (17,54,2,'Grave','Edema de glote','2025-10-01',11);
INSERT INTO `pacienteAlergia` VALUES (18,64,10,'Grave','Inchaço local extenso','2023-02-18',1);
INSERT INTO `pacienteAlergia` VALUES (19,64,8,'Leve','Rinite e espirros','2023-10-22',2);
INSERT INTO `pacienteAlergia` VALUES (20,38,1,'Leve','Hipotensão e mal-estar','2025-06-15',3);
INSERT INTO `pacienteAlergia` VALUES (21,38,10,'Leve','Reação sistêmica com falta de ar','2025-03-02',11);
INSERT INTO `pacienteAlergia` VALUES (22,70,3,'Grave','Broncoespasmo','2022-08-03',10);
INSERT INTO `pacienteAlergia` VALUES (23,75,9,'Grave','Rinite e conjuntivite','2022-02-21',10);
/*!40000 ALTER TABLE `pacienteAlergia` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pacientePlano` (
  `idpacientePlano` int(11) NOT NULL AUTO_INCREMENT,
  `paciente_idpessoa` int(11) NOT NULL,
  `plano_idplano` int(11) NOT NULL,
  `numeroCarteirinha` varchar(30) NOT NULL,
  `titular` tinyint(4) NOT NULL DEFAULT 1 COMMENT '1 = titular; 0 = dependente.',
  `dataInicioVigencia` date NOT NULL,
  `dataFimVigencia` date DEFAULT NULL,
  `situacao` enum('Ativo','Suspenso','Cancelado') NOT NULL DEFAULT 'Ativo',
  PRIMARY KEY (`idpacientePlano`),
  UNIQUE KEY `idpacientePlano_UNIQUE` (`idpacientePlano`),
  UNIQUE KEY `plano_carteirinha_UNIQUE` (`plano_idplano`,`numeroCarteirinha`),
  KEY `fk_pacientePlano_pessoa1_idx` (`paciente_idpessoa`),
  KEY `fk_pacientePlano_plano1_idx` (`plano_idplano`),
  CONSTRAINT `fk_pacientePlano_pessoa1` FOREIGN KEY (`paciente_idpessoa`) REFERENCES `pessoa` (`idpessoa`) ON UPDATE CASCADE,
  CONSTRAINT `fk_pacientePlano_plano1` FOREIGN KEY (`plano_idplano`) REFERENCES `plano` (`idplano`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=42 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Carteirinhas: adesão de um paciente a um plano.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `pacientePlano` WRITE;
/*!40000 ALTER TABLE `pacientePlano` DISABLE KEYS */;
INSERT INTO `pacientePlano` VALUES (1,29,4,'8790420988344136',0,'2025-02-25',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (2,31,8,'0319750034415769',0,'2020-10-13',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (3,33,5,'6615043214171529',0,'2023-03-01',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (4,34,5,'1050081833976972',0,'2022-05-20',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (5,35,9,'2235978843008136',0,'2021-07-05','2026-03-31','Cancelado');
INSERT INTO `pacientePlano` VALUES (6,35,5,'5240681687790643',0,'2026-04-05',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (7,36,4,'2684779450477651',0,'2020-11-24',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (8,37,5,'5793317359059044',0,'2025-05-15',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (9,39,7,'8913955132845696',1,'2017-08-04',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (10,40,7,'2010887876364154',1,'2022-09-23',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (11,41,1,'1604334390870921',0,'2017-05-24',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (12,42,4,'8337873398456843',1,'2018-10-29',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (13,43,1,'7364146381957466',0,'2017-04-28',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (14,46,1,'6069254594911162',1,'2018-04-06',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (15,47,4,'9704704228105199',0,'2024-10-20','2026-08-31','Cancelado');
INSERT INTO `pacientePlano` VALUES (16,48,5,'5258051388027291',1,'2024-05-11',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (17,49,3,'9216528066813683',1,'2020-07-21',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (18,50,6,'0866603888549699',1,'2018-12-27',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (19,51,5,'3790538813746379',1,'2024-06-05',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (20,52,8,'2082853840510908',1,'2024-10-26',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (21,55,6,'1883106002357805',1,'2024-11-10',NULL,'Suspenso');
INSERT INTO `pacientePlano` VALUES (22,57,2,'8053197947247624',1,'2024-02-21',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (23,58,7,'1691330659625707',1,'2024-09-22',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (24,60,3,'4012745276797699',0,'2025-02-11',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (25,61,9,'1690163421035134',1,'2024-07-23','2026-03-31','Cancelado');
INSERT INTO `pacientePlano` VALUES (26,62,7,'5629718739643087',1,'2022-02-04',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (27,63,6,'3088681460002059',1,'2017-09-04',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (28,65,5,'5118309837628076',1,'2017-12-13',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (29,67,9,'5927688778669600',1,'2025-10-06','2026-03-31','Cancelado');
INSERT INTO `pacientePlano` VALUES (30,67,8,'4337132321929831',1,'2026-05-01',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (31,69,8,'0362380197150263',1,'2022-11-07',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (32,72,4,'2166735709728620',1,'2022-06-05',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (33,73,3,'1408221006209781',0,'2017-08-27',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (34,74,8,'9592761401895135',1,'2019-11-12',NULL,'Suspenso');
INSERT INTO `pacientePlano` VALUES (35,75,6,'2563557337232611',1,'2018-04-07',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (36,76,1,'6923243976911715',1,'2025-09-20',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (37,77,7,'5043249892432329',1,'2017-07-03',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (38,78,7,'4539051486075279',1,'2018-05-04',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (39,79,7,'7503874035836326',1,'2021-07-23',NULL,'Ativo');
INSERT INTO `pacientePlano` VALUES (40,3,9,'6144944727551862',1,'2025-09-27','2026-03-31','Cancelado');
INSERT INTO `pacientePlano` VALUES (41,21,6,'0631823251500646',1,'2025-03-30',NULL,'Suspenso');
/*!40000 ALTER TABLE `pacientePlano` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pagamento` (
  `idpagamento` int(11) NOT NULL AUTO_INCREMENT,
  `cobranca_idcobranca` int(11) NOT NULL,
  `dataPagamento` datetime NOT NULL,
  `valorPago` decimal(10,2) NOT NULL,
  `formaPagamento` enum('Dinheiro','PIX','Cartão de Crédito','Cartão de Débito','Boleto','Repasse de Convênio') NOT NULL,
  `numeroParcelas` tinyint(4) NOT NULL DEFAULT 1,
  `recebedor_idpessoa` int(11) DEFAULT NULL COMMENT 'Colaborador que registrou o recebimento. NULL em repasses automáticos.',
  PRIMARY KEY (`idpagamento`),
  UNIQUE KEY `idpagamento_UNIQUE` (`idpagamento`),
  KEY `fk_pagamento_cobranca1_idx` (`cobranca_idcobranca`),
  KEY `fk_pagamento_pessoa1_idx` (`recebedor_idpessoa`),
  CONSTRAINT `fk_pagamento_cobranca1` FOREIGN KEY (`cobranca_idcobranca`) REFERENCES `cobranca` (`idcobranca`) ON UPDATE CASCADE,
  CONSTRAINT `fk_pagamento_pessoa1` FOREIGN KEY (`recebedor_idpessoa`) REFERENCES `pessoa` (`idpessoa`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=202 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Pagamentos recebidos; uma cobrança pode ter vários pagamentos.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `pagamento` WRITE;
/*!40000 ALTER TABLE `pagamento` DISABLE KEYS */;
INSERT INTO `pagamento` VALUES (1,1,'2026-03-12 10:00:00',175.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (2,3,'2026-01-07 09:52:00',280.00,'Cartão de Débito',1,23);
INSERT INTO `pagamento` VALUES (3,4,'2026-01-13 12:07:00',330.00,'Cartão de Débito',1,23);
INSERT INTO `pagamento` VALUES (4,6,'2026-03-22 10:00:00',140.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (5,7,'2026-02-19 10:00:00',247.50,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (6,9,'2026-01-16 16:29:00',435.00,'PIX',1,22);
INSERT INTO `pagamento` VALUES (7,11,'2026-01-26 12:06:00',280.00,'PIX',1,23);
INSERT INTO `pagamento` VALUES (8,12,'2026-03-03 10:00:00',181.50,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (9,13,'2026-01-28 10:06:00',380.00,'Cartão de Débito',1,25);
INSERT INTO `pagamento` VALUES (10,15,'2026-04-07 10:00:00',84.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (11,17,'2026-03-10 10:00:00',192.50,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (12,18,'2026-03-12 10:00:00',159.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (13,19,'2026-02-05 14:32:00',330.00,'Cartão de Crédito',3,26);
INSERT INTO `pagamento` VALUES (14,20,'2026-03-09 10:00:00',140.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (15,21,'2026-04-06 10:00:00',200.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (16,22,'2026-03-19 10:00:00',298.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (17,23,'2026-03-23 10:00:00',180.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (18,24,'2026-02-09 16:11:00',280.00,'PIX',1,27);
INSERT INTO `pagamento` VALUES (19,25,'2026-02-10 11:25:00',330.00,'PIX',1,23);
INSERT INTO `pagamento` VALUES (20,26,'2026-02-10 14:05:00',350.00,'Dinheiro',1,26);
INSERT INTO `pagamento` VALUES (21,27,'2026-02-11 16:45:00',170.00,'PIX',1,26);
INSERT INTO `pagamento` VALUES (22,28,'2026-03-26 10:00:00',228.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (23,29,'2026-04-14 10:00:00',140.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (24,30,'2026-02-16 11:09:00',450.00,'Cartão de Débito',1,22);
INSERT INTO `pagamento` VALUES (25,31,'2026-02-23 10:24:00',315.00,'PIX',1,24);
INSERT INTO `pagamento` VALUES (26,32,'2026-05-01 10:00:00',225.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (27,33,'2026-05-02 10:00:00',165.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (28,34,'2026-02-24 10:44:00',280.00,'PIX',1,24);
INSERT INTO `pagamento` VALUES (29,35,'2026-04-19 10:00:00',153.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (30,36,'2026-02-27 17:05:00',252.00,'Dinheiro',1,22);
INSERT INTO `pagamento` VALUES (31,38,'2026-03-29 10:00:00',340.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (32,39,'2026-04-08 10:00:00',151.72,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (33,40,'2026-04-02 10:00:00',247.50,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (34,41,'2026-05-08 10:00:00',114.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (35,42,'2026-03-06 15:33:00',400.00,'PIX',1,22);
INSERT INTO `pagamento` VALUES (36,43,'2026-05-08 10:00:00',265.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (37,44,'2026-03-11 15:09:00',350.00,'Cartão de Débito',1,23);
INSERT INTO `pagamento` VALUES (38,45,'2026-05-01 10:00:00',228.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (39,46,'2026-03-13 09:36:00',300.00,'Cartão de Crédito',1,25);
INSERT INTO `pagamento` VALUES (40,47,'2026-03-13 11:34:00',135.00,'PIX',1,24);
INSERT INTO `pagamento` VALUES (41,47,'2026-03-13 11:34:00',135.00,'Dinheiro',1,24);
INSERT INTO `pagamento` VALUES (42,48,'2026-05-22 10:00:00',140.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (43,49,'2026-04-24 10:00:00',190.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (44,50,'2026-03-19 12:23:00',400.00,'Cartão de Crédito',1,25);
INSERT INTO `pagamento` VALUES (45,51,'2026-05-27 10:00:00',165.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (46,52,'2026-03-20 09:15:00',190.00,'PIX',1,26);
INSERT INTO `pagamento` VALUES (47,53,'2026-04-23 10:00:00',209.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (48,54,'2026-04-30 10:00:00',270.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (49,55,'2026-05-14 10:00:00',300.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (50,56,'2026-03-31 12:06:00',280.00,'PIX',1,25);
INSERT INTO `pagamento` VALUES (51,57,'2026-05-06 10:00:00',192.50,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (52,58,'2026-04-02 16:37:00',380.00,'PIX',1,28);
INSERT INTO `pagamento` VALUES (53,59,'2026-06-13 10:00:00',161.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (54,60,'2026-06-06 10:00:00',140.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (55,61,'2026-05-26 10:00:00',210.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (56,62,'2026-04-08 17:12:00',350.00,'Cartão de Crédito',1,28);
INSERT INTO `pagamento` VALUES (57,63,'2026-06-04 10:00:00',204.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (58,64,'2026-05-11 10:00:00',135.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (59,65,'2026-04-15 15:10:00',270.00,'Dinheiro',1,27);
INSERT INTO `pagamento` VALUES (60,66,'2026-04-17 11:45:00',170.00,'PIX',1,25);
INSERT INTO `pagamento` VALUES (61,67,'2026-05-28 10:00:00',192.50,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (62,68,'2026-05-21 10:00:00',157.50,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (63,69,'2026-04-22 14:21:00',500.00,'PIX',1,24);
INSERT INTO `pagamento` VALUES (64,70,'2026-04-22 16:47:00',350.00,'Dinheiro',1,23);
INSERT INTO `pagamento` VALUES (65,71,'2026-04-23 11:19:00',340.00,'Dinheiro',1,23);
INSERT INTO `pagamento` VALUES (66,72,'2026-06-01 10:00:00',209.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (67,73,'2026-04-24 12:12:00',297.00,'PIX',1,28);
INSERT INTO `pagamento` VALUES (68,74,'2026-06-17 10:00:00',168.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (69,75,'2026-07-05 10:00:00',165.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (70,76,'2026-05-04 09:04:00',315.00,'PIX',1,24);
INSERT INTO `pagamento` VALUES (71,77,'2026-05-04 13:54:00',280.00,'Cartão de Débito',1,27);
INSERT INTO `pagamento` VALUES (72,78,'2026-06-24 10:00:00',168.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (73,79,'2026-05-05 12:07:00',330.00,'Cartão de Débito',1,28);
INSERT INTO `pagamento` VALUES (74,80,'2026-05-06 11:38:00',450.00,'Cartão de Crédito',3,23);
INSERT INTO `pagamento` VALUES (75,81,'2026-05-07 15:58:00',171.00,'PIX',1,23);
INSERT INTO `pagamento` VALUES (76,81,'2026-05-07 15:58:00',171.00,'Dinheiro',1,23);
INSERT INTO `pagamento` VALUES (77,82,'2026-05-08 14:14:00',435.00,'PIX',1,28);
INSERT INTO `pagamento` VALUES (78,83,'2026-07-15 10:00:00',140.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (79,84,'2026-05-13 16:30:00',350.00,'PIX',1,24);
INSERT INTO `pagamento` VALUES (80,85,'2026-07-05 10:00:00',180.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (81,87,'2026-05-19 09:50:00',300.00,'Cartão de Crédito',1,27);
INSERT INTO `pagamento` VALUES (82,88,'2026-07-08 10:00:00',210.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (83,89,'2026-07-24 10:00:00',122.50,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (84,90,'2026-07-04 10:00:00',228.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (85,91,'2026-07-02 10:00:00',126.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (86,92,'2026-07-09 10:00:00',180.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (87,93,'2026-05-28 14:48:00',380.00,'Cartão de Débito',1,23);
INSERT INTO `pagamento` VALUES (88,94,'2026-06-01 09:02:00',175.00,'PIX',1,24);
INSERT INTO `pagamento` VALUES (89,94,'2026-06-01 09:02:00',175.00,'Dinheiro',1,24);
INSERT INTO `pagamento` VALUES (90,95,'2026-06-01 14:16:00',280.00,'Cartão de Débito',1,26);
INSERT INTO `pagamento` VALUES (91,96,'2026-07-07 10:00:00',192.50,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (92,97,'2026-08-12 10:00:00',225.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (93,98,'2026-07-15 10:00:00',157.50,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (94,99,'2026-06-10 14:12:00',315.00,'Dinheiro',1,25);
INSERT INTO `pagamento` VALUES (95,100,'2026-06-15 09:01:00',450.00,'PIX',1,28);
INSERT INTO `pagamento` VALUES (96,101,'2026-08-20 10:00:00',140.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (97,102,'2026-07-13 10:00:00',209.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (98,103,'2026-08-07 10:00:00',108.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (99,104,'2026-06-18 13:46:00',342.00,'PIX',1,24);
INSERT INTO `pagamento` VALUES (100,106,'2026-06-19 15:09:00',217.50,'PIX',1,23);
INSERT INTO `pagamento` VALUES (101,106,'2026-06-19 15:09:00',217.50,'Dinheiro',1,23);
INSERT INTO `pagamento` VALUES (102,107,'2026-08-08 10:00:00',168.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (103,108,'2026-08-20 10:00:00',148.75,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (104,109,'2026-06-25 16:45:00',190.00,'PIX',1,25);
INSERT INTO `pagamento` VALUES (105,110,'2026-06-26 17:14:00',252.00,'PIX',1,28);
INSERT INTO `pagamento` VALUES (106,112,'2026-08-05 10:00:00',163.62,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (107,113,'2026-07-02 13:45:00',190.00,'PIX',1,25);
INSERT INTO `pagamento` VALUES (108,114,'2026-07-03 08:47:00',380.00,'Cartão de Débito',1,27);
INSERT INTO `pagamento` VALUES (109,115,'2026-09-20 10:00:00',165.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (110,116,'2026-07-15 13:45:00',175.00,'PIX',1,25);
INSERT INTO `pagamento` VALUES (111,117,'2026-08-20 10:00:00',247.50,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (112,118,'2026-09-18 10:00:00',165.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (113,119,'2026-08-18 10:00:00',167.20,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (114,120,'2026-07-20 09:03:00',450.00,'Cartão de Crédito',1,28);
INSERT INTO `pagamento` VALUES (115,121,'2026-08-23 10:00:00',247.50,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (116,122,'2026-09-26 10:00:00',161.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (117,123,'2026-09-03 10:00:00',180.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (118,124,'2026-09-27 10:00:00',140.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (119,125,'2026-09-17 10:00:00',225.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (120,126,'2026-09-03 10:00:00',180.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (121,127,'2026-09-01 10:00:00',94.50,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (122,128,'2026-07-28 16:25:00',380.00,'Cartão de Crédito',3,23);
INSERT INTO `pagamento` VALUES (123,129,'2026-07-29 15:32:00',300.00,'PIX',1,26);
INSERT INTO `pagamento` VALUES (124,130,'2026-09-15 10:00:00',136.80,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (125,131,'2026-10-03 10:00:00',140.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (126,132,'2026-08-07 14:43:00',400.00,'PIX',1,23);
INSERT INTO `pagamento` VALUES (127,134,'2026-08-10 11:07:00',126.00,'PIX',1,23);
INSERT INTO `pagamento` VALUES (128,134,'2026-08-10 11:07:00',126.00,'Dinheiro',1,23);
INSERT INTO `pagamento` VALUES (129,135,'2026-10-09 10:00:00',165.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (130,136,'2026-09-08 10:00:00',192.50,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (131,137,'2026-10-10 10:00:00',165.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (132,138,'2026-09-19 10:00:00',126.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (133,139,'2026-08-14 16:04:00',360.00,'PIX',1,28);
INSERT INTO `pagamento` VALUES (134,140,'2026-08-18 12:08:00',140.00,'PIX',1,25);
INSERT INTO `pagamento` VALUES (135,140,'2026-08-18 12:08:00',140.00,'Dinheiro',1,25);
INSERT INTO `pagamento` VALUES (136,141,'2026-09-27 10:00:00',126.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (137,142,'2026-10-04 10:00:00',108.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (138,143,'2026-08-24 11:43:00',350.00,'Dinheiro',1,24);
INSERT INTO `pagamento` VALUES (139,144,'2026-10-13 10:00:00',180.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (140,145,'2026-08-25 10:30:00',330.00,'Cartão de Débito',1,23);
INSERT INTO `pagamento` VALUES (141,146,'2026-08-26 13:59:00',350.00,'PIX',1,24);
INSERT INTO `pagamento` VALUES (142,147,'2026-08-27 10:24:00',400.00,'Dinheiro',1,24);
INSERT INTO `pagamento` VALUES (143,148,'2026-10-09 10:00:00',180.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (144,149,'2026-08-28 16:28:00',435.00,'Cartão de Débito',1,23);
INSERT INTO `pagamento` VALUES (145,151,'2026-09-01 08:51:00',165.00,'PIX',1,23);
INSERT INTO `pagamento` VALUES (146,151,'2026-09-01 08:51:00',165.00,'Dinheiro',1,23);
INSERT INTO `pagamento` VALUES (147,152,'2026-10-04 10:00:00',157.50,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (148,153,'2026-09-02 10:10:00',280.00,'PIX',1,23);
INSERT INTO `pagamento` VALUES (149,154,'2026-09-02 16:57:00',175.00,'PIX',1,23);
INSERT INTO `pagamento` VALUES (150,154,'2026-09-02 16:57:00',175.00,'Dinheiro',1,23);
INSERT INTO `pagamento` VALUES (151,155,'2026-09-03 11:31:00',315.00,'PIX',1,27);
INSERT INTO `pagamento` VALUES (152,156,'2026-09-09 09:33:00',342.00,'PIX',1,25);
INSERT INTO `pagamento` VALUES (153,157,'2026-09-09 16:49:00',350.00,'Cartão de Crédito',3,24);
INSERT INTO `pagamento` VALUES (154,158,'2026-10-07 10:00:00',192.50,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (155,159,'2026-09-11 09:08:00',340.00,'PIX',1,25);
INSERT INTO `pagamento` VALUES (156,160,'2026-10-28 10:00:00',204.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (157,161,'2026-09-15 09:28:00',280.00,'Cartão de Débito',1,24);
INSERT INTO `pagamento` VALUES (158,162,'2026-11-19 10:00:00',140.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (159,163,'2026-11-07 10:00:00',228.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (160,164,'2026-09-18 09:08:00',300.00,'Cartão de Débito',1,24);
INSERT INTO `pagamento` VALUES (161,165,'2026-09-18 10:08:00',300.00,'Cartão de Crédito',1,24);
INSERT INTO `pagamento` VALUES (162,166,'2026-09-23 14:20:00',350.00,'Cartão de Crédito',1,25);
INSERT INTO `pagamento` VALUES (163,167,'2026-10-27 10:00:00',154.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (164,168,'2026-09-25 10:10:00',342.00,'PIX',1,26);
INSERT INTO `pagamento` VALUES (165,169,'2026-11-30 10:00:00',165.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (166,170,'2026-11-13 10:00:00',168.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (167,171,'2026-10-28 10:00:00',126.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (168,172,'2026-10-02 10:30:00',380.00,'PIX',1,26);
INSERT INTO `pagamento` VALUES (169,173,'2026-10-05 10:34:00',175.00,'PIX',1,24);
INSERT INTO `pagamento` VALUES (170,173,'2026-10-05 10:34:00',175.00,'Dinheiro',1,24);
INSERT INTO `pagamento` VALUES (171,174,'2026-10-05 10:42:00',280.00,'Cartão de Crédito',1,23);
INSERT INTO `pagamento` VALUES (172,175,'2026-10-06 09:15:00',165.00,'PIX',1,23);
INSERT INTO `pagamento` VALUES (173,177,'2026-11-05 10:00:00',192.50,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (174,178,'2026-11-14 10:00:00',159.00,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (175,179,'2026-10-14 10:38:00',450.00,'Cartão de Crédito',1,28);
INSERT INTO `pagamento` VALUES (176,180,'2026-10-15 11:32:00',280.00,'PIX',1,26);
INSERT INTO `pagamento` VALUES (177,181,'2026-10-15 12:25:00',306.00,'PIX',1,28);
INSERT INTO `pagamento` VALUES (178,182,'2026-10-15 16:04:00',190.00,'PIX',1,24);
INSERT INTO `pagamento` VALUES (179,182,'2026-10-15 16:04:00',190.00,'Dinheiro',1,24);
INSERT INTO `pagamento` VALUES (180,183,'2026-10-16 09:24:00',280.00,'Cartão de Débito',1,23);
INSERT INTO `pagamento` VALUES (181,184,'2026-10-19 09:46:00',450.00,'PIX',1,28);
INSERT INTO `pagamento` VALUES (182,187,'2026-11-26 10:00:00',213.50,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (183,188,'2026-10-21 15:50:00',157.50,'PIX',1,28);
INSERT INTO `pagamento` VALUES (184,188,'2026-10-21 15:50:00',157.50,'Dinheiro',1,28);
INSERT INTO `pagamento` VALUES (185,189,'2026-10-22 10:32:00',252.00,'PIX',1,27);
INSERT INTO `pagamento` VALUES (186,190,'2026-11-26 10:00:00',247.50,'Repasse de Convênio',1,NULL);
INSERT INTO `pagamento` VALUES (187,192,'2026-10-29 14:15:00',190.00,'PIX',1,25);
INSERT INTO `pagamento` VALUES (188,194,'2026-10-30 09:12:00',300.00,'Cartão de Crédito',1,25);
INSERT INTO `pagamento` VALUES (189,196,'2026-10-30 14:30:00',400.00,'Cartão de Crédito',1,23);
INSERT INTO `pagamento` VALUES (190,197,'2026-11-05 09:24:00',435.00,'Cartão de Crédito',1,25);
INSERT INTO `pagamento` VALUES (191,198,'2026-11-05 17:32:00',380.00,'Cartão de Crédito',1,23);
INSERT INTO `pagamento` VALUES (192,199,'2026-11-09 09:20:00',280.00,'Cartão de Débito',1,23);
INSERT INTO `pagamento` VALUES (193,203,'2026-11-11 15:37:00',350.00,'Cartão de Crédito',1,23);
INSERT INTO `pagamento` VALUES (194,204,'2026-11-12 09:15:00',200.00,'PIX',1,25);
INSERT INTO `pagamento` VALUES (195,205,'2026-11-12 17:12:00',380.00,'Dinheiro',1,24);
INSERT INTO `pagamento` VALUES (196,206,'2026-11-13 10:15:00',165.00,'PIX',1,28);
INSERT INTO `pagamento` VALUES (197,208,'2026-11-16 09:42:00',330.00,'Cartão de Crédito',1,26);
INSERT INTO `pagamento` VALUES (198,212,'2026-11-23 10:49:00',350.00,'PIX',1,25);
INSERT INTO `pagamento` VALUES (199,215,'2026-11-25 09:20:00',380.00,'PIX',1,24);
INSERT INTO `pagamento` VALUES (200,219,'2026-12-02 15:40:00',350.00,'Dinheiro',1,23);
INSERT INTO `pagamento` VALUES (201,220,'2026-12-02 16:53:00',270.00,'PIX',1,27);
/*!40000 ALTER TABLE `pagamento` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pessoa` (
  `idpessoa` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(180) NOT NULL,
  `telefoneCelular` varchar(10) NOT NULL,
  `telefoneFixo` varchar(10) DEFAULT NULL,
  `papel` varchar(45) NOT NULL COMMENT 'Vetor de papéis para permitir mais de uma função no sistema. Por exemplo, "1,2" -> Pode assumir função de Paciente e Médico no sistema.\n\n1. Paciente\n2. Médico\n3. Técnico de Enfermagem\n4. Funcionário Administrativo\n99. Geral',
  `numeroEndereco` varchar(45) NOT NULL,
  `complemento` varchar(45) NOT NULL,
  `endereco_idendereco` int(11) NOT NULL,
  PRIMARY KEY (`idpessoa`),
  UNIQUE KEY `idpessoa_UNIQUE` (`idpessoa`),
  KEY `fk_pessoa_endereco1_idx` (`endereco_idendereco`),
  CONSTRAINT `fk_pessoa_endereco1` FOREIGN KEY (`endereco_idendereco`) REFERENCES `endereco` (`idendereco`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=81 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `pessoa` WRITE;
/*!40000 ALTER TABLE `pessoa` DISABLE KEYS */;
INSERT INTO `pessoa` VALUES (1,'Natália Fernandes Soares','923483780',NULL,'2','395','Sobrado',9);
INSERT INTO `pessoa` VALUES (2,'Carlos Pereira Souza','989917862','1928083349','2','704','Fundos',10);
INSERT INTO `pessoa` VALUES (3,'Diego Nascimento Lopes','999870057',NULL,'1,2','2519','Casa 2',11);
INSERT INTO `pessoa` VALUES (4,'Eduarda Campos Gonçalves','915488713',NULL,'2','428','Casa',12);
INSERT INTO `pessoa` VALUES (5,'Bruno Barbosa Oliveira','912861098',NULL,'2','63','Casa 2',13);
INSERT INTO `pessoa` VALUES (6,'Rosana Machado','930681174',NULL,'2','1986','Apto 81',14);
INSERT INTO `pessoa` VALUES (7,'Paulo Pinto','991156181',NULL,'2','3373','Casa',15);
INSERT INTO `pessoa` VALUES (8,'Patrícia Santos Campos','955618928','1148869810','2','3355','Casa',16);
INSERT INTO `pessoa` VALUES (9,'Bruna Pereira Ramos','900365478',NULL,'2','2451','Sobrado',17);
INSERT INTO `pessoa` VALUES (10,'Fernando Cardoso Teixeira','982039319','1343249144','2','3102','Casa 2',18);
INSERT INTO `pessoa` VALUES (11,'Vinícius Vieira Teixeira','937300905','1930440801','2','1142','Apto 52, Bloco B',19);
INSERT INTO `pessoa` VALUES (12,'André Santana Souza','985878560',NULL,'2','2231','Fundos',20);
INSERT INTO `pessoa` VALUES (13,'Renata Nascimento Marques','982226912',NULL,'2','940','Fundos',21);
INSERT INTO `pessoa` VALUES (14,'João Andrade Gonçalves','917773776',NULL,'2','44','Fundos',22);
INSERT INTO `pessoa` VALUES (15,'Elaine Lima Freitas','982853312',NULL,'2','795','Casa',23);
INSERT INTO `pessoa` VALUES (16,'Vanessa Campos Lopes','923400576','1134358791','3','2557','Apto 52, Bloco B',24);
INSERT INTO `pessoa` VALUES (17,'Gabriela Ribeiro Pereira','947117584',NULL,'3','296','Apto 81',25);
INSERT INTO `pessoa` VALUES (18,'Helena Dias Alves','976431648',NULL,'3','2929','Apto 81',26);
INSERT INTO `pessoa` VALUES (19,'Ana Andrade Teixeira','952375572',NULL,'3','643','Casa',27);
INSERT INTO `pessoa` VALUES (20,'Luana Carvalho','951071658',NULL,'3','2224','Sobrado',28);
INSERT INTO `pessoa` VALUES (21,'Elaine Campos Teixeira','974371048','1338187690','1,3','2793','Apto 81',29);
INSERT INTO `pessoa` VALUES (22,'Elaine Freitas Soares','963106252',NULL,'4','412','Apto 52, Bloco B',30);
INSERT INTO `pessoa` VALUES (23,'Thiago Silva Almeida','999185555',NULL,'4','2477','Casa',31);
INSERT INTO `pessoa` VALUES (24,'Regina Ramos Cardoso','992215258',NULL,'4','1950','Casa',32);
INSERT INTO `pessoa` VALUES (25,'Daniela Machado Martins','981788665',NULL,'4','3362','Apto 81',33);
INSERT INTO `pessoa` VALUES (26,'Camila Martins','904053443','1344159444','4','547','Fundos',34);
INSERT INTO `pessoa` VALUES (27,'Helena Nunes Machado','957494532',NULL,'4','3043','Sobrado',35);
INSERT INTO `pessoa` VALUES (28,'Giovana Freitas','978727971','1135950339','4','1461','Apto 52, Bloco B',36);
INSERT INTO `pessoa` VALUES (29,'Lívia Rocha Andrade','948957134','1140113943','1','1727','Apto 12',37);
INSERT INTO `pessoa` VALUES (30,'Pedro Soares Souza','947270209','1921087133','1','725','Casa',38);
INSERT INTO `pessoa` VALUES (31,'Gael Santos Gomes','930985113',NULL,'1','2909','Casa',39);
INSERT INTO `pessoa` VALUES (32,'Cecília Ribeiro Fernandes','923409283',NULL,'1','2996','Casa 2',40);
INSERT INTO `pessoa` VALUES (33,'Pedro Souza Marques','983431713','1134440454','1','3488','Apto 31',41);
INSERT INTO `pessoa` VALUES (34,'Valentina Marques Carvalho','906408052',NULL,'1','1744','Apto 104',42);
INSERT INTO `pessoa` VALUES (35,'Bernardo Dias Batista','969356728',NULL,'1','680','Apto 52, Bloco B',43);
INSERT INTO `pessoa` VALUES (36,'Bernardo Vieira Souza','925185707','1146983792','1','1795','Apto 12',44);
INSERT INTO `pessoa` VALUES (37,'Heloísa Ribeiro','967052447','1129973783','1','3130','Casa 2',45);
INSERT INTO `pessoa` VALUES (38,'Heitor Batista Carvalho','990330461',NULL,'1','340','Casa',46);
INSERT INTO `pessoa` VALUES (39,'Fernanda Ferreira','987480297',NULL,'1','2396','Sobrado',47);
INSERT INTO `pessoa` VALUES (40,'Giovana Gonçalves Soares','927165582',NULL,'1','1504','Apto 81',48);
INSERT INTO `pessoa` VALUES (41,'Fernanda Silva Rodrigues','964563699',NULL,'1','391','Fundos',49);
INSERT INTO `pessoa` VALUES (42,'Juliana Ferreira Nascimento','914044499',NULL,'1','955','Casa 2',50);
INSERT INTO `pessoa` VALUES (43,'Thiago Machado Nunes','957072020','1320540804','1','1436','Casa',51);
INSERT INTO `pessoa` VALUES (44,'Fernanda Souza Fernandes','978294485',NULL,'1','3482','Apto 31',52);
INSERT INTO `pessoa` VALUES (45,'Sofia Nascimento Carvalho','981884279',NULL,'1','710','Casa',53);
INSERT INTO `pessoa` VALUES (46,'Mauro Lima','901207790',NULL,'1','2651','Sobrado',54);
INSERT INTO `pessoa` VALUES (47,'Fernanda Moura Soares','995020056','1356503848','1','2488','Casa',55);
INSERT INTO `pessoa` VALUES (48,'Larissa Pereira Lopes','957108928','1943735953','1','1292','Apto 81',56);
INSERT INTO `pessoa` VALUES (49,'Wagner Nunes Freitas','988154495','1352841436','1','1047','Casa 2',57);
INSERT INTO `pessoa` VALUES (50,'Mauro Pinto','923765207','1948407417','1','2536','Apto 81',58);
INSERT INTO `pessoa` VALUES (51,'Fernando Moreira Costa','911941255',NULL,'1','2770','Apto 12',59);
INSERT INTO `pessoa` VALUES (52,'Débora Nascimento Santana','969446583','1332965456','1','2314','Sobrado',60);
INSERT INTO `pessoa` VALUES (53,'Tatiane Andrade','941736242',NULL,'1','48','Apto 31',61);
INSERT INTO `pessoa` VALUES (54,'Renata Fernandes Pereira','954909155',NULL,'1','821','Apto 12',62);
INSERT INTO `pessoa` VALUES (55,'Nicolas Teixeira Gonçalves','908138830',NULL,'1','3207','Sobrado',63);
INSERT INTO `pessoa` VALUES (56,'Isabela Vieira','968210428','1931672442','1','3293','Casa',64);
INSERT INTO `pessoa` VALUES (57,'Isabela Martins Freitas','965020924',NULL,'1','1501','Apto 52, Bloco B',65);
INSERT INTO `pessoa` VALUES (58,'José Cavalcanti Oliveira','996790346',NULL,'1','2256','Casa 2',66);
INSERT INTO `pessoa` VALUES (59,'Gabriela Ramos Alves','924349148',NULL,'1','690','Casa 2',67);
INSERT INTO `pessoa` VALUES (60,'Fernanda Gonçalves','997808504',NULL,'1','252','Casa 2',68);
INSERT INTO `pessoa` VALUES (61,'Camila Ferreira Pereira','965907410','1151694546','1','138','Casa',69);
INSERT INTO `pessoa` VALUES (62,'Nicolas Fernandes Barbosa','991539173',NULL,'1','946','Apto 52, Bloco B',70);
INSERT INTO `pessoa` VALUES (63,'Wagner Ribeiro Andrade','927846992','1132258755','1','2296','Sobrado',71);
INSERT INTO `pessoa` VALUES (64,'Tatiane Silva Gonçalves','997166721',NULL,'1','1181','Casa',72);
INSERT INTO `pessoa` VALUES (65,'Fábio Vieira Soares','975694160','1129254041','1','1576','Casa 2',73);
INSERT INTO `pessoa` VALUES (66,'Mauro Moreira Moura','948756813','1930876859','1','917','Apto 31',74);
INSERT INTO `pessoa` VALUES (67,'Juliana Nunes Soares','995684587',NULL,'1','1488','Fundos',75);
INSERT INTO `pessoa` VALUES (68,'Teresa Ribeiro','967269873',NULL,'1','2273','Casa',76);
INSERT INTO `pessoa` VALUES (69,'Rafael Souza Dias','962764599','1337161961','1','335','Casa',77);
INSERT INTO `pessoa` VALUES (70,'Lúcia Vieira Soares','917238199',NULL,'1','653','Apto 104',78);
INSERT INTO `pessoa` VALUES (71,'Ana Almeida Barbosa','925613122',NULL,'1','2498','Casa',79);
INSERT INTO `pessoa` VALUES (72,'Felipe Soares Nascimento','959040261',NULL,'1','2823','Apto 52, Bloco B',80);
INSERT INTO `pessoa` VALUES (73,'Mauro Batista','979085131',NULL,'1','3482','Apto 52, Bloco B',81);
INSERT INTO `pessoa` VALUES (74,'Isabela Pinto Gomes','950371497',NULL,'1','404','Apto 12',82);
INSERT INTO `pessoa` VALUES (75,'Gabriela Lima Moura','989421027',NULL,'1','1484','Apto 104',83);
INSERT INTO `pessoa` VALUES (76,'Wagner Vieira Teixeira','958364104',NULL,'1','2669','Apto 81',84);
INSERT INTO `pessoa` VALUES (77,'Marta Ferreira Batista','947696619',NULL,'1','3361','Apto 31',85);
INSERT INTO `pessoa` VALUES (78,'Vanessa Oliveira','931685559','1333663361','1','1432','Apto 81',86);
INSERT INTO `pessoa` VALUES (79,'Ricardo Batista','932093511',NULL,'1','3020','Apto 31',87);
INSERT INTO `pessoa` VALUES (80,'Vanessa Cavalcanti Oliveira','912304792',NULL,'1','1468','Fundos',88);
/*!40000 ALTER TABLE `pessoa` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pessoaEspecialidade` (
  `idpessoaEspecialidade` int(11) NOT NULL AUTO_INCREMENT,
  `pessoa_idpessoa` int(11) NOT NULL,
  `especialidade_idespecialidade` int(11) NOT NULL,
  `registroProfissional` varchar(20) NOT NULL,
  `tipoRegistroProfissional` enum('CRM','COREN') NOT NULL,
  PRIMARY KEY (`idpessoaEspecialidade`),
  UNIQUE KEY `idpessoaEspecialidade_UNIQUE` (`idpessoaEspecialidade`),
  KEY `fk_pessoaEspecialidade_especialidade1_idx` (`especialidade_idespecialidade`),
  KEY `fk_pessoaEspecialidade_pessoa1_idx` (`pessoa_idpessoa`),
  CONSTRAINT `fk_pessoaEspecialidade_especialidade1` FOREIGN KEY (`especialidade_idespecialidade`) REFERENCES `especialidade` (`idespecialidade`) ON UPDATE CASCADE,
  CONSTRAINT `fk_pessoaEspecialidade_pessoa1` FOREIGN KEY (`pessoa_idpessoa`) REFERENCES `pessoa` (`idpessoa`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `pessoaEspecialidade` WRITE;
/*!40000 ALTER TABLE `pessoaEspecialidade` DISABLE KEYS */;
INSERT INTO `pessoaEspecialidade` VALUES (1,1,1,'CRM-SP 150672','CRM');
INSERT INTO `pessoaEspecialidade` VALUES (2,2,1,'CRM-SP 140830','CRM');
INSERT INTO `pessoaEspecialidade` VALUES (3,2,7,'CRM-SP 140830','CRM');
INSERT INTO `pessoaEspecialidade` VALUES (4,3,1,'CRM-SP 154682','CRM');
INSERT INTO `pessoaEspecialidade` VALUES (5,4,2,'CRM-SP 184286','CRM');
INSERT INTO `pessoaEspecialidade` VALUES (6,4,1,'CRM-SP 184286','CRM');
INSERT INTO `pessoaEspecialidade` VALUES (7,5,2,'CRM-SP 115036','CRM');
INSERT INTO `pessoaEspecialidade` VALUES (8,6,3,'CRM-SP 157146','CRM');
INSERT INTO `pessoaEspecialidade` VALUES (9,7,3,'CRM-SP 131223','CRM');
INSERT INTO `pessoaEspecialidade` VALUES (10,8,4,'CRM-SP 184700','CRM');
INSERT INTO `pessoaEspecialidade` VALUES (11,9,5,'CRM-SP 133992','CRM');
INSERT INTO `pessoaEspecialidade` VALUES (12,10,5,'CRM-SP 120174','CRM');
INSERT INTO `pessoaEspecialidade` VALUES (13,11,6,'CRM-SP 212107','CRM');
INSERT INTO `pessoaEspecialidade` VALUES (14,12,7,'CRM-SP 119503','CRM');
INSERT INTO `pessoaEspecialidade` VALUES (15,13,8,'CRM-SP 176210','CRM');
INSERT INTO `pessoaEspecialidade` VALUES (16,14,9,'CRM-SP 214458','CRM');
INSERT INTO `pessoaEspecialidade` VALUES (17,15,7,'CRM-SP 130539','CRM');
INSERT INTO `pessoaEspecialidade` VALUES (18,16,10,'COREN-SP 913729-TE','COREN');
INSERT INTO `pessoaEspecialidade` VALUES (19,17,10,'COREN-SP 983302-TE','COREN');
INSERT INTO `pessoaEspecialidade` VALUES (20,18,10,'COREN-SP 924495-TE','COREN');
INSERT INTO `pessoaEspecialidade` VALUES (21,19,10,'COREN-SP 942102-TE','COREN');
INSERT INTO `pessoaEspecialidade` VALUES (22,20,10,'COREN-SP 511203-TE','COREN');
INSERT INTO `pessoaEspecialidade` VALUES (23,21,10,'COREN-SP 740156-TE','COREN');
/*!40000 ALTER TABLE `pessoaEspecialidade` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pessoaFuncao` (
  `idpessoaFuncao` int(11) NOT NULL AUTO_INCREMENT,
  `pessoa_idpessoa` int(11) NOT NULL,
  `funcao_idfuncao` int(11) NOT NULL,
  PRIMARY KEY (`idpessoaFuncao`),
  UNIQUE KEY `idpessoaFuncao_UNIQUE` (`idpessoaFuncao`),
  KEY `fk_pessoaFuncao_pessoa1_idx` (`pessoa_idpessoa`),
  KEY `fk_pessoaFuncao_funcao1_idx` (`funcao_idfuncao`),
  CONSTRAINT `fk_pessoaFuncao_funcao1` FOREIGN KEY (`funcao_idfuncao`) REFERENCES `funcao` (`idfuncao`) ON UPDATE CASCADE,
  CONSTRAINT `fk_pessoaFuncao_pessoa1` FOREIGN KEY (`pessoa_idpessoa`) REFERENCES `pessoa` (`idpessoa`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=83 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `pessoaFuncao` WRITE;
/*!40000 ALTER TABLE `pessoaFuncao` DISABLE KEYS */;
INSERT INTO `pessoaFuncao` VALUES (1,1,2);
INSERT INTO `pessoaFuncao` VALUES (2,2,2);
INSERT INTO `pessoaFuncao` VALUES (3,3,1);
INSERT INTO `pessoaFuncao` VALUES (4,3,2);
INSERT INTO `pessoaFuncao` VALUES (5,4,2);
INSERT INTO `pessoaFuncao` VALUES (6,5,2);
INSERT INTO `pessoaFuncao` VALUES (7,6,2);
INSERT INTO `pessoaFuncao` VALUES (8,7,2);
INSERT INTO `pessoaFuncao` VALUES (9,8,2);
INSERT INTO `pessoaFuncao` VALUES (10,9,2);
INSERT INTO `pessoaFuncao` VALUES (11,10,2);
INSERT INTO `pessoaFuncao` VALUES (12,11,2);
INSERT INTO `pessoaFuncao` VALUES (13,12,2);
INSERT INTO `pessoaFuncao` VALUES (14,13,2);
INSERT INTO `pessoaFuncao` VALUES (15,14,2);
INSERT INTO `pessoaFuncao` VALUES (16,15,2);
INSERT INTO `pessoaFuncao` VALUES (17,16,3);
INSERT INTO `pessoaFuncao` VALUES (18,17,3);
INSERT INTO `pessoaFuncao` VALUES (19,18,3);
INSERT INTO `pessoaFuncao` VALUES (20,19,3);
INSERT INTO `pessoaFuncao` VALUES (21,20,3);
INSERT INTO `pessoaFuncao` VALUES (22,21,1);
INSERT INTO `pessoaFuncao` VALUES (23,21,3);
INSERT INTO `pessoaFuncao` VALUES (24,22,4);
INSERT INTO `pessoaFuncao` VALUES (25,23,4);
INSERT INTO `pessoaFuncao` VALUES (26,24,4);
INSERT INTO `pessoaFuncao` VALUES (27,25,4);
INSERT INTO `pessoaFuncao` VALUES (28,26,4);
INSERT INTO `pessoaFuncao` VALUES (29,27,4);
INSERT INTO `pessoaFuncao` VALUES (30,28,4);
INSERT INTO `pessoaFuncao` VALUES (31,29,1);
INSERT INTO `pessoaFuncao` VALUES (32,30,1);
INSERT INTO `pessoaFuncao` VALUES (33,31,1);
INSERT INTO `pessoaFuncao` VALUES (34,32,1);
INSERT INTO `pessoaFuncao` VALUES (35,33,1);
INSERT INTO `pessoaFuncao` VALUES (36,34,1);
INSERT INTO `pessoaFuncao` VALUES (37,35,1);
INSERT INTO `pessoaFuncao` VALUES (38,36,1);
INSERT INTO `pessoaFuncao` VALUES (39,37,1);
INSERT INTO `pessoaFuncao` VALUES (40,38,1);
INSERT INTO `pessoaFuncao` VALUES (41,39,1);
INSERT INTO `pessoaFuncao` VALUES (42,40,1);
INSERT INTO `pessoaFuncao` VALUES (43,41,1);
INSERT INTO `pessoaFuncao` VALUES (44,42,1);
INSERT INTO `pessoaFuncao` VALUES (45,43,1);
INSERT INTO `pessoaFuncao` VALUES (46,44,1);
INSERT INTO `pessoaFuncao` VALUES (47,45,1);
INSERT INTO `pessoaFuncao` VALUES (48,46,1);
INSERT INTO `pessoaFuncao` VALUES (49,47,1);
INSERT INTO `pessoaFuncao` VALUES (50,48,1);
INSERT INTO `pessoaFuncao` VALUES (51,49,1);
INSERT INTO `pessoaFuncao` VALUES (52,50,1);
INSERT INTO `pessoaFuncao` VALUES (53,51,1);
INSERT INTO `pessoaFuncao` VALUES (54,52,1);
INSERT INTO `pessoaFuncao` VALUES (55,53,1);
INSERT INTO `pessoaFuncao` VALUES (56,54,1);
INSERT INTO `pessoaFuncao` VALUES (57,55,1);
INSERT INTO `pessoaFuncao` VALUES (58,56,1);
INSERT INTO `pessoaFuncao` VALUES (59,57,1);
INSERT INTO `pessoaFuncao` VALUES (60,58,1);
INSERT INTO `pessoaFuncao` VALUES (61,59,1);
INSERT INTO `pessoaFuncao` VALUES (62,60,1);
INSERT INTO `pessoaFuncao` VALUES (63,61,1);
INSERT INTO `pessoaFuncao` VALUES (64,62,1);
INSERT INTO `pessoaFuncao` VALUES (65,63,1);
INSERT INTO `pessoaFuncao` VALUES (66,64,1);
INSERT INTO `pessoaFuncao` VALUES (67,65,1);
INSERT INTO `pessoaFuncao` VALUES (68,66,1);
INSERT INTO `pessoaFuncao` VALUES (69,67,1);
INSERT INTO `pessoaFuncao` VALUES (70,68,1);
INSERT INTO `pessoaFuncao` VALUES (71,69,1);
INSERT INTO `pessoaFuncao` VALUES (72,70,1);
INSERT INTO `pessoaFuncao` VALUES (73,71,1);
INSERT INTO `pessoaFuncao` VALUES (74,72,1);
INSERT INTO `pessoaFuncao` VALUES (75,73,1);
INSERT INTO `pessoaFuncao` VALUES (76,74,1);
INSERT INTO `pessoaFuncao` VALUES (77,75,1);
INSERT INTO `pessoaFuncao` VALUES (78,76,1);
INSERT INTO `pessoaFuncao` VALUES (79,77,1);
INSERT INTO `pessoaFuncao` VALUES (80,78,1);
INSERT INTO `pessoaFuncao` VALUES (81,79,1);
INSERT INTO `pessoaFuncao` VALUES (82,80,1);
/*!40000 ALTER TABLE `pessoaFuncao` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `plano` (
  `idplano` int(11) NOT NULL AUTO_INCREMENT,
  `convenio_idconvenio` int(11) NOT NULL,
  `nome` varchar(120) NOT NULL,
  `segmentacao` enum('Ambulatorial','Hospitalar','Ambulatorial + Hospitalar','Referência') NOT NULL,
  `acomodacao` enum('Enfermaria','Apartamento','Não se aplica') NOT NULL,
  `percentualCoparticipacao` decimal(5,2) NOT NULL DEFAULT 0.00 COMMENT 'Percentual pago pelo paciente em cada atendimento.',
  `ativo` tinyint(4) NOT NULL DEFAULT 1,
  PRIMARY KEY (`idplano`),
  UNIQUE KEY `idplano_UNIQUE` (`idplano`),
  KEY `fk_plano_convenio1_idx` (`convenio_idconvenio`),
  CONSTRAINT `fk_plano_convenio1` FOREIGN KEY (`convenio_idconvenio`) REFERENCES `convenio` (`idconvenio`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Planos comercializados por cada convênio.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `plano` WRITE;
/*!40000 ALTER TABLE `plano` DISABLE KEYS */;
INSERT INTO `plano` VALUES (1,1,'Vida Plena Essencial','Ambulatorial','Não se aplica',30.00,1);
INSERT INTO `plano` VALUES (2,1,'Vida Plena Plus','Ambulatorial + Hospitalar','Enfermaria',10.00,1);
INSERT INTO `plano` VALUES (3,1,'Vida Plena Premium','Ambulatorial + Hospitalar','Apartamento',0.00,1);
INSERT INTO `plano` VALUES (4,2,'Horizonte Bronze','Ambulatorial + Hospitalar','Enfermaria',20.00,1);
INSERT INTO `plano` VALUES (5,2,'Horizonte Ouro','Ambulatorial + Hospitalar','Apartamento',0.00,1);
INSERT INTO `plano` VALUES (6,3,'SaúdeMais Regional','Referência','Enfermaria',0.00,1);
INSERT INTO `plano` VALUES (7,3,'SaúdeMais Empresarial','Ambulatorial + Hospitalar','Apartamento',0.00,1);
INSERT INTO `plano` VALUES (8,4,'Cuidar Bem Ambulatorial','Ambulatorial','Não se aplica',40.00,1);
INSERT INTO `plano` VALUES (9,5,'MedPrime Clássico','Ambulatorial + Hospitalar','Enfermaria',15.00,0);
/*!40000 ALTER TABLE `plano` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `procedimento` (
  `idprocedimento` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(120) NOT NULL,
  `codigoTUSS` varchar(10) DEFAULT NULL,
  `descricao` mediumtext DEFAULT NULL,
  `duracaoEstimadaMinutos` smallint(6) NOT NULL,
  `valorParticular` decimal(10,2) NOT NULL,
  PRIMARY KEY (`idprocedimento`),
  UNIQUE KEY `idprocedimento_UNIQUE` (`idprocedimento`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Catálogo de procedimentos ambulatoriais (curativo, sutura, aplicação de injetável etc.).';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `procedimento` WRITE;
/*!40000 ALTER TABLE `procedimento` DISABLE KEYS */;
INSERT INTO `procedimento` VALUES (1,'Curativo simples','39999384','Limpeza e cobertura de ferimento.',20,60.00);
INSERT INTO `procedimento` VALUES (2,'Sutura simples','39802017','Sutura de ferimento superficial com anestesia local.',30,180.00);
INSERT INTO `procedimento` VALUES (3,'Retirada de pontos','36841948','Remoção de pontos de sutura.',15,50.00);
INSERT INTO `procedimento` VALUES (4,'Drenagem de abscesso','32856415','Incisão e drenagem de abscesso cutâneo com anestesia local.',40,250.00);
INSERT INTO `procedimento` VALUES (5,'Aplicação de medicação intramuscular','39704791','Administração de medicamento injetável por via intramuscular.',10,35.00);
INSERT INTO `procedimento` VALUES (6,'Nebulização','37147374','Inalação com soro fisiológico.',20,40.00);
INSERT INTO `procedimento` VALUES (7,'Infiltração articular','38347761','Injeção intra-articular de corticosteroide.',30,320.00);
INSERT INTO `procedimento` VALUES (8,'Imobilização provisória','30134155','Imobilização com tala e enfaixamento.',25,150.00);
INSERT INTO `procedimento` VALUES (9,'Cauterização química de lesão','37009878','Aplicação de agente cáustico em lesão de pele.',20,200.00);
/*!40000 ALTER TABLE `procedimento` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `prontuario` (
  `idprontuario` int(11) NOT NULL AUTO_INCREMENT,
  `paciente_idpessoa` int(11) NOT NULL,
  `numeroProntuario` varchar(20) NOT NULL,
  `dataAbertura` date NOT NULL,
  `dataNascimento` date NOT NULL,
  `sexo` enum('Feminino','Masculino','Intersexo','Não informado') NOT NULL,
  `tipoSanguineo` enum('A+','A-','B+','B-','AB+','AB-','O+','O-','Desconhecido') NOT NULL DEFAULT 'Desconhecido',
  `fumante` tinyint(4) NOT NULL DEFAULT 0,
  `observacoesGerais` mediumtext DEFAULT NULL,
  PRIMARY KEY (`idprontuario`),
  UNIQUE KEY `idprontuario_UNIQUE` (`idprontuario`),
  UNIQUE KEY `numeroProntuario_UNIQUE` (`numeroProntuario`),
  UNIQUE KEY `fk_prontuario_pessoa1_idx` (`paciente_idpessoa`),
  CONSTRAINT `fk_prontuario_pessoa1` FOREIGN KEY (`paciente_idpessoa`) REFERENCES `pessoa` (`idpessoa`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=55 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Ficha clínica do paciente (1:1 com pessoa).';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `prontuario` WRITE;
/*!40000 ALTER TABLE `prontuario` DISABLE KEYS */;
INSERT INTO `prontuario` VALUES (1,29,'PR-000001','2024-06-22','2017-05-13','Feminino','B+',0,'Asma.');
INSERT INTO `prontuario` VALUES (2,30,'PR-000002','2021-10-10','2015-06-26','Masculino','O+',0,'Asma.');
INSERT INTO `prontuario` VALUES (3,31,'PR-000003','2025-01-12','2015-11-10','Masculino','Desconhecido',0,'Asma.');
INSERT INTO `prontuario` VALUES (4,32,'PR-000004','2021-02-03','2015-06-28','Feminino','O+',0,NULL);
INSERT INTO `prontuario` VALUES (5,33,'PR-000005','2023-09-23','2022-11-03','Masculino','A+',0,NULL);
INSERT INTO `prontuario` VALUES (6,34,'PR-000006','2025-01-05','2017-11-09','Feminino','O+',0,NULL);
INSERT INTO `prontuario` VALUES (7,35,'PR-000007','2025-12-21','2016-04-07','Masculino','O-',0,NULL);
INSERT INTO `prontuario` VALUES (8,36,'PR-000008','2026-02-26','2017-12-10','Masculino','A+',0,NULL);
INSERT INTO `prontuario` VALUES (9,37,'PR-000009','2024-05-25','2024-05-25','Feminino','O-',0,NULL);
INSERT INTO `prontuario` VALUES (10,38,'PR-000010','2026-09-18','2015-05-27','Masculino','O+',0,NULL);
INSERT INTO `prontuario` VALUES (11,39,'PR-000011','2022-11-14','1997-03-01','Feminino','O+',0,'Gestante (DUM aproximada em 01/02/2026).');
INSERT INTO `prontuario` VALUES (12,40,'PR-000012','2026-07-16','1996-01-09','Feminino','A+',0,'Gestante (DUM aproximada em 01/07/2026).');
INSERT INTO `prontuario` VALUES (13,41,'PR-000013','2026-01-14','1954-07-02','Feminino','A+',0,NULL);
INSERT INTO `prontuario` VALUES (14,42,'PR-000014','2026-01-14','1948-03-31','Feminino','A+',0,'Hipertensão arterial em acompanhamento. Epilepsia.');
INSERT INTO `prontuario` VALUES (15,43,'PR-000015','2019-02-02','1987-09-06','Masculino','A-',0,NULL);
INSERT INTO `prontuario` VALUES (16,44,'PR-000016','2025-11-25','1960-02-15','Feminino','A+',0,'Diabetes tipo 2.');
INSERT INTO `prontuario` VALUES (17,45,'PR-000017','2022-04-10','1947-07-22','Feminino','A+',0,NULL);
INSERT INTO `prontuario` VALUES (18,46,'PR-000018','2019-02-17','1950-11-21','Masculino','A+',0,NULL);
INSERT INTO `prontuario` VALUES (19,47,'PR-000019','2023-12-17','1945-08-25','Feminino','O+',0,'Diabetes tipo 2. Hipotireoidismo.');
INSERT INTO `prontuario` VALUES (20,48,'PR-000020','2026-03-25','1943-12-01','Feminino','O+',0,'Fibrilação atrial em anticoagulação.');
INSERT INTO `prontuario` VALUES (21,49,'PR-000021','2026-02-09','1945-06-03','Masculino','AB-',0,'Diabetes tipo 2. Fibrilação atrial em anticoagulação.');
INSERT INTO `prontuario` VALUES (22,50,'PR-000022','2021-11-24','2000-12-05','Masculino','Desconhecido',1,NULL);
INSERT INTO `prontuario` VALUES (23,51,'PR-000023','2026-05-20','2003-01-06','Masculino','O+',1,'Hipotireoidismo.');
INSERT INTO `prontuario` VALUES (24,52,'PR-000024','2021-05-21','1985-05-19','Feminino','A+',0,'Hipertensão arterial em acompanhamento.');
INSERT INTO `prontuario` VALUES (25,53,'PR-000025','2020-12-07','1952-11-07','Feminino','A+',0,NULL);
INSERT INTO `prontuario` VALUES (26,54,'PR-000026','2024-03-01','1986-10-13','Feminino','A+',0,'Hipotireoidismo.');
INSERT INTO `prontuario` VALUES (27,55,'PR-000027','2024-05-07','1961-11-27','Masculino','O+',0,NULL);
INSERT INTO `prontuario` VALUES (28,56,'PR-000028','2024-05-28','1965-08-02','Feminino','O-',0,'Hipertensão arterial em acompanhamento.');
INSERT INTO `prontuario` VALUES (29,57,'PR-000029','2019-05-24','1992-01-28','Feminino','A+',1,NULL);
INSERT INTO `prontuario` VALUES (30,58,'PR-000030','2026-11-17','1980-08-08','Masculino','O+',0,NULL);
INSERT INTO `prontuario` VALUES (31,59,'PR-000031','2020-04-30','1958-06-09','Feminino','AB+',0,'Asma.');
INSERT INTO `prontuario` VALUES (32,60,'PR-000032','2022-07-26','1995-01-03','Feminino','O+',0,'Hipotireoidismo.');
INSERT INTO `prontuario` VALUES (33,61,'PR-000033','2021-09-10','1954-05-02','Feminino','A+',0,'Hipertensão arterial em acompanhamento. Diabetes tipo 2. Hipotireoidismo.');
INSERT INTO `prontuario` VALUES (34,62,'PR-000034','2024-01-14','1943-05-31','Masculino','O+',1,NULL);
INSERT INTO `prontuario` VALUES (35,63,'PR-000035','2024-06-05','1964-03-14','Masculino','A+',1,'Hipertensão arterial em acompanhamento.');
INSERT INTO `prontuario` VALUES (36,64,'PR-000036','2023-07-22','1954-12-13','Feminino','O+',0,'Hipertensão arterial em acompanhamento.');
INSERT INTO `prontuario` VALUES (37,65,'PR-000037','2019-05-14','1962-03-07','Masculino','Desconhecido',0,NULL);
INSERT INTO `prontuario` VALUES (38,66,'PR-000038','2025-03-11','1992-10-19','Masculino','A+',0,NULL);
INSERT INTO `prontuario` VALUES (39,67,'PR-000039','2022-01-12','2002-08-09','Feminino','A+',0,'Asma.');
INSERT INTO `prontuario` VALUES (40,68,'PR-000040','2019-08-30','1951-01-23','Feminino','B+',0,'Hipertensão arterial em acompanhamento.');
INSERT INTO `prontuario` VALUES (41,69,'PR-000041','2024-07-28','1959-12-08','Masculino','O-',0,'Hipertensão arterial em acompanhamento. Doença arterial coronariana.');
INSERT INTO `prontuario` VALUES (42,70,'PR-000042','2026-01-16','1952-03-08','Feminino','O-',0,'Hipertensão arterial em acompanhamento. Hipotireoidismo.');
INSERT INTO `prontuario` VALUES (43,71,'PR-000043','2020-12-26','1955-12-28','Feminino','A-',0,'Diabetes tipo 2.');
INSERT INTO `prontuario` VALUES (44,72,'PR-000044','2024-11-09','1979-05-13','Masculino','O+',0,NULL);
INSERT INTO `prontuario` VALUES (45,73,'PR-000045','2026-03-11','1985-12-21','Masculino','A+',0,NULL);
INSERT INTO `prontuario` VALUES (46,74,'PR-000046','2022-09-10','1977-08-16','Feminino','A+',0,NULL);
INSERT INTO `prontuario` VALUES (47,75,'PR-000047','2026-02-03','1991-04-05','Feminino','O+',0,'Asma.');
INSERT INTO `prontuario` VALUES (48,76,'PR-000048','2021-04-10','1966-04-13','Masculino','O+',0,NULL);
INSERT INTO `prontuario` VALUES (49,77,'PR-000049','2021-09-09','1990-08-31','Feminino','O+',0,'Hipotireoidismo.');
INSERT INTO `prontuario` VALUES (50,78,'PR-000050','2023-04-30','2007-03-01','Feminino','A+',1,NULL);
INSERT INTO `prontuario` VALUES (51,79,'PR-000051','2026-01-05','1998-09-13','Masculino','O+',0,NULL);
INSERT INTO `prontuario` VALUES (52,80,'PR-000052','2023-09-05','1997-02-22','Feminino','A-',0,NULL);
INSERT INTO `prontuario` VALUES (53,3,'PR-000053','2026-01-27','1992-06-10','Masculino','O+',1,'Hipertensão arterial em acompanhamento.');
INSERT INTO `prontuario` VALUES (54,21,'PR-000054','2025-03-24','1986-12-08','Feminino','O+',0,NULL);
/*!40000 ALTER TABLE `prontuario` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `resultadoExame` (
  `idresultadoExame` int(11) NOT NULL AUTO_INCREMENT,
  `solicitacaoExame_idsolicitacaoExame` int(11) NOT NULL,
  `parametro` varchar(120) NOT NULL COMMENT 'Item medido. Ex.: Hemoglobina, Glicose de jejum, Laudo geral.',
  `valor` varchar(60) DEFAULT NULL,
  `unidadeMedida` varchar(20) DEFAULT NULL,
  `valorReferencia` varchar(120) DEFAULT NULL,
  `alterado` tinyint(4) NOT NULL DEFAULT 0 COMMENT '1 = valor fora da faixa de referência.',
  `laudo` longtext DEFAULT NULL,
  `dataResultado` datetime NOT NULL,
  `laudista_idpessoa` int(11) DEFAULT NULL COMMENT 'Profissional que assinou o laudo.',
  PRIMARY KEY (`idresultadoExame`),
  UNIQUE KEY `idresultadoExame_UNIQUE` (`idresultadoExame`),
  KEY `fk_resultadoExame_solicitacaoExame1_idx` (`solicitacaoExame_idsolicitacaoExame`),
  KEY `fk_resultadoExame_pessoa1_idx` (`laudista_idpessoa`),
  CONSTRAINT `fk_resultadoExame_pessoa1` FOREIGN KEY (`laudista_idpessoa`) REFERENCES `pessoa` (`idpessoa`) ON UPDATE CASCADE,
  CONSTRAINT `fk_resultadoExame_solicitacaoExame1` FOREIGN KEY (`solicitacaoExame_idsolicitacaoExame`) REFERENCES `solicitacaoExame` (`idsolicitacaoExame`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=243 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Resultados de exame, um registro por parâmetro medido.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `resultadoExame` WRITE;
/*!40000 ALTER TABLE `resultadoExame` DISABLE KEYS */;
INSERT INTO `resultadoExame` VALUES (1,1,'Creatinina','0.84','mg/dL','0.60 a 1.20',0,NULL,'2026-01-19 12:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (2,2,'Colesterol total','185','mg/dL','menor que 190',0,NULL,'2026-01-11 11:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (3,2,'LDL','101','mg/dL','menor que 130',0,NULL,'2026-01-11 11:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (4,2,'HDL','44','mg/dL','maior que 40',0,NULL,'2026-01-11 11:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (5,2,'Triglicerídeos','201','mg/dL','menor que 150',1,NULL,'2026-01-11 11:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (6,3,'Creatinina','0.98','mg/dL','0.60 a 1.20',0,NULL,'2026-01-18 09:15:00',NULL);
INSERT INTO `resultadoExame` VALUES (7,4,'Hemoglobina','14.6','g/dL','12.0 a 16.0',0,NULL,'2026-01-26 10:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (8,4,'Leucócitos','8412','/mm³','4000 a 11000',0,NULL,'2026-01-26 10:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (9,4,'Plaquetas','258000','/mm³','150000 a 450000',0,NULL,'2026-01-26 10:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (10,6,'Laudo',NULL,NULL,NULL,0,'Exame dentro dos limites da normalidade.','2026-01-27 14:50:00',14);
INSERT INTO `resultadoExame` VALUES (11,7,'Laudo',NULL,NULL,NULL,1,'Tendinopatia do supraespinhal, sem rotura.','2026-02-01 15:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (12,8,'Leucócitos na urina','54','/campo','até 5',1,NULL,'2026-02-04 09:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (13,8,'Nitrito','Positivo',NULL,'Negativo',1,NULL,'2026-02-04 09:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (14,9,'Urocultura','Positiva',NULL,'Negativa',1,'Crescimento de Escherichia coli acima de 100.000 UFC/mL.','2026-02-03 11:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (15,10,'Laudo',NULL,NULL,NULL,0,'Teste máximo, sem alterações isquêmicas.','2026-01-31 13:30:00',5);
INSERT INTO `resultadoExame` VALUES (16,12,'Laudo',NULL,NULL,NULL,0,'Campos pulmonares sem alterações. Área cardíaca normal.','2026-02-18 14:50:00',NULL);
INSERT INTO `resultadoExame` VALUES (17,13,'Laudo',NULL,NULL,NULL,0,'Negativo para lesão intraepitelial ou malignidade.','2026-02-26 11:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (18,14,'Laudo',NULL,NULL,NULL,0,'Exame dentro dos limites da normalidade.','2026-02-20 11:00:00',14);
INSERT INTO `resultadoExame` VALUES (19,15,'Laudo',NULL,NULL,NULL,1,'Alterações degenerativas com redução do espaço articular medial e osteófitos marginais.','2026-02-19 11:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (20,16,'Laudo',NULL,NULL,NULL,1,'Hiperinsuflação pulmonar discreta.','2026-02-24 13:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (21,17,'Laudo',NULL,NULL,NULL,1,'Hérnia hiatal pequena. Mucosa esofágica sem erosões.','2026-02-24 16:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (22,18,'TSH','1.47','µUI/mL','0.40 a 4.50',0,NULL,'2026-02-28 12:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (23,19,'Hemoglobina','14.4','g/dL','12.0 a 16.0',0,NULL,'2026-03-05 11:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (24,19,'Leucócitos','8140','/mm³','4000 a 11000',0,NULL,'2026-03-05 11:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (25,19,'Plaquetas','244000','/mm³','150000 a 450000',0,NULL,'2026-03-05 11:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (26,20,'Laudo',NULL,NULL,NULL,0,'Gestação tópica, feto único, vivo, biometria compatível com a idade gestacional.','2026-03-06 10:20:00',NULL);
INSERT INTO `resultadoExame` VALUES (27,21,'Glicose','81','mg/dL','70 a 99',0,NULL,'2026-03-01 09:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (28,22,'Glicose','80','mg/dL','70 a 99',0,NULL,'2026-03-02 15:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (29,23,'Colesterol total','234','mg/dL','menor que 190',1,NULL,'2026-03-08 12:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (30,23,'LDL','114','mg/dL','menor que 130',0,NULL,'2026-03-08 12:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (31,23,'HDL','67','mg/dL','maior que 40',0,NULL,'2026-03-08 12:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (32,23,'Triglicerídeos','265','mg/dL','menor que 150',1,NULL,'2026-03-08 12:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (33,24,'Laudo',NULL,NULL,NULL,0,'Negativo para lesão intraepitelial ou malignidade.','2026-03-21 16:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (34,25,'TSH','3.09','µUI/mL','0.40 a 4.50',0,NULL,'2026-03-19 13:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (35,26,'Hemoglobina','13.1','g/dL','12.0 a 16.0',0,NULL,'2026-03-11 10:15:00',NULL);
INSERT INTO `resultadoExame` VALUES (36,26,'Leucócitos','4640','/mm³','4000 a 11000',0,NULL,'2026-03-11 10:15:00',NULL);
INSERT INTO `resultadoExame` VALUES (37,26,'Plaquetas','329000','/mm³','150000 a 450000',0,NULL,'2026-03-11 10:15:00',NULL);
INSERT INTO `resultadoExame` VALUES (38,27,'Laudo',NULL,NULL,NULL,0,'Ritmo sinusal, frequência cardíaca normal, sem alterações de repolarização.','2026-03-06 14:15:00',5);
INSERT INTO `resultadoExame` VALUES (39,28,'Laudo',NULL,NULL,NULL,1,'Infradesnivelamento do segmento ST de 1,5 mm no pico do esforço. Teste positivo para isquemia.','2026-03-08 12:20:00',5);
INSERT INTO `resultadoExame` VALUES (40,29,'Laudo',NULL,NULL,NULL,0,'Exame dentro dos limites da normalidade.','2026-03-22 13:45:00',14);
INSERT INTO `resultadoExame` VALUES (41,30,'Laudo',NULL,NULL,NULL,0,'Ausência de fraturas. Edema de partes moles.','2026-03-21 12:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (42,31,'Laudo',NULL,NULL,NULL,1,'Presença de hifas hialinas septadas.','2026-03-22 14:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (43,32,'Hemoglobina','14.0','g/dL','12.0 a 16.0',0,NULL,'2026-03-16 11:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (44,32,'Leucócitos','13668','/mm³','4000 a 11000',1,NULL,'2026-03-16 11:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (45,32,'Plaquetas','165000','/mm³','150000 a 450000',0,NULL,'2026-03-16 11:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (46,33,'Laudo',NULL,NULL,NULL,1,'Hérnia hiatal pequena. Mucosa esofágica sem erosões.','2026-03-25 12:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (47,35,'Laudo',NULL,NULL,NULL,0,'Ritmo sinusal, frequência cardíaca normal, sem alterações de repolarização.','2026-03-24 14:15:00',4);
INSERT INTO `resultadoExame` VALUES (48,36,'Colesterol total','196','mg/dL','menor que 190',1,NULL,'2026-03-25 15:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (49,36,'LDL','128','mg/dL','menor que 130',0,NULL,'2026-03-25 15:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (50,36,'HDL','48','mg/dL','maior que 40',0,NULL,'2026-03-25 15:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (51,36,'Triglicerídeos','101','mg/dL','menor que 150',0,NULL,'2026-03-25 15:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (52,37,'Laudo',NULL,NULL,NULL,0,'Exame dentro dos limites da normalidade.','2026-03-26 16:40:00',14);
INSERT INTO `resultadoExame` VALUES (53,38,'Colesterol total','279','mg/dL','menor que 190',1,NULL,'2026-04-01 12:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (54,38,'LDL','177','mg/dL','menor que 130',1,NULL,'2026-04-01 12:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (55,38,'HDL','52','mg/dL','maior que 40',0,NULL,'2026-04-01 12:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (56,38,'Triglicerídeos','252','mg/dL','menor que 150',1,NULL,'2026-04-01 12:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (57,39,'Laudo',NULL,NULL,NULL,1,'Infradesnivelamento do segmento ST de 1,5 mm no pico do esforço. Teste positivo para isquemia.','2026-03-29 11:30:00',4);
INSERT INTO `resultadoExame` VALUES (58,40,'Laudo',NULL,NULL,NULL,1,'Aumento discreto de átrio esquerdo. Função sistólica preservada.','2026-04-02 09:50:00',4);
INSERT INTO `resultadoExame` VALUES (59,41,'Colesterol total','275','mg/dL','menor que 190',1,NULL,'2026-03-31 15:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (60,41,'LDL','177','mg/dL','menor que 130',1,NULL,'2026-03-31 15:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (61,41,'HDL','65','mg/dL','maior que 40',0,NULL,'2026-03-31 15:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (62,41,'Triglicerídeos','169','mg/dL','menor que 150',1,NULL,'2026-03-31 15:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (63,42,'TSH','3.74','µUI/mL','0.40 a 4.50',0,NULL,'2026-04-15 08:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (64,43,'Laudo',NULL,NULL,NULL,1,'Hérnia hiatal pequena. Mucosa esofágica sem erosões.','2026-04-21 11:15:00',NULL);
INSERT INTO `resultadoExame` VALUES (65,44,'Laudo',NULL,NULL,NULL,1,'Alterações degenerativas com redução do espaço articular medial e osteófitos marginais.','2026-04-17 14:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (66,45,'Laudo',NULL,NULL,NULL,0,'Campos pulmonares sem alterações. Área cardíaca normal.','2026-04-24 10:20:00',NULL);
INSERT INTO `resultadoExame` VALUES (67,46,'Laudo',NULL,NULL,NULL,0,'Ausência de fraturas. Edema de partes moles.','2026-04-30 14:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (68,48,'Laudo',NULL,NULL,NULL,1,'Aumento discreto de átrio esquerdo. Função sistólica preservada.','2026-05-08 11:30:00',4);
INSERT INTO `resultadoExame` VALUES (69,49,'TSH','3.46','µUI/mL','0.40 a 4.50',0,NULL,'2026-05-09 13:50:00',NULL);
INSERT INTO `resultadoExame` VALUES (70,50,'Leucócitos na urina','48','/campo','até 5',1,NULL,'2026-05-09 10:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (71,50,'Nitrito','Positivo',NULL,'Negativo',1,NULL,'2026-05-09 10:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (72,52,'Laudo',NULL,NULL,NULL,1,'Hérnia hiatal pequena. Mucosa esofágica sem erosões.','2026-05-10 14:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (73,53,'Laudo',NULL,NULL,NULL,0,'Negativo para lesão intraepitelial ou malignidade.','2026-05-20 10:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (74,54,'TSH','1.09','µUI/mL','0.40 a 4.50',0,NULL,'2026-05-11 16:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (75,55,'Hemoglobina','14.0','g/dL','12.0 a 16.0',0,NULL,'2026-05-13 11:50:00',NULL);
INSERT INTO `resultadoExame` VALUES (76,55,'Leucócitos','7652','/mm³','4000 a 11000',0,NULL,'2026-05-13 11:50:00',NULL);
INSERT INTO `resultadoExame` VALUES (77,55,'Plaquetas','247000','/mm³','150000 a 450000',0,NULL,'2026-05-13 11:50:00',NULL);
INSERT INTO `resultadoExame` VALUES (78,56,'Laudo',NULL,NULL,NULL,0,'Exame dentro dos limites da normalidade.','2026-05-16 10:30:00',14);
INSERT INTO `resultadoExame` VALUES (79,57,'Laudo',NULL,NULL,NULL,1,'Hérnia hiatal pequena. Mucosa esofágica sem erosões.','2026-05-18 11:20:00',NULL);
INSERT INTO `resultadoExame` VALUES (80,58,'Laudo',NULL,NULL,NULL,1,'Alterações degenerativas com redução do espaço articular medial e osteófitos marginais.','2026-05-28 12:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (81,59,'Hemoglobina','15.5','g/dL','12.0 a 16.0',0,NULL,'2026-05-29 15:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (82,59,'Leucócitos','6003','/mm³','4000 a 11000',0,NULL,'2026-05-29 15:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (83,59,'Plaquetas','201000','/mm³','150000 a 450000',0,NULL,'2026-05-29 15:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (84,60,'Laudo',NULL,NULL,NULL,1,'Presença de hifas hialinas septadas.','2026-06-02 10:50:00',NULL);
INSERT INTO `resultadoExame` VALUES (85,61,'Colesterol total','164','mg/dL','menor que 190',0,NULL,'2026-06-01 11:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (86,61,'LDL','81','mg/dL','menor que 130',0,NULL,'2026-06-01 11:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (87,61,'HDL','57','mg/dL','maior que 40',0,NULL,'2026-06-01 11:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (88,61,'Triglicerídeos','133','mg/dL','menor que 150',0,NULL,'2026-06-01 11:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (89,62,'TSH','1.82','µUI/mL','0.40 a 4.50',0,NULL,'2026-06-02 10:20:00',NULL);
INSERT INTO `resultadoExame` VALUES (90,63,'TSH','9.23','µUI/mL','0.40 a 4.50',1,NULL,'2026-06-03 12:20:00',NULL);
INSERT INTO `resultadoExame` VALUES (91,64,'Laudo',NULL,NULL,NULL,1,'Presença de hifas hialinas septadas.','2026-06-19 10:50:00',NULL);
INSERT INTO `resultadoExame` VALUES (92,65,'TSH','3.69','µUI/mL','0.40 a 4.50',0,NULL,'2026-06-24 13:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (93,66,'Hemoglobina','15.2','g/dL','12.0 a 16.0',0,NULL,'2026-06-18 16:15:00',NULL);
INSERT INTO `resultadoExame` VALUES (94,66,'Leucócitos','4871','/mm³','4000 a 11000',0,NULL,'2026-06-18 16:15:00',NULL);
INSERT INTO `resultadoExame` VALUES (95,66,'Plaquetas','275000','/mm³','150000 a 450000',0,NULL,'2026-06-18 16:15:00',NULL);
INSERT INTO `resultadoExame` VALUES (96,67,'Laudo',NULL,NULL,NULL,1,'Presença de hifas hialinas septadas.','2026-06-28 13:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (97,68,'Laudo',NULL,NULL,NULL,1,'Hérnia hiatal pequena. Mucosa esofágica sem erosões.','2026-06-28 13:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (98,69,'TSH','0.08','µUI/mL','0.40 a 4.50',1,NULL,'2026-06-28 13:50:00',NULL);
INSERT INTO `resultadoExame` VALUES (99,71,'Laudo',NULL,NULL,NULL,0,'Exame dentro dos limites da normalidade.','2026-07-05 12:45:00',14);
INSERT INTO `resultadoExame` VALUES (100,72,'Laudo',NULL,NULL,NULL,1,'Hérnia hiatal pequena. Mucosa esofágica sem erosões.','2026-07-01 12:15:00',NULL);
INSERT INTO `resultadoExame` VALUES (101,73,'Laudo',NULL,NULL,NULL,1,'Tendinopatia do supraespinhal, sem rotura.','2026-07-05 14:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (102,74,'Colesterol total','264','mg/dL','menor que 190',1,NULL,'2026-07-07 11:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (103,74,'LDL','170','mg/dL','menor que 130',1,NULL,'2026-07-07 11:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (104,74,'HDL','58','mg/dL','maior que 40',0,NULL,'2026-07-07 11:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (105,74,'Triglicerídeos','183','mg/dL','menor que 150',1,NULL,'2026-07-07 11:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (106,75,'Laudo',NULL,NULL,NULL,0,'Ausência de fraturas. Edema de partes moles.','2026-07-08 08:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (107,76,'Glicose','172','mg/dL','70 a 99',1,NULL,'2026-07-11 13:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (108,77,'Hemoglobina glicada','7.6','%','menor que 5.7',1,NULL,'2026-07-16 12:50:00',NULL);
INSERT INTO `resultadoExame` VALUES (109,79,'Creatinina','1.05','mg/dL','0.60 a 1.20',0,NULL,'2026-07-15 12:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (110,81,'Colesterol total','165','mg/dL','menor que 190',0,NULL,'2026-07-12 12:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (111,81,'LDL','82','mg/dL','menor que 130',0,NULL,'2026-07-12 12:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (112,81,'HDL','40','mg/dL','maior que 40',0,NULL,'2026-07-12 12:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (113,81,'Triglicerídeos','217','mg/dL','menor que 150',1,NULL,'2026-07-12 12:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (114,82,'Laudo',NULL,NULL,NULL,0,'Gestação tópica, feto único, vivo, biometria compatível com a idade gestacional.','2026-07-18 10:20:00',NULL);
INSERT INTO `resultadoExame` VALUES (115,83,'Hemoglobina','12.9','g/dL','12.0 a 16.0',0,NULL,'2026-07-19 15:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (116,83,'Leucócitos','7059','/mm³','4000 a 11000',0,NULL,'2026-07-19 15:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (117,83,'Plaquetas','319000','/mm³','150000 a 450000',0,NULL,'2026-07-19 15:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (118,84,'Glicose','94','mg/dL','70 a 99',0,NULL,'2026-07-21 13:50:00',NULL);
INSERT INTO `resultadoExame` VALUES (119,85,'Laudo',NULL,NULL,NULL,0,'Ausência de fraturas. Edema de partes moles.','2026-07-20 09:50:00',NULL);
INSERT INTO `resultadoExame` VALUES (120,86,'Laudo',NULL,NULL,NULL,0,'Gestação tópica, feto único, vivo, biometria compatível com a idade gestacional.','2026-07-22 15:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (121,87,'Hemoglobina','13.6','g/dL','12.0 a 16.0',0,NULL,'2026-07-25 13:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (122,87,'Leucócitos','5761','/mm³','4000 a 11000',0,NULL,'2026-07-25 13:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (123,87,'Plaquetas','184000','/mm³','150000 a 450000',0,NULL,'2026-07-25 13:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (124,88,'Glicose','108','mg/dL','70 a 99',1,NULL,'2026-07-21 13:50:00',NULL);
INSERT INTO `resultadoExame` VALUES (125,89,'Laudo',NULL,NULL,NULL,0,'Ritmo sinusal, frequência cardíaca normal, sem alterações de repolarização.','2026-07-21 13:45:00',4);
INSERT INTO `resultadoExame` VALUES (126,90,'Laudo',NULL,NULL,NULL,0,'Teste máximo, sem alterações isquêmicas.','2026-07-20 11:00:00',4);
INSERT INTO `resultadoExame` VALUES (127,91,'TSH','2.83','µUI/mL','0.40 a 4.50',0,NULL,'2026-07-28 11:50:00',NULL);
INSERT INTO `resultadoExame` VALUES (128,92,'Hemoglobina','11.6','g/dL','12.0 a 16.0',1,NULL,'2026-07-23 10:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (129,92,'Leucócitos','4829','/mm³','4000 a 11000',0,NULL,'2026-07-23 10:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (130,92,'Plaquetas','382000','/mm³','150000 a 450000',0,NULL,'2026-07-23 10:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (131,93,'TSH','2.74','µUI/mL','0.40 a 4.50',0,NULL,'2026-08-01 12:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (132,95,'Laudo',NULL,NULL,NULL,0,'Exame dentro dos limites da normalidade.','2026-07-27 10:10:00',14);
INSERT INTO `resultadoExame` VALUES (133,96,'Hemoglobina','11.6','g/dL','12.0 a 16.0',1,NULL,'2026-08-03 12:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (134,96,'Leucócitos','9747','/mm³','4000 a 11000',0,NULL,'2026-08-03 12:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (135,96,'Plaquetas','346000','/mm³','150000 a 450000',0,NULL,'2026-08-03 12:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (136,97,'Creatinina','1.13','mg/dL','0.60 a 1.20',0,NULL,'2026-08-05 10:50:00',NULL);
INSERT INTO `resultadoExame` VALUES (137,98,'Laudo',NULL,NULL,NULL,0,'Ritmo sinusal, frequência cardíaca normal, sem alterações de repolarização.','2026-08-04 13:15:00',4);
INSERT INTO `resultadoExame` VALUES (138,99,'Colesterol total','186','mg/dL','menor que 190',0,NULL,'2026-08-09 13:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (139,99,'LDL','118','mg/dL','menor que 130',0,NULL,'2026-08-09 13:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (140,99,'HDL','36','mg/dL','maior que 40',1,NULL,'2026-08-09 13:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (141,99,'Triglicerídeos','161','mg/dL','menor que 150',1,NULL,'2026-08-09 13:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (142,100,'Laudo',NULL,NULL,NULL,0,'Exame dentro dos limites da normalidade.','2026-08-23 11:30:00',14);
INSERT INTO `resultadoExame` VALUES (143,101,'Creatinina','0.83','mg/dL','0.60 a 1.20',0,NULL,'2026-08-13 14:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (144,102,'Laudo',NULL,NULL,NULL,0,'Ritmo sinusal, frequência cardíaca normal, sem alterações de repolarização.','2026-08-18 10:10:00',4);
INSERT INTO `resultadoExame` VALUES (145,103,'Colesterol total','232','mg/dL','menor que 190',1,NULL,'2026-08-17 15:15:00',NULL);
INSERT INTO `resultadoExame` VALUES (146,103,'LDL','140','mg/dL','menor que 130',1,NULL,'2026-08-17 15:15:00',NULL);
INSERT INTO `resultadoExame` VALUES (147,103,'HDL','67','mg/dL','maior que 40',0,NULL,'2026-08-17 15:15:00',NULL);
INSERT INTO `resultadoExame` VALUES (148,103,'Triglicerídeos','127','mg/dL','menor que 150',0,NULL,'2026-08-17 15:15:00',NULL);
INSERT INTO `resultadoExame` VALUES (149,104,'Colesterol total','248','mg/dL','menor que 190',1,NULL,'2026-08-14 14:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (150,104,'LDL','171','mg/dL','menor que 130',1,NULL,'2026-08-14 14:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (151,104,'HDL','39','mg/dL','maior que 40',1,NULL,'2026-08-14 14:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (152,104,'Triglicerídeos','190','mg/dL','menor que 150',1,NULL,'2026-08-14 14:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (153,105,'Colesterol total','246','mg/dL','menor que 190',1,NULL,'2026-08-23 13:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (154,105,'LDL','170','mg/dL','menor que 130',1,NULL,'2026-08-23 13:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (155,105,'HDL','41','mg/dL','maior que 40',0,NULL,'2026-08-23 13:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (156,105,'Triglicerídeos','178','mg/dL','menor que 150',1,NULL,'2026-08-23 13:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (157,106,'Laudo',NULL,NULL,NULL,0,'Exame dentro dos limites da normalidade.','2026-08-30 11:50:00',14);
INSERT INTO `resultadoExame` VALUES (158,107,'Creatinina','1.26','mg/dL','0.60 a 1.20',1,NULL,'2026-08-28 16:20:00',NULL);
INSERT INTO `resultadoExame` VALUES (159,108,'Colesterol total','147','mg/dL','menor que 190',0,NULL,'2026-08-29 14:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (160,108,'LDL','90','mg/dL','menor que 130',0,NULL,'2026-08-29 14:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (161,108,'HDL','42','mg/dL','maior que 40',0,NULL,'2026-08-29 14:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (162,108,'Triglicerídeos','75','mg/dL','menor que 150',0,NULL,'2026-08-29 14:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (163,110,'Laudo',NULL,NULL,NULL,0,'Ritmo sinusal, frequência cardíaca normal, sem alterações de repolarização.','2026-08-28 09:50:00',4);
INSERT INTO `resultadoExame` VALUES (164,111,'Colesterol total','177','mg/dL','menor que 190',0,NULL,'2026-08-28 08:20:00',NULL);
INSERT INTO `resultadoExame` VALUES (165,111,'LDL','111','mg/dL','menor que 130',0,NULL,'2026-08-28 08:20:00',NULL);
INSERT INTO `resultadoExame` VALUES (166,111,'HDL','52','mg/dL','maior que 40',0,NULL,'2026-08-28 08:20:00',NULL);
INSERT INTO `resultadoExame` VALUES (167,111,'Triglicerídeos','71','mg/dL','menor que 150',0,NULL,'2026-08-28 08:20:00',NULL);
INSERT INTO `resultadoExame` VALUES (168,112,'Laudo',NULL,NULL,NULL,1,'Presença de hifas hialinas septadas.','2026-09-06 12:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (169,113,'Hemoglobina','12.0','g/dL','12.0 a 16.0',0,NULL,'2026-09-01 13:15:00',NULL);
INSERT INTO `resultadoExame` VALUES (170,113,'Leucócitos','4615','/mm³','4000 a 11000',0,NULL,'2026-09-01 13:15:00',NULL);
INSERT INTO `resultadoExame` VALUES (171,113,'Plaquetas','215000','/mm³','150000 a 450000',0,NULL,'2026-09-01 13:15:00',NULL);
INSERT INTO `resultadoExame` VALUES (172,114,'Laudo',NULL,NULL,NULL,0,'Negativo para lesão intraepitelial ou malignidade.','2026-09-08 08:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (173,115,'Laudo',NULL,NULL,NULL,1,'Tendinopatia do supraespinhal, sem rotura.','2026-09-07 13:50:00',NULL);
INSERT INTO `resultadoExame` VALUES (174,116,'Laudo',NULL,NULL,NULL,0,'Exame dentro dos limites da normalidade.','2026-09-09 09:10:00',14);
INSERT INTO `resultadoExame` VALUES (175,117,'Hemoglobina','15.2','g/dL','12.0 a 16.0',0,NULL,'2026-08-31 14:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (176,117,'Leucócitos','5460','/mm³','4000 a 11000',0,NULL,'2026-08-31 14:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (177,117,'Plaquetas','215000','/mm³','150000 a 450000',0,NULL,'2026-08-31 14:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (178,119,'Creatinina','1.30','mg/dL','0.60 a 1.20',1,NULL,'2026-09-21 15:50:00',NULL);
INSERT INTO `resultadoExame` VALUES (179,120,'Laudo',NULL,NULL,NULL,0,'Ritmo sinusal, frequência cardíaca normal, sem alterações de repolarização.','2026-09-12 15:50:00',5);
INSERT INTO `resultadoExame` VALUES (180,121,'Laudo',NULL,NULL,NULL,0,'Campos pulmonares sem alterações. Área cardíaca normal.','2026-09-21 12:50:00',NULL);
INSERT INTO `resultadoExame` VALUES (181,123,'Glicose','88','mg/dL','70 a 99',0,NULL,'2026-09-25 16:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (182,124,'Laudo',NULL,NULL,NULL,1,'Tendinopatia do supraespinhal, sem rotura.','2026-10-07 11:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (183,125,'Glicose','176','mg/dL','70 a 99',1,NULL,'2026-10-03 12:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (184,126,'Colesterol total','267','mg/dL','menor que 190',1,NULL,'2026-10-06 14:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (185,126,'LDL','185','mg/dL','menor que 130',1,NULL,'2026-10-06 14:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (186,126,'HDL','58','mg/dL','maior que 40',0,NULL,'2026-10-06 14:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (187,126,'Triglicerídeos','120','mg/dL','menor que 150',0,NULL,'2026-10-06 14:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (188,127,'TSH','3.79','µUI/mL','0.40 a 4.50',0,NULL,'2026-10-06 11:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (189,128,'Laudo',NULL,NULL,NULL,0,'Teste máximo, sem alterações isquêmicas.','2026-09-30 12:50:00',4);
INSERT INTO `resultadoExame` VALUES (190,129,'Colesterol total','244','mg/dL','menor que 190',1,NULL,'2026-10-04 13:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (191,129,'LDL','179','mg/dL','menor que 130',1,NULL,'2026-10-04 13:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (192,129,'HDL','35','mg/dL','maior que 40',1,NULL,'2026-10-04 13:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (193,129,'Triglicerídeos','151','mg/dL','menor que 150',1,NULL,'2026-10-04 13:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (194,130,'Laudo',NULL,NULL,NULL,0,'Ritmo sinusal, frequência cardíaca normal, sem alterações de repolarização.','2026-10-07 12:20:00',4);
INSERT INTO `resultadoExame` VALUES (195,131,'Colesterol total','292','mg/dL','menor que 190',1,NULL,'2026-10-12 14:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (196,131,'LDL','208','mg/dL','menor que 130',1,NULL,'2026-10-12 14:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (197,131,'HDL','62','mg/dL','maior que 40',0,NULL,'2026-10-12 14:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (198,131,'Triglicerídeos','114','mg/dL','menor que 150',0,NULL,'2026-10-12 14:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (199,132,'Laudo',NULL,NULL,NULL,0,'Ritmo sinusal, frequência cardíaca normal, sem alterações de repolarização.','2026-10-04 11:40:00',4);
INSERT INTO `resultadoExame` VALUES (200,133,'Laudo',NULL,NULL,NULL,0,'Teste máximo, sem alterações isquêmicas.','2026-10-06 13:45:00',4);
INSERT INTO `resultadoExame` VALUES (201,134,'Laudo',NULL,NULL,NULL,1,'Presença de hifas hialinas septadas.','2026-10-17 14:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (202,135,'Hemoglobina','12.7','g/dL','12.0 a 16.0',0,NULL,'2026-10-11 13:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (203,135,'Leucócitos','6548','/mm³','4000 a 11000',0,NULL,'2026-10-11 13:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (204,135,'Plaquetas','380000','/mm³','150000 a 450000',0,NULL,'2026-10-11 13:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (205,136,'Colesterol total','149','mg/dL','menor que 190',0,NULL,'2026-10-13 10:20:00',NULL);
INSERT INTO `resultadoExame` VALUES (206,136,'LDL','79','mg/dL','menor que 130',0,NULL,'2026-10-13 10:20:00',NULL);
INSERT INTO `resultadoExame` VALUES (207,136,'HDL','47','mg/dL','maior que 40',0,NULL,'2026-10-13 10:20:00',NULL);
INSERT INTO `resultadoExame` VALUES (208,136,'Triglicerídeos','119','mg/dL','menor que 150',0,NULL,'2026-10-13 10:20:00',NULL);
INSERT INTO `resultadoExame` VALUES (209,137,'Leucócitos na urina','4','/campo','até 5',0,NULL,'2026-10-18 14:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (210,137,'Nitrito','Negativo',NULL,'Negativo',0,NULL,'2026-10-18 14:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (211,138,'Urocultura','Positiva',NULL,'Negativa',1,'Crescimento de Escherichia coli acima de 100.000 UFC/mL.','2026-10-15 09:20:00',NULL);
INSERT INTO `resultadoExame` VALUES (212,139,'Laudo',NULL,NULL,NULL,1,'Presença de hifas hialinas septadas.','2026-10-26 09:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (213,140,'Laudo',NULL,NULL,NULL,0,'Campos pulmonares sem alterações. Área cardíaca normal.','2026-10-21 12:15:00',NULL);
INSERT INTO `resultadoExame` VALUES (214,141,'Laudo',NULL,NULL,NULL,0,'Campos pulmonares sem alterações. Área cardíaca normal.','2026-10-20 12:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (215,142,'Hemoglobina','15.4','g/dL','12.0 a 16.0',0,NULL,'2026-10-29 13:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (216,142,'Leucócitos','6674','/mm³','4000 a 11000',0,NULL,'2026-10-29 13:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (217,142,'Plaquetas','279000','/mm³','150000 a 450000',0,NULL,'2026-10-29 13:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (218,143,'Hemoglobina','14.6','g/dL','12.0 a 16.0',0,NULL,'2026-10-23 12:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (219,143,'Leucócitos','16474','/mm³','4000 a 11000',1,NULL,'2026-10-23 12:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (220,143,'Plaquetas','307000','/mm³','150000 a 450000',0,NULL,'2026-10-23 12:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (221,144,'Glicose','191','mg/dL','70 a 99',1,NULL,'2026-10-26 11:50:00',NULL);
INSERT INTO `resultadoExame` VALUES (222,145,'Creatinina','1.22','mg/dL','0.60 a 1.20',1,NULL,'2026-10-30 13:20:00',NULL);
INSERT INTO `resultadoExame` VALUES (223,147,'Hemoglobina','14.9','g/dL','12.0 a 16.0',0,NULL,'2026-11-04 08:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (224,147,'Leucócitos','8974','/mm³','4000 a 11000',0,NULL,'2026-11-04 08:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (225,147,'Plaquetas','245000','/mm³','150000 a 450000',0,NULL,'2026-11-04 08:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (226,148,'Glicose','202','mg/dL','70 a 99',1,NULL,'2026-11-18 14:45:00',NULL);
INSERT INTO `resultadoExame` VALUES (227,149,'Hemoglobina glicada','9.3','%','menor que 5.7',1,NULL,'2026-11-13 12:15:00',NULL);
INSERT INTO `resultadoExame` VALUES (228,150,'Creatinina','1.20','mg/dL','0.60 a 1.20',0,NULL,'2026-11-22 11:10:00',NULL);
INSERT INTO `resultadoExame` VALUES (229,151,'Colesterol total','233','mg/dL','menor que 190',1,NULL,'2026-11-18 14:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (230,151,'LDL','131','mg/dL','menor que 130',1,NULL,'2026-11-18 14:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (231,151,'HDL','65','mg/dL','maior que 40',0,NULL,'2026-11-18 14:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (232,151,'Triglicerídeos','186','mg/dL','menor que 150',1,NULL,'2026-11-18 14:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (233,152,'Laudo',NULL,NULL,NULL,1,'Presença de hifas hialinas septadas.','2026-11-30 13:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (234,153,'Laudo',NULL,NULL,NULL,0,'Exame dentro dos limites da normalidade.','2026-11-24 14:40:00',14);
INSERT INTO `resultadoExame` VALUES (235,154,'Colesterol total','190','mg/dL','menor que 190',1,NULL,'2026-11-17 13:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (236,154,'LDL','87','mg/dL','menor que 130',0,NULL,'2026-11-17 13:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (237,154,'HDL','68','mg/dL','maior que 40',0,NULL,'2026-11-17 13:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (238,154,'Triglicerídeos','176','mg/dL','menor que 150',1,NULL,'2026-11-17 13:30:00',NULL);
INSERT INTO `resultadoExame` VALUES (239,155,'TSH','1.85','µUI/mL','0.40 a 4.50',0,NULL,'2026-11-20 15:00:00',NULL);
INSERT INTO `resultadoExame` VALUES (240,156,'Laudo',NULL,NULL,NULL,0,'Exame dentro dos limites da normalidade.','2026-11-23 12:10:00',14);
INSERT INTO `resultadoExame` VALUES (241,157,'Laudo',NULL,NULL,NULL,1,'Tendinopatia do supraespinhal, sem rotura.','2026-11-28 12:40:00',NULL);
INSERT INTO `resultadoExame` VALUES (242,161,'Laudo',NULL,NULL,NULL,0,'Ritmo sinusal, frequência cardíaca normal, sem alterações de repolarização.','2026-12-01 11:15:00',4);
/*!40000 ALTER TABLE `resultadoExame` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sala` (
  `idsala` int(11) NOT NULL AUTO_INCREMENT,
  `clinica_idclinica` int(11) NOT NULL,
  `identificacao` varchar(20) NOT NULL COMMENT 'Ex.: "Sala 101", "Consultório 3".',
  `tipoSala` enum('Consultório','Triagem','Exames','Procedimentos','Vacinação','Observação') NOT NULL,
  `andar` tinyint(4) NOT NULL DEFAULT 0,
  `ativa` tinyint(4) NOT NULL DEFAULT 1,
  PRIMARY KEY (`idsala`),
  UNIQUE KEY `idsala_UNIQUE` (`idsala`),
  UNIQUE KEY `sala_clinica_identificacao_UNIQUE` (`clinica_idclinica`,`identificacao`),
  KEY `fk_sala_clinica1_idx` (`clinica_idclinica`),
  CONSTRAINT `fk_sala_clinica1` FOREIGN KEY (`clinica_idclinica`) REFERENCES `clinica` (`idclinica`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Salas e consultórios de cada unidade.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `sala` WRITE;
/*!40000 ALTER TABLE `sala` DISABLE KEYS */;
INSERT INTO `sala` VALUES (1,1,'Consultório 1','Consultório',1,1);
INSERT INTO `sala` VALUES (2,1,'Consultório 2','Consultório',1,1);
INSERT INTO `sala` VALUES (3,1,'Consultório 3','Consultório',2,1);
INSERT INTO `sala` VALUES (4,1,'Consultório 4','Consultório',2,1);
INSERT INTO `sala` VALUES (5,1,'Sala de Triagem','Triagem',0,1);
INSERT INTO `sala` VALUES (6,1,'Procedimentos','Procedimentos',0,1);
INSERT INTO `sala` VALUES (7,1,'Sala de Coleta','Exames',0,1);
INSERT INTO `sala` VALUES (8,2,'Consultório 1','Consultório',1,1);
INSERT INTO `sala` VALUES (9,2,'Consultório 2','Consultório',1,1);
INSERT INTO `sala` VALUES (10,2,'Consultório 3','Consultório',2,1);
INSERT INTO `sala` VALUES (11,2,'Consultório 4','Consultório',2,1);
INSERT INTO `sala` VALUES (12,2,'Sala de Triagem','Triagem',0,1);
INSERT INTO `sala` VALUES (13,2,'Procedimentos','Procedimentos',0,1);
INSERT INTO `sala` VALUES (14,2,'Sala de Coleta','Exames',0,1);
INSERT INTO `sala` VALUES (15,3,'Consultório 1','Consultório',1,1);
INSERT INTO `sala` VALUES (16,3,'Consultório 2','Consultório',1,1);
INSERT INTO `sala` VALUES (17,3,'Consultório 3','Consultório',2,1);
INSERT INTO `sala` VALUES (18,3,'Consultório 4','Consultório',2,1);
INSERT INTO `sala` VALUES (19,3,'Sala de Triagem','Triagem',0,1);
INSERT INTO `sala` VALUES (20,3,'Procedimentos','Procedimentos',0,1);
INSERT INTO `sala` VALUES (21,3,'Sala de Coleta','Exames',0,1);
INSERT INTO `sala` VALUES (22,4,'Consultório 1','Consultório',0,0);
INSERT INTO `sala` VALUES (23,4,'Consultório 2','Consultório',0,0);
/*!40000 ALTER TABLE `sala` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sinalVital` (
  `idsinalVital` int(11) NOT NULL AUTO_INCREMENT,
  `consultaTriagem_idconsultaTriagem` int(11) NOT NULL,
  `dataHoraAfericao` datetime NOT NULL,
  `pressaoSistolica` smallint(6) DEFAULT NULL COMMENT 'mmHg',
  `pressaoDiastolica` smallint(6) DEFAULT NULL COMMENT 'mmHg',
  `frequenciaCardiaca` smallint(6) DEFAULT NULL COMMENT 'bpm',
  `frequenciaRespiratoria` smallint(6) DEFAULT NULL COMMENT 'irpm',
  `temperatura` decimal(4,1) DEFAULT NULL COMMENT '°C',
  `saturacaoOxigenio` tinyint(4) DEFAULT NULL COMMENT '%',
  `glicemiaCapilar` smallint(6) DEFAULT NULL COMMENT 'mg/dL',
  `pesoKg` decimal(5,2) DEFAULT NULL,
  `alturaM` decimal(3,2) DEFAULT NULL,
  `escalaDor` tinyint(4) DEFAULT NULL COMMENT '0 (sem dor) a 10 (dor máxima).',
  `classificacaoRisco` enum('Vermelho','Laranja','Amarelo','Verde','Azul') DEFAULT NULL COMMENT 'Protocolo de Manchester.',
  PRIMARY KEY (`idsinalVital`),
  UNIQUE KEY `idsinalVital_UNIQUE` (`idsinalVital`),
  KEY `fk_sinalVital_consultaTriagem1_idx` (`consultaTriagem_idconsultaTriagem`),
  CONSTRAINT `fk_sinalVital_consultaTriagem1` FOREIGN KEY (`consultaTriagem_idconsultaTriagem`) REFERENCES `consultaTriagem` (`idconsultaTriagem`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=219 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Sinais vitais aferidos durante a triagem.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `sinalVital` WRITE;
/*!40000 ALTER TABLE `sinalVital` DISABLE KEYS */;
INSERT INTO `sinalVital` VALUES (1,1,'2026-01-05 07:28:00',166,90,75,19,36.9,98,NULL,60.80,1.61,1,'Amarelo');
INSERT INTO `sinalVital` VALUES (2,1,'2026-01-05 07:37:00',149,85,75,19,36.9,98,NULL,60.80,1.61,1,'Amarelo');
INSERT INTO `sinalVital` VALUES (3,2,'2026-01-06 11:05:00',92,62,88,23,36.0,93,NULL,26.88,1.32,2,'Azul');
INSERT INTO `sinalVital` VALUES (4,3,'2026-01-07 08:29:00',166,100,68,13,36.5,95,NULL,60.30,1.62,0,'Amarelo');
INSERT INTO `sinalVital` VALUES (5,3,'2026-01-07 08:38:00',152,97,68,13,36.5,95,NULL,60.30,1.62,0,'Amarelo');
INSERT INTO `sinalVital` VALUES (6,4,'2026-01-13 11:21:00',133,70,86,13,36.9,97,85,66.22,1.74,1,'Verde');
INSERT INTO `sinalVital` VALUES (7,5,'2026-01-14 08:19:00',136,102,83,20,36.0,95,NULL,71.37,1.68,1,'Azul');
INSERT INTO `sinalVital` VALUES (8,6,'2026-01-14 10:47:00',114,79,74,17,38.4,96,89,53.67,1.59,2,'Verde');
INSERT INTO `sinalVital` VALUES (9,7,'2026-01-14 10:32:00',127,68,76,20,36.0,95,NULL,73.64,1.63,2,NULL);
INSERT INTO `sinalVital` VALUES (10,8,'2026-01-16 08:28:00',97,60,94,25,36.7,92,NULL,27.65,1.32,1,'Azul');
INSERT INTO `sinalVital` VALUES (11,9,'2026-01-16 15:10:00',169,104,65,16,36.4,98,NULL,53.78,1.54,5,'Amarelo');
INSERT INTO `sinalVital` VALUES (12,9,'2026-01-16 15:19:00',158,101,65,16,36.4,98,NULL,53.78,1.54,5,'Amarelo');
INSERT INTO `sinalVital` VALUES (13,10,'2026-01-26 10:43:00',135,81,86,18,35.9,97,NULL,73.88,1.68,1,NULL);
INSERT INTO `sinalVital` VALUES (14,11,'2026-01-27 11:06:00',128,78,95,14,36.3,96,NULL,69.25,1.66,1,'Verde');
INSERT INTO `sinalVital` VALUES (15,12,'2026-01-28 08:34:00',153,96,85,18,36.2,97,105,72.00,1.70,7,'Amarelo');
INSERT INTO `sinalVital` VALUES (16,13,'2026-01-28 12:48:00',115,73,69,17,36.6,97,NULL,67.76,1.62,7,'Amarelo');
INSERT INTO `sinalVital` VALUES (17,14,'2026-01-29 09:19:00',122,84,88,15,36.4,95,NULL,76.59,1.77,0,'Azul');
INSERT INTO `sinalVital` VALUES (18,15,'2026-02-03 09:14:00',130,77,84,13,36.5,96,NULL,99.32,1.62,0,'Azul');
INSERT INTO `sinalVital` VALUES (19,16,'2026-02-05 10:51:00',102,66,91,20,37.0,95,NULL,35.50,1.42,0,'Azul');
INSERT INTO `sinalVital` VALUES (20,17,'2026-02-05 13:02:00',126,76,62,12,36.0,98,154,51.84,1.53,0,'Azul');
INSERT INTO `sinalVital` VALUES (21,18,'2026-02-06 14:18:00',139,69,64,13,36.3,95,99,69.61,1.68,2,'Azul');
INSERT INTO `sinalVital` VALUES (22,19,'2026-02-06 14:49:00',117,73,76,20,36.8,95,104,54.93,1.63,6,'Verde');
INSERT INTO `sinalVital` VALUES (23,20,'2026-02-09 14:00:00',93,66,113,22,36.1,96,NULL,16.02,0.98,0,'Azul');
INSERT INTO `sinalVital` VALUES (24,21,'2026-02-09 15:02:00',123,72,86,20,36.4,96,210,52.41,1.57,8,'Amarelo');
INSERT INTO `sinalVital` VALUES (25,22,'2026-02-10 10:03:00',112,76,68,13,36.0,95,NULL,53.61,1.63,2,'Azul');
INSERT INTO `sinalVital` VALUES (26,23,'2026-02-10 12:32:00',164,93,86,20,36.6,96,NULL,71.07,1.70,4,'Verde');
INSERT INTO `sinalVital` VALUES (27,23,'2026-02-10 12:41:00',155,88,86,20,36.6,96,NULL,71.07,1.70,4,'Verde');
INSERT INTO `sinalVital` VALUES (28,24,'2026-02-12 14:34:00',121,72,71,12,37.0,98,101,107.13,1.83,0,'Azul');
INSERT INTO `sinalVital` VALUES (29,25,'2026-02-13 14:14:00',131,71,62,19,37.0,95,NULL,61.42,1.51,0,'Azul');
INSERT INTO `sinalVital` VALUES (30,26,'2026-02-16 09:36:00',122,83,80,15,36.0,95,NULL,74.49,1.68,0,'Azul');
INSERT INTO `sinalVital` VALUES (31,27,'2026-02-23 09:13:00',163,91,92,12,36.1,99,NULL,52.84,1.54,1,NULL);
INSERT INTO `sinalVital` VALUES (32,27,'2026-02-23 09:22:00',149,87,92,12,36.1,99,NULL,52.84,1.54,1,NULL);
INSERT INTO `sinalVital` VALUES (33,28,'2026-02-23 09:32:00',169,93,65,18,36.1,99,NULL,59.80,1.61,1,'Amarelo');
INSERT INTO `sinalVital` VALUES (34,28,'2026-02-23 09:41:00',153,87,65,18,36.1,99,NULL,59.80,1.61,1,'Amarelo');
INSERT INTO `sinalVital` VALUES (35,29,'2026-02-24 09:12:00',128,72,85,16,36.5,97,110,55.65,1.63,0,'Azul');
INSERT INTO `sinalVital` VALUES (36,30,'2026-02-24 09:37:00',120,78,77,17,36.8,97,103,78.83,1.53,0,'Azul');
INSERT INTO `sinalVital` VALUES (37,31,'2026-02-26 09:00:00',99,57,100,26,36.1,98,NULL,25.97,1.26,1,'Azul');
INSERT INTO `sinalVital` VALUES (38,32,'2026-02-27 16:13:00',134,81,89,15,38.8,98,150,52.59,1.57,3,'Laranja');
INSERT INTO `sinalVital` VALUES (39,33,'2026-03-02 11:15:00',121,70,86,20,36.9,99,220,62.75,1.57,2,'Azul');
INSERT INTO `sinalVital` VALUES (40,34,'2026-03-02 14:02:00',111,70,95,12,37.7,96,NULL,69.77,1.66,4,'Verde');
INSERT INTO `sinalVital` VALUES (41,35,'2026-03-03 13:09:00',128,83,70,18,36.8,99,106,54.57,1.63,6,'Verde');
INSERT INTO `sinalVital` VALUES (42,36,'2026-03-04 07:37:00',117,73,61,20,36.8,97,NULL,71.80,1.63,2,'Azul');
INSERT INTO `sinalVital` VALUES (43,37,'2026-03-04 08:21:00',131,71,60,13,36.3,99,NULL,75.45,1.71,7,'Laranja');
INSERT INTO `sinalVital` VALUES (44,38,'2026-03-06 14:13:00',132,68,79,16,36.7,96,NULL,72.83,1.68,8,'Amarelo');
INSERT INTO `sinalVital` VALUES (45,39,'2026-03-10 15:07:00',124,77,78,12,36.8,97,NULL,61.88,1.59,5,'Verde');
INSERT INTO `sinalVital` VALUES (46,40,'2026-03-11 14:06:00',117,75,79,20,36.1,97,NULL,70.55,1.74,1,'Verde');
INSERT INTO `sinalVital` VALUES (47,41,'2026-03-12 12:30:00',112,73,68,19,35.9,98,NULL,108.91,1.83,2,'Azul');
INSERT INTO `sinalVital` VALUES (48,42,'2026-03-13 08:02:00',91,67,104,26,38.4,95,NULL,32.98,1.43,6,'Verde');
INSERT INTO `sinalVital` VALUES (49,43,'2026-03-13 10:07:00',102,55,118,24,37.8,97,NULL,30.98,1.43,5,'Verde');
INSERT INTO `sinalVital` VALUES (50,44,'2026-03-16 10:16:00',123,84,78,15,36.1,99,83,71.24,1.86,0,'Azul');
INSERT INTO `sinalVital` VALUES (51,45,'2026-03-17 16:10:00',134,94,81,18,36.8,96,159,61.50,1.52,0,'Azul');
INSERT INTO `sinalVital` VALUES (52,46,'2026-03-19 11:15:00',155,88,76,16,36.3,98,NULL,71.16,1.68,7,'Amarelo');
INSERT INTO `sinalVital` VALUES (53,47,'2026-03-20 07:28:00',127,72,69,16,36.3,99,NULL,55.75,1.63,1,'Azul');
INSERT INTO `sinalVital` VALUES (54,48,'2026-03-20 08:20:00',120,76,96,16,36.4,99,160,51.94,1.57,2,'Azul');
INSERT INTO `sinalVital` VALUES (55,49,'2026-03-23 14:34:00',169,93,64,14,36.6,98,NULL,75.60,1.73,4,'Amarelo');
INSERT INTO `sinalVital` VALUES (56,49,'2026-03-23 14:43:00',158,90,64,14,36.6,98,NULL,75.60,1.73,4,'Amarelo');
INSERT INTO `sinalVital` VALUES (57,50,'2026-03-25 14:29:00',134,77,128,17,36.4,97,NULL,73.71,1.72,8,'Amarelo');
INSERT INTO `sinalVital` VALUES (58,51,'2026-03-31 10:29:00',159,87,80,19,37.1,97,86,53.80,1.54,0,'Azul');
INSERT INTO `sinalVital` VALUES (59,52,'2026-04-01 13:09:00',121,73,67,12,37.0,97,102,70.21,1.74,0,'Verde');
INSERT INTO `sinalVital` VALUES (60,53,'2026-04-02 15:21:00',118,70,94,12,37.1,96,84,75.73,1.68,1,'Azul');
INSERT INTO `sinalVital` VALUES (61,54,'2026-04-06 12:43:00',145,90,79,13,36.1,97,NULL,60.57,1.61,6,'Verde');
INSERT INTO `sinalVital` VALUES (62,55,'2026-04-06 15:30:00',123,74,72,18,36.7,99,NULL,58.87,1.51,2,'Azul');
INSERT INTO `sinalVital` VALUES (63,56,'2026-04-08 15:12:00',156,89,91,13,35.9,98,NULL,71.28,1.68,4,'Verde');
INSERT INTO `sinalVital` VALUES (64,57,'2026-04-08 15:51:00',131,72,63,20,36.4,96,NULL,74.78,1.68,1,'Verde');
INSERT INTO `sinalVital` VALUES (65,58,'2026-04-13 12:36:00',92,55,101,23,36.5,96,NULL,28.07,1.32,1,'Azul');
INSERT INTO `sinalVital` VALUES (66,59,'2026-04-15 13:45:00',91,66,119,30,38.8,95,NULL,24.46,1.25,6,'Laranja');
INSERT INTO `sinalVital` VALUES (67,60,'2026-04-17 10:43:00',110,66,85,27,36.2,93,NULL,31.14,1.43,0,'Azul');
INSERT INTO `sinalVital` VALUES (68,61,'2026-04-20 09:08:00',127,77,90,15,36.6,96,NULL,96.18,1.88,1,'Verde');
INSERT INTO `sinalVital` VALUES (69,62,'2026-04-20 10:04:00',119,78,67,18,36.7,99,NULL,55.12,1.63,2,'Azul');
INSERT INTO `sinalVital` VALUES (70,63,'2026-04-22 12:55:00',159,94,70,17,36.3,98,NULL,70.48,1.70,6,'Verde');
INSERT INTO `sinalVital` VALUES (71,64,'2026-04-23 10:19:00',100,62,91,21,36.6,94,NULL,27.18,1.32,1,'Azul');
INSERT INTO `sinalVital` VALUES (72,65,'2026-04-24 08:39:00',117,79,108,17,37.1,96,141,116.17,1.78,1,'Azul');
INSERT INTO `sinalVital` VALUES (73,66,'2026-04-24 10:58:00',156,89,85,17,37.0,95,NULL,75.06,1.65,0,'Verde');
INSERT INTO `sinalVital` VALUES (74,67,'2026-04-29 09:15:00',137,75,89,14,36.6,95,NULL,72.55,1.72,2,NULL);
INSERT INTO `sinalVital` VALUES (75,68,'2026-04-30 12:34:00',128,77,77,13,38.9,96,NULL,60.00,1.59,2,'Laranja');
INSERT INTO `sinalVital` VALUES (76,69,'2026-05-04 08:10:00',129,78,83,15,36.1,98,101,51.79,1.51,0,'Verde');
INSERT INTO `sinalVital` VALUES (77,70,'2026-05-05 08:32:00',138,98,82,12,36.1,97,92,70.86,1.68,1,'Azul');
INSERT INTO `sinalVital` VALUES (78,71,'2026-05-05 10:31:00',136,90,83,18,36.7,98,90,70.02,1.70,0,'Azul');
INSERT INTO `sinalVital` VALUES (79,72,'2026-05-06 10:41:00',145,90,72,12,36.2,97,NULL,76.58,1.65,2,'Azul');
INSERT INTO `sinalVital` VALUES (80,73,'2026-05-07 14:30:00',127,68,96,20,37.1,99,92,73.03,1.68,1,'Azul');
INSERT INTO `sinalVital` VALUES (81,74,'2026-05-08 13:06:00',142,87,66,15,36.1,98,NULL,60.93,1.62,8,'Amarelo');
INSERT INTO `sinalVital` VALUES (82,75,'2026-05-11 07:40:00',109,68,64,19,36.1,95,NULL,63.72,1.52,2,'Azul');
INSERT INTO `sinalVital` VALUES (83,76,'2026-05-13 15:04:00',152,97,83,20,36.7,96,NULL,70.38,1.70,4,'Verde');
INSERT INTO `sinalVital` VALUES (84,77,'2026-05-14 11:02:00',109,58,119,29,38.1,97,NULL,13.21,0.87,3,'Verde');
INSERT INTO `sinalVital` VALUES (85,78,'2026-05-18 07:44:00',129,72,88,19,36.9,98,NULL,65.97,1.74,0,'Azul');
INSERT INTO `sinalVital` VALUES (86,79,'2026-05-19 08:49:00',110,61,108,22,36.2,95,107,31.86,1.43,1,'Verde');
INSERT INTO `sinalVital` VALUES (87,80,'2026-05-20 15:31:00',128,69,92,19,36.7,96,NULL,88.52,1.80,1,'Verde');
INSERT INTO `sinalVital` VALUES (88,81,'2026-05-20 16:02:00',120,75,84,19,36.5,98,NULL,53.47,1.63,0,'Verde');
INSERT INTO `sinalVital` VALUES (89,82,'2026-05-21 13:35:00',118,81,91,14,36.4,96,NULL,109.70,1.83,1,'Azul');
INSERT INTO `sinalVital` VALUES (90,83,'2026-05-25 13:19:00',138,91,69,12,36.7,97,NULL,74.88,1.66,2,'Azul');
INSERT INTO `sinalVital` VALUES (91,84,'2026-05-27 16:01:00',104,63,104,30,36.2,96,102,16.09,0.98,1,'Azul');
INSERT INTO `sinalVital` VALUES (92,85,'2026-05-28 13:36:00',131,80,68,13,36.2,97,NULL,73.83,1.68,0,'Azul');
INSERT INTO `sinalVital` VALUES (93,86,'2026-06-01 07:42:00',128,78,60,14,36.7,97,NULL,78.27,1.73,1,'Verde');
INSERT INTO `sinalVital` VALUES (94,87,'2026-06-01 13:15:00',126,79,74,14,36.9,95,172,51.37,1.53,1,'Azul');
INSERT INTO `sinalVital` VALUES (95,88,'2026-06-03 14:50:00',113,80,63,12,36.5,95,NULL,69.57,1.74,1,'Verde');
INSERT INTO `sinalVital` VALUES (96,89,'2026-06-10 12:53:00',144,101,77,12,36.7,99,100,70.16,1.68,1,'Verde');
INSERT INTO `sinalVital` VALUES (97,90,'2026-06-10 13:05:00',124,70,86,20,36.3,99,NULL,78.38,1.53,5,'Verde');
INSERT INTO `sinalVital` VALUES (98,91,'2026-06-15 07:48:00',146,85,90,18,36.5,97,NULL,75.33,1.65,0,'Azul');
INSERT INTO `sinalVital` VALUES (99,92,'2026-06-15 11:08:00',117,77,62,16,36.6,95,NULL,70.82,1.86,0,'Azul');
INSERT INTO `sinalVital` VALUES (100,93,'2026-06-16 13:35:00',118,83,95,15,36.8,99,NULL,93.47,1.88,1,'Azul');
INSERT INTO `sinalVital` VALUES (101,94,'2026-06-18 08:31:00',108,63,115,29,36.8,98,97,13.81,0.87,0,'Azul');
INSERT INTO `sinalVital` VALUES (102,95,'2026-06-18 12:32:00',172,104,76,12,36.5,96,NULL,54.64,1.54,1,'Amarelo');
INSERT INTO `sinalVital` VALUES (103,95,'2026-06-18 12:41:00',156,99,76,12,36.5,96,NULL,54.64,1.54,1,'Amarelo');
INSERT INTO `sinalVital` VALUES (104,96,'2026-06-18 15:10:00',133,70,68,13,35.9,95,97,79.22,1.53,1,'Azul');
INSERT INTO `sinalVital` VALUES (105,97,'2026-06-19 13:41:00',120,80,81,13,36.4,99,NULL,60.23,1.59,9,'Amarelo');
INSERT INTO `sinalVital` VALUES (106,98,'2026-06-23 07:45:00',160,96,83,14,36.6,97,79,69.07,1.68,0,'Azul');
INSERT INTO `sinalVital` VALUES (107,98,'2026-06-23 07:54:00',147,91,83,14,36.6,97,79,69.07,1.68,0,'Azul');
INSERT INTO `sinalVital` VALUES (108,99,'2026-06-23 13:28:00',115,81,74,19,36.0,98,NULL,76.95,1.71,4,'Verde');
INSERT INTO `sinalVital` VALUES (109,100,'2026-06-25 15:42:00',131,72,88,19,36.6,96,88,53.04,1.51,1,'Azul');
INSERT INTO `sinalVital` VALUES (110,101,'2026-06-26 16:13:00',127,74,68,14,37.8,96,NULL,78.32,1.73,4,'Verde');
INSERT INTO `sinalVital` VALUES (111,102,'2026-07-01 13:48:00',125,68,79,16,36.3,99,NULL,69.85,1.74,8,'Amarelo');
INSERT INTO `sinalVital` VALUES (112,103,'2026-07-01 16:08:00',130,71,74,13,37.0,97,NULL,95.31,1.88,0,'Verde');
INSERT INTO `sinalVital` VALUES (113,104,'2026-07-02 12:51:00',118,72,96,17,36.7,98,110,73.06,1.68,2,'Azul');
INSERT INTO `sinalVital` VALUES (114,105,'2026-07-03 07:39:00',154,93,80,13,36.7,99,NULL,74.86,1.66,2,'Azul');
INSERT INTO `sinalVital` VALUES (115,106,'2026-07-15 12:41:00',139,95,81,20,36.2,98,NULL,70.79,1.70,6,'Verde');
INSERT INTO `sinalVital` VALUES (116,107,'2026-07-15 14:27:00',116,71,69,13,36.8,97,NULL,53.89,1.63,4,'Verde');
INSERT INTO `sinalVital` VALUES (117,108,'2026-07-16 16:00:00',131,79,87,13,36.5,96,NULL,66.16,1.73,2,'Azul');
INSERT INTO `sinalVital` VALUES (118,109,'2026-07-17 10:46:00',133,75,94,15,36.5,97,NULL,65.02,1.73,4,'Laranja');
INSERT INTO `sinalVital` VALUES (119,110,'2026-07-20 07:45:00',121,72,82,14,36.1,99,NULL,78.85,1.73,2,'Azul');
INSERT INTO `sinalVital` VALUES (120,111,'2026-07-20 08:33:00',125,78,74,13,36.5,99,NULL,72.69,1.63,2,'Azul');
INSERT INTO `sinalVital` VALUES (121,112,'2026-07-20 10:20:00',109,77,79,15,37.0,99,NULL,63.04,1.52,9,'Amarelo');
INSERT INTO `sinalVital` VALUES (122,113,'2026-07-21 11:14:00',100,55,95,24,36.6,96,NULL,16.97,0.98,2,'Azul');
INSERT INTO `sinalVital` VALUES (123,114,'2026-07-22 07:46:00',134,76,74,20,36.4,99,NULL,99.47,1.62,1,'Azul');
INSERT INTO `sinalVital` VALUES (124,115,'2026-07-22 10:45:00',114,76,83,13,36.5,96,109,65.01,1.52,1,'Azul');
INSERT INTO `sinalVital` VALUES (125,116,'2026-07-27 12:39:00',109,59,99,25,37.1,98,NULL,35.80,1.42,4,'Verde');
INSERT INTO `sinalVital` VALUES (126,117,'2026-07-28 14:59:00',160,84,70,19,36.0,98,156,62.27,1.52,1,'Azul');
INSERT INTO `sinalVital` VALUES (127,117,'2026-07-28 15:08:00',146,78,70,19,36.0,98,156,62.27,1.52,1,'Azul');
INSERT INTO `sinalVital` VALUES (128,118,'2026-07-29 14:17:00',109,59,92,29,36.9,96,NULL,33.91,1.43,1,NULL);
INSERT INTO `sinalVital` VALUES (129,119,'2026-07-31 09:20:00',158,88,82,18,36.6,98,NULL,70.53,1.68,1,'Azul');
INSERT INTO `sinalVital` VALUES (130,120,'2026-08-03 08:32:00',129,81,78,20,36.4,98,NULL,71.13,1.86,1,'Azul');
INSERT INTO `sinalVital` VALUES (131,121,'2026-08-07 13:28:00',131,79,79,12,36.0,98,NULL,66.05,1.74,7,'Amarelo');
INSERT INTO `sinalVital` VALUES (132,122,'2026-08-07 14:39:00',134,86,70,17,36.3,96,NULL,58.76,1.62,2,'Azul');
INSERT INTO `sinalVital` VALUES (133,123,'2026-08-10 10:16:00',120,76,80,17,37.0,97,NULL,53.25,1.51,2,'Azul');
INSERT INTO `sinalVital` VALUES (134,124,'2026-08-12 16:20:00',129,77,73,15,36.1,95,NULL,73.48,1.63,2,'Verde');
INSERT INTO `sinalVital` VALUES (135,125,'2026-08-14 11:13:00',125,81,85,17,36.2,95,NULL,55.48,1.63,2,'Azul');
INSERT INTO `sinalVital` VALUES (136,126,'2026-08-14 12:37:00',161,85,92,17,36.6,97,107,69.01,1.68,0,'Azul');
INSERT INTO `sinalVital` VALUES (137,126,'2026-08-14 12:46:00',150,78,92,17,36.6,97,107,69.01,1.68,0,'Azul');
INSERT INTO `sinalVital` VALUES (138,127,'2026-08-14 14:38:00',138,96,76,20,36.7,99,NULL,58.68,1.61,8,'Amarelo');
INSERT INTO `sinalVital` VALUES (139,128,'2026-08-20 09:42:00',152,87,66,12,36.2,98,NULL,75.42,1.66,1,'Azul');
INSERT INTO `sinalVital` VALUES (140,129,'2026-08-21 08:47:00',110,55,116,30,36.7,92,NULL,27.03,1.32,2,'Azul');
INSERT INTO `sinalVital` VALUES (141,130,'2026-08-24 10:10:00',129,71,93,20,36.7,95,NULL,59.11,1.62,2,'Verde');
INSERT INTO `sinalVital` VALUES (142,131,'2026-08-24 14:06:00',93,70,86,27,37.7,95,90,17.20,0.98,5,'Verde');
INSERT INTO `sinalVital` VALUES (143,132,'2026-08-25 09:09:00',118,80,68,13,36.9,99,NULL,80.11,1.53,2,'Azul');
INSERT INTO `sinalVital` VALUES (144,133,'2026-08-26 12:59:00',118,75,87,20,36.1,99,NULL,53.92,1.51,3,'Verde');
INSERT INTO `sinalVital` VALUES (145,134,'2026-08-27 09:00:00',125,70,90,19,36.9,99,NULL,61.46,1.62,9,'Amarelo');
INSERT INTO `sinalVital` VALUES (146,135,'2026-08-28 08:08:00',95,68,108,23,36.1,99,NULL,29.51,1.37,0,'Azul');
INSERT INTO `sinalVital` VALUES (147,136,'2026-08-28 14:58:00',121,74,95,16,36.7,95,NULL,78.72,1.73,8,'Amarelo');
INSERT INTO `sinalVital` VALUES (148,137,'2026-08-31 07:31:00',136,93,71,19,38.5,96,NULL,71.23,1.68,5,'Verde');
INSERT INTO `sinalVital` VALUES (149,138,'2026-09-01 07:38:00',133,74,60,20,37.0,97,87,74.59,1.68,0,'Verde');
INSERT INTO `sinalVital` VALUES (150,139,'2026-09-01 12:29:00',153,89,87,15,35.9,98,NULL,77.01,1.66,4,'Verde');
INSERT INTO `sinalVital` VALUES (151,140,'2026-09-02 09:07:00',128,82,62,12,36.5,96,83,53.38,1.59,0,'Azul');
INSERT INTO `sinalVital` VALUES (152,141,'2026-09-02 16:05:00',122,68,86,20,36.0,99,142,60.27,1.57,2,'Verde');
INSERT INTO `sinalVital` VALUES (153,142,'2026-09-03 10:14:00',120,83,73,14,36.6,97,162,62.22,1.57,5,'Verde');
INSERT INTO `sinalVital` VALUES (154,143,'2026-09-09 07:58:00',169,86,92,17,36.4,95,NULL,53.46,1.54,1,'Amarelo');
INSERT INTO `sinalVital` VALUES (155,143,'2026-09-09 08:07:00',151,78,92,17,36.4,95,NULL,53.46,1.54,1,'Amarelo');
INSERT INTO `sinalVital` VALUES (156,144,'2026-09-09 15:23:00',127,74,73,14,36.6,98,147,52.80,1.53,7,'Amarelo');
INSERT INTO `sinalVital` VALUES (157,145,'2026-09-09 16:00:00',128,77,60,17,36.5,95,NULL,73.56,1.63,1,'Verde');
INSERT INTO `sinalVital` VALUES (158,146,'2026-09-11 08:07:00',108,56,118,22,36.7,94,NULL,31.87,1.43,2,'Azul');
INSERT INTO `sinalVital` VALUES (159,147,'2026-09-14 13:15:00',90,67,98,29,36.1,95,NULL,26.61,1.32,0,'Azul');
INSERT INTO `sinalVital` VALUES (160,148,'2026-09-15 08:21:00',161,96,67,17,36.3,95,NULL,53.42,1.54,6,'Verde');
INSERT INTO `sinalVital` VALUES (161,148,'2026-09-15 08:30:00',152,93,67,17,36.3,95,NULL,53.42,1.54,6,'Verde');
INSERT INTO `sinalVital` VALUES (162,149,'2026-09-16 08:09:00',116,73,84,13,37.1,95,NULL,98.92,1.62,1,'Azul');
INSERT INTO `sinalVital` VALUES (163,150,'2026-09-17 13:01:00',110,79,65,19,36.8,98,NULL,89.96,1.80,2,'Azul');
INSERT INTO `sinalVital` VALUES (164,151,'2026-09-18 07:40:00',109,67,108,24,36.7,96,NULL,38.82,1.44,0,'Verde');
INSERT INTO `sinalVital` VALUES (165,152,'2026-09-18 09:20:00',93,61,109,23,36.9,99,NULL,32.84,1.43,0,'Azul');
INSERT INTO `sinalVital` VALUES (166,153,'2026-09-23 13:30:00',129,70,83,14,36.8,99,100,78.27,1.73,4,'Verde');
INSERT INTO `sinalVital` VALUES (167,154,'2026-09-24 10:36:00',111,83,127,20,37.1,95,215,114.86,1.78,1,'Azul');
INSERT INTO `sinalVital` VALUES (168,155,'2026-09-25 08:51:00',146,104,92,15,37.0,97,NULL,75.89,1.66,7,'Amarelo');
INSERT INTO `sinalVital` VALUES (169,156,'2026-09-25 10:58:00',139,71,66,17,36.2,99,NULL,65.81,1.73,0,'Azul');
INSERT INTO `sinalVital` VALUES (170,157,'2026-10-02 09:15:00',126,71,65,17,36.3,99,155,61.38,1.57,7,'Amarelo');
INSERT INTO `sinalVital` VALUES (171,158,'2026-10-05 09:28:00',145,97,83,16,36.7,99,107,76.90,1.73,0,'Verde');
INSERT INTO `sinalVital` VALUES (172,159,'2026-10-05 09:39:00',132,78,65,18,36.0,97,80,74.90,1.68,0,'Azul');
INSERT INTO `sinalVital` VALUES (173,160,'2026-10-06 08:05:00',145,100,79,12,36.9,97,143,61.74,1.52,0,'Verde');
INSERT INTO `sinalVital` VALUES (174,161,'2026-10-07 10:12:00',130,73,81,14,36.9,95,NULL,72.19,1.86,1,'Azul');
INSERT INTO `sinalVital` VALUES (175,162,'2026-10-07 15:14:00',124,80,69,14,36.9,99,NULL,72.39,1.63,0,'Verde');
INSERT INTO `sinalVital` VALUES (176,163,'2026-10-13 10:38:00',91,60,110,25,37.0,92,NULL,34.28,1.42,1,'Azul');
INSERT INTO `sinalVital` VALUES (177,164,'2026-10-15 10:02:00',116,78,74,13,36.2,97,224,60.28,1.57,2,'Azul');
INSERT INTO `sinalVital` VALUES (178,165,'2026-10-15 10:58:00',92,58,83,27,36.7,96,NULL,36.38,1.42,0,'Azul');
INSERT INTO `sinalVital` VALUES (179,166,'2026-10-15 14:34:00',122,71,86,18,36.8,99,102,76.78,1.70,2,'Azul');
INSERT INTO `sinalVital` VALUES (180,167,'2026-10-19 15:36:00',125,69,81,15,38.4,96,NULL,66.10,1.62,4,'Verde');
INSERT INTO `sinalVital` VALUES (181,168,'2026-10-19 16:02:00',107,69,97,28,38.3,97,99,28.64,1.32,2,'Verde');
INSERT INTO `sinalVital` VALUES (182,169,'2026-10-20 15:34:00',125,75,93,13,36.8,97,NULL,72.92,1.79,7,'Amarelo');
INSERT INTO `sinalVital` VALUES (183,170,'2026-10-21 14:41:00',146,98,78,16,36.7,95,NULL,58.76,1.62,0,'Verde');
INSERT INTO `sinalVital` VALUES (184,171,'2026-10-22 09:11:00',124,68,65,20,36.2,98,185,52.84,1.53,2,NULL);
INSERT INTO `sinalVital` VALUES (185,172,'2026-10-27 16:09:00',133,92,77,15,36.0,99,NULL,76.29,1.73,6,'Verde');
INSERT INTO `sinalVital` VALUES (186,173,'2026-10-29 11:03:00',132,69,66,17,36.0,95,NULL,61.79,1.59,4,'Verde');
INSERT INTO `sinalVital` VALUES (187,174,'2026-10-29 13:00:00',130,74,61,14,36.2,95,86,52.56,1.51,0,'Azul');
INSERT INTO `sinalVital` VALUES (188,175,'2026-10-29 14:47:00',119,83,89,15,35.9,97,NULL,56.07,1.63,2,'Azul');
INSERT INTO `sinalVital` VALUES (189,176,'2026-10-30 08:05:00',109,66,98,24,38.9,98,NULL,34.50,1.43,2,'Laranja');
INSERT INTO `sinalVital` VALUES (190,177,'2026-10-30 11:15:00',162,87,86,14,36.6,98,80,60.09,1.61,0,'Azul');
INSERT INTO `sinalVital` VALUES (191,177,'2026-10-30 11:24:00',144,80,86,14,36.6,98,80,60.09,1.61,0,'Azul');
INSERT INTO `sinalVital` VALUES (192,178,'2026-10-30 13:19:00',118,79,90,14,36.4,95,NULL,56.69,1.63,1,'Azul');
INSERT INTO `sinalVital` VALUES (193,179,'2026-11-05 08:14:00',131,80,90,18,36.1,99,100,78.30,1.71,5,'Verde');
INSERT INTO `sinalVital` VALUES (194,180,'2026-11-05 15:59:00',169,102,65,14,36.8,99,144,61.94,1.52,1,'Amarelo');
INSERT INTO `sinalVital` VALUES (195,180,'2026-11-05 16:08:00',158,98,65,14,36.8,99,144,61.94,1.52,1,'Amarelo');
INSERT INTO `sinalVital` VALUES (196,181,'2026-11-09 08:14:00',145,95,66,19,37.0,99,NULL,83.73,1.70,0,'Azul');
INSERT INTO `sinalVital` VALUES (197,182,'2026-11-10 15:59:00',125,80,77,14,36.6,96,NULL,97.47,1.62,4,'Verde');
INSERT INTO `sinalVital` VALUES (198,183,'2026-11-11 09:50:00',127,77,63,16,36.5,97,NULL,76.66,1.77,2,'Azul');
INSERT INTO `sinalVital` VALUES (199,184,'2026-11-11 14:32:00',141,87,88,20,36.2,96,NULL,75.57,1.65,2,'Verde');
INSERT INTO `sinalVital` VALUES (200,185,'2026-11-12 08:03:00',120,81,88,16,36.9,96,NULL,76.97,1.71,9,'Amarelo');
INSERT INTO `sinalVital` VALUES (201,186,'2026-11-12 16:06:00',131,75,93,18,37.1,96,NULL,78.06,1.53,0,'Azul');
INSERT INTO `sinalVital` VALUES (202,187,'2026-11-13 09:14:00',139,95,82,19,36.7,95,NULL,60.16,1.62,0,'Verde');
INSERT INTO `sinalVital` VALUES (203,188,'2026-11-13 14:50:00',130,73,74,14,37.0,96,NULL,99.42,1.62,6,'Verde');
INSERT INTO `sinalVital` VALUES (204,189,'2026-11-16 08:33:00',130,81,84,16,36.9,96,101,76.82,1.70,1,'Verde');
INSERT INTO `sinalVital` VALUES (205,190,'2026-11-17 10:31:00',118,77,73,15,36.2,99,NULL,75.97,1.77,9,'Amarelo');
INSERT INTO `sinalVital` VALUES (206,191,'2026-11-18 14:50:00',166,90,88,18,36.8,95,NULL,69.78,1.68,5,'Amarelo');
INSERT INTO `sinalVital` VALUES (207,191,'2026-11-18 14:59:00',155,84,88,18,36.8,95,NULL,69.78,1.68,5,'Amarelo');
INSERT INTO `sinalVital` VALUES (208,192,'2026-11-19 11:11:00',98,68,116,21,36.9,93,NULL,27.42,1.32,0,'Azul');
INSERT INTO `sinalVital` VALUES (209,193,'2026-11-23 09:39:00',127,81,62,12,36.8,95,NULL,76.18,1.71,1,'Verde');
INSERT INTO `sinalVital` VALUES (210,194,'2026-11-23 15:10:00',111,70,61,20,36.5,95,NULL,70.12,1.66,0,'Azul');
INSERT INTO `sinalVital` VALUES (211,195,'2026-11-24 13:33:00',131,69,75,20,36.8,95,NULL,77.79,1.70,4,'Verde');
INSERT INTO `sinalVital` VALUES (212,196,'2026-11-25 08:18:00',126,69,99,16,36.9,98,149,73.96,1.72,1,'Azul');
INSERT INTO `sinalVital` VALUES (213,197,'2026-11-27 10:00:00',120,83,76,13,36.3,98,NULL,69.41,1.74,6,'Laranja');
INSERT INTO `sinalVital` VALUES (214,198,'2026-11-30 09:17:00',118,76,74,20,36.2,99,NULL,74.47,1.77,2,'Verde');
INSERT INTO `sinalVital` VALUES (215,199,'2026-12-02 09:28:00',119,75,91,14,37.0,96,NULL,75.11,1.77,7,'Laranja');
INSERT INTO `sinalVital` VALUES (216,200,'2026-12-02 14:16:00',147,90,68,12,36.2,98,NULL,60.31,1.62,2,'Verde');
INSERT INTO `sinalVital` VALUES (217,201,'2026-12-02 15:40:00',97,70,120,29,36.6,98,109,30.93,1.43,1,'Verde');
INSERT INTO `sinalVital` VALUES (218,202,'2026-12-03 10:33:00',132,75,89,12,36.2,95,228,51.60,1.53,9,'Amarelo');
/*!40000 ALTER TABLE `sinalVital` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `solicitacaoExame` (
  `idsolicitacaoExame` int(11) NOT NULL AUTO_INCREMENT,
  `consulta_idconsulta` int(11) NOT NULL,
  `exame_idexame` int(11) NOT NULL,
  `dataSolicitacao` datetime NOT NULL,
  `prioridade` enum('Rotina','Urgente') NOT NULL DEFAULT 'Rotina',
  `situacao` enum('Solicitado','Agendado','Coletado','Laudado','Cancelado') NOT NULL,
  `dataAgendamento` datetime DEFAULT NULL,
  `justificativaClinica` mediumtext DEFAULT NULL,
  PRIMARY KEY (`idsolicitacaoExame`),
  UNIQUE KEY `idsolicitacaoExame_UNIQUE` (`idsolicitacaoExame`),
  KEY `fk_solicitacaoExame_consulta1_idx` (`consulta_idconsulta`),
  KEY `fk_solicitacaoExame_exame1_idx` (`exame_idexame`),
  CONSTRAINT `fk_solicitacaoExame_consulta1` FOREIGN KEY (`consulta_idconsulta`) REFERENCES `consulta` (`idconsulta`) ON UPDATE CASCADE,
  CONSTRAINT `fk_solicitacaoExame_exame1` FOREIGN KEY (`exame_idexame`) REFERENCES `exame` (`idexame`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=164 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Pedidos de exame feitos durante uma consulta.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `solicitacaoExame` WRITE;
/*!40000 ALTER TABLE `solicitacaoExame` DISABLE KEYS */;
INSERT INTO `solicitacaoExame` VALUES (1,4,6,'2026-01-07 09:25:00','Rotina','Laudado','2026-01-18 07:10:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (2,4,4,'2026-01-07 09:12:00','Rotina','Laudado','2026-01-09 07:45:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (3,6,6,'2026-01-14 08:53:00','Rotina','Laudado','2026-01-17 08:15:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (4,7,1,'2026-01-14 11:21:00','Rotina','Laudado','2026-01-25 08:10:00','Investigação/controle: Diarréia e gastroenterite de origem infecciosa presumível.');
INSERT INTO `solicitacaoExame` VALUES (5,8,5,'2026-01-14 11:17:00','Rotina','Solicitado',NULL,'Investigação/controle: Ansiedade generalizada.');
INSERT INTO `solicitacaoExame` VALUES (6,10,17,'2026-01-16 15:53:00','Rotina','Laudado','2026-01-22 10:50:00','Investigação/controle: Cefaléia.');
INSERT INTO `solicitacaoExame` VALUES (7,11,15,'2026-01-20 14:20:00','Rotina','Laudado','2026-01-30 10:30:00','Investigação/controle: Síndrome do manguito rotador.');
INSERT INTO `solicitacaoExame` VALUES (8,14,7,'2026-01-27 11:45:00','Rotina','Laudado','2026-02-03 07:40:00','Investigação/controle: Infecção do trato urinário de localização não especificada.');
INSERT INTO `solicitacaoExame` VALUES (9,14,8,'2026-01-27 11:42:00','Rotina','Laudado','2026-01-30 08:00:00','Investigação/controle: Infecção do trato urinário de localização não especificada.');
INSERT INTO `solicitacaoExame` VALUES (10,15,11,'2026-01-28 09:15:00','Urgente','Laudado','2026-01-29 07:30:00','Investigação/controle: Dor torácica, não especificada.');
INSERT INTO `solicitacaoExame` VALUES (11,17,4,'2026-01-29 09:42:00','Rotina','Cancelado',NULL,'Investigação/controle: Hipercolesterolemia pura.');
INSERT INTO `solicitacaoExame` VALUES (12,21,12,'2026-02-05 11:13:00','Rotina','Laudado','2026-02-17 09:50:00','Investigação/controle: Asma não especificada.');
INSERT INTO `solicitacaoExame` VALUES (13,22,20,'2026-02-05 13:51:00','Rotina','Laudado','2026-02-16 08:10:00','Investigação/controle: Exame ginecológico (geral) (de rotina).');
INSERT INTO `solicitacaoExame` VALUES (14,24,17,'2026-02-06 15:25:00','Rotina','Laudado','2026-02-15 08:00:00','Investigação/controle: Cefaléia.');
INSERT INTO `solicitacaoExame` VALUES (15,29,16,'2026-02-10 13:25:00','Rotina','Laudado','2026-02-14 07:45:00','Investigação/controle: Gonartrose não especificada.');
INSERT INTO `solicitacaoExame` VALUES (16,30,12,'2026-02-11 16:13:00','Rotina','Laudado','2026-02-23 07:45:00','Investigação/controle: Asma não especificada.');
INSERT INTO `solicitacaoExame` VALUES (17,33,19,'2026-02-13 14:52:00','Rotina','Laudado','2026-02-21 10:10:00','Investigação/controle: Doença de refluxo gastroesofágico sem esofagite.');
INSERT INTO `solicitacaoExame` VALUES (18,36,5,'2026-02-23 10:22:00','Rotina','Laudado','2026-02-25 10:30:00','Investigação/controle: Episódio depressivo não especificado.');
INSERT INTO `solicitacaoExame` VALUES (19,36,1,'2026-02-23 10:16:00','Rotina','Laudado','2026-03-04 08:00:00','Investigação/controle: Episódio depressivo não especificado.');
INSERT INTO `solicitacaoExame` VALUES (20,37,14,'2026-02-24 09:49:00','Rotina','Laudado','2026-03-05 07:20:00','Investigação/controle: Supervisão de gravidez normal, não especificada.');
INSERT INTO `solicitacaoExame` VALUES (21,37,2,'2026-02-24 09:41:00','Rotina','Laudado','2026-02-28 07:00:00','Investigação/controle: Supervisão de gravidez normal, não especificada.');
INSERT INTO `solicitacaoExame` VALUES (22,38,2,'2026-02-24 10:15:00','Rotina','Laudado','2026-03-01 10:40:00','Investigação/controle: Obesidade não especificada.');
INSERT INTO `solicitacaoExame` VALUES (23,38,4,'2026-02-24 10:18:00','Rotina','Laudado','2026-03-06 07:45:00','Investigação/controle: Obesidade não especificada.');
INSERT INTO `solicitacaoExame` VALUES (24,41,20,'2026-03-02 11:51:00','Rotina','Laudado','2026-03-11 10:30:00','Investigação/controle: Exame ginecológico (geral) (de rotina).');
INSERT INTO `solicitacaoExame` VALUES (25,44,5,'2026-03-04 08:13:00','Rotina','Laudado','2026-03-16 08:10:00','Investigação/controle: Ansiedade generalizada.');
INSERT INTO `solicitacaoExame` VALUES (26,44,1,'2026-03-04 08:12:00','Rotina','Laudado','2026-03-10 08:15:00','Investigação/controle: Ansiedade generalizada.');
INSERT INTO `solicitacaoExame` VALUES (27,45,9,'2026-03-04 08:43:00','Urgente','Laudado','2026-03-05 10:15:00','Investigação/controle: Dor torácica, não especificada.');
INSERT INTO `solicitacaoExame` VALUES (28,45,11,'2026-03-04 08:51:00','Urgente','Laudado','2026-03-06 07:20:00','Investigação/controle: Dor torácica, não especificada.');
INSERT INTO `solicitacaoExame` VALUES (29,46,17,'2026-03-06 14:40:00','Rotina','Laudado','2026-03-17 09:45:00','Investigação/controle: Cefaléia.');
INSERT INTO `solicitacaoExame` VALUES (30,47,13,'2026-03-10 15:39:00','Rotina','Laudado','2026-03-20 07:30:00','Investigação/controle: Entorse e distensão do tornozelo.');
INSERT INTO `solicitacaoExame` VALUES (31,48,21,'2026-03-11 14:41:00','Rotina','Laudado','2026-03-15 08:45:00','Investigação/controle: Tinha das unhas.');
INSERT INTO `solicitacaoExame` VALUES (32,51,1,'2026-03-13 10:44:00','Rotina','Laudado','2026-03-15 10:00:00','Investigação/controle: Faringite aguda não especificada.');
INSERT INTO `solicitacaoExame` VALUES (33,52,19,'2026-03-16 10:42:00','Rotina','Laudado','2026-03-22 10:30:00','Investigação/controle: Doença de refluxo gastroesofágico sem esofagite.');
INSERT INTO `solicitacaoExame` VALUES (34,53,6,'2026-03-17 16:47:00','Rotina','Cancelado',NULL,'Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (35,53,9,'2026-03-17 16:48:00','Rotina','Laudado','2026-03-23 09:15:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (36,53,4,'2026-03-17 16:40:00','Rotina','Laudado','2026-03-23 09:30:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (37,55,17,'2026-03-19 11:51:00','Rotina','Laudado','2026-03-21 10:40:00','Investigação/controle: Enxaqueca, sem especificação.');
INSERT INTO `solicitacaoExame` VALUES (38,57,4,'2026-03-20 08:48:00','Rotina','Laudado','2026-03-30 08:40:00','Investigação/controle: Hipercolesterolemia pura.');
INSERT INTO `solicitacaoExame` VALUES (39,58,11,'2026-03-20 11:43:00','Rotina','Laudado','2026-03-27 08:30:00','Investigação/controle: Doença aterosclerótica do coração.');
INSERT INTO `solicitacaoExame` VALUES (40,58,10,'2026-03-20 11:40:00','Rotina','Laudado','2026-03-30 08:50:00','Investigação/controle: Doença aterosclerótica do coração.');
INSERT INTO `solicitacaoExame` VALUES (41,58,4,'2026-03-20 11:43:00','Rotina','Laudado','2026-03-29 09:40:00','Investigação/controle: Doença aterosclerótica do coração.');
INSERT INTO `solicitacaoExame` VALUES (42,66,5,'2026-04-02 15:42:00','Rotina','Laudado','2026-04-12 07:40:00','Investigação/controle: Hipotireoidismo não especificado.');
INSERT INTO `solicitacaoExame` VALUES (43,68,19,'2026-04-06 16:20:00','Rotina','Laudado','2026-04-18 07:15:00','Investigação/controle: Doença de refluxo gastroesofágico sem esofagite.');
INSERT INTO `solicitacaoExame` VALUES (44,69,16,'2026-04-08 15:50:00','Rotina','Laudado','2026-04-12 09:30:00','Investigação/controle: Gonartrose não especificada.');
INSERT INTO `solicitacaoExame` VALUES (45,71,12,'2026-04-13 13:20:00','Rotina','Laudado','2026-04-23 08:20:00','Investigação/controle: Asma não especificada.');
INSERT INTO `solicitacaoExame` VALUES (46,80,13,'2026-04-22 13:42:00','Rotina','Laudado','2026-04-29 08:10:00','Investigação/controle: Entorse e distensão do tornozelo.');
INSERT INTO `solicitacaoExame` VALUES (47,83,9,'2026-04-24 09:22:00','Rotina','Cancelado',NULL,'Investigação/controle: Flutter e fibrilação atrial.');
INSERT INTO `solicitacaoExame` VALUES (48,83,10,'2026-04-24 09:16:00','Rotina','Laudado','2026-05-05 09:30:00','Investigação/controle: Flutter e fibrilação atrial.');
INSERT INTO `solicitacaoExame` VALUES (49,83,5,'2026-04-24 09:21:00','Rotina','Laudado','2026-05-06 08:50:00','Investigação/controle: Flutter e fibrilação atrial.');
INSERT INTO `solicitacaoExame` VALUES (50,86,7,'2026-04-30 13:15:00','Rotina','Laudado','2026-05-08 08:30:00','Investigação/controle: Infecção do trato urinário de localização não especificada.');
INSERT INTO `solicitacaoExame` VALUES (51,86,8,'2026-04-30 13:10:00','Rotina','Solicitado',NULL,'Investigação/controle: Infecção do trato urinário de localização não especificada.');
INSERT INTO `solicitacaoExame` VALUES (52,89,19,'2026-05-05 09:15:00','Rotina','Laudado','2026-05-07 09:30:00','Investigação/controle: Doença de refluxo gastroesofágico sem esofagite.');
INSERT INTO `solicitacaoExame` VALUES (53,90,20,'2026-05-05 11:11:00','Rotina','Laudado','2026-05-10 07:45:00','Investigação/controle: Exame ginecológico (geral) (de rotina).');
INSERT INTO `solicitacaoExame` VALUES (54,91,5,'2026-05-06 11:11:00','Rotina','Laudado','2026-05-08 10:10:00','Investigação/controle: Ansiedade generalizada.');
INSERT INTO `solicitacaoExame` VALUES (55,91,1,'2026-05-06 11:19:00','Rotina','Laudado','2026-05-12 10:50:00','Investigação/controle: Ansiedade generalizada.');
INSERT INTO `solicitacaoExame` VALUES (56,93,17,'2026-05-08 13:42:00','Rotina','Laudado','2026-05-11 09:30:00','Investigação/controle: Cefaléia.');
INSERT INTO `solicitacaoExame` VALUES (57,94,19,'2026-05-11 08:11:00','Rotina','Laudado','2026-05-15 10:20:00','Investigação/controle: Doença de refluxo gastroesofágico sem esofagite.');
INSERT INTO `solicitacaoExame` VALUES (58,95,16,'2026-05-13 15:45:00','Rotina','Laudado','2026-05-23 07:00:00','Investigação/controle: Gonartrose não especificada.');
INSERT INTO `solicitacaoExame` VALUES (59,98,1,'2026-05-18 08:13:00','Rotina','Laudado','2026-05-28 10:10:00','Investigação/controle: Ansiedade generalizada.');
INSERT INTO `solicitacaoExame` VALUES (60,101,21,'2026-05-20 16:45:00','Rotina','Laudado','2026-05-26 08:50:00','Investigação/controle: Tinha das unhas.');
INSERT INTO `solicitacaoExame` VALUES (61,102,4,'2026-05-21 14:22:00','Rotina','Laudado','2026-05-30 09:45:00','Investigação/controle: Obesidade não especificada.');
INSERT INTO `solicitacaoExame` VALUES (62,102,5,'2026-05-21 14:16:00','Rotina','Laudado','2026-05-30 07:20:00','Investigação/controle: Obesidade não especificada.');
INSERT INTO `solicitacaoExame` VALUES (63,105,5,'2026-05-28 14:15:00','Rotina','Laudado','2026-05-31 10:20:00','Investigação/controle: Hipotireoidismo não especificado.');
INSERT INTO `solicitacaoExame` VALUES (64,108,21,'2026-06-03 15:43:00','Rotina','Laudado','2026-06-12 08:50:00','Investigação/controle: Tinha das unhas.');
INSERT INTO `solicitacaoExame` VALUES (65,109,5,'2026-06-10 08:15:00','Rotina','Laudado','2026-06-21 10:30:00','Investigação/controle: Ansiedade generalizada.');
INSERT INTO `solicitacaoExame` VALUES (66,109,1,'2026-06-10 08:15:00','Rotina','Laudado','2026-06-17 10:15:00','Investigação/controle: Ansiedade generalizada.');
INSERT INTO `solicitacaoExame` VALUES (67,110,21,'2026-06-10 13:33:00','Rotina','Laudado','2026-06-21 08:40:00','Investigação/controle: Tinha das unhas.');
INSERT INTO `solicitacaoExame` VALUES (68,113,19,'2026-06-15 11:50:00','Rotina','Laudado','2026-06-25 09:10:00','Investigação/controle: Doença de refluxo gastroesofágico sem esofagite.');
INSERT INTO `solicitacaoExame` VALUES (69,116,5,'2026-06-18 13:10:00','Rotina','Laudado','2026-06-25 09:50:00','Investigação/controle: Tireotoxicose não especificada.');
INSERT INTO `solicitacaoExame` VALUES (70,117,4,'2026-06-18 15:41:00','Rotina','Solicitado',NULL,'Investigação/controle: Hipercolesterolemia pura.');
INSERT INTO `solicitacaoExame` VALUES (71,118,17,'2026-06-19 14:10:00','Rotina','Laudado','2026-06-30 10:45:00','Investigação/controle: Cefaléia.');
INSERT INTO `solicitacaoExame` VALUES (72,119,19,'2026-06-23 08:16:00','Rotina','Laudado','2026-06-28 10:15:00','Investigação/controle: Doença de refluxo gastroesofágico sem esofagite.');
INSERT INTO `solicitacaoExame` VALUES (73,120,15,'2026-06-23 14:05:00','Rotina','Laudado','2026-07-03 09:30:00','Investigação/controle: Síndrome do manguito rotador.');
INSERT INTO `solicitacaoExame` VALUES (74,122,4,'2026-06-25 16:20:00','Rotina','Laudado','2026-07-05 08:45:00','Investigação/controle: Hipercolesterolemia pura.');
INSERT INTO `solicitacaoExame` VALUES (75,124,13,'2026-07-01 14:38:00','Rotina','Laudado','2026-07-07 07:30:00','Investigação/controle: Entorse e distensão do tornozelo.');
INSERT INTO `solicitacaoExame` VALUES (76,126,2,'2026-07-02 13:15:00','Rotina','Laudado','2026-07-10 08:40:00','Investigação/controle: Diabetes mellitus não-insulino-dependente - sem complicações.');
INSERT INTO `solicitacaoExame` VALUES (77,126,3,'2026-07-02 13:25:00','Rotina','Laudado','2026-07-14 07:50:00','Investigação/controle: Diabetes mellitus não-insulino-dependente - sem complicações.');
INSERT INTO `solicitacaoExame` VALUES (78,126,6,'2026-07-02 13:11:00','Rotina','Solicitado',NULL,'Investigação/controle: Diabetes mellitus não-insulino-dependente - sem complicações.');
INSERT INTO `solicitacaoExame` VALUES (79,127,6,'2026-07-03 08:24:00','Rotina','Laudado','2026-07-14 07:40:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (80,127,9,'2026-07-03 08:25:00','Rotina','Solicitado',NULL,'Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (81,127,4,'2026-07-03 08:11:00','Rotina','Laudado','2026-07-10 10:45:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (82,131,14,'2026-07-14 10:51:00','Rotina','Laudado','2026-07-17 08:20:00','Investigação/controle: Supervisão de gravidez normal, não especificada.');
INSERT INTO `solicitacaoExame` VALUES (83,131,1,'2026-07-14 10:49:00','Rotina','Laudado','2026-07-18 10:30:00','Investigação/controle: Supervisão de gravidez normal, não especificada.');
INSERT INTO `solicitacaoExame` VALUES (84,131,2,'2026-07-14 10:41:00','Rotina','Laudado','2026-07-20 07:50:00','Investigação/controle: Supervisão de gravidez normal, não especificada.');
INSERT INTO `solicitacaoExame` VALUES (85,134,13,'2026-07-15 14:50:00','Rotina','Laudado','2026-07-19 07:50:00','Investigação/controle: Entorse e distensão do tornozelo.');
INSERT INTO `solicitacaoExame` VALUES (86,135,14,'2026-07-16 16:48:00','Rotina','Laudado','2026-07-21 09:10:00','Investigação/controle: Supervisão de gravidez normal, não especificada.');
INSERT INTO `solicitacaoExame` VALUES (87,135,1,'2026-07-16 16:48:00','Rotina','Laudado','2026-07-24 08:40:00','Investigação/controle: Supervisão de gravidez normal, não especificada.');
INSERT INTO `solicitacaoExame` VALUES (88,135,2,'2026-07-16 16:41:00','Rotina','Laudado','2026-07-20 09:50:00','Investigação/controle: Supervisão de gravidez normal, não especificada.');
INSERT INTO `solicitacaoExame` VALUES (89,136,9,'2026-07-17 11:20:00','Urgente','Laudado','2026-07-20 10:45:00','Investigação/controle: Dor torácica, não especificada.');
INSERT INTO `solicitacaoExame` VALUES (90,136,11,'2026-07-17 11:23:00','Urgente','Laudado','2026-07-18 08:00:00','Investigação/controle: Dor torácica, não especificada.');
INSERT INTO `solicitacaoExame` VALUES (91,138,5,'2026-07-20 08:13:00','Rotina','Laudado','2026-07-25 08:50:00','Investigação/controle: Ansiedade generalizada.');
INSERT INTO `solicitacaoExame` VALUES (92,138,1,'2026-07-20 08:22:00','Rotina','Laudado','2026-07-22 07:30:00','Investigação/controle: Ansiedade generalizada.');
INSERT INTO `solicitacaoExame` VALUES (93,139,5,'2026-07-20 09:24:00','Rotina','Laudado','2026-07-29 10:45:00','Investigação/controle: Ansiedade generalizada.');
INSERT INTO `solicitacaoExame` VALUES (94,139,1,'2026-07-20 09:14:00','Rotina','Cancelado',NULL,'Investigação/controle: Ansiedade generalizada.');
INSERT INTO `solicitacaoExame` VALUES (95,140,17,'2026-07-20 10:51:00','Rotina','Laudado','2026-07-22 08:10:00','Investigação/controle: Cefaléia.');
INSERT INTO `solicitacaoExame` VALUES (96,145,1,'2026-07-27 13:21:00','Rotina','Laudado','2026-08-02 08:30:00','Investigação/controle: Faringite aguda não especificada.');
INSERT INTO `solicitacaoExame` VALUES (97,146,6,'2026-07-28 15:42:00','Rotina','Laudado','2026-08-04 08:50:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (98,146,9,'2026-07-28 15:48:00','Rotina','Laudado','2026-08-03 09:15:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (99,146,4,'2026-07-28 15:43:00','Rotina','Laudado','2026-08-07 07:10:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (100,151,17,'2026-08-07 14:23:00','Rotina','Laudado','2026-08-18 08:30:00','Investigação/controle: Cefaléia.');
INSERT INTO `solicitacaoExame` VALUES (101,152,6,'2026-08-07 15:19:00','Rotina','Laudado','2026-08-12 10:40:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (102,152,9,'2026-08-07 15:22:00','Rotina','Laudado','2026-08-17 08:10:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (103,152,4,'2026-08-07 15:15:00','Rotina','Laudado','2026-08-15 09:15:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (104,154,4,'2026-08-10 10:54:00','Rotina','Laudado','2026-08-12 10:10:00','Investigação/controle: Hipercolesterolemia pura.');
INSERT INTO `solicitacaoExame` VALUES (105,159,4,'2026-08-14 13:25:00','Rotina','Laudado','2026-08-21 08:00:00','Investigação/controle: Hipercolesterolemia pura.');
INSERT INTO `solicitacaoExame` VALUES (106,160,17,'2026-08-14 15:23:00','Rotina','Laudado','2026-08-25 09:50:00','Investigação/controle: Enxaqueca, sem especificação.');
INSERT INTO `solicitacaoExame` VALUES (107,161,6,'2026-08-18 11:19:00','Rotina','Laudado','2026-08-27 10:20:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (108,161,4,'2026-08-18 11:16:00','Rotina','Laudado','2026-08-27 09:45:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (109,162,6,'2026-08-20 10:15:00','Rotina','Solicitado',NULL,'Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (110,162,9,'2026-08-20 10:18:00','Rotina','Laudado','2026-08-27 07:50:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (111,162,4,'2026-08-20 10:12:00','Rotina','Laudado','2026-08-26 07:20:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (112,164,21,'2026-08-24 10:51:00','Rotina','Laudado','2026-08-30 09:45:00','Investigação/controle: Tinha das unhas.');
INSERT INTO `solicitacaoExame` VALUES (113,165,1,'2026-08-24 14:41:00','Rotina','Laudado','2026-08-31 10:15:00','Investigação/controle: Faringite aguda não especificada.');
INSERT INTO `solicitacaoExame` VALUES (114,166,20,'2026-08-25 09:47:00','Rotina','Laudado','2026-08-29 07:45:00','Investigação/controle: Exame ginecológico (geral) (de rotina).');
INSERT INTO `solicitacaoExame` VALUES (115,167,15,'2026-08-26 13:33:00','Rotina','Laudado','2026-09-05 10:50:00','Investigação/controle: Síndrome do manguito rotador.');
INSERT INTO `solicitacaoExame` VALUES (116,168,17,'2026-08-27 09:46:00','Rotina','Laudado','2026-09-04 07:10:00','Investigação/controle: Enxaqueca, sem especificação.');
INSERT INTO `solicitacaoExame` VALUES (117,170,1,'2026-08-28 08:50:00','Rotina','Laudado','2026-08-30 10:30:00','Investigação/controle: Exame médico geral.');
INSERT INTO `solicitacaoExame` VALUES (118,175,13,'2026-09-01 13:16:00','Rotina','Solicitado',NULL,'Investigação/controle: Entorse e distensão do tornozelo.');
INSERT INTO `solicitacaoExame` VALUES (119,179,6,'2026-09-09 08:40:00','Rotina','Laudado','2026-09-20 10:50:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (120,179,9,'2026-09-09 08:43:00','Rotina','Laudado','2026-09-11 10:50:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (121,183,12,'2026-09-14 13:45:00','Rotina','Laudado','2026-09-20 09:50:00','Investigação/controle: Asma não especificada.');
INSERT INTO `solicitacaoExame` VALUES (122,185,4,'2026-09-16 08:46:00','Rotina','Solicitado',NULL,'Investigação/controle: Hipercolesterolemia pura.');
INSERT INTO `solicitacaoExame` VALUES (123,187,2,'2026-09-17 13:52:00','Rotina','Laudado','2026-09-24 10:00:00','Investigação/controle: Obesidade não especificada.');
INSERT INTO `solicitacaoExame` VALUES (124,190,15,'2026-09-23 14:03:00','Rotina','Laudado','2026-10-05 09:10:00','Investigação/controle: Síndrome do manguito rotador.');
INSERT INTO `solicitacaoExame` VALUES (125,191,2,'2026-09-24 11:15:00','Rotina','Laudado','2026-10-02 08:10:00','Investigação/controle: Obesidade não especificada.');
INSERT INTO `solicitacaoExame` VALUES (126,191,4,'2026-09-24 11:14:00','Rotina','Laudado','2026-10-04 10:30:00','Investigação/controle: Obesidade não especificada.');
INSERT INTO `solicitacaoExame` VALUES (127,191,5,'2026-09-24 11:18:00','Rotina','Laudado','2026-10-03 08:45:00','Investigação/controle: Obesidade não especificada.');
INSERT INTO `solicitacaoExame` VALUES (128,192,11,'2026-09-25 09:21:00','Urgente','Laudado','2026-09-28 07:50:00','Investigação/controle: Dor torácica, não especificada.');
INSERT INTO `solicitacaoExame` VALUES (129,195,4,'2026-09-30 08:51:00','Rotina','Laudado','2026-10-02 10:10:00','Investigação/controle: Hipercolesterolemia pura.');
INSERT INTO `solicitacaoExame` VALUES (130,196,9,'2026-10-01 09:16:00','Rotina','Laudado','2026-10-06 08:20:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (131,196,4,'2026-10-01 09:24:00','Rotina','Laudado','2026-10-10 08:10:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (132,197,9,'2026-10-02 09:51:00','Urgente','Laudado','2026-10-03 10:40:00','Investigação/controle: Dor torácica, não especificada.');
INSERT INTO `solicitacaoExame` VALUES (133,197,11,'2026-10-02 09:41:00','Urgente','Laudado','2026-10-04 07:45:00','Investigação/controle: Dor torácica, não especificada.');
INSERT INTO `solicitacaoExame` VALUES (134,198,21,'2026-10-05 10:04:00','Rotina','Laudado','2026-10-10 10:10:00','Investigação/controle: Tinha das unhas.');
INSERT INTO `solicitacaoExame` VALUES (135,199,1,'2026-10-05 10:22:00','Rotina','Laudado','2026-10-10 10:40:00','Investigação/controle: Exame médico geral.');
INSERT INTO `solicitacaoExame` VALUES (136,199,4,'2026-10-05 10:20:00','Rotina','Laudado','2026-10-11 09:20:00','Investigação/controle: Exame médico geral.');
INSERT INTO `solicitacaoExame` VALUES (137,199,7,'2026-10-05 10:23:00','Rotina','Laudado','2026-10-17 10:45:00','Investigação/controle: Exame médico geral.');
INSERT INTO `solicitacaoExame` VALUES (138,200,8,'2026-10-06 08:46:00','Rotina','Laudado','2026-10-11 07:20:00','Investigação/controle: Infecção do trato urinário de localização não especificada.');
INSERT INTO `solicitacaoExame` VALUES (139,202,21,'2026-10-07 15:54:00','Rotina','Laudado','2026-10-19 08:40:00','Investigação/controle: Tinha das unhas.');
INSERT INTO `solicitacaoExame` VALUES (140,204,12,'2026-10-13 11:17:00','Rotina','Laudado','2026-10-20 10:15:00','Investigação/controle: Asma não especificada.');
INSERT INTO `solicitacaoExame` VALUES (141,207,12,'2026-10-15 11:42:00','Rotina','Laudado','2026-10-19 10:40:00','Investigação/controle: Asma não especificada.');
INSERT INTO `solicitacaoExame` VALUES (142,210,1,'2026-10-19 09:24:00','Rotina','Laudado','2026-10-28 09:45:00','Investigação/controle: Ansiedade generalizada.');
INSERT INTO `solicitacaoExame` VALUES (143,212,1,'2026-10-19 16:55:00','Rotina','Laudado','2026-10-22 07:40:00','Investigação/controle: Diarréia e gastroenterite de origem infecciosa presumível.');
INSERT INTO `solicitacaoExame` VALUES (144,215,2,'2026-10-22 09:48:00','Rotina','Laudado','2026-10-25 08:50:00','Investigação/controle: Diabetes mellitus não-insulino-dependente - sem complicações.');
INSERT INTO `solicitacaoExame` VALUES (145,215,6,'2026-10-22 09:43:00','Rotina','Laudado','2026-10-29 08:20:00','Investigação/controle: Diabetes mellitus não-insulino-dependente - sem complicações.');
INSERT INTO `solicitacaoExame` VALUES (146,218,4,'2026-10-29 13:46:00','Rotina','Cancelado',NULL,'Investigação/controle: Hipercolesterolemia pura.');
INSERT INTO `solicitacaoExame` VALUES (147,220,1,'2026-10-30 08:54:00','Rotina','Laudado','2026-11-03 07:40:00','Investigação/controle: Infecção aguda das vias aéreas superiores não especificada.');
INSERT INTO `solicitacaoExame` VALUES (148,226,2,'2026-11-05 16:55:00','Rotina','Laudado','2026-11-17 09:45:00','Investigação/controle: Diabetes mellitus não-insulino-dependente - sem complicações.');
INSERT INTO `solicitacaoExame` VALUES (149,226,3,'2026-11-05 16:46:00','Rotina','Laudado','2026-11-11 09:15:00','Investigação/controle: Diabetes mellitus não-insulino-dependente - sem complicações.');
INSERT INTO `solicitacaoExame` VALUES (150,227,6,'2026-11-09 08:51:00','Rotina','Laudado','2026-11-21 08:10:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (151,227,4,'2026-11-09 08:41:00','Rotina','Laudado','2026-11-16 10:00:00','Investigação/controle: Hipertensão essencial (primária).');
INSERT INTO `solicitacaoExame` VALUES (152,231,21,'2026-11-11 15:22:00','Rotina','Laudado','2026-11-23 10:00:00','Investigação/controle: Tinha das unhas.');
INSERT INTO `solicitacaoExame` VALUES (153,232,17,'2026-11-12 08:49:00','Rotina','Laudado','2026-11-19 08:40:00','Investigação/controle: Cefaléia.');
INSERT INTO `solicitacaoExame` VALUES (154,233,4,'2026-11-12 16:43:00','Rotina','Laudado','2026-11-15 08:30:00','Investigação/controle: Obesidade não especificada.');
INSERT INTO `solicitacaoExame` VALUES (155,233,5,'2026-11-12 16:45:00','Rotina','Laudado','2026-11-17 10:00:00','Investigação/controle: Obesidade não especificada.');
INSERT INTO `solicitacaoExame` VALUES (156,235,17,'2026-11-13 15:12:00','Rotina','Laudado','2026-11-18 09:10:00','Investigação/controle: Cefaléia.');
INSERT INTO `solicitacaoExame` VALUES (157,239,15,'2026-11-18 15:12:00','Rotina','Laudado','2026-11-26 09:40:00','Investigação/controle: Síndrome do manguito rotador.');
INSERT INTO `solicitacaoExame` VALUES (158,240,12,'2026-11-19 11:43:00','Rotina','Solicitado',NULL,'Investigação/controle: Asma não especificada.');
INSERT INTO `solicitacaoExame` VALUES (159,245,9,'2026-11-25 08:41:00','Rotina','Agendado','2026-12-05 10:30:00','Investigação/controle: Flutter e fibrilação atrial.');
INSERT INTO `solicitacaoExame` VALUES (160,245,10,'2026-11-25 08:40:00','Rotina','Agendado','2026-12-04 08:15:00','Investigação/controle: Flutter e fibrilação atrial.');
INSERT INTO `solicitacaoExame` VALUES (161,246,9,'2026-11-27 10:45:00','Urgente','Laudado','2026-11-30 10:15:00','Investigação/controle: Dor torácica, não especificada.');
INSERT INTO `solicitacaoExame` VALUES (162,252,1,'2026-12-02 16:19:00','Rotina','Agendado','2026-12-04 09:20:00','Investigação/controle: Diarréia e gastroenterite de origem infecciosa presumível.');
INSERT INTO `solicitacaoExame` VALUES (163,253,17,'2026-12-03 11:14:00','Rotina','Agendado','2026-12-10 07:00:00','Investigação/controle: Cefaléia.');
/*!40000 ALTER TABLE `solicitacaoExame` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vinculoColaborador` (
  `idvinculoColaborador` int(11) NOT NULL AUTO_INCREMENT,
  `pessoa_idpessoa` int(11) NOT NULL,
  `clinica_idclinica` int(11) NOT NULL,
  `funcao_idfuncao` int(11) NOT NULL,
  `regimeContratacao` enum('CLT','PJ','Autônomo','Residente','Estagiário') NOT NULL,
  `dataAdmissao` date NOT NULL,
  `dataDesligamento` date DEFAULT NULL COMMENT 'NULL = vínculo ativo.',
  `cargaHorariaSemanal` tinyint(4) NOT NULL,
  `salarioBase` decimal(10,2) DEFAULT NULL COMMENT 'Valor mensal (CLT) ou valor de referência do contrato (PJ).',
  PRIMARY KEY (`idvinculoColaborador`),
  UNIQUE KEY `idvinculoColaborador_UNIQUE` (`idvinculoColaborador`),
  KEY `fk_vinculoColaborador_pessoa1_idx` (`pessoa_idpessoa`),
  KEY `fk_vinculoColaborador_clinica1_idx` (`clinica_idclinica`),
  KEY `fk_vinculoColaborador_funcao1_idx` (`funcao_idfuncao`),
  CONSTRAINT `fk_vinculoColaborador_clinica1` FOREIGN KEY (`clinica_idclinica`) REFERENCES `clinica` (`idclinica`) ON UPDATE CASCADE,
  CONSTRAINT `fk_vinculoColaborador_funcao1` FOREIGN KEY (`funcao_idfuncao`) REFERENCES `funcao` (`idfuncao`) ON UPDATE CASCADE,
  CONSTRAINT `fk_vinculoColaborador_pessoa1` FOREIGN KEY (`pessoa_idpessoa`) REFERENCES `pessoa` (`idpessoa`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci COMMENT='Vínculo empregatício de um colaborador com uma unidade, em uma função.';
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `vinculoColaborador` WRITE;
/*!40000 ALTER TABLE `vinculoColaborador` DISABLE KEYS */;
INSERT INTO `vinculoColaborador` VALUES (1,1,1,2,'CLT','2021-10-04',NULL,12,19500.00);
INSERT INTO `vinculoColaborador` VALUES (2,2,2,2,'PJ','2022-07-03',NULL,8,21500.00);
INSERT INTO `vinculoColaborador` VALUES (3,3,3,2,'PJ','2019-01-27',NULL,8,27500.00);
INSERT INTO `vinculoColaborador` VALUES (4,4,1,2,'PJ','2020-01-11',NULL,4,18500.00);
INSERT INTO `vinculoColaborador` VALUES (5,4,3,2,'PJ','2017-10-24',NULL,4,16000.00);
INSERT INTO `vinculoColaborador` VALUES (6,5,2,2,'PJ','2019-02-20',NULL,4,23000.00);
INSERT INTO `vinculoColaborador` VALUES (7,6,1,2,'PJ','2022-06-18',NULL,8,19000.00);
INSERT INTO `vinculoColaborador` VALUES (8,7,2,2,'PJ','2023-06-26',NULL,4,29500.00);
INSERT INTO `vinculoColaborador` VALUES (9,7,3,2,'PJ','2019-07-08',NULL,8,25500.00);
INSERT INTO `vinculoColaborador` VALUES (10,8,1,2,'PJ','2023-07-30',NULL,4,18000.00);
INSERT INTO `vinculoColaborador` VALUES (11,8,2,2,'PJ','2022-01-31',NULL,4,23000.00);
INSERT INTO `vinculoColaborador` VALUES (12,9,1,2,'PJ','2020-02-22',NULL,8,24500.00);
INSERT INTO `vinculoColaborador` VALUES (13,10,3,2,'PJ','2017-05-07',NULL,8,16000.00);
INSERT INTO `vinculoColaborador` VALUES (14,11,2,2,'PJ','2024-05-03',NULL,4,26000.00);
INSERT INTO `vinculoColaborador` VALUES (15,11,3,2,'PJ','2017-12-29',NULL,4,20500.00);
INSERT INTO `vinculoColaborador` VALUES (16,12,1,2,'PJ','2024-12-27','2026-06-30',4,18000.00);
INSERT INTO `vinculoColaborador` VALUES (17,13,1,2,'PJ','2019-01-11',NULL,8,19000.00);
INSERT INTO `vinculoColaborador` VALUES (18,14,1,2,'PJ','2023-06-20',NULL,4,27500.00);
INSERT INTO `vinculoColaborador` VALUES (19,14,2,2,'PJ','2018-09-23',NULL,4,19500.00);
INSERT INTO `vinculoColaborador` VALUES (20,15,1,2,'PJ','2026-07-15',NULL,4,23500.00);
INSERT INTO `vinculoColaborador` VALUES (21,16,1,3,'CLT','2022-07-12',NULL,36,3500.00);
INSERT INTO `vinculoColaborador` VALUES (22,17,1,3,'CLT','2020-05-29',NULL,36,3300.00);
INSERT INTO `vinculoColaborador` VALUES (23,18,2,3,'CLT','2019-07-11',NULL,36,3150.00);
INSERT INTO `vinculoColaborador` VALUES (24,19,2,3,'CLT','2018-12-24',NULL,36,3550.00);
INSERT INTO `vinculoColaborador` VALUES (25,20,3,3,'CLT','2023-09-10',NULL,36,3550.00);
INSERT INTO `vinculoColaborador` VALUES (26,21,3,3,'CLT','2021-04-17',NULL,36,3400.00);
INSERT INTO `vinculoColaborador` VALUES (27,22,1,4,'CLT','2020-02-03','2026-03-13',44,2900.00);
INSERT INTO `vinculoColaborador` VALUES (28,23,1,4,'CLT','2022-09-12',NULL,44,2750.00);
INSERT INTO `vinculoColaborador` VALUES (29,24,2,4,'CLT','2019-08-05',NULL,44,3100.00);
INSERT INTO `vinculoColaborador` VALUES (30,25,2,4,'CLT','2023-04-17',NULL,44,2850.00);
INSERT INTO `vinculoColaborador` VALUES (31,26,3,4,'CLT','2021-02-01',NULL,44,2500.00);
INSERT INTO `vinculoColaborador` VALUES (32,27,3,4,'CLT','2024-01-15',NULL,44,3250.00);
INSERT INTO `vinculoColaborador` VALUES (33,28,1,4,'CLT','2026-03-16',NULL,44,2700.00);
/*!40000 ALTER TABLE `vinculoColaborador` ENABLE KEYS */;
UNLOCK TABLES;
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

