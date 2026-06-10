# On-site photo-report analysis (n8n)

**Stack:** n8n (self-hosted) · Telegram · OpenAI Whisper · OpenRouter (Vision) · PostgreSQL · Google Sheets

A two-workflow system for an interior-design studio that runs several remote sites. Field
crews send voice + photos to a Telegram bot; the manager gets a structured digest with a
separate critical alert. It cut photo-report review from ~1–1.5 hours to ~10–20 minutes
per site. AI is used only on unstructured input (vision + voice); routing and
prioritization are plain Switch / SQL.

> **Published for portfolio review, not for reuse.**
>
> All sample data is synthetic (crews, sites, photos, voice messages are fictional).
> Prompt texts are not published.

## Problem

The manager reviewed every photo report by hand — ~1–1.5 hours per site, repeated for
each active site — and could miss something critical (a mistake that is cheaper to fix now
than a week later under the finish layer).

## Architecture — two linked workflows

Split into two workflows to isolate the **light intake** from the **heavy report build**.

### Workflow 1 — Intake
Runs on every chat message. Routes by content type **without AI**: commands, voice, photo
and text go to their own branches. Voice is transcribed (Whisper); photos are kept as
Telegram `file_id`; text is kept as is. Everything lands in a `pending_items` buffer in
PostgreSQL. The crew first binds the current site once with `/object <name>`; after that
all material attaches to that site until they switch. Every message gets an instant ack
(`👌 photo received`). A clean session boundary comes from an explicit `/done` command —
no guessing "when the crew finished".

### Workflow 2 — Builder
Triggered by `/done`. Loads all `pending_items` for that crew, downloads the photos as
binaries, and sends them together with the voice transcript to a **Vision agent**
(OpenRouter). Photos and voice are analyzed in **one LLM request**, with defects tied to
specific photos in the output (`where_loc: "Photo 1, Photo 2"`) — so the agent can match
what the foreman said against what the photos actually show.

The agent returns strict JSON (via a Structured Output Parser): `summary`, `priority`
(`critical` / `attention` / `normal`), `defects[]` (`severity`, `what`, `where_loc`),
`done_items[]`, `questions_to_brigade[]`. Then a fan-out of six parallel actions:

- **PostgreSQL (source of truth):** `reports` + one row per defect in `report_defects`.
- **Google Sheets (mirror):** a "Reports" tab and a "Defects" tab for the manager to
  browse from any device. Sheets is a read-only mirror, written only by n8n.
- **Telegram (two recipients):** a short "report accepted" to the foreman; to the manager
  a `🚨 CRITICAL` separate message (only critical defects) when `priority = critical`,
  otherwise a normal `📝 digest`.

## Engineering points

- **Role-split.** The crew interface is as low-barrier as possible (just voice + photos,
  no forms); the manager interface is inverted — critical first as a separate message,
  then everything else as one card. The same data is assembled differently per role.
- **AI only where input is unstructured.** Message routing, current-site switching, and
  priority → notification routing are Switch / SQL, not AI. AI is used only for photo +
  voice analysis.
- **Stable schema + flexible part.** Top-level fields (`priority`, `summary`, `defects`,
  `done_items`) are stable; variable fields live in a `jsonb` column — stable DB/Sheets
  mapping without schema migrations.

## Data model

`reports`, `report_defects`, `brigades`, `objects`, plus the `pending_items` buffer. See
[`/schema`](schema).

## Results

- Photo-report review: **~1–1.5 hours → ~10–20 minutes** per site.
- Serves **3 sites / 1 crew**; built in **~2 weeks**.
- Critical findings arrive immediately as a separate message, not on the next planned
  review.
- One model and one workflow handle very different work types (electrics vs plumbing,
  different sites) with no per-type tuning.

## Possible next steps

- A defect classifier fine-tuned on the studio's real examples.
- Completeness control: if a site's report is missing on its planned date, remind the crew
  and signal the manager.
- Audio denoising before transcription (site noise).
- Telegram media-album support (`media_group_id`).

## Repository structure

| Path | What |
|---|---|
| [`/workflows`](workflows) | sanitized n8n workflow JSON (intake + builder) |
| [`/code`](code) | code-node logic |
| [`/schema`](schema) | sanitized PostgreSQL DDL + notes |
| [`/assets`](assets) | architecture diagram + screenshots |
| [`.env.example`](.env.example) | names of the secrets to configure |

## Note on secrets

Secrets live in n8n's encrypted credential store, separated from workflow logic — the
exported JSON references credentials by name only. The Google Sheet id was replaced with a
placeholder, credential names were genericized, and the inline Vision prompt was redacted.
