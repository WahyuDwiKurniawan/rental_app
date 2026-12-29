create table if not exists public.rentals (
  id            uuid primary key,                       
  user_id       uuid not null default auth.uid()
                references auth.users (id) on delete cascade,
  customer_name text not null check (length(trim(customer_name)) > 0),
  car_id        text not null,
  duration_days int  not null check (duration_days between 1 and 365),
  status        text not null default 'active'
                check (status in ('active', 'completed')),
  created_at    timestamptz not null default now()
);

alter table public.rentals enable row level security;

-- Setiap pengguna hanya bisa melihat dan mengubah sewa miliknya sendiri.
create policy "rentals_select_own" on public.rentals
  for select to authenticated using (auth.uid() = user_id);

create policy "rentals_insert_own" on public.rentals
  for insert to authenticated with check (auth.uid() = user_id);

create policy "rentals_update_own" on public.rentals
  for update to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "rentals_delete_own" on public.rentals
  for delete to authenticated using (auth.uid() = user_id);

grant usage on schema public to authenticated;
grant select, insert, update, delete on public.rentals to authenticated;

