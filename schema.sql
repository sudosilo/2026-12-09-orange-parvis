-- run once in the Supabase SQL editor

create table if not exists pv_events (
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
create index if not exists pv_events_user_ts on pv_events (user_id, ts);

create table if not exists pv_predictions (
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

alter table pv_events enable row level security;
alter table pv_predictions enable row level security;

create policy "own pv_events" on pv_events for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own pv_predictions" on pv_predictions for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
