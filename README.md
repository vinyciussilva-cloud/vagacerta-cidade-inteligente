# 🚗 VagaCerta — Estacionamento Rotativo Municipal

\<p align="center">   \<strong>TRANSPORTSOLUTION\</strong>\<br>   Sistema de gerenciamento de estacionamento rotativo municipal \</p>

\<p align="center">   \<img src="[https://img.shields.io/badge/Projeto-Cidade%20Inteligente-16A34A?style=for-the-badge](https://img.shields.io/badge/Projeto-Cidade%20Inteligente-16A34A?style=for-the-badge)" alt="Projeto Cidade Inteligente">   \<img src="[https://img.shields.io/badge/Database-MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white](https://img.shields.io/badge/Database-MySQL-4479A1?style=for-the-badge\&logo=mysql\&logoColor=white)" alt="MySQL">   \<img src="[https://img.shields.io/badge/Language-SQL-00758F?style=for-the-badge](https://img.shields.io/badge/Language-SQL-00758F?style=for-the-badge)" alt="SQL">   \<img src="[https://img.shields.io/badge/Institution-SENAI--SP-005CA9?style=for-the-badge](https://img.shields.io/badge/Institution-SENAI--SP-005CA9?style=for-the-badge)" alt="SENAI-SP"> \</p>

---

## 📌 Sobre o projeto

O **VagaCerta** é um projeto acadêmico de banco de dados desenvolvido pela equipe **TransportSolution**, no contexto da atividade integradora *Projeto Cidade Inteligente*, do curso Técnico em Desenvolvimento de Sistemas do SENAI-SP.

A solução foi idealizada para auxiliar na gestão do estacionamento rotativo municipal, centralizando informações sobre vagas, setores, bairros, usuários, veículos, períodos de ocupação e pagamentos.

O sistema utiliza um banco de dados relacional desenvolvido em **MySQL**, permitindo organizar informações, preservar a integridade dos registros e produzir consultas que apoiam a administração pública na identificação dos horários de maior demanda.

## 🎯 Objetivo

Desenvolver uma estrutura de banco de dados capaz de:

- Gerenciar vagas e setores de estacionamento rotativo.
- Registrar veículos e seus respectivos proprietários.
- Controlar períodos de entrada, permanência e saída.
- Registrar e consultar pagamentos.
- Identificar os horários de maior movimentação.
- Analisar a utilização das vagas por setor e bairro.
- Garantir integridade, consistência e segurança dos dados.

## 🏙️ Problema abordado

A administração municipal precisa compreender como as vagas de estacionamento rotativo são utilizadas ao longo do dia.

Sem uma estrutura centralizada, torna-se mais difícil identificar os períodos de maior procura, acompanhar a disponibilidade das vagas e analisar a movimentação dos veículos.

O VagaCerta propõe uma solução baseada em banco de dados relacional para organizar essas informações e disponibilizar consultas úteis para a gestão municipal.

**Pergunta central do projeto:**

> Quais são os horários de maior demanda no estacionamento rotativo municipal e como ocorre a utilização das vagas nos diferentes setores da cidade?

## ⚙️ Funcionalidades implementadas

| Funcionalidade         | Descrição                                               |
| ---------------------- | ------------------------------------------------------- |
| Gestão de bairros      | Organização dos bairros atendidos.                      |
| Gestão de setores      | Controle de tarifas, horários e limites de permanência. |
| Cadastro de vagas      | Identificação e controle da situação das vagas.         |
| Cadastro de usuários   | Registro dos usuários do sistema.                       |
| Cadastro de veículos   | Associação de veículos aos respectivos usuários.        |
| Controle de ocupações  | Registro de entrada, permanência e saída.               |
| Gestão de pagamentos   | Registro dos valores e formas de pagamento.             |
| Consultas gerenciais   | Análise de demanda, utilização e faturamento.           |
| Procedures             | Automatização de consultas e operações transacionais.   |
| Controle de permissões | Gerenciamento de usuários e privilégios de acesso.      |

## 🗄️ Estrutura do banco de dados

O banco de dados utiliza o esquema:

`estacionamento_rotativo`

Sua estrutura é composta por oito tabelas relacionadas:

| Tabela         | Responsabilidade                               |
| -------------- | ---------------------------------------------- |
| `bairro`       | Armazenar os bairros cadastrados.              |
| `setor`        | Definir os setores e suas configurações.       |
| `tipo_veiculo` | Classificar os tipos de veículos.              |
| `vaga`         | Registrar as vagas disponíveis no sistema.     |
| `usuario`      | Armazenar os usuários cadastrados.             |
| `veiculo`      | Registrar os veículos associados aos usuários. |
| `ocupacao`     | Controlar os períodos de utilização das vagas. |
| `pagamento`    | Armazenar os pagamentos das ocupações.         |

### Relacionamentos

O modelo relacional utiliza chaves primárias, chaves estrangeiras e restrições para estabelecer os relacionamentos entre as entidades e preservar a integridade referencial.

A tabela `ocupacao` também funciona como estrutura associativa entre vagas e veículos, registrando os períodos de utilização.

## 🧩 Recursos técnicos do MySQL

O projeto contempla os seguintes recursos:

**Modelagem e integridade**

- Chaves primárias (PRIMARY KEY).
- Chaves estrangeiras (FOREIGN KEY).
- Restrições UNIQUE e CHECK.
- Relacionamentos entre tabelas.
- Trigger para validação de ocupações.
- Mecanismos de integridade referencial.

**Consultas e manipulação**

- SELECT, INSERT, UPDATE e DELETE.
- JOIN e WHERE.
- GROUP BY e HAVING.
- Subconsultas e funções de agregação.
- Consultas gerenciais para análise de demanda.

**Automação e transações**

- Stored Procedures com parâmetros.
- COMMIT e ROLLBACK.
- Tratamento de exceções.
- Controle de concorrência com FOR UPDATE.

**Segurança e desempenho**

- CREATE USER.
- GRANT e REVOKE.
- Controle de privilégios por usuário.
- CREATE INDEX.
- Análise de desempenho utilizando EXPLAIN.

## 📊 Consultas gerenciais

O banco disponibiliza consultas para responder a diferentes necessidades da administração municipal, incluindo:

1. Identificação das faixas horárias com maior número de entradas.
2. Análise da ocupação por bairro.
3. Quantidade de vagas por setor.
4. Identificação das vagas livres.
5. Análise do tempo médio de permanência.
6. Quantidade de ocupações por dia.
7. Faturamento por dia e turno.
8. Histórico de utilização por veículo.
9. Identificação dos setores com maior utilização.
10. Cálculo percentual da taxa de ocupação.
11. Identificação de veículos com tempo pago vencido.

## 🛠️ Tecnologias e ferramentas

- **MySQL:** gerenciamento do banco de dados relacional.
- **SQL:** criação, manipulação e consulta de dados.
- **MySQL Workbench:** ambiente de desenvolvimento e execução.
- **Microsoft Excel:** planejamento e organização das atividades.
- **Draw\.io:** ferramenta de apoio à modelagem, quando utilizada.
- **PDF:** documentação técnica e apresentação acadêmica.

## 📁 Organização do repositório

```text
vagacerta-cidade-inteligente/
│
├── README.md
├── .gitignore
│
├── database/
│   ├── Cidade_Inteligente.sql
│   └── README.md
│
├── docs/
│   ├── README.md
│   ├── Relatorio_Cidade_Inteligente.pdf
│   ├── Relato_Individual.pdf
│   │
│   ├── modelagem/
│   │   ├── DER.png
│   │   └── Dicionario_de_Dados.pdf
│   │
│   └── evidencias/
│       ├── consultas/
│       ├── procedures/
│       ├── transacoes/
│       ├── permissoes/
│       └── indices/
│
├── planning/
│   ├── Planejamento_5W2H.xlsx
│   ├── Cronograma_Projeto.xlsx
│   └── README.md
│
└── presentation/
    ├── Apresentacao_Equipe.pdf
    └── README.md
```

## 🚀 Como executar o projeto

### Pré-requisitos

- MySQL Server instalado e configurado.
- MySQL Workbench ou outro cliente compatível.
- Permissões administrativas para criação do banco, procedures e usuários.

### Instalação

**1. Clone o repositório**

```bash
git clone https://github.com/SEU-USUARIO/vagacerta-cidade-inteligente.git
```

**2. Acesse o diretório**

```bash
cd vagacerta-cidade-inteligente
```

**3. Abra o script SQL**

Localize o arquivo:

```text
database/Cidade_Inteligente.sql
```

**4. Execute no MySQL Workbench**

Revise as instruções e execute o script conforme a ordem de execução documentada nos comentários.

**5. Verifique os resultados**

Execute as consultas de conferência e os testes documentados no próprio script.

> **Atenção:** utilize exclusivamente um ambiente de desenvolvimento ou testes. Os testes de falha, permissões e transações devem ser executados nas conexões indicadas no script. Configure credenciais próprias e não utilize senhas publicadas no repositório.

## 📅 Planejamento do projeto

O desenvolvimento foi organizado utilizando ferramentas de planejamento e acompanhamento:

- Planejamento 5W2H.
- Cronograma de atividades.
- Divisão de responsabilidades.
- Desenvolvimento e implementação do banco.
- Testes e validação.
- Documentação e apresentação dos resultados.

## 👥 Equipe — TransportSolution

Projeto desenvolvido colaborativamente pelos seguintes integrantes:

| Integrante                       | Participação               |
| -------------------------------- | -------------------------- |
| Luana de Camargo Benati          | Desenvolvimento do projeto |
| Samilly Matos Barranovan         | Desenvolvimento do projeto |
| Vinycius Lopes Monteiro da Silva | Product Owner (PO)         |
| Vitor Andrade Veiga da Silva     | Desenvolvimento do projeto |

**Product Owner:** Vinycius Lopes Monteiro da Silva.

## 🎓 Informações acadêmicas

| Informação            | Identificação                             |
| --------------------- | ----------------------------------------- |
| Instituição           | SENAI-SP                                  |
| Unidade               | Escola SENAI “A. Jacob Lafer”             |
| Curso                 | Técnico em Desenvolvimento de Sistemas    |
| Componente curricular | Tecnologia da Informação e Banco de Dados |
| Professor             | Paulo Cesar de Camargo                    |
| Projeto               | Cidade Inteligente — Tema 07              |
| Empresa fictícia      | TransportSolution                         |
| Sistema               | VagaCerta                                 |
| Local                 | Santo André — SP                          |
| Ano                   | 2026                                      |

## 📚 Documentação

Os documentos complementares do projeto estão disponíveis no diretório `docs/`.

- Relatório técnico da equipe.
- Relato individual de participação.
- Modelagem do banco de dados.
- Evidências dos testes realizados.

A apresentação em grupo está disponível em `presentation/`, enquanto os materiais de planejamento estão em `planning/`.

## 📌 Considerações finais

O VagaCerta demonstra a aplicação prática dos conceitos de banco de dados relacionais na resolução de problemas urbanos.

Por meio da utilização do MySQL, o projeto busca demonstrar como a organização, a integridade e a análise de dados podem contribuir para uma gestão mais eficiente do estacionamento rotativo municipal.

Mais do que implementar tabelas e consultas, o trabalho representa a aplicação dos conhecimentos de modelagem, programação SQL, transações, segurança e análise de dados em um cenário de Cidade Inteligente.

---

\<p align="center">   \<strong>VAGACERTA\</strong>\<br>   \<sub>Uma solução acadêmica para uma cidade mais inteligente.\</sub>\<br>\<br>   \<strong>TRANSPORTSOLUTION · SENAI-SP · 2026\</strong> \</p>
