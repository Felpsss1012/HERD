# Protocolo de Sessão - Sistema de Continuidade

# 13 — Session Protocol (SESSION PROTOCOL)

> **Norma permanente de execução e continuidade entre sessões e agentes de IA.**

## Ciclo Obrigatório de Execução

### 1. Recuperação de Contexto
- Consultar `AGENTS.md` e `docs/12_PROJECT_STATE.md` ao iniciar nova sessão.
- Identificar execução em andamento ou última execução concluída.
- Verificar estado do Git e alterações OpenSpec.

### 2. Verificação do Estado Real do Repositório
- Executar `git status --short` antes de iniciar trabalho.
- Conferir se há alterações preexistentes não confirmadas.
- Snapshot do estado antes de modificar arquivos críticos.

### 3. Identificação do Escopo Autorizado
- Revisar `04_ROADMAP.md` para tarefas confirmadas e propostas.
- Consultar `05_DECISIONS.md` para decisões aprovadas.
- Verificar `openspec/` para alterações em especificação.
- Confirmar restrições em `AGENTS.md`.

### 4. Planejamento da Tarefa
- Definir identificador da execução: `HERD-P{FASE}-{SEQUENCIAL}`.
- Preencher `docs/templates/OPENCODE_TASK_TEMPLATE.md`.
- Estabelecer critérios de aceitação claros.
- Identificar dependências e blocos.

### 5. Execução
- Implementar somente o que está no escopo autorizado.
- Preservar alterações preexistentes.
- Verificar Git antes e depois de cada mudança.
- Não commitar nem push sem autorização explícita.

### 6. Testes e Validações
- Executar validadores existentes (`tests/validate_*.gd`).
- Verificar comportamentos esperados.
- Registrar evidências de passagem ou falha.

### 7. Atualização Documental
- Atualizar `docs/12_PROJECT_STATE.md` com estado consolidado.
- Registrar alterações nos documentos correspondentes.
- Atualizar `docs/06_PROGRESS.md` com resultado da execução.
- Se necessário, atualizar `docs/07_AI_HANDOFF.md`.

### 8. Registro de Pendências
- Identificar tudo que ficou incompleto.
- Classificar por tipo: bloqueado, decisão pendente, dependência.
- Registrar para próxima sessão.

### 9. Preparação da Próxima Sessão
- Garantir que `docs/12_PROJECT_STATE.md` reflita o estado atual.
- Confirmar que `docs/13_SESSION_PROTOCOL.md` está disponível.
- Definir próximo ponto de continuidade.
- Preparar `docs/templates/OPENCODE_TASK_TEMPLATE.md` para próxima tarefa.

---