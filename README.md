# ShopSaathi (PS4)

Voice-first, trust-first operational copilot for Indian neighborhood retail shops (*kirana*, pharmacy, hardware, bakery, general stores), built for **Yugmora Hackathon — PS4**.

ShopSaathi converts Hinglish/regional voice notes (via **Gnani.ai Prisma v3.0 STT**) and pasted WhatsApp messages into a **Draft-First Action Queue** with live PostgreSQL stock and alias verification. One tap commits **Order + Stock Deduction + Customer *Udhaar* Ledger** atomically inside a PostgreSQL transaction, logs an immutable **Activity Audit entry with 1-tap Undo**, streams live updates across devices via **Serverpod 4 Streams**, and generates itemized WhatsApp (`wa.me`) payment reminders.

## Architecture

- **`shopsaathi_server/`** — Serverpod 4.2.0 backend with PostgreSQL (8 tables, indexes, atomic transactions), `serverpod_auth_idp_server` (JWT + Email OTP), `serverpod_cloud_storage`, real-time per-shop streams (`shop_events_<shopId>`), and all external STT/LLM calls kept strictly server-side.
- **`shopsaathi_client/`** — Auto-generated type-safe Dart RPC & stream client. **Never edit generated files by hand.**
- **`shopsaathi_flutter/`** — Responsive Flutter 3.50+ (Mobile + Web) app using Riverpod, `serverpod_auth_idp_flutter`, `record`, `url_launcher`, `intl`, and `google_fonts`.

## Local Development

Serverpod 4.2.0 uses embedded PostgreSQL for both `development` and `test` environments (configured via `database.dataPath`), so Docker is optional for local runs and tests.

```powershell
# 1. Start the Serverpod stack (embedded Postgres + API on :8080 + Web on :8082)
cd shopsaathi_server
serverpod start

# 2. Regenerate client & server code after changing .spy.yaml or endpoints
serverpod generate

# 3. Create a migration after changing table models
serverpod create-migration

# 4. Run server tests (no Docker required)
dart test
```

## Serverpod Cloud Deployment

```powershell
# Authenticate and launch/deploy to Serverpod Cloud
serverpod cloud launch
serverpod cloud deploy

# Configure production secrets (never commit actual values!)
serverpod cloud password set GNANI_API_KEY
serverpod cloud password set GEMINI_API_KEY
# Optional alternative LLM providers:
# serverpod cloud password set OPENAI_API_KEY
# serverpod cloud password set GROQ_API_KEY
```

## Secret Names (Store Only in `config/passwords.yaml` or Serverpod Cloud)

| Secret Name | Purpose |
| :--- | :--- |
| `GNANI_API_KEY` | Gnani.ai Vachana STT v3 (`prisma-v3.0`) speech-to-text |
| `GEMINI_API_KEY` | Optional primary LLM structured JSON extractor |
| `OPENAI_API_KEY` | Optional alternative LLM extractor |
| `GROQ_API_KEY` | Optional alternative LLM extractor |

> Note: `shopsaathi_server` also ships a deterministic Hinglish/English fallback parser so core workflows remain functional even without an external LLM key.

## Security Guardrails

- `config/passwords.yaml`, `.env*`, `*.key`, and `.serverpod/` are gitignored.
- All endpoints require login (`requireLogin => true`) and enforce strict `shopId` scoping via `ShopAuthGuard`.
- Never edit `shopsaathi_server/lib/src/generated/` or `shopsaathi_client/lib/src/protocol/`.
