-- Budget Tracker: database setup
-- Where to run it: Supabase dashboard > SQL Editor > New query > paste all of this > Run.
-- Run it once. If you see "already exists" errors, it has run before.

-- 1. Tables ------------------------------------------------------------

create table public.statements (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null default auth.uid() references auth.users(id) on delete cascade,
  file_name    text,
  bank         text,
  period_start date,
  period_end   date,
  uploaded_at  timestamptz not null default now()
);

create table public.transactions (
  id                   uuid primary key default gen_random_uuid(),
  user_id              uuid not null default auth.uid() references auth.users(id) on delete cascade,
  statement_id         uuid references public.statements(id) on delete cascade,
  transaction_date     timestamp not null,            -- date and time exactly as on the statement (no time zone shifting)
  description          text not null,
  money_in             numeric(14,2) not null default 0,
  money_out            numeric(14,2) not null default 0,
  balance_after        numeric(14,2),
  channel              text,
  reference            text not null,                 -- the bank's transaction number (or a fingerprint if the bank gives none)
  category             text not null default 'Other',
  category_set_by_user boolean not null default false,
  created_at           timestamptz not null default now(),
  unique (user_id, reference)                         -- stops duplicates when statements overlap
);

create table public.category_rules (
  id              uuid primary key default gen_random_uuid(),
  user_id         uuid not null default auth.uid() references auth.users(id) on delete cascade,
  description_key text not null,
  category        text not null,
  created_at      timestamptz not null default now(),
  unique (user_id, description_key)
);

create index transactions_user_date_idx on public.transactions (user_id, transaction_date desc);

-- 2. Row Level Security: each person can only touch their own rows ------

alter table public.statements     enable row level security;
alter table public.transactions   enable row level security;
alter table public.category_rules enable row level security;

create policy "Users manage their own statements"
  on public.statements for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Users manage their own transactions"
  on public.transactions for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Users manage their own rules"
  on public.category_rules for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- 3. Permissions for the Data API: logged-in users only, nobody else ---

grant select, insert, update, delete on public.statements     to authenticated;
grant select, insert, update, delete on public.transactions   to authenticated;
grant select, insert, update, delete on public.category_rules to authenticated;
