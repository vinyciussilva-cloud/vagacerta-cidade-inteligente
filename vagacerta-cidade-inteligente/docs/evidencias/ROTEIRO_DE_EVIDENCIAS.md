# Roteiro de evidências dos testes MySQL

Este diretório organiza as evidências que devem ser capturadas durante a execução real do script no MySQL Workbench. **Nenhuma captura foi criada artificialmente**: os arquivos de imagem devem ser adicionados pela equipe após executar cada teste.

## Padrão de nome
Use PNG com nomes objetivos, por exemplo `01_consulta_demanda.png`, `02_procedure_disponibilidade.png` e `03_explain_com_indice.png`. Em cada captura, deixe visíveis o comando executado e o resultado. Oculte senhas e dados pessoais.

## Registro obrigatório por teste
Para cada evidência, registre: (1) identificação; (2) objetivo/pergunta; (3) comando executado; (4) resultado esperado; (5) resultado observado; (6) conexão/usuário utilizado; (7) nome do arquivo de captura. Não preencha resultado observado antes de executar.

## Lista de captura
- [ ] Consultas: JOIN, WHERE e GROUP BY; registrar pergunta e resultado.
- [ ] Procedures: executar as procedures de consulta e registrar retorno.
- [ ] Transação COMMIT: mostrar estado anterior e posterior confirmado.
- [ ] Transação ROLLBACK: demonstrar falha/estorno e comparar estado anterior e posterior.
- [ ] Integridade referencial: tentar vínculo inválido e registrar rejeição.
- [ ] Regras da trigger: documentar os cenários de erro comentados no SQL (vaga ocupada, veículo simultâneo, vaga inativa, duração, horário, tipo incompatível).
- [ ] Permissões: operação permitida e negada com usuário operacional; repetir após REVOKE.
- [ ] Índice: capturar EXPLAIN antes e depois de criar `idx_ocupacao_entrada`.

## Cuidado com testes destrutivos
Execute os testes em banco descartável/de desenvolvimento. O script contém `DROP DATABASE IF EXISTS`; não o execute em uma base com dados importantes. Siga as marcações `[CONEXÃO: ...]` e os blocos comentados de testes de erro no SQL.
