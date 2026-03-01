# odma.mk

Macedonian AI-powered marketplace for Instagram sellers: automate storefront creation, product importing via AI (OpenRouter), and featured product boosting.

## Tech stack

- **Rails 8** (monolith), **Tailwind CSS**, **Hotwire** (Turbo + Stimulus)
- **PostgreSQL**, **Solid Queue** (background jobs), **Cloudflare R2** (images)
- **Rails 8 built-in authentication** (no Devise)
- **OpenRouter** for AI caption parsing (model configurable via `OPENROUTER_MODEL`)
- **Kamal 2** for deployment to Hetzner VPS

## Prerequisites

- Ruby 3.4+
- PostgreSQL (running locally or via Docker)
- Node.js (for Tailwind asset build)

## Setup

1. **Install dependencies**

   ```bash
   bundle install
   ```

2. **Database**

   Create and migrate (ensure PostgreSQL is running):

   ```bash
   bin/rails db:create db:migrate
   ```

3. **Environment (development)**

   Optional for local development:

   - **OpenRouter** (for Instagram sync AI): `OPENROUTER_API_KEY`, optionally `OPENROUTER_MODEL` (default: `google/gemini-2.0-flash-001`)
   - **Instagram**: Sellers set their Instagram access token in the app (or you add a profile field). Token is used by `SyncInstagramJob` to fetch media via Instagram Graph API.
   - **R2**: Not required in development; Active Storage uses local disk.

4. **Run the app**

   ```bash
   bin/dev
   ```

   Visit http://localhost:3000. Sign up, then go to Dashboard. To sync from Instagram, the user must have `instagram_token` set (e.g. via console: `user.update!(instagram_token: '...')`).

## Configuration

### Environment variables

| Variable | Description |
|--------|-------------|
| `OPENROUTER_API_KEY` | Required for AI caption parsing (sync). |
| `OPENROUTER_MODEL` | Optional. Model ID (e.g. `google/gemini-2.0-flash-001`, `openai/gpt-4o-mini`). |
| `R2_ACCESS_KEY_ID` | Cloudflare R2 (production). |
| `R2_SECRET_ACCESS_KEY` | Cloudflare R2 (production). |
| `R2_BUCKET` | R2 bucket name (default: `odma`). |
| `R2_ACCOUNT_ID` | Cloudflare account ID for R2 endpoint. |

### Seller tiers and credits

- **Free**: 10 products max. **Basic**: 50. **Pro**: unlimited.
- **Featured credits**: Grant in Rails console, e.g. `user.update!(featured_credits: 5)` or `user.increment!(:featured_credits, 5)`.
- **Tier**: `user.update!(tier: User::TIER_BASIC)` or `User::TIER_PRO`.

## Deployment (Kamal → Hetzner)

1. **Configure `config/deploy.yml`**

   - Set `servers.web` to your Hetzner VPS IP.
   - Ensure `proxy.host` is `odma.mk` (and DNS points to the server).
   - For a PostgreSQL accessory, uncomment the `accessories.db` section and set `DB_HOST` in `env.clear` to the accessory host.

2. **Secrets**

   Create `.kamal/secrets` (or use `kamal env push` with env vars) with:

   - `RAILS_MASTER_KEY`
   - `ODMA_MK_DATABASE_PASSWORD` (if using the PostgreSQL accessory)
   - `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`, `R2_ACCOUNT_ID`
   - `OPENROUTER_API_KEY`

3. **Deploy**

   ```bash
   kamal setup   # first time: installs app and accessories
   kamal deploy # subsequent deploys
   ```

4. **SSL**

   Kamal’s proxy uses Let’s Encrypt. Production is configured with `config.assume_ssl = true` and `config.force_ssl = true`.

## License

Proprietary.
