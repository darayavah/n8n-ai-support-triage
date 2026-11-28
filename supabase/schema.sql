-- Schema for the n8n AI support-triage demo.
-- n8n writes with the service_role key (bypasses RLS); anon/authenticated get no access.

create table if not exists public.customers (
  id          bigint generated always as identity primary key,
  email       text not null unique,
  company     text not null,
  sla_tier    text not null default 'standard' check (sla_tier in ('platinum', 'gold', 'standard')),
  created_at  timestamptz not null default now()
);

create table if not exists public.support_tickets (
  id               uuid primary key default gen_random_uuid(),
  created_at       timestamptz not null default now(),
  source           text not null check (source in ('form', 'webhook')),
  requester_name   text,
  requester_email  text not null,
  company          text,
  customer_tier    text not null default 'standard',
  affected_system  text,
  subject          text not null,
  description      text not null,
  ai_score         smallint check (ai_score between 1 and 10),
  final_score      smallint not null check (final_score between 1 and 10),
  priority         text not null check (priority in ('P1', 'P2', 'P3')),
  category         text,
  ai_reasoning     text,
  rules_applied    text[] not null default '{}',
  triage_mode      text not null check (triage_mode in ('ai', 'fallback')),
  notified         boolean not null default false
);

create index if not exists support_tickets_priority_idx on public.support_tickets (priority, created_at desc);

alter table public.customers enable row level security;
alter table public.support_tickets enable row level security;

-- Seed data: fictional customers used for the SLA-tier lookup.
insert into public.customers (email, company, sla_tier) values
  ('ops@nordgrid-energy.example',  'Nordgrid Energy',  'platinum'),
  ('it@alpenwerk.example',         'Alpenwerk GmbH',   'gold'),
  ('hello@kleinbaeckerei.example', 'Kleine Bäckerei',  'standard')
on conflict (email) do nothing;
