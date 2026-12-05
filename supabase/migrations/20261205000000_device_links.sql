-- Codes that link another device (the e-ink reader, eink/) to the
-- owner's account without signing in there: a signed-in device asks the
-- device-link function for one (it lives ten minutes, is kept here only
-- as its SHA-256, and is taken once); the other device gives it back and
-- gets a session of its own. Only the function (secret key) reads or
-- writes these tables: no policies, nothing granted to anon or
-- authenticated.

create table public.device_links (
  code_hash text primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  email text not null,
  expires_at timestamptz not null,
  created_at timestamptz not null default now()
);
create index device_links_user_id_idx on public.device_links (user_id);
alter table public.device_links enable row level security;
revoke all on public.device_links from anon, authenticated;

-- Wrong codes, counted, so a code cannot be guessed at speed.
create table public.device_link_failures (
  id bigint generated always as identity primary key,
  at timestamptz not null default now()
);
create index device_link_failures_at_idx on public.device_link_failures (at);
alter table public.device_link_failures enable row level security;
revoke all on public.device_link_failures from anon, authenticated;
