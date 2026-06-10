-- On-site photo-report analysis - sanitized PostgreSQL schema (schema "portfolio_demo").
-- PostgreSQL is the source of truth; Google Sheets is only a read-only mirror.
-- Tables are linked by UUID. Top-level report fields are stable; variable fields live in
-- a jsonb column so new fields don't require a schema migration.

create schema if not exists portfolio_demo;

-- Sites under remote control.
create table portfolio_demo.objects (
    id   uuid primary key default gen_random_uuid(),
    name text
);

-- Field crews (brigades). The current site is set by the /object command.
create table portfolio_demo.brigades (
    id                uuid primary key default gen_random_uuid(),
    chat_id           bigint,        -- Telegram chat of the crew
    name              text,
    current_object_id uuid references portfolio_demo.objects(id)
);

-- Buffer of incoming material between /object and /done (cleared after a report builds).
create table portfolio_demo.pending_items (
    id         uuid primary key default gen_random_uuid(),
    brigade_id uuid references portfolio_demo.brigades(id),
    type       text,                 -- voice | photo | text
    content    text,                 -- transcript / text comment
    file_id    text,                 -- Telegram file_id for photos
    processed  boolean default false,
    created_at timestamptz default now()
);

-- One report per /done, with the full structured AI output.
create table portfolio_demo.reports (
    id         uuid primary key default gen_random_uuid(),
    brigade_id uuid references portfolio_demo.brigades(id),
    object_id  uuid references portfolio_demo.objects(id),
    created_at timestamptz default now(),
    priority   text,                 -- critical | attention | normal
    summary    text,
    result     jsonb,                -- full structured AI output
    extracted  jsonb                 -- variable fields (no schema migration)
);

-- One row per defect, linked to its report.
create table portfolio_demo.report_defects (
    id        uuid primary key default gen_random_uuid(),
    report_id uuid references portfolio_demo.reports(id),
    severity  text,                  -- critical | attention | normal
    what      text,
    where_loc text                   -- e.g. "Photo 1, Photo 2"
);
