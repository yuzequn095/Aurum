# Aurum

![Node.js](https://img.shields.io/badge/Node.js-20.x-339933?logo=node.js&logoColor=white)
![pnpm](https://img.shields.io/badge/pnpm-9.x-F69220?logo=pnpm&logoColor=white)
![Next.js](https://img.shields.io/badge/Next.js-16-000000?logo=next.js&logoColor=white)
![NestJS](https://img.shields.io/badge/NestJS-11-E0234E?logo=nestjs&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-336791?logo=postgresql&logoColor=white)

Aurum is an AI-driven Personal Wealth Operating System. It brings together
cash-flow tracking, portfolio snapshots, financial analytics, and explainable
AI insights in one product.

<p align="center">
  <img src="./assets/readme/aurum-product-showcase.png" alt="Aurum product showcase" width="100%" />
</p>

## Product

- **Dashboard** — a daily view of cash flow, portfolio posture, and next actions.
- **Portfolio** — multi-account holdings, allocation, valuations, and snapshots.
- **Transactions** — income and expense ledger with categories and import/export.
- **AI Insights** — reports, financial-health analysis, and saved conversations.
- **Settings** — account, session, and product preferences.

Aurum uses synthetic/demo data during development. Provider integrations and
production financial-data workflows are intentionally separate from the core
product foundation.

## Architecture

The repository is a pnpm workspace and Turborepo monorepo:

```text
apps/web          Next.js web application
apps/api          NestJS API
apps/mobile-shell Capacitor iOS shell
packages/core     Shared domain and AI foundations
```

The web client communicates with the API through same-origin `/api` routes in
hosted deployments. The API is server-authoritative for accounts, transactions,
portfolio data, and AI artifacts. The mobile shell hosts the web runtime and
does not contain financial-domain state.

## Local development

Requirements:

- Node.js 20 or newer
- pnpm 9
- Docker Desktop with Docker Compose (provides PostgreSQL 16 and Redis 7)
- Windows PowerShell if you want to use the `aurum` helper command

The repository includes the local database services in
[`infra/docker/docker-compose.yml`](infra/docker/docker-compose.yml). On
Windows, run the one-time setup from the repository root:

```powershell
pnpm run setup
```

This creates `apps/api/.env` and `apps/web/.env.local` from the checked-in
examples, installs the workspace dependencies, generates the Prisma Client,
starts PostgreSQL and Redis, and applies the pending Prisma migrations. The
same preparation can be done manually with `pnpm install --frozen-lockfile`,
`pnpm --filter api exec prisma generate`, and
`docker compose -f infra/docker/docker-compose.yml up -d`.

### Start and stop the app

To install the `aurum` PowerShell command into your PowerShell profile once:

```powershell
.\scripts\install-aurum-command.ps1
```

Open a new PowerShell window (or reload your profile), then use:

```powershell
aurum --start   # start Docker services, migrate, and launch web + API
aurum --stop    # stop web + API listeners and Docker services
aurum --help    # show all supported commands
```

If you do not want to install the profile command, invoke the script directly:

```powershell
.\scripts\aurum.ps1 --start
.\scripts\aurum.ps1 --stop
```

For a development server without the Docker wrapper, use `pnpm dev:app` after
the database is running. The web app is at `http://localhost:3000`, the API is
at `http://localhost:3001`, and the API health check is
`http://localhost:3001/v1/health`.

```bash
pnpm install
pnpm dev
```

Useful checks:

```bash
pnpm lint
pnpm typecheck
pnpm build
pnpm --filter api test
pnpm --filter web test
```

The local demo account is documented in [`apps/api/README.md`](apps/api/README.md).
Mobile setup is documented in [`apps/mobile-shell/README.md`](apps/mobile-shell/README.md).

## Repository guides

- [`apps/api/README.md`](apps/api/README.md)
- [`apps/web/README.md`](apps/web/README.md)
- [`apps/mobile-shell/README.md`](apps/mobile-shell/README.md)

## Status

Aurum is an active product prototype. The current focus is a stable web and
mobile foundation with synthetic data, explicit session behavior, and a clear
path toward later hosting, data-safety, and provider-integration work.
