# Data model notes

PostgreSQL is the **source of truth**; Google Sheets is a **read-only mirror** (written
only by n8n, for the manager's online access from any device). Tables are linked by UUID.

| Table | Role |
|---|---|
| `objects` | sites under remote control |
| `brigades` | field crews; `current_object_id` is set by `/object <name>` |
| `pending_items` | buffer of incoming voice/photo/text between `/object` and `/done` |
| `reports` | one report per `/done`, with the full structured AI output |
| `report_defects` | one row per defect, linked to its report |

## Session model

A crew binds the current site once with `/object`, sends voice + photos (each buffered in
`pending_items` with an instant ack), then closes the session with an explicit `/done`.
The explicit command gives a clean session boundary instead of guessing "when the crew
finished". After a report is built, `pending_items` for that crew is cleared.

## Stable schema + flexible part

Top-level report fields (`priority`, `summary`, plus defects in their own table) are
stable, so DB and Google Sheets mapping stay simple. Variable, case-specific fields go
into the `extracted` jsonb column — new fields without a schema migration.

## Notifications

Priority decides the manager's message: `critical` → a separate `🚨` alert with only the
critical defects; otherwise a normal `📝` digest with everything. The crew always gets a
short "report accepted" confirmation. Routing by priority is plain SQL/Switch, not AI.
