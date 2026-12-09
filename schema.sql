-- run once in the Supabase SQL editor

create table if not exists events (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  ts timestamptz not null,
  lat double precision,
  lng double precision,
  source text not null,
  kind text not null default 'ping',
  payload jsonb default '{}'::jsonb,
  created_at timestamptz default now()
);
create index if not exists events_user_ts on events (user_id, ts);

create table if not exists predictions (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  day date not null,
  kind text not null,
  text text not null,
  value jsonb default '{}'::jsonb,
  outcome text,
  created_at timestamptz default now(),
  unique (user_id, day, kind, text)
);

alter table events enable row level security;
alter table predictions enable row level security;

create policy "own events" on events for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own predictions" on predictions for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
