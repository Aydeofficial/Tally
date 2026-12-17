-- Run this once in Supabase: SQL Editor > New query > paste > Run.

create table if not exists public.lists (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 80),
  created_at timestamptz not null default now()
);

create table if not exists public.items (
  id uuid primary key default gen_random_uuid(),
  list_id uuid not null references public.lists(id) on delete cascade,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  text text not null check (char_length(trim(text)) between 1 and 300),
  done boolean not null default false,
  due date,
  position integer not null default 0,
  created_at timestamptz not null default now()
);

create index if not exists items_list_idx on public.items(list_id);
create index if not exists lists_user_idx on public.lists(user_id);

alter table public.lists enable row level security;
alter table public.items enable row level security;

-- Lists: a user can only see and change their own rows.
create policy "lists_select_own" on public.lists for select using (user_id = auth.uid());
create policy "lists_insert_own" on public.lists for insert with check (user_id = auth.uid());
create policy "lists_update_own" on public.lists for update using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "lists_delete_own" on public.lists for delete using (user_id = auth.uid());

-- Items: same rule, and an item can only be attached to a list the user owns.
create policy "items_select_own" on public.items for select using (user_id = auth.uid());
create policy "items_insert_own" on public.items for insert with check (
  user_id = auth.uid()
  and exists (select 1 from public.lists l where l.id = list_id and l.user_id = auth.uid())
);
create policy "items_update_own" on public.items for update using (user_id = auth.uid()) with check (
  user_id = auth.uid()
  and exists (select 1 from public.lists l where l.id = list_id and l.user_id = auth.uid())
);
create policy "items_delete_own" on public.items for delete using (user_id = auth.uid());

-- OPTIONAL: skip email confirmation (use if the dashboard has no "Confirm email" switch).
create or replace function public.auto_confirm_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  new.email_confirmed_at := coalesce(new.email_confirmed_at, now());
  return new;
end $$;
drop trigger if exists auto_confirm_user on auth.users;
create trigger auto_confirm_user before insert on auth.users
  for each row execute function public.auto_confirm_user();
