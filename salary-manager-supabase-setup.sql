-- Salary Manager: schema multi-user dengan isolasi data menggunakan RLS.
-- Jalankan seluruh isi file ini di Supabase > SQL Editor.

create table if not exists public.salary_records (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  month text not null check (month ~ '^[0-9]{4}-[0-9]{2}$'),
  amount bigint not null default 0 check (amount >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint salary_records_user_month_unique unique (user_id, month)
);

create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  description text not null check (char_length(description) between 1 and 70),
  type text not null check (type in ('income', 'expense')),
  category text not null,
  amount bigint not null check (amount > 0),
  transaction_date date not null,
  created_at timestamptz not null default now()
);

create index if not exists salary_records_user_id_idx
  on public.salary_records(user_id);

create index if not exists transactions_user_date_idx
  on public.transactions(user_id, transaction_date desc);

alter table public.salary_records enable row level security;
alter table public.transactions enable row level security;

drop policy if exists "Users manage their own salary records" on public.salary_records;
create policy "Users manage their own salary records"
  on public.salary_records
  for all
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users manage their own transactions" on public.transactions;
create policy "Users manage their own transactions"
  on public.transactions
  for all
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

grant select, insert, update, delete on public.salary_records to authenticated;
grant select, insert, update, delete on public.transactions to authenticated;
