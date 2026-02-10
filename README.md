Ledger Sync
===========

Rails API for team expense management with JWT auth, approval workflows, CSV-style imports, audit logs, and real-time updates via Action Cable.

### Features

- **Team-based expenses**: Create teams and manage expenses scoped to each team.
- **Approval workflow**: Submit, approve, and reject expenses with audit trail entries.
- **Authentication & authorization**: JWT-based auth with `has_secure_password` and Pundit policies.
- **Realtime updates**: Action Cable channels broadcast changes to teams and expenses.
- **Background processing**: Solid Queue (production) and Sidekiq (development) for async jobs such as imports.
- **Security & quality**: RuboCop, Brakeman, and bundler-audit wired into CI.
- **Containerized deployment**: Docker + Kamal configuration for production deploys.

---

### Tech Stack

- **Language**: Ruby 3.2.2  
- **Framework**: Rails 8.1 (API-only)  
- **Database**: MySQL (via `mysql2`)  
- **Job processing**: Solid Queue (prod), Sidekiq + Redis (dev)  
- **Realtime**: Action Cable (Solid Cable)  
- **Storage**: Active Storage (with `image_processing`)  
- **Infra / deployment**: Puma, Thruster, Kamal, Docker  

---

### Prerequisites

- Ruby **3.2.2**
- Bundler
- MySQL **5.6.4+**
- Redis (for Sidekiq in development)
- Docker (optional, for production-style environments)

---

### Setup

1. **Clone the repo**

   ```bash
   git clone <your-fork-or-origin-url>
   cd ledger_sync
   ```

2. **Install Ruby gems**

   ```bash
   bundle install
   ```

3. **Configure the database**

   Edit `config/database.yml` as needed for your local MySQL setup.  
   By default it expects:

   - user: `root`
   - password: (blank)
   - socket: `/tmp/mysql.sock`

   Alternatively, you can set `DATABASE_URL` or `LEDGER_SYNC_DATABASE_PASSWORD` for production-like environments.

4. **Create and migrate the database**

   ```bash
   bin/rails db:prepare
   # or, if you prefer explicitly:
   # bin/rails db:create
   # bin/rails db:migrate
   ```

5. **(Optional) Reset and seed**

   There is a `bin/setup` helper that can reset the DB and run basic setup:

   ```bash
   bin/setup --reset
   ```

   `db/seeds.rb` is currently empty, so this is mainly useful for resetting local state.

---

### Running the app (development)

Start the Rails API (and any dev tooling wired through `bin/dev`):

```bash
bin/dev
```

If you prefer the classic server:

```bash
bin/rails server
```

#### Background jobs in development

- Start Redis (required for Sidekiq).
- Then run Sidekiq in a separate terminal:

```bash
bundle exec sidekiq
```

In production, Solid Queue is usually run in-process with Puma via `SOLID_QUEUE_IN_PUMA=true`.

---

### API & Realtime Overview

- **Auth endpoints**: signup/login style endpoints for JWT token issuance (see `routes.rb` and auth controllers).
- **Teams**: CRUD APIs for teams plus a `TeamChannel` for real-time updates.
- **Expenses**:
  - CRUD endpoints
  - State transitions such as submit/approve/reject
  - Audit trail endpoints for tracking changes
  - CSV-style imports that enqueue `ImportExpensesJob`
- **Action Cable**:
  - Mounted at `/cable`
  - `TeamChannel` and `ExpenseChannel` broadcast changes to subscribed clients.

For full details, inspect `config/routes.rb`, `app/controllers`, `app/channels`, and `app/models`.

---

### Environment Variables & Configuration

Commonly used configuration:

- **Database**
  - `DATABASE_URL` – overrides `config/database.yml`.
  - `LEDGER_SYNC_DATABASE_PASSWORD` – production DB password helper.
- **Rails**
  - `RAILS_MASTER_KEY` – decrypts credentials for production.
  - `RAILS_MAX_THREADS` – Puma thread count (default: 5).
  - `PORT` – web server port (default: 3000).
- **Jobs**
  - `SOLID_QUEUE_IN_PUMA` – run Solid Queue inside Puma (production).
  - `JOB_CONCURRENCY` – Solid Queue worker process count.
  - `WEB_CONCURRENCY` – Puma worker count.

**CORS**

`config/initializers/cors.rb` is configured to allow a local frontend at `http://localhost:5173` (typical Vite dev server).

---

### Code Quality & Security

The `bin/ci` script runs several checks:

- **RuboCop** via `rubocop-rails-omakase`
- **Brakeman** for security scanning
- **bundler-audit** for vulnerable gems

You can run these locally with:

```bash
bin/ci
```

There is currently no Rails test suite configured (`rails/test_unit/railtie` is commented and there is no `test/` directory).

---

### Background & Recurring Jobs

- **Imports**: `ImportExpensesJob` processes expense imports for a team.
- **Recurring cleanup**: `config/recurring.yml` defines an hourly cleanup job that prunes finished Solid Queue jobs.

---

### Deployment

This app is set up for containerized deployment with **Docker + Kamal**:

- Kamal configuration lives under `config/deploy.yml`.
- Kamal helper scripts are available under `bin/kamal` (e.g. `bin/kamal console`, `bin/kamal shell`, `bin/kamal logs`, `bin/kamal dbc`).
- Secrets for deployment are managed in `.kamal/secrets`.

Refer to Kamal’s documentation and the existing config for environment-specific details.

---

### Contributing

- Open issues or feature requests before large changes.
- Keep RuboCop clean and ensure `bin/ci` passes.
- Prefer small, focused pull requests with clear descriptions.

---

### License

Specify your license here (e.g., MIT) if applicable.

