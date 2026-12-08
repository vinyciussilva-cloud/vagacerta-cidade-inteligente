# Dicionário de Dados — VagaCerta

**Fonte:** definições `CREATE TABLE`, chaves e restrições do arquivo `database/Cidade_Inteligente.sql`.

> Tipos, nulabilidade e regras abaixo refletem o script fornecido. `AI` significa AUTO_INCREMENT; `PK` chave primária; `FK` chave estrangeira.

## Tabela `bairro`

| Campo | Tipo | Regra / significado |
|---|---|---|
| `id_bairro` | `INT UNSIGNED` | PK, AI |
| `nome` | `VARCHAR(60)` | NOT NULL, UNIQUE |

## Tabela `setor`

| Campo | Tipo | Regra / significado |
|---|---|---|
| `id_setor` | `INT UNSIGNED` | PK, AI |
| `id_bairro` | `INT UNSIGNED` | FK → bairro |
| `nome` | `VARCHAR(80)` | NOT NULL, UNIQUE |
| `tarifa_hora` | `DECIMAL(6,2)` | > 0 |
| `tempo_max_min` | `SMALLINT UNSIGNED` | 30–480 |
| `hora_abertura` | `TIME` | NOT NULL |
| `hora_fechamento` | `TIME` | > abertura |

## Tabela `tipo_veiculo`

| Campo | Tipo | Regra / significado |
|---|---|---|
| `id_tipo` | `INT UNSIGNED` | PK, AI |
| `descricao` | `VARCHAR(30)` | NOT NULL, UNIQUE |

## Tabela `vaga`

| Campo | Tipo | Regra / significado |
|---|---|---|
| `id_vaga` | `INT UNSIGNED` | PK, AI |
| `id_setor` | `INT UNSIGNED` | FK → setor |
| `id_tipo` | `INT UNSIGNED` | FK → tipo_veiculo |
| `codigo` | `VARCHAR(10)` | NOT NULL, UNIQUE |
| `situacao` | `ENUM('ATIVA','INATIVA')` | DEFAULT ATIVA |

## Tabela `usuario`

| Campo | Tipo | Regra / significado |
|---|---|---|
| `id_usuario` | `INT UNSIGNED` | PK, AI |
| `nome` | `VARCHAR(100)` | NOT NULL |
| `cpf` | `CHAR(11)` | UNIQUE, 11 dígitos |
| `email` | `VARCHAR(120)` | NOT NULL, UNIQUE |

## Tabela `veiculo`

| Campo | Tipo | Regra / significado |
|---|---|---|
| `id_veiculo` | `INT UNSIGNED` | PK, AI |
| `id_usuario` | `INT UNSIGNED` | FK → usuario |
| `id_tipo` | `INT UNSIGNED` | FK → tipo_veiculo |
| `placa` | `CHAR(7)` | UNIQUE, padrão Mercosul |
| `modelo` | `VARCHAR(50)` | NOT NULL |

## Tabela `ocupacao`

| Campo | Tipo | Regra / significado |
|---|---|---|
| `id_ocupacao` | `INT UNSIGNED` | PK, AI |
| `id_vaga` | `INT UNSIGNED` | FK → vaga |
| `id_veiculo` | `INT UNSIGNED` | FK → veiculo |
| `data_hora_entrada` | `DATETIME` | NOT NULL |
| `data_hora_limite` | `DATETIME` | > entrada |
| `data_hora_saida` | `DATETIME` | NULL permitido |

## Tabela `pagamento`

| Campo | Tipo | Regra / significado |
|---|---|---|
| `id_pagamento` | `INT UNSIGNED` | PK, AI |
| `id_ocupacao` | `INT UNSIGNED` | FK → ocupacao, UNIQUE |
| `valor` | `DECIMAL(8,2)` | > 0 |
| `forma_pagamento` | `ENUM('PIX','CARTAO','APLICATIVO')` | NOT NULL |
| `data_hora_pagamento` | `DATETIME` | NOT NULL |

## Relacionamentos identificados

| Origem | Destino | Cardinalidade | Implementação |
|---|---|---|---|
| `bairro` | `setor` | 1:N | `setor.id_bairro` referencia `bairro.id_bairro` |
| `setor` | `vaga` | 1:N | `vaga.id_setor` referencia `setor.id_setor` |
| `tipo_veiculo` | `vaga` | 1:N | `vaga.id_tipo` referencia `tipo_veiculo.id_tipo` |
| `usuario` | `veiculo` | 1:N | `veiculo.id_usuario` referencia `usuario.id_usuario` |
| `tipo_veiculo` | `veiculo` | 1:N | `veiculo.id_tipo` referencia `tipo_veiculo.id_tipo` |
| `vaga` | `ocupacao` | 1:N | `ocupacao.id_vaga` referencia `vaga.id_vaga` |
| `veiculo` | `ocupacao` | 1:N | `ocupacao.id_veiculo` referencia `veiculo.id_veiculo` |
| `ocupacao` | `pagamento` | 1:0..1 | `pagamento.id_ocupacao` é FK e UNIQUE |

## Regras e observações de modelagem

- As tabelas são criadas com mecanismo `InnoDB`.
- As chaves estrangeiras adotam `ON DELETE RESTRICT` e `ON UPDATE RESTRICT`, preservando o histórico vinculado.
- A tabela `pagamento` possui restrição `UNIQUE` em `id_ocupacao`, limitando a um pagamento por ocupação.
- A tabela `ocupacao` registra o vínculo operacional entre uma vaga e um veículo ao longo de um intervalo de tempo.
- A tarifa, o tempo máximo e o horário de funcionamento são armazenados em `setor`, evitando repetir essas configurações em cada vaga.
- As validações de sobreposição de ocupações, compatibilidade de tipo, situação da vaga, horário e duração são realizadas pelo trigger `trg_ocupacao_bi`.
- O script contém dados fictícios; não utilizar CPFs ou placas como dados reais.
