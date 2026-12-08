# 🚗 VagaCerta — Estacionamento Rotativo Municipal

<p align="center">
  <strong>TRANSPORTSOLUTION</strong><br>
  Sistema de gerenciamento de estacionamento rotativo municipal
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Projeto-Cidade%20Inteligente-16A34A?style=for-the-badge" alt="Projeto Cidade Inteligente">
  <img src="https://img.shields.io/badge/Database-MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white" alt="MySQL">
  <img src="https://img.shields.io/badge/Language-SQL-00758F?style=for-the-badge" alt="SQL">
  <img src="https://img.shields.io/badge/Institution-SENAI--SP-005CA9?style=for-the-badge" alt="SENAI-SP">
</p>

---

## 📌 Sobre o projeto

O **VagaCerta** é um projeto acadêmico de banco de dados desenvolvido pela equipe **TransportSolution**, no contexto da atividade integradora *Projeto Cidade Inteligente*, do SENAI-SP.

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
- Aplicar regras de integridade, transações e permissões de acesso.

## 🏙️ Problema abordado

A administração municipal precisa compreender como as vagas de estacionamento rotativo são utilizadas ao longo do dia. O projeto propõe centralizar os registros para apoiar a análise da demanda e a gestão dos espaços.

**Pergunta central:**

> Quais são os horários de maior demanda no estacionamento rotativo municipal e como ocorre a utilização das vagas nos diferentes setores da cidade?

## ⚙️ Funcionalidades e recursos

O material técnico descreve cadastro e relacionamento de bairros, setores, tipos de veículos, vagas, usuários e veículos, além do controle de ocupações e pagamentos. O script também contempla consultas gerenciais, stored procedures, trigger, transações, permissões e análise de índice.

### Recursos técnicos documentados

- Chaves primárias e estrangeiras.
- Restrições `UNIQUE` e `CHECK`.
- Relacionamentos e integridade referencial.
- Consultas com `SELECT`, `JOIN`, `WHERE` e agregações.
- Stored procedures e trigger.
- Transações com `COMMIT` e `ROLLBACK`.
- Controle de acesso com `CREATE USER`, `GRANT` e `REVOKE`.
- Índice e análise de plano de execução com `EXPLAIN`.

## 🗄️ Estrutura do banco de dados

O esquema utilizado é `estacionamento_rotativo` e, conforme o relatório técnico, possui oito tabelas:

| Tabela | Responsabilidade |
|---|---|
| `bairro` | Armazenar os bairros cadastrados. |
| `setor` | Definir os setores e suas configurações. |
| `tipo_veiculo` | Classificar os tipos de veículos. |
| `vaga` | Registrar as vagas do sistema. |
| `usuario` | Armazenar os usuários cadastrados. |
| `veiculo` | Registrar os veículos associados aos usuários. |
| `ocupacao` | Controlar os períodos de utilização das vagas. |
| `pagamento` | Armazenar os pagamentos das ocupações. |

## 🛠️ Tecnologias e ferramentas

- **MySQL 8.0.16 ou superior:** sistema gerenciador de banco de dados indicado no script.
- **SQL:** definição, manipulação e consulta de dados.
- **MySQL Workbench:** cliente recomendado para executar e inspecionar o script.
- **Microsoft Excel:** planejamento e cronograma.
- **PDF:** documentação técnica e apresentação.

## 📁 Organização do repositório

```text
vagacerta-cidade-inteligente/
├── README.md
├── .gitignore
├── database/
│   ├── Cidade_Inteligente.sql
│   └── README.md
├── docs/
│   ├── README.md
│   ├── Relatorio_Cidade_Inteligente.pdf
│   ├── Relato_Individual.pdf
│   ├── modelagem/
│   │   └── README.md
│   └── evidencias/
│       ├── README.md
│       ├── consultas/
│       ├── procedures/
│       ├── transacoes/
│       ├── permissoes/
│       └── indices/
├── planning/
│   ├── README.md
│   ├── Planejamento_5W2H.xlsx
│   └── Cronograma_Projeto.xlsx
└── presentation/
    ├── README.md
    └── Apresentacao_Equipe.pdf
```

## 🚀 Como executar

### Pré-requisitos

- MySQL Server 8.0.16 ou superior.
- MySQL Workbench ou cliente compatível.
- Conta administrativa para criação do banco, usuários e permissões.

### Passos

1. Clone ou baixe este repositório.
2. Abra `database/Cidade_Inteligente.sql` no MySQL Workbench.
3. Leia os comentários do script e confira a ordem de execução.
4. **Antes de executar**, substitua os valores `ALTERE_ESTA_SENHA_...` nos comandos `CREATE USER` por senhas fortes e exclusivas.
5. Execute a parte principal em uma conexão administrativa, conforme indicado nos comentários.
6. Execute separadamente os blocos identificados para conexões específicas e testes que devem produzir erro.
7. Confira os resultados com as consultas e evidências do projeto.

> **Atenção:** o script contém `DROP DATABASE IF EXISTS` para o banco `estacionamento_rotativo`. Execute somente em ambiente de teste e confirme que não há dados importantes nesse banco. Os dados do projeto são fictícios.

## 📚 Documentação e materiais

- `docs/Relatorio_Cidade_Inteligente.pdf` — relatório técnico da equipe.
- `docs/Relato_Individual.pdf` — relato individual de Vinycius Lopes Monteiro da Silva.
- `planning/Planejamento_5W2H.xlsx` — planejamento pelo método 5W2H.
- `planning/Cronograma_Projeto.xlsx` — cronograma de atividades.
- `presentation/Apresentacao_Equipe.pdf` — apresentação da equipe.

A pasta de modelagem e as pastas de evidências estão preparadas para receber o DER, o dicionário de dados e as capturas reais dos testes. Esses materiais não estavam presentes no arquivo compactado original e, por isso, não foram inventados ou simulados nesta organização.

## 👥 Equipe — TransportSolution

| Integrante | Participação indicada |
|---|---|
| Luana de Camargo Benati | Integrante da equipe |
| Samilly Matos Barranovan | Integrante da equipe |
| Vinycius Lopes Monteiro da Silva | Product Owner (PO) |
| Vitor Andrade Veiga da Silva | Integrante da equipe |

## 🎓 Informações acadêmicas

| Informação | Identificação |
|---|---|
| Instituição | SENAI-SP |
| Unidade | Escola SENAI “A. Jacob Lafer” |
| Curso | Técnico em Desenvolvimento de Sistemas |
| Componente curricular | Tecnologia da Informação e Banco de Dados |
| Professor | Paulo Cesar de Camargo |
| Projeto | Cidade Inteligente — Tema 07: Estacionamento rotativo |
| Empresa fictícia | TransportSolution |
| Sistema | VagaCerta |
| Local | Santo André — SP |
| Ano | 2026 |

## 📌 Considerações finais

O VagaCerta demonstra a aplicação de conceitos de bancos de dados relacionais em um cenário de gestão urbana. O projeto reúne modelagem, implementação SQL, integridade, consultas, transações, segurança e análise de dados para apoiar a gestão do estacionamento rotativo municipal.

---

<p align="center">
  <strong>VAGACERTA</strong><br>
  <sub>Uma solução acadêmica para uma cidade mais inteligente.</sub><br><br>
  <strong>TRANSPORTSOLUTION · SENAI-SP · 2026</strong>
</p>


## 🧭 Modelagem e evidências

O diretório `docs/modelagem/` contém o DER (PNG e SVG) e o dicionário de dados (PDF e Markdown), derivados diretamente da estrutura declarada no script SQL. O diretório `docs/evidencias/` contém um roteiro e uma planilha CSV para registrar os testes. As capturas de tela e os resultados observados devem ser adicionados pela equipe após execução real no MySQL; não foram simulados.
