# ⬡ GitHub Trends Analyzer

Ferramenta interna para análise de tendências do GitHub. Rastreia os 100 repositórios mais estrelados, linguagens, tópicos e atividade de commits em tempo real.

---

## Stack

- **Rails 8** · **PostgreSQL** · **Redis + Sidekiq** · **Hotwire (Turbo + Stimulus)** · **ActionCable**
- Deploy: **Heroku**

---

## Setup local

### 1. Requisitos

- Ruby ~> 3.3
- PostgreSQL 16
- Redis

### 2. Instalar dependências

```bash
git clone <repo-url>
cd github-trends-analyzer
bundle install
cp .env.example .env
```

### 3. Configurar `.env`

```
GITHUB_ACCESS_TOKEN=ghp_your_token_here
DATABASE_URL=postgres://localhost/github_trends_development
REDIS_URL=redis://localhost:6379/0
```

> Crie um token em: https://github.com/settings/tokens (scope: public_repo, read:org)

### 4. Banco de dados

```bash
rails db:create db:migrate db:seed
```

O seed cria dados de exemplo para rodar sem precisar da API do GitHub.

### 5. Rodar localmente

```bash
# Terminal 1 — Rails
rails server

# Terminal 2 — Sidekiq (jobs + real-time)
bundle exec sidekiq

# Terminal 3 — Redis (se não tiver como serviço)
redis-server
```

### 6. Executar testes

O projeto agora inclui uma suite de testes RSpec. Para rodá-los:

```bash
bundle exec rspec
```

Certifique-se de criar o banco de dados de teste (`rails db:create db:migrate RAILS_ENV=test`) antes de executar os specs.


Acesse: http://localhost:3000

---

## Jobs

| Job | Frequência | Descrição |
|---|---|---|
| `SnapshotFetchJob` | A cada 6h | Busca top 100 repos do GitHub |
| `CommitActivityJob` | A cada 30min | Atualiza commits dos top 10 repos |
| `AggregateStatsJob` | Após snapshot | Calcula estatísticas de linguagens e tópicos |

### Trigger manual

```ruby
# Rails console
SnapshotFetchJob.perform_now(period: "weekly")
CommitActivityJob.perform_now
```

Ou pelo botão **↻ Fetch now** na sidebar da aplicação.

---

## Deploy no Heroku

```bash
heroku create github-trends-analyzer
heroku addons:create heroku-postgresql:essential-0
heroku addons:create heroku-redis:mini

heroku config:set GITHUB_ACCESS_TOKEN=ghp_...
heroku config:set RAILS_MASTER_KEY=$(cat config/master.key)

git push heroku main
heroku run rails db:migrate
```

---

## Estrutura do projeto

```
app/
  models/         → TrendSnapshot, Repository, LanguageStat, TopicTrend, CommitActivity
  controllers/    → dashboard, repositories, languages, topics, commits
  jobs/           → SnapshotFetchJob, CommitActivityJob, AggregateStatsJob
  services/
    github/       → Client, TrendingReposFetcher, CommitActivityFetcher
    stats/        → LanguageAggregator, TopicAggregator
  channels/       → CommitCounterChannel (ActionCable)
  views/          → Hotwire/Turbo views com dark theme terminal
docs/
  SCHEMA.md       → Modelagem do banco
  ARCHITECTURE.md → Decisões técnicas
  BUSINESS_RULES.md → Regras de negócio
  DESIGN.md       → Identidade visual
  STACK.md        → Stack e setup
```

---

## Funcionalidades

- **Dashboard** — overview com stats, top repos, linguagens e tópicos
- **Repositórios** — tabela completa com filtros por linguagem e tópico
- **Linguagens** — distribuição com barras proporcionais e stats
- **Tópicos** — nuvem de tópicos + tabela ranqueada
- **Commits** — atividade semanal dos top 10 repos com **contador em tempo real via WebSocket**
