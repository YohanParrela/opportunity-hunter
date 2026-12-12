# Opportunity Hunter v1.2 (Documentação em Português)

Plataforma multiagente de inteligência para descoberta contínua de **vagas de carreira**, **tendências tecnológicas**, **hackathons/formação** e **dores de mercado com potencial SaaS**.

## Visão Geral

O **Opportunity Hunter** orquestra 6 agentes especializados no OpenBot (dependência externa) em um pipeline paralelo com auditoria rigorosa, deduplicação determinística, persistência SQLite e dashboard local atualizado automaticamente:

- **Atlas (Supervisor):** planejamento, auditoria de guardrails e relatório executivo de 10 seções.
- **Scout (Carreira e Freelas):** estágios, vagas júnior e projetos freelance remunerados em fontes diversas.
- **Pulse (Tecnologia):** releases oficiais da stack e notícias de IA/agentes (últimos 7 dias).
- **Midas (Negócios):** dores públicas de mercado e hipóteses SaaS viáveis para dev solo.
- **Forge (Formação):** hackathons, cursos gratuitos e projetos open source.
- **Nexus (Dados):** consolidação, deduplicação, pontuação objetiva/personalizada, persistência SQLite e atualização do dashboard.

## Estrutura do Repositório

- `agents/`: instruções sanitizadas dos 6 agentes.
- `workflows/`: definições exportáveis dos workflows (`Daily Radar` e `Weekly Report`) com placeholders genéricos.
- `skills/`: 4 habilidades reutilizáveis (`source-verification`, `opportunity-scoring`, `data-validation`, `error-recovery`).
- `dashboard/`: interface web local (Dark Mode) + dados demonstrativos fictícios.
- `database/`: schema SQLite completo e migrações de feedback e da categoria `freelance`.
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

Se já usa o OpenBot com um banco existente, faça um backup SQLite e execute `python database/migrations/002_freelance_category.py CAMINHO_DO_BANCO` antes de ativar a busca. Atualize os prompts dos agentes, a skill de pontuação e as etapas dos fluxos instalados.

## Freelas

O radar diário pesquisa em português e inglês em plataformas de freelas, portais de vagas, sites de empresas, fóruns e comunidades acessíveis. O Scout prioriza clientes brasileiros e projetos de entrega rápida que uma pessoa consiga tocar com Vibe Coding, como sites e automações. Projetos de outros tipos, acima de alguns dias e de clientes internacionais também podem entrar. A busca aceita qualquer orçamento, inclusive quando o anúncio não informa o valor.

Consulte o relatório diário ou a aba **Freelas** para ver o escopo, orçamento e prazo quando divulgados, esforço estimado quando houver dados e o link original para enviar sua proposta.

## Coleta, triagem e rascunhos

O Scout descobre links públicos. O [Jina Reader](https://r.jina.ai/docs) converte as páginas em Markdown sem LLM. O pipeline reaproveita aprovações e descartes recentes de anúncios com o mesmo conteúdo e usa até uma chamada ao GPT-6 Luna (`low`) por rodada para fazer a triagem. O arquivo de resultado registra quantas chamadas foram feitas em `model_calls` e quantas decisões foram reaproveitadas em `cache_hits`.

Disponibilize `scripts/opportunity-pipeline.py` na pasta compartilhada do projeto e use Python 3.10+ e o Codex CLI autenticado. O script recebe um arquivo JSON com até 16 links diretos. Para rodar manualmente, crie a pasta de saída e execute:

```powershell
python .\scripts\opportunity-pipeline.py --input .\listing-urls.json --output .\reports\opportunity-pipeline\manual.json
```

Quando escolher um anúncio aprovado, solicite um rascunho específico. O GPT-6.1 Terra (`medium`) avalia o encaixe técnico e os sinais de estilo de trabalho e gera o texto para você revisar e enviar pela plataforma.

```powershell
python .\scripts\opportunity-pipeline.py --draft-from .\reports\opportunity-pipeline\manual.json --listing 'https://example.com/project' --output .\reports\opportunity-pipeline\proposta.json
```

## Testes Reproduzíveis

```powershell
.\tests\test-feedback-validation.ps1
.\tests\test-opportunity-pipeline.ps1
python .\tests\test-freelance-migration.py
```

## Segurança e Privacidade

Este repositório **não contém** tokens, chaves de API, cookies, banco de dados pessoal, feedbacks privados, caminhos absolutos com nome de usuário ou IDs privados de agentes. O código-fonte proprietário do OpenBot não é incluído.
