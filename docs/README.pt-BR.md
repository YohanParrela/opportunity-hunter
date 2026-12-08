# Opportunity Hunter v1.2 (Documentação em Português)

Plataforma multiagente de inteligência para descoberta contínua de **vagas de carreira**, **tendências tecnológicas**, **hackathons/formação** e **dores de mercado com potencial SaaS**.

## Visão Geral

O **Opportunity Hunter** orquestra 6 agentes especializados no OpenBot (dependência externa) em um pipeline paralelo com auditoria rigorosa, deduplicação determinística, persistência SQLite e dashboard local atualizado automaticamente:

- **Atlas (Supervisor):** planejamento, auditoria de guardrails e relatório executivo de 10 seções.
- **Scout (Carreira):** estágios e vagas júnior em fontes diversas.
- **Pulse (Tecnologia):** releases oficiais da stack e notícias de IA/agentes (últimos 7 dias).
- **Midas (Negócios):** dores públicas de mercado e hipóteses SaaS viáveis para dev solo.
- **Forge (Formação):** hackathons, cursos gratuitos e projetos open source.
- **Nexus (Dados):** consolidação, deduplicação, pontuação objetiva/personalizada, persistência SQLite e atualização do dashboard.

## Estrutura do Repositório

- `agents/`: instruções sanitizadas dos 6 agentes.
- `workflows/`: definições exportáveis dos workflows (`Daily Radar` e `Weekly Report`) com placeholders genéricos.
- `skills/`: 4 habilidades reutilizáveis (`source-verification`, `opportunity-scoring`, `data-validation`, `error-recovery`).
- `dashboard/`: interface web local (Dark Mode) + dados demonstrativos fictícios.
- `database/`: schema SQLite completo e migração `v1.1`.
- `scripts/`: validador estrito de JSON de feedback (`validate-feedback-json.ps1`).
- `examples/`: exemplos demonstrativos de feedback e relatório.
- `tests/`: suíte de testes reproduzíveis em PowerShell.

## Como Reproduzir

1. Instale e configure o **OpenBot** (dependência externa sujeita à sua própria licença).
2. Crie os 6 agentes usando os arquivos em `agents/` e instale as 4 skills em `skills/`.
3. Crie as tabelas no SQLite compartilhado com `database/schema.sql`.
4. Configure suas preferências em `oh_user_preferences`.
5. Importe os workflows de `workflows/`, substituindo os placeholders `<AGENT_ID_*>`, `<OPENBOT_CHANNEL_ID>`, `<OPENBOT_SHARED_DIR>` e `<YOUR_TIMEZONE>`.
6. Abra `dashboard/index.html` no navegador para visualizar a interface (carregada com dados demonstrativos neste repositório).

## Testes Reproduzíveis

```powershell
.\tests\test-feedback-validation.ps1
```

## Segurança e Privacidade

Este repositório **não contém** tokens, chaves de API, cookies, banco de dados pessoal, feedbacks privados, caminhos absolutos com nome de usuário ou IDs privados de agentes. O código-fonte proprietário do OpenBot não é incluído.
