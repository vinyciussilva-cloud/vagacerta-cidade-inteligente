/* =====================================================================
   PROJETO VAGACERTA — Estacionamento Rotativo Municipal
   SENAI-SP | Banco de Dados | Aula 23 — Projeto Cidade Inteligente
   Tema 07: controlar vagas e períodos de ocupação e identificar
            os horários de maior demanda.
   Equipe: Vinycius Lopes Monteiro da Silva, Luana de Camargo Benati,
           Samilly Matos Barranovan e Vitor Andrade Veiga da Silva
   Professor: Paulo Cesar de Camargo
   SGBD: MySQL 8.0.16 ou superior (CHECK constraints são aplicadas a partir da 8.0.16;
   a collation utf8mb4_0900_ai_ci requer MySQL 8.0+)

   COMO EXECUTAR
   - Execute o arquivo inteiro numa conexão ROOT (ou administrador global).
   - Blocos [CONEXÃO: ...] e [TESTES DE ERRO] estão comentados de propósito,
     para que a execução completa não seja interrompida. Execute-os um a um.
   - Dados 100% fictícios. Semana simulada: 19/10/2026 (seg) a 24/10/2026 (sáb).
     Data de referência do "agora" simulado: 26/10/2026.
      Observação: datas e cadastros são cenários didáticos; não representam operação real.
   ===================================================================== */

SET NAMES utf8mb4;
SET lc_time_names = 'pt_BR';   -- nomes de dias em português (DAYNAME)

/* ATENÇÃO À SEGURANÇA: substitua as três senhas de demonstração
   (ALTERE_ESTA_SENHA_...) por senhas fortes e exclusivas antes de executar
   os comandos CREATE USER. Não reutilize senhas pessoais ou de produção. */

/* =====================================================================
   PARTE 1 — BANCO DE DADOS            [CONEXÃO: root]
   ===================================================================== */
DROP DATABASE IF EXISTS estacionamento_rotativo;
CREATE DATABASE estacionamento_rotativo
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE estacionamento_rotativo;

/* =====================================================================
   PARTE 2 — TABELAS (InnoDB, PK, FK, UNIQUE, CHECK)
   Regra de exclusão adotada: ON DELETE RESTRICT em todas as FKs, para
   preservar o histórico operacional e financeiro (RN10).
   ===================================================================== */

-- Bairros atendidos pelo estacionamento rotativo
CREATE TABLE bairro (
  id_bairro  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome       VARCHAR(60)  NOT NULL,
  PRIMARY KEY (id_bairro),
  CONSTRAINT uq_bairro_nome UNIQUE (nome)
) ENGINE=InnoDB;

-- Setor de estacionamento: a tarifa, o tempo máximo e o horário ficam aqui,
-- e não em cada vaga (decisão de normalização: evita repetir a tarifa).
CREATE TABLE setor (
  id_setor         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_bairro        INT UNSIGNED NOT NULL,
  nome             VARCHAR(80)  NOT NULL,
  tarifa_hora      DECIMAL(6,2) NOT NULL,
  tempo_max_min    SMALLINT UNSIGNED NOT NULL,
  hora_abertura    TIME NOT NULL,
  hora_fechamento  TIME NOT NULL,
  PRIMARY KEY (id_setor),
  CONSTRAINT uq_setor_nome UNIQUE (nome),
  CONSTRAINT fk_setor_bairro FOREIGN KEY (id_bairro)
    REFERENCES bairro (id_bairro) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_setor_tarifa  CHECK (tarifa_hora > 0),
  CONSTRAINT chk_setor_tempo   CHECK (tempo_max_min BETWEEN 30 AND 480),
  CONSTRAINT chk_setor_horario CHECK (hora_fechamento > hora_abertura)
) ENGINE=InnoDB;

-- Tipos de veículo (a vaga define qual tipo pode estacionar nela)
CREATE TABLE tipo_veiculo (
  id_tipo    INT UNSIGNED NOT NULL AUTO_INCREMENT,
  descricao  VARCHAR(30)  NOT NULL,
  PRIMARY KEY (id_tipo),
  CONSTRAINT uq_tipo_descricao UNIQUE (descricao)
) ENGINE=InnoDB;

-- Vagas públicas demarcadas
CREATE TABLE vaga (
  id_vaga   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_setor  INT UNSIGNED NOT NULL,
  id_tipo   INT UNSIGNED NOT NULL,
  codigo    VARCHAR(10)  NOT NULL,
  situacao  ENUM('ATIVA','INATIVA') NOT NULL DEFAULT 'ATIVA', -- INATIVA = manutenção ou obra
  PRIMARY KEY (id_vaga),
  CONSTRAINT uq_vaga_codigo UNIQUE (codigo),
  CONSTRAINT fk_vaga_setor FOREIGN KEY (id_setor)
    REFERENCES setor (id_setor) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_vaga_tipo FOREIGN KEY (id_tipo)
    REFERENCES tipo_veiculo (id_tipo) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

-- Usuários cadastrados no aplicativo
CREATE TABLE usuario (
  id_usuario  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome        VARCHAR(100) NOT NULL,
  cpf         CHAR(11)     NOT NULL,
  email       VARCHAR(120) NOT NULL,
  PRIMARY KEY (id_usuario),
  CONSTRAINT uq_usuario_cpf   UNIQUE (cpf),
  CONSTRAINT uq_usuario_email UNIQUE (email),
  CONSTRAINT chk_usuario_cpf  CHECK (cpf REGEXP '^[0-9]{11}$')
) ENGINE=InnoDB;

-- Veículos (um usuário pode ter vários veículos)
CREATE TABLE veiculo (
  id_veiculo  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario  INT UNSIGNED NOT NULL,
  id_tipo     INT UNSIGNED NOT NULL,
  placa       CHAR(7)      NOT NULL,
  modelo      VARCHAR(50)  NOT NULL,
  PRIMARY KEY (id_veiculo),
  CONSTRAINT uq_veiculo_placa UNIQUE (placa),
  CONSTRAINT fk_veiculo_usuario FOREIGN KEY (id_usuario)
    REFERENCES usuario (id_usuario) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_veiculo_tipo FOREIGN KEY (id_tipo)
    REFERENCES tipo_veiculo (id_tipo) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_veiculo_placa CHECK (placa REGEXP '^[A-Z]{3}[0-9][A-Z0-9][0-9]{2}$')
) ENGINE=InnoDB;

-- Ocupação: tabela associativa da relação N:N entre vaga e veículo.
-- data_hora_saida NULL = veículo ainda estacionado.
CREATE TABLE ocupacao (
  id_ocupacao        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_vaga            INT UNSIGNED NOT NULL,
  id_veiculo         INT UNSIGNED NOT NULL,
  data_hora_entrada  DATETIME NOT NULL,
  data_hora_limite   DATETIME NOT NULL,   -- fim do tempo pago
  data_hora_saida    DATETIME NULL,
  PRIMARY KEY (id_ocupacao),
  CONSTRAINT fk_ocupacao_vaga FOREIGN KEY (id_vaga)
    REFERENCES vaga (id_vaga) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_ocupacao_veiculo FOREIGN KEY (id_veiculo)
    REFERENCES veiculo (id_veiculo) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_ocupacao_limite CHECK (data_hora_limite > data_hora_entrada),          -- RN02
  CONSTRAINT chk_ocupacao_saida  CHECK (data_hora_saida IS NULL
                                        OR data_hora_saida > data_hora_entrada)          -- RN02
) ENGINE=InnoDB;

-- Pagamento: 1:1 com ocupação (UNIQUE). O valor é guardado como registro
-- histórico, porque a tarifa do setor pode mudar depois.
CREATE TABLE pagamento (
  id_pagamento         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_ocupacao          INT UNSIGNED NOT NULL,
  valor                DECIMAL(8,2) NOT NULL,
  forma_pagamento      ENUM('PIX','CARTAO','APLICATIVO') NOT NULL,
  data_hora_pagamento  DATETIME NOT NULL,
  PRIMARY KEY (id_pagamento),
  CONSTRAINT uq_pagamento_ocupacao UNIQUE (id_ocupacao),                                  -- RN04
  CONSTRAINT fk_pagamento_ocupacao FOREIGN KEY (id_ocupacao)
    REFERENCES ocupacao (id_ocupacao) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_pagamento_valor CHECK (valor > 0)
) ENGINE=InnoDB;

/* =====================================================================
   PARTE 3 — TRIGGER DE VALIDAÇÃO (RN01, RN03, RN05, RN06, RN07, RN08)
   Funciona em qualquer INSERT: pela procedure ou por um comando direto.
   ===================================================================== */
DELIMITER $$
CREATE TRIGGER trg_ocupacao_bi
BEFORE INSERT ON ocupacao
FOR EACH ROW
BEGIN
  DECLARE v_situacao  VARCHAR(10) DEFAULT NULL;
  DECLARE v_tipo_vaga INT UNSIGNED DEFAULT NULL;
  DECLARE v_tipo_veic INT UNSIGNED DEFAULT NULL;
  DECLARE v_abre      TIME;
  DECLARE v_fecha     TIME;
  DECLARE v_max       SMALLINT UNSIGNED;

  SELECT v.situacao, v.id_tipo, s.hora_abertura, s.hora_fechamento, s.tempo_max_min
    INTO v_situacao, v_tipo_vaga, v_abre, v_fecha, v_max
    FROM vaga v JOIN setor s ON s.id_setor = v.id_setor
   WHERE v.id_vaga = NEW.id_vaga;

  IF v_situacao IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vaga inexistente.';
  END IF;
  IF v_situacao = 'INATIVA' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN05: vaga inativa nao pode receber ocupacao.';
  END IF;

  SELECT id_tipo INTO v_tipo_veic FROM veiculo WHERE id_veiculo = NEW.id_veiculo;
  IF v_tipo_veic IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Veiculo inexistente.';
  END IF;
  IF v_tipo_veic <> v_tipo_vaga THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN08: tipo do veiculo incompativel com a vaga.';
  END IF;

  IF TIME(NEW.data_hora_entrada) < v_abre OR TIME(NEW.data_hora_entrada) >= v_fecha THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN07: entrada fora do horario de funcionamento do setor.';
  END IF;

  IF TIMESTAMPDIFF(MINUTE, NEW.data_hora_entrada, NEW.data_hora_limite) > v_max THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN06: tempo pago excede o maximo permitido no setor.';
  END IF;

  -- RN01: a vaga não pode ter dois períodos sobrepostos (saída nula = período em aberto)
  IF EXISTS (SELECT 1 FROM ocupacao o
              WHERE o.id_vaga = NEW.id_vaga
                AND o.data_hora_entrada < COALESCE(NEW.data_hora_saida, '9999-12-31')
                AND COALESCE(o.data_hora_saida, '9999-12-31') > NEW.data_hora_entrada) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN01: vaga ja ocupada neste periodo.';
  END IF;

  -- RN03: o veículo não pode estar em duas vagas ao mesmo tempo
  IF EXISTS (SELECT 1 FROM ocupacao o
              WHERE o.id_veiculo = NEW.id_veiculo
                AND o.data_hora_entrada < COALESCE(NEW.data_hora_saida, '9999-12-31')
                AND COALESCE(o.data_hora_saida, '9999-12-31') > NEW.data_hora_entrada) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN03: veiculo ja possui ocupacao neste periodo.';
  END IF;
END$$
DELIMITER ;

/* =====================================================================
   PARTE 4 — DADOS FICTÍCIOS
   ===================================================================== */
INSERT INTO bairro (nome) VALUES ('Centro'), ('Jardim das Flores'), ('Vila Nova');

INSERT INTO setor (id_bairro, nome, tarifa_hora, tempo_max_min, hora_abertura, hora_fechamento) VALUES
 (1, 'Centro - Praca da Matriz',       4.00, 120, '08:00', '18:00'),
 (1, 'Centro - Rua do Comercio',       4.00, 120, '08:00', '18:00'),
 (2, 'Jardim - Av. das Palmeiras',     3.00, 180, '08:00', '20:00'),
 (3, 'Vila Nova - Hospital Municipal', 2.50, 240, '07:00', '22:00');

INSERT INTO tipo_veiculo (descricao) VALUES ('Automovel'), ('Motocicleta');

-- ids 1..12 (V203 inativa para manutenção; V104 é vaga de moto)
INSERT INTO vaga (id_setor, id_tipo, codigo, situacao) VALUES
 (1,1,'V101','ATIVA'), (1,1,'V102','ATIVA'), (1,1,'V103','ATIVA'), (1,2,'V104','ATIVA'),
 (2,1,'V201','ATIVA'), (2,1,'V202','ATIVA'), (2,1,'V203','INATIVA'),
 (3,1,'V301','ATIVA'), (3,1,'V302','ATIVA'), (3,1,'V303','ATIVA'),
 (4,1,'V401','ATIVA'), (4,1,'V402','ATIVA');

INSERT INTO usuario (nome, cpf, email) VALUES
 ('Ana Paula Ribeiro',     '11122233301', 'ana.ribeiro@example.com'),
 ('Bruno Henrique Lima',   '11122233302', 'bruno.lima@example.com'),
 ('Carla Mendes Souza',    '11122233303', 'carla.souza@example.com'),
 ('Diego Alves Pereira',   '11122233304', 'diego.pereira@example.com'),
 ('Elaine Cristina Rocha', '11122233305', 'elaine.rocha@example.com'),
 ('Fabio Nogueira Santos', '11122233306', 'fabio.santos@example.com');

INSERT INTO veiculo (id_usuario, id_tipo, placa, modelo) VALUES
 (1,1,'FRT2A41','Fiat Argo'),       (2,1,'GHB7C19','VW Polo'),
 (3,1,'KLM3D58','Chevrolet Onix'),  (4,1,'BRA2E19','Hyundai HB20'),
 (5,1,'QWE5F07','Toyota Corolla'),  (6,1,'RST8G32','Renault Kwid'),
 (1,1,'JKL1H64','Fiat Strada'),     (3,2,'MTC4J90','Honda CG 160');

-- Semana simulada de 19/10 a 24/10/2026, com picos às 8h e às 12h.
-- Toda linha passa pelo trigger (validação real dos dados).
INSERT INTO ocupacao (id_vaga, id_veiculo, data_hora_entrada, data_hora_limite, data_hora_saida) VALUES
 -- segunda 19/10
 (1, 1,'2026-10-19 08:10','2026-10-19 10:10','2026-10-19 09:55'),
 (5, 2,'2026-10-19 09:05','2026-10-19 10:05','2026-10-19 10:00'),
 (8, 3,'2026-10-19 12:05','2026-10-19 13:35','2026-10-19 13:30'),
 (2, 4,'2026-10-19 12:20','2026-10-19 13:20','2026-10-19 13:15'),
 (11,5,'2026-10-19 12:40','2026-10-19 14:40','2026-10-19 14:30'),
 (9, 6,'2026-10-19 17:10','2026-10-19 18:10','2026-10-19 18:05'),
 -- terça 20/10
 (2, 2,'2026-10-20 08:20','2026-10-20 10:20','2026-10-20 10:15'),
 (11,7,'2026-10-20 08:45','2026-10-20 12:45','2026-10-20 12:30'),
 (1, 1,'2026-10-20 12:00','2026-10-20 13:00','2026-10-20 12:58'),
 (6, 3,'2026-10-20 12:15','2026-10-20 13:15','2026-10-20 13:20'),  -- saiu 5 min após o limite
 (4, 8,'2026-10-20 12:30','2026-10-20 13:00','2026-10-20 12:55'),
 (10,4,'2026-10-20 18:30','2026-10-20 19:30','2026-10-20 19:20'),
 -- quarta 21/10
 (3, 5,'2026-10-21 08:05','2026-10-21 10:05','2026-10-21 10:00'),
 (5, 6,'2026-10-21 11:50','2026-10-21 13:20','2026-10-21 13:10'),
 (8, 1,'2026-10-21 12:10','2026-10-21 14:10','2026-10-21 13:50'),
 (1, 2,'2026-10-21 12:25','2026-10-21 13:25','2026-10-21 13:20'),
 (12,3,'2026-10-21 13:05','2026-10-21 16:05','2026-10-21 15:40'),
 (11,7,'2026-10-21 17:30','2026-10-21 18:30','2026-10-21 18:20'),
 -- quinta 22/10
 (6, 4,'2026-10-22 08:15','2026-10-22 09:15','2026-10-22 09:10'),
 (9, 5,'2026-10-22 09:30','2026-10-22 11:30','2026-10-22 11:20'),
 (2, 6,'2026-10-22 12:05','2026-10-22 13:05','2026-10-22 13:00'),
 (3, 7,'2026-10-22 12:35','2026-10-22 14:05','2026-10-22 14:00'),
 (4, 8,'2026-10-22 12:50','2026-10-22 13:50','2026-10-22 13:40'),
 (11,1,'2026-10-22 19:00','2026-10-22 21:00','2026-10-22 20:45'),
 -- sexta 23/10
 (1, 3,'2026-10-23 08:00','2026-10-23 10:00','2026-10-23 09:50'),
 (5, 4,'2026-10-23 12:00','2026-10-23 14:00','2026-10-23 13:45'),
 (10,5,'2026-10-23 12:15','2026-10-23 13:15','2026-10-23 13:30'),  -- saiu 15 min após o limite
 (6, 2,'2026-10-23 12:45','2026-10-23 13:45','2026-10-23 13:40'),
 (2, 6,'2026-10-23 17:05','2026-10-23 18:05','2026-10-23 17:55'),
 (11,7,'2026-10-23 18:10','2026-10-23 20:10','2026-10-23 19:50'),
 -- sábado 24/10
 (1, 1,'2026-10-24 09:10','2026-10-24 10:40','2026-10-24 10:35'),
 (8, 2,'2026-10-24 10:20','2026-10-24 12:20','2026-10-24 12:00'),
 (2, 3,'2026-10-24 11:30','2026-10-24 12:30','2026-10-24 12:25'),
 (12,4,'2026-10-24 12:10','2026-10-24 13:10','2026-10-24 13:00'),
 (3, 5,'2026-10-24 12:30','2026-10-24 13:30','2026-10-24 13:25'),
 (9, 6,'2026-10-24 13:00','2026-10-24 15:00','2026-10-24 14:50'),
 -- segunda 26/10 ("agora"): veículos ainda estacionados (saída NULL)
 (1, 1,'2026-10-26 12:10','2026-10-26 14:10',NULL),
 (5, 2,'2026-10-26 12:20','2026-10-26 13:20',NULL),
 (8, 3,'2026-10-26 12:30','2026-10-26 14:30',NULL);

-- Um pagamento para cada ocupação: valor = tarifa do setor x tempo pago
INSERT INTO pagamento (id_ocupacao, valor, forma_pagamento, data_hora_pagamento)
SELECT o.id_ocupacao,
       ROUND(s.tarifa_hora * TIMESTAMPDIFF(MINUTE, o.data_hora_entrada, o.data_hora_limite) / 60, 2),
       ELT(MOD(o.id_ocupacao, 3) + 1, 'PIX', 'CARTAO', 'APLICATIVO'),
       o.data_hora_entrada
  FROM ocupacao o
  JOIN vaga  v ON v.id_vaga  = o.id_vaga
  JOIN setor s ON s.id_setor = v.id_setor;

-- Conferência rápida (esperado: 3, 4, 2, 12, 6, 8, 39, 39)
SELECT (SELECT COUNT(*) FROM bairro) bairros, (SELECT COUNT(*) FROM setor) setores,
       (SELECT COUNT(*) FROM tipo_veiculo) tipos, (SELECT COUNT(*) FROM vaga) vagas,
       (SELECT COUNT(*) FROM usuario) usuarios, (SELECT COUNT(*) FROM veiculo) veiculos,
       (SELECT COUNT(*) FROM ocupacao) ocupacoes, (SELECT COUNT(*) FROM pagamento) pagamentos;

/* =====================================================================
   PARTE 5 — MANUTENÇÃO: INSERT, UPDATE, DELETE        [CONEXÃO: root]
   ===================================================================== */
-- INSERT: um novo veículo cadastrado pelo usuário 2
INSERT INTO veiculo (id_usuario, id_tipo, placa, modelo) VALUES (2, 1, 'TST1A23', 'Fiat Mobi');
SELECT * FROM veiculo WHERE placa = 'TST1A23';
-- UPDATE: a placa estava certa, mas o modelo foi digitado errado
UPDATE veiculo SET modelo = 'Fiat Mobi Like' WHERE placa = 'TST1A23';
-- UPDATE: a vaga V303 entra em manutenção e depois volta a funcionar
UPDATE vaga SET situacao = 'INATIVA' WHERE codigo = 'V303';
UPDATE vaga SET situacao = 'ATIVA'   WHERE codigo = 'V303';
-- DELETE: o veículo foi descadastrado (não tem ocupações, então a exclusão é permitida)
DELETE FROM veiculo WHERE placa = 'TST1A23';
SELECT * FROM veiculo WHERE placa = 'TST1A23';   -- esperado: 0 linhas

/* =====================================================================
   PARTE 6 — CONSULTAS PARA A PREFEITURA
   ===================================================================== */
-- Q1. Em quais faixas horárias há mais entradas? (pergunta central)
SELECT t.hora AS faixa_horaria, COUNT(*) AS entradas,
       CASE WHEN t.hora < 12 THEN 'Manha' WHEN t.hora < 18 THEN 'Tarde' ELSE 'Noite' END AS turno
  FROM (SELECT HOUR(o.data_hora_entrada) AS hora FROM ocupacao o) t
 GROUP BY t.hora
 ORDER BY entradas DESC, t.hora;

-- Q2. Quais bairros têm mais ocupação?
SELECT b.nome AS bairro, COUNT(o.id_ocupacao) AS ocupacoes,
       SUM(TIMESTAMPDIFF(MINUTE, o.data_hora_entrada, o.data_hora_saida)) AS minutos_ocupados
  FROM bairro b
  JOIN setor s    ON s.id_bairro = b.id_bairro
  JOIN vaga v     ON v.id_setor  = s.id_setor
  JOIN ocupacao o ON o.id_vaga   = v.id_vaga
 GROUP BY b.id_bairro, b.nome
 ORDER BY ocupacoes DESC;

-- Q3. Quantas vagas existem em cada setor?
SELECT s.nome AS setor, COUNT(v.id_vaga) AS total_vagas,
       SUM(CASE WHEN v.situacao = 'ATIVA' THEN 1 ELSE 0 END) AS vagas_ativas
  FROM setor s LEFT JOIN vaga v ON v.id_setor = s.id_setor
 GROUP BY s.id_setor, s.nome
 ORDER BY s.id_setor;

-- Q4. Quantas vagas estão livres agora, por setor? (subquery NOT EXISTS)
SELECT s.nome AS setor, COUNT(*) AS vagas_livres
  FROM vaga v JOIN setor s ON s.id_setor = v.id_setor
 WHERE v.situacao = 'ATIVA'
   AND NOT EXISTS (SELECT 1 FROM ocupacao o
                    WHERE o.id_vaga = v.id_vaga AND o.data_hora_saida IS NULL)
 GROUP BY s.id_setor, s.nome
 ORDER BY s.id_setor;

-- Q5. Qual é a permanência média, mínima e máxima por setor? (só ocupações encerradas)
SELECT s.nome AS setor,
       ROUND(AVG(TIMESTAMPDIFF(MINUTE, o.data_hora_entrada, o.data_hora_saida)), 1) AS media_min,
       MIN(TIMESTAMPDIFF(MINUTE, o.data_hora_entrada, o.data_hora_saida)) AS minimo_min,
       MAX(TIMESTAMPDIFF(MINUTE, o.data_hora_entrada, o.data_hora_saida)) AS maximo_min
  FROM ocupacao o JOIN vaga v ON v.id_vaga = o.id_vaga JOIN setor s ON s.id_setor = v.id_setor
 WHERE o.data_hora_saida IS NOT NULL
 GROUP BY s.id_setor, s.nome
 ORDER BY media_min DESC;

-- Q6. Quantas ocupações houve por dia?
SELECT DATE(o.data_hora_entrada) AS dia, DAYNAME(o.data_hora_entrada) AS dia_semana,
       COUNT(*) AS ocupacoes
  FROM ocupacao o
 GROUP BY dia, dia_semana
 ORDER BY dia;

-- Q7. Qual foi o faturamento por dia e por turno?
SELECT DATE(p.data_hora_pagamento) AS dia,
       CASE WHEN HOUR(p.data_hora_pagamento) < 12 THEN 'Manha'
            WHEN HOUR(p.data_hora_pagamento) < 18 THEN 'Tarde' ELSE 'Noite' END AS turno,
       COUNT(*) AS pagamentos, SUM(p.valor) AS faturamento
  FROM pagamento p
 WHERE p.data_hora_pagamento >= '2026-10-19' AND p.data_hora_pagamento < '2026-10-25'
 GROUP BY dia, turno
 ORDER BY dia, FIELD(turno, 'Manha', 'Tarde', 'Noite');

-- Q8. Quais veículos usaram o estacionamento, quantas vezes e quanto pagaram?
SELECT ve.placa, ve.modelo, u.nome AS proprietario, COUNT(o.id_ocupacao) AS usos,
       MAX(o.data_hora_entrada) AS ultimo_uso, SUM(p.valor) AS total_pago
  FROM veiculo ve
  JOIN usuario u        ON u.id_usuario  = ve.id_usuario
  JOIN ocupacao o       ON o.id_veiculo  = ve.id_veiculo
  LEFT JOIN pagamento p ON p.id_ocupacao = o.id_ocupacao
 GROUP BY ve.id_veiculo, ve.placa, ve.modelo, u.nome
 ORDER BY usos DESC, ve.placa;

-- Q9. Quais setores têm alta utilização (8 ou mais ocupações)? (HAVING)
SELECT s.nome AS setor, COUNT(*) AS ocupacoes
  FROM ocupacao o JOIN vaga v ON v.id_vaga = o.id_vaga JOIN setor s ON s.id_setor = v.id_setor
 GROUP BY s.id_setor, s.nome
HAVING COUNT(*) >= 8
 ORDER BY ocupacoes DESC;

-- Q10. Qual foi a taxa percentual de ocupação por setor na semana de 19 a 24/10?
-- taxa = minutos ocupados / (vagas ativas x minutos de funcionamento por dia x 6 dias)
SELECT s.nome AS setor, a.vagas_ativas,
       COALESCE(u.min_ocupados, 0) AS minutos_ocupados,
       ROUND(100 * COALESCE(u.min_ocupados, 0) /
             (a.vagas_ativas * TIME_TO_SEC(TIMEDIFF(s.hora_fechamento, s.hora_abertura)) / 60 * 6), 1)
             AS taxa_ocupacao_pct
  FROM setor s
  JOIN (SELECT id_setor, COUNT(*) AS vagas_ativas FROM vaga
         WHERE situacao = 'ATIVA' GROUP BY id_setor) a ON a.id_setor = s.id_setor
  LEFT JOIN (SELECT v.id_setor,
                    SUM(TIMESTAMPDIFF(MINUTE, o.data_hora_entrada, o.data_hora_saida)) AS min_ocupados
               FROM ocupacao o JOIN vaga v ON v.id_vaga = o.id_vaga
              WHERE o.data_hora_saida IS NOT NULL
                AND o.data_hora_entrada >= '2026-10-19' AND o.data_hora_entrada < '2026-10-25'
              GROUP BY v.id_setor) u ON u.id_setor = s.id_setor
 ORDER BY taxa_ocupacao_pct DESC;

-- Q11 (fiscalização). Quais veículos estão estacionados com o tempo pago vencido?
SET @agora = '2026-10-26 13:30:00';   -- "agora" simulado para resultados reproduzíveis
SELECT ve.placa, va.codigo AS vaga, o.data_hora_limite,
       TIMESTAMPDIFF(MINUTE, o.data_hora_limite, @agora) AS minutos_vencidos
  FROM ocupacao o JOIN veiculo ve ON ve.id_veiculo = o.id_veiculo JOIN vaga va ON va.id_vaga = o.id_vaga
 WHERE o.data_hora_saida IS NULL AND o.data_hora_limite < @agora;

/* =====================================================================
   PARTE 7 — STORED PROCEDURES
   O sql_mode estrito é fixado aqui porque a procedure guarda o modo
   ativo no momento da criação. É ele que faz um valor inválido de ENUM
   gerar erro.
   ===================================================================== */
SET SESSION sql_mode = 'STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION,ONLY_FULL_GROUP_BY';

DELIMITER $$

-- P1 (consulta): situação de cada vaga. p_id_setor NULL = todos os setores.
CREATE PROCEDURE sp_consultar_disponibilidade (IN p_id_setor INT UNSIGNED)
BEGIN
  SELECT s.nome AS setor, v.codigo AS vaga, t.descricao AS tipo,
         CASE WHEN v.situacao = 'INATIVA' THEN 'INATIVA'
              WHEN EXISTS (SELECT 1 FROM ocupacao o
                            WHERE o.id_vaga = v.id_vaga AND o.data_hora_saida IS NULL)
                   THEN 'OCUPADA'
              ELSE 'LIVRE' END AS status
    FROM vaga v
    JOIN setor s        ON s.id_setor = v.id_setor
    JOIN tipo_veiculo t ON t.id_tipo  = v.id_tipo
   WHERE p_id_setor IS NULL OR v.id_setor = p_id_setor
   ORDER BY s.id_setor, v.codigo;
END$$

-- P2 (consulta): demanda por faixa horária num período (setor opcional)
CREATE PROCEDURE sp_relatorio_demanda_horaria (IN p_data_ini DATE, IN p_data_fim DATE,
                                               IN p_id_setor INT UNSIGNED)
BEGIN
  IF p_data_ini IS NULL OR p_data_fim IS NULL OR p_data_fim < p_data_ini THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Periodo invalido.';
  END IF;
  SELECT HOUR(o.data_hora_entrada) AS faixa_horaria,
         COUNT(*) AS entradas,
         ROUND(AVG(TIMESTAMPDIFF(MINUTE, o.data_hora_entrada,
                   COALESCE(o.data_hora_saida, o.data_hora_limite))), 1) AS permanencia_media_min,
         COALESCE(SUM(p.valor), 0) AS faturamento
    FROM ocupacao o
    JOIN vaga v           ON v.id_vaga     = o.id_vaga
    LEFT JOIN pagamento p ON p.id_ocupacao = o.id_ocupacao
   WHERE o.data_hora_entrada >= p_data_ini
     AND o.data_hora_entrada <  p_data_fim + INTERVAL 1 DAY
     AND (p_id_setor IS NULL OR v.id_setor = p_id_setor)
   GROUP BY faixa_horaria
   ORDER BY entradas DESC, faixa_horaria;
END$$

-- P3 (alteração transacional): grava a OCUPAÇÃO e o PAGAMENTO juntos.
-- Se qualquer passo falhar, o handler faz ROLLBACK e repassa o erro.
CREATE PROCEDURE sp_registrar_ocupacao (
  IN  p_id_vaga     INT UNSIGNED,
  IN  p_placa       CHAR(7),
  IN  p_entrada     DATETIME,
  IN  p_minutos     INT,
  IN  p_forma       VARCHAR(20),
  OUT p_id_ocupacao INT UNSIGNED)
BEGIN
  DECLARE v_id_veiculo INT UNSIGNED DEFAULT NULL;
  DECLARE v_tarifa     DECIMAL(6,2) DEFAULT NULL;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    SET p_id_ocupacao = NULL;
    RESIGNAL;
  END;

  IF p_minutos IS NULL OR p_minutos <= 0 OR MOD(p_minutos, 30) <> 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tempo deve ser multiplo de 30 minutos.';
  END IF;
  IF p_entrada IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Data/hora de entrada obrigatoria.';
  END IF;

  START TRANSACTION;

  -- FOR UPDATE bloqueia a linha da vaga: duas sessões não ocupam a mesma vaga ao mesmo tempo
  SELECT s.tarifa_hora INTO v_tarifa
    FROM vaga v JOIN setor s ON s.id_setor = v.id_setor
   WHERE v.id_vaga = p_id_vaga
     FOR UPDATE;
  IF v_tarifa IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vaga inexistente.';
  END IF;

  SELECT id_veiculo INTO v_id_veiculo FROM veiculo WHERE placa = p_placa;
  IF v_id_veiculo IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Placa nao cadastrada.';
  END IF;

  -- 1ª alteração: tabela ocupacao (o trigger valida RN01, RN03, RN05 a RN08)
  INSERT INTO ocupacao (id_vaga, id_veiculo, data_hora_entrada, data_hora_limite)
  VALUES (p_id_vaga, v_id_veiculo, p_entrada, p_entrada + INTERVAL p_minutos MINUTE);
  SET p_id_ocupacao = LAST_INSERT_ID();

  -- 2ª alteração: tabela pagamento (uma forma inválida falha aqui, depois da 1ª alteração)
  INSERT INTO pagamento (id_ocupacao, valor, forma_pagamento, data_hora_pagamento)
  VALUES (p_id_ocupacao, ROUND(v_tarifa * p_minutos / 60, 2), p_forma, p_entrada);

  COMMIT;
END$$

-- P4 (alteração): registra a saída de um veículo
CREATE PROCEDURE sp_registrar_saida (IN p_id_ocupacao INT UNSIGNED, IN p_saida DATETIME)
BEGIN
  UPDATE ocupacao SET data_hora_saida = p_saida
   WHERE id_ocupacao = p_id_ocupacao AND data_hora_saida IS NULL;
  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ocupacao inexistente ou ja encerrada.';
  END IF;
END$$

DELIMITER ;

-- Chamadas de consulta (esperado em P2: a faixa das 12h no topo, com 16 entradas)
CALL sp_consultar_disponibilidade(NULL);
CALL sp_consultar_disponibilidade(1);
CALL sp_relatorio_demanda_horaria('2026-10-19', '2026-10-24', NULL);

/* =====================================================================
   PARTE 8 — TRANSAÇÕES: COMMIT e ROLLBACK         [CONEXÃO: root]
   ===================================================================== */
-- 8.1 ANTES (anote o total e o último id de cada tabela)
SELECT COUNT(*) AS total_ocupacoes, MAX(id_ocupacao) AS ultimo_id FROM ocupacao;
SELECT COUNT(*) AS total_pagamentos, MAX(id_pagamento) AS ultimo_id FROM pagamento;

-- 8.2 SUCESSO -> COMMIT: veículo BRA2E19 na vaga V102 (id 2), 60 min, PIX
CALL sp_registrar_ocupacao(2, 'BRA2E19', '2026-10-26 14:00:00', 60, 'PIX', @id_ok);
SELECT @id_ok AS id_gerado;
SELECT o.*, p.valor, p.forma_pagamento
  FROM ocupacao o JOIN pagamento p ON p.id_ocupacao = o.id_ocupacao
 WHERE o.id_ocupacao = @id_ok;                 -- esperado: 1 linha, valor 4.00

-- 8.3 FALHA DEPOIS DA 1ª ALTERAÇÃO -> ROLLBACK
-- A ocupação é inserida. Depois, o pagamento falha porque 'CHEQUE' não
-- pertence ao ENUM (erro 1265 em modo estrito). O handler desfaz tudo.
-- Execute esta linha isoladamente: ela DEVE gerar erro.
-- CALL sp_registrar_ocupacao(3, 'QWE5F07', '2026-10-26 14:00:00', 60, 'CHEQUE', @id_falha);

-- 8.4 DEPOIS: a contagem deve ter subido só 1 (pelo teste 8.2), e não existe
-- nenhuma ocupação aberta na vaga 3 para QWE5F07
SELECT COUNT(*) AS total_ocupacoes, MAX(id_ocupacao) AS ultimo_id FROM ocupacao;
SELECT COUNT(*) AS total_pagamentos FROM pagamento;
SELECT * FROM ocupacao WHERE id_vaga = 3 AND data_hora_saida IS NULL;   -- esperado: 0 linhas
-- Observação: o id consumido pela tentativa desfeita não é reutilizado
-- (lacuna no AUTO_INCREMENT). Esse comportamento do InnoDB é normal.

/* =====================================================================
   PARTE 9 — TESTES QUE DEVEM GERAR ERRO   [CONEXÃO: root]
   Execute um de cada vez e registre a mensagem.
   ===================================================================== */
-- E1 Integridade referencial: vaga 999 não existe -> mensagem do trigger "Vaga inexistente."
--    (o trigger BEFORE roda antes da checagem da FK)
-- INSERT INTO ocupacao (id_vaga,id_veiculo,data_hora_entrada,data_hora_limite) VALUES (999,1,'2026-10-27 09:00','2026-10-27 10:00');
-- E1b FK pura (sem trigger): pagamento para uma ocupação inexistente -> ERROR 1452
-- INSERT INTO pagamento (id_ocupacao,valor,forma_pagamento,data_hora_pagamento) VALUES (9999,4.00,'PIX','2026-10-27 09:00');
-- E2 Exclusão de registro vinculado (RESTRICT) -> ERROR 1451
-- DELETE FROM vaga WHERE id_vaga = 1;
-- E3 RN01 vaga ocupada (V101 está ocupada desde 12:10)
-- CALL sp_registrar_ocupacao(1, 'RST8G32', '2026-10-26 13:00:00', 60, 'PIX', @x);
-- E4 RN03 veículo já estacionado (FRT2A41 está na V101)
-- CALL sp_registrar_ocupacao(3, 'FRT2A41', '2026-10-26 13:00:00', 60, 'PIX', @x);
-- E5 RN05 vaga inativa (V203 = id 7)
-- CALL sp_registrar_ocupacao(7, 'RST8G32', '2026-10-26 13:00:00', 60, 'PIX', @x);
-- E6 RN06 tempo acima do máximo (setor 1 = 120 min)
-- CALL sp_registrar_ocupacao(3, 'RST8G32', '2026-10-26 09:00:00', 150, 'PIX', @x);
-- E7 RN07 fora do horário (setor 1 fecha às 18h)
-- CALL sp_registrar_ocupacao(3, 'RST8G32', '2026-10-26 19:00:00', 60, 'PIX', @x);
-- E8 RN08 moto em vaga de automóvel
-- CALL sp_registrar_ocupacao(3, 'MTC4J90', '2026-10-26 09:00:00', 60, 'PIX', @x);
-- E9 RN02 saída antes da entrada -> ERROR 3819 (CHECK violada)
-- UPDATE ocupacao SET data_hora_saida = '2026-10-19 08:00' WHERE id_ocupacao = 1;
-- E10 placa não cadastrada
-- CALL sp_registrar_ocupacao(3, 'ZZZ9Z99', '2026-10-26 09:00:00', 60, 'PIX', @x);

/* =====================================================================
   PARTE 10 — ÍNDICE com EXPLAIN antes/depois     [CONEXÃO: root]
   Consulta escolhida: demanda horária de um dia específico.
   As FKs já criam índices em id_vaga e id_veiculo; faltava um índice
   na data/hora de entrada, que é o filtro das análises de demanda.
   ===================================================================== */
ANALYZE TABLE ocupacao;
-- ANTES: esperado type = ALL, key = NULL (varredura completa)
EXPLAIN SELECT HOUR(data_hora_entrada) AS hora, COUNT(*) AS entradas
          FROM ocupacao
         WHERE data_hora_entrada >= '2026-10-24 00:00:00'
           AND data_hora_entrada <  '2026-10-25 00:00:00'
         GROUP BY hora;

CREATE INDEX idx_ocupacao_entrada ON ocupacao (data_hora_entrada);
ANALYZE TABLE ocupacao;

-- DEPOIS: esperado type = range, key = idx_ocupacao_entrada, Extra com "Using index"
EXPLAIN SELECT HOUR(data_hora_entrada) AS hora, COUNT(*) AS entradas
          FROM ocupacao
         WHERE data_hora_entrada >= '2026-10-24 00:00:00'
           AND data_hora_entrada <  '2026-10-25 00:00:00'
         GROUP BY hora;
SHOW INDEX FROM ocupacao;

/* =====================================================================
   PARTE 11 — USUÁRIOS E PERMISSÕES (administrativo)  [CONEXÃO: root]
   Senhas fictícias de laboratório: troque em ambiente real.
   ===================================================================== */
DROP USER IF EXISTS 'adm_estacionamento'@'localhost',
                    'op_estacionamento'@'localhost',
                    'gestor_consulta'@'localhost';

CREATE USER 'adm_estacionamento'@'localhost' IDENTIFIED BY 'ALTERE_ESTA_SENHA_ADMIN';
CREATE USER 'op_estacionamento'@'localhost'  IDENTIFIED BY 'ALTERE_ESTA_SENHA_OPERACIONAL';
CREATE USER 'gestor_consulta'@'localhost'    IDENTIFIED BY 'ALTERE_ESTA_SENHA_GESTOR';

-- Administrador: controle total, mas SOMENTE deste banco (sem privilégios globais)
GRANT ALL PRIVILEGES ON estacionamento_rotativo.* TO 'adm_estacionamento'@'localhost';

-- Operador (atendente/aplicativo): lê o cadastro, registra ocupações e
-- pagamentos, mas não exclui nada e não altera tarifas
GRANT SELECT ON estacionamento_rotativo.bairro       TO 'op_estacionamento'@'localhost';
GRANT SELECT ON estacionamento_rotativo.setor        TO 'op_estacionamento'@'localhost';
GRANT SELECT ON estacionamento_rotativo.tipo_veiculo TO 'op_estacionamento'@'localhost';
GRANT SELECT ON estacionamento_rotativo.vaga         TO 'op_estacionamento'@'localhost';
GRANT SELECT ON estacionamento_rotativo.veiculo      TO 'op_estacionamento'@'localhost';
GRANT SELECT, INSERT, UPDATE ON estacionamento_rotativo.ocupacao  TO 'op_estacionamento'@'localhost';
GRANT SELECT, INSERT         ON estacionamento_rotativo.pagamento TO 'op_estacionamento'@'localhost';
GRANT EXECUTE ON PROCEDURE estacionamento_rotativo.sp_registrar_ocupacao        TO 'op_estacionamento'@'localhost';
GRANT EXECUTE ON PROCEDURE estacionamento_rotativo.sp_registrar_saida           TO 'op_estacionamento'@'localhost';
GRANT EXECUTE ON PROCEDURE estacionamento_rotativo.sp_consultar_disponibilidade TO 'op_estacionamento'@'localhost';

-- Gestor da prefeitura: somente leitura e relatório
GRANT SELECT ON estacionamento_rotativo.* TO 'gestor_consulta'@'localhost';
GRANT EXECUTE ON PROCEDURE estacionamento_rotativo.sp_relatorio_demanda_horaria TO 'gestor_consulta'@'localhost';

SHOW GRANTS FOR 'op_estacionamento'@'localhost';
SHOW GRANTS FOR 'gestor_consulta'@'localhost';

/* ---------------------------------------------------------------------
   11.1 TESTES NA CONEXÃO DO OPERADOR   [CONEXÃO: op_estacionamento]
   Crie no Workbench uma conexão com usuário op_estacionamento.
   ---------------------------------------------------------------------
USE estacionamento_rotativo;
SELECT CURRENT_USER();                         -- confirma o usuário
SELECT codigo, situacao FROM vaga;             -- PERMITIDO: lista as 12 vagas
CALL sp_consultar_disponibilidade(NULL);       -- PERMITIDO
DELETE FROM pagamento WHERE id_pagamento = 1;  -- NEGADO: ERROR 1142 (DELETE command denied)
UPDATE setor SET tarifa_hora = 1.00;           -- NEGADO: ERROR 1142 (UPDATE command denied)
--------------------------------------------------------------------- */

-- 11.2 REVOKE                                    [CONEXÃO: root]
REVOKE SELECT ON estacionamento_rotativo.vaga FROM 'op_estacionamento'@'localhost';
SHOW GRANTS FOR 'op_estacionamento'@'localhost';

/* 11.3 RETESTE                                  [CONEXÃO: op_estacionamento]
SELECT codigo, situacao FROM vaga;   -- agora NEGADO: ERROR 1142 (SELECT command denied ... table 'vaga')
*/

-- 11.4 (opcional) Restaurar o acesso             [CONEXÃO: root]
-- GRANT SELECT ON estacionamento_rotativo.vaga TO 'op_estacionamento'@'localhost';

/* =====================================================================
   PARTE 12 — VALIDAÇÃO FINAL                     [CONEXÃO: root]
   ===================================================================== */
SHOW TABLES;
SELECT TABLE_NAME, ENGINE FROM information_schema.TABLES
 WHERE TABLE_SCHEMA = 'estacionamento_rotativo';
SELECT TABLE_NAME, CONSTRAINT_NAME, REFERENCED_TABLE_NAME
  FROM information_schema.KEY_COLUMN_USAGE
 WHERE TABLE_SCHEMA = 'estacionamento_rotativo' AND REFERENCED_TABLE_NAME IS NOT NULL;
SELECT ROUTINE_NAME, ROUTINE_TYPE FROM information_schema.ROUTINES
 WHERE ROUTINE_SCHEMA = 'estacionamento_rotativo';
SHOW TRIGGERS FROM estacionamento_rotativo;
-- Toda ocupação tem pagamento? (esperado: 0)
SELECT COUNT(*) AS ocupacoes_sem_pagamento FROM ocupacao o
 WHERE NOT EXISTS (SELECT 1 FROM pagamento p WHERE p.id_ocupacao = o.id_ocupacao);
/* FIM DO SCRIPT */