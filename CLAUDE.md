# Know Your Flock — CLAUDE.md

## Stack
- Ruby on Rails 8.1, PostgreSQL, Tailwind CSS (via tailwindcss-rails)
- Hotwire (Turbo + Stimulus), importmap
- Solid Queue for background jobs (PostgreSQL-backed, no Redis needed)
- Devise for auth, acts_as_tenant for multi-tenancy, attr_encrypted for API keys
- Active Storage (local disk in dev, S3 in prod)

## Local dev
```bash
bin/dev          # starts web + tailwind watcher + solid_queue worker (Procfile.dev)
rails db:seed    # seeds: admin@example.com / password, Grace Community Church
```
No Redis required — solid_queue uses PostgreSQL.

**First-time setup:** after `db:create db:migrate`, also run:
```bash
rails runner 'load Rails.root.join("db/queue_schema.rb")'
```
(Solid Queue tables live in `db/queue_schema.rb`, not standard migrations.)

## Key files
- `app/services/vision/` — provider abstraction (Base, Result, ProviderFactory, Claude, OpenAI, YoloV8)
- `app/services/vision/result.rb` — `Vision::Result = Data.define(:count, :reasoning)`
- `app/jobs/analyse_photo_job.rb` — queued to :vision queue; broadcasts Turbo Stream updates to photo row and service totals
- `app/models/vision_provider_config.rb` — encrypted API key via attr_encrypted; column is `vision_model_name` (not `model_name` — reserved by AR)
- `app/controllers/services/photos_controller.rb` — handles multi-file upload + manual count PATCH
- `app/controllers/settings/vision_providers_controller.rb` — only updates api_key if non-blank

## Architecture notes
- Tenant set in `ApplicationController#set_tenant` via `ActsAsTenant.current_tenant = current_user.organisation`
- Photos are scoped through Service (no direct acts_as_tenant on Photo)
- `_totals.html.erb` partial wraps itself in `<turbo-frame id="service_totals_<id>">` so broadcast_replace_to targets it correctly
- `_photo_row.html.erb` subscribes via `turbo_stream_from "photo_<id>"` and wraps in `turbo_frame_tag "photo_<id>"`
- Job broadcasts to both `photo_<id>` and `service_<id>_totals` after each photo update
- attr_encrypted uses `credentials.attr_encrypted_key` (32-char hex, set in credentials)
- Vision providers return `Vision::Result` (not a raw integer) — job saves both `ai_count` and `reasoning`

## Stimulus controllers
- `upload` — per-file fetch upload, appends rows live
- `manual-count` — saves on blur/Enter via PATCH
- `provider-form` — toggles YOLOv8 endpoint field
- `copy-summary` — clipboard copy of attendance summary
- `disclosure` — toggles the AI reasoning panel on each photo row

## Column gotcha
- `VisionProviderConfig#vision_model_name` (not `model_name` — ActiveRecord reserves `model_name`)

## Credentials
```
attr_encrypted_key: "0515e254949fc2802580dc0e799e185c"
```

## TODO (outside MVP scope)
- Password reset emails (mailer is stubbed)
- Photo / service deletion UI
- Multi-user invitations
- Historical reporting / analytics
- YOLOv8 self-hosted server implementation
