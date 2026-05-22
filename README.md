# Know Your Flock

A church attendance tracking tool for non-technical administrators. Upload photos of your congregation after each service and let an AI vision model count the people visible in each photo. Counts update live as each photo is analysed, and you can cross-check with a manual count per photo.

## Features

- Upload multiple photos per service — each is analysed in the background
- Live updates via Turbo Streams as analysis completes (no page refresh)
- AI explains how it arrived at each count (expandable reasoning per photo)
- Manual count input per photo with automatic accuracy delta
- Supports Claude (Anthropic) and OpenAI vision models, plus a YOLOv8 self-hosted stub
- Multi-tenant — each organisation has its own data and provider config
- API keys encrypted at rest

## Requirements

- Ruby 3.2+ (tested on 4.0.1)
- PostgreSQL
- No Redis — background jobs run via Solid Queue (PostgreSQL-backed)

## Getting started

```bash
# Install dependencies
bundle install

# Create and migrate the database (also loads Solid Queue schema)
rails db:create db:migrate
rails runner 'load Rails.root.join("db/queue_schema.rb")'

# Seed a demo organisation and admin account
rails db:seed

# Start the app (web + Tailwind watcher + job worker)
bin/dev
```

Visit `http://localhost:3000` and sign in with:
- Email: `admin@example.com`
- Password: `password`

## Configuration

Go to **Settings → Vision Provider** to enter your API key and select a provider.

| Provider | Default model | Notes |
|----------|--------------|-------|
| Claude   | `claude-sonnet-4-6` | Recommended |
| OpenAI   | `gpt-4o` | |
| YOLOv8   | N/A | Requires a self-hosted endpoint |

## Environment

Copy `.env.example` to `.env` and fill in as needed:

```
DATABASE_URL=   # optional, defaults to local PostgreSQL
```

Rails credentials store the `attr_encrypted_key` for API key encryption. To edit:

```bash
rails credentials:edit
```

## Architecture overview

- `app/services/vision/` — provider abstraction (`Base`, `ProviderFactory`, `Result`)
- `app/jobs/analyse_photo_job.rb` — runs in the `vision` queue; broadcasts Turbo Stream updates
- `app/controllers/services/photos_controller.rb` — multi-file upload and manual count PATCH
- `app/controllers/settings/vision_providers_controller.rb` — provider config form

See `CLAUDE.md` for implementation details and gotchas.
