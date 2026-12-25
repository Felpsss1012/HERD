# Template de Tarefa OpenCode

# OPENCODE TASK TEMPLATE

> **Template reutilizável para documentação de tarefas entre sessões e agentes de IA.**

## Identificador da Tarefa
- **ID da execução**: `HERD-P{FASE}-{SEQUENCIAL}` (ex: `HERD-P1-001`)
- **ID da tarefa do Roadmap**: `007`, `008.1`, etc. (consultar `04_ROADMAP.md`)
- **ID da alteração OpenSpec** (se aplicar): `implement-physical-crouch`, etc. (consultar `openspec/`)

## Contexto
- **Estado atual do projeto**: Recuperar de `docs/12_PROJECT_STATE.md`.
- **Última execução**: ID e estado da execução anterior (`docs/12_PROJECT_STATE.md`).
- **O que já foi feito**: Resumo das conclusões da sessão anterior.
- **O que está em andamento**: Estado atual da tarefa.
- **O que está bloqueado**: Motivos das bloqueios conhecidos.

## Oficialmente
- **Fontes oficiais consultadas**:
  - `04_ROADMAP.md` — planejamento, fases, tarefas, dependências, prioridades aprovadas.
  - `05_DECISIONS.md` — decisões humanas e técnicas formalmente aprovadas.
  - `06_PROGRESS.md` — histórico cronológico de execuções, resultados, testes, falhas.
  - `03_SYSTEMS.md` — especificações e estados dos sistemas.
  - `02_TECHNICAL_ARCHITECTURE.md` — arquitetura técnica aprovada.
  - `07_AI_HANDOFF.md` — contexto de transferência entre agentes/sessões.
  - `AGENTS.md` — instruções operacionais atuais.
  - `openspec/` — especificações e ciclo de vida das alterações.

> **Sugestões não podem ser registradas como decisões aprovadas.**

## Objetivo
- **Descrição clara do que esta tarefa deve alcançar**.
- **Critérios de aceitação**: condições específicas que definem conclusão bem-sucedida.
- **Fronteira do escopo**: o que está incluído e o que está fora do escopo desta tarefa.

## Verificação Inicial
- **Branch corrente**: confirmar antes de iniciar.
- **Git status --short**: registry estado antes de modificar.
- **Documentos existenciais**: verificar se os 3 documentos obrigatórios existem (`12_PROJECT_STATE.md`, `13_SESSION_PROTOCOL.md`, template).
- **Restrições ativas**: revisar `AGENTS.md` para regras vigentes.
- **Dependências**: identificar o que precisa estar pronto antes de avançar.

## Escopo Autorizado
- **O que está incluído**: atividades e arquivos explicitamente permitidos.
- **O que está fora do escopo**: restrições explícitas (ver `AGENTS.md`, `05_DECISIONS.md`).
- **Dependências externas**: o que precisa ser aprovado ou concluído previamente.
- **Limitações conhecidas**: hardware, engine version, platform constraints.

## Restrições
- **Free models/services only**: sem APIs pagas, sem fallback pago sem autorização.
- **Não mudar decisões de Game Design** sem aprovação.
- **Não implementar gameplay** fora do escopo autorizado.
- **Não gerar arte final** (humanos fazem; IA só referencia/programa).
- **Não inventar Godot APIs** ou comandos de tool.
- **Não modificar arquivos fora do escopo autorizado**.
- **Sem `git reset --hard`, `git clean`, `git restore`** destrutivas sem autorização explícita.
- **Não commitar/push** sem autorização explícita.

## Dependências
- **O que precisa estar pronto antes de avançar**: lista de bloqueios.
- **Aprovações necessárias**: quem precisa validar antes de prosseguir.
- **OpenSpec necessário**: alterações complexas passam por fluxo `openspec-propose` → revisão → `openspec-apply-change`.

## Etapas de Execução
1. **Recuperar contexto** de `docs/12_PROJECT_STATE.md` e `docs/13_SESSION_PROTOCOL.md`.
2. **Verificar estado real** do repositório (`git status --short`).
3. **Planejar a tarefa** com base neste documento.
4. **Executar** somente o que está no escopo autorizado.
5. **Testar e validar** comportamentos esperados.
6. **Atualizar documentação** obrigatoriamente ao final.
7. **Registrar pendências** para próxima sessão.

## Critérios de Aceitação
- **Funcionalidade**: o que deve funcionar corretamente ao final.
- **Sem regressões**: nada do que estava funcionando deve ter quebrado.
- **Documentação atualizada**: `docs/12_PROJECT_STATE.md` refletir estado novo.
- **Testes passados**: validadores `tests/validate_*.gd` aprovados.
- **Evidências registradas**: logs, exit codes, capturas de evidência.

> **Para tarefas pequenas**, os campos podem ser preenchidos de forma resumida sem gerar prompts desnecessariamente extensos. O template deve ser flexível ao tamanho da tarefa.

## Atualizações Documentais Obrigatórias
Ao concluir a tarefa, **obrigatoriamente**:
- [ ] Atualizar `docs/12_PROJECT_STATE.md` com estado consolidado.
- [ ] Registry resultado em `docs/06_PROGRESS.md`.
- [ ] Se houver necessidade, atualizar `docs/07_AI_HANDOFF.md` com instruções específicas para próxima sessão.
- [ ] Verificar se `docs/13_SESSION_PROTOCOL.md` ainda está consistente.
- [ ] Confirmar que `AGENTS.md` não foi comprometido por alterações feitas.

> **Não modifique o Roadmap** sem necessidade comprovada.
> **Não registry decisões não aprovadas** em `05_DECISIONS.md`.
> **Não altere o estado de alterações OpenSpec** para fazê-las parecer concluídas.

## Tratamento de Falhas
If a task cannot be completed:
- **Tipo de falha**: bloqueio, decisão pendente, dependência não satisfeita, erro de implementação.
- **O que falhou**: descrição concreta do que não funcionou.
- **Provável causa**: raiz identificada (sem especular além do evidenciado).
- **Próximo passo recomendado**: o que a próxima sessão deve fazer.
- **Registry em `docs/06_PROGRESS.md`** com status `BLOCKED` ou `INTERRUPTED`.

## Relatório Final (para esta execução)
Ao finalizar, filling:
- **Objetivo**: o que foi proposto vs. o que foi concluído.
- **Documentos criados**: caminhos dos novos arquivos.
- **Documentos modificados**: caminhos e alterações resumidas.
- **Estado do Git**: branch, inicial vs. final, arquivos modificados.
- **Validações**: verificações executadas e resultados reais.
- **Pendências**: tudo que permaneceu incompleto.
- **Continuidade**: exatamente onde a próxima sessão deve começar, qual documento consultar primeiro, próxima tarefa recomendada e se está autorizada.

> **Não invente files, results, tests or evidências.** Se algo não puder ser validado, registre explicitamente sua condição.

> **A execução só estará encerrada quando o resultado real estiver documentado e a próxima sessão conseguir identificar precisamente de onde continuar.**