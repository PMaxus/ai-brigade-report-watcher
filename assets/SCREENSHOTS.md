# Screenshots (to be added)

`architecture.svg` is generated and used in the README. The screenshots below are
placeholders — drop the image files here with these names and they will line up with the
README references. **All sample data must be synthetic** (fictional crews, sites, photos,
voice messages).

| File | What it should show |
|---|---|
| `intake-workflow.png` | The intake workflow in n8n (Telegram Trigger → Switch by message type → branches → `pending_items`). |
| `builder-workflow.png` | The builder workflow (`/done` → load `pending_items` → Vision agent → fan-out to PostgreSQL / Sheets / Telegram). |
| `telegram-intake.png` | A Telegram dialog: `/object`, a series of photos, a voice note, `/done`. |
| `critical-card.png` | The `🚨 CRITICAL` card the manager receives (separate message). |
| `digest-card.png` | The normal `📝 digest` card. |
| `db-tables.png` | The PostgreSQL tables (`reports`, `report_defects`, `brigades`, `objects`) with synthetic rows. |
| `sheets-mirror.png` | The Google Sheets mirror ("Reports" + "Defects" tabs). |
