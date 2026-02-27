-- =====================================================
-- Mini HelpDesk — Supabase Schema
-- Выполни этот SQL в Supabase → SQL Editor
-- =====================================================

-- 1. Таблица профилей пользователей
create table public.profiles (
  id        uuid references auth.users on delete cascade primary key,
  email     text not null,
  full_name text not null default '',
  role      text not null default 'user'
            check (role in ('user', 'operator', 'admin')),
  created_at timestamptz default now()
);

-- 2. Таблица заявок
create table public.tickets (
  id          bigserial primary key,
  title       text not null,
  description text not null,
  status      text not null default 'new'
              check (status in ('new', 'in_progress', 'done')),
  priority    text not null default 'medium'
              check (priority in ('low', 'medium', 'high')),
  created_by  uuid references public.profiles(id) on delete set null,
  assigned_to uuid references public.profiles(id) on delete set null,
  created_at  timestamptz default now(),
  updated_at  timestamptz default now()
);

-- 3. Автоматическое создание профиля при регистрации
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer as $$
begin
  insert into public.profiles (id, email, full_name)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'full_name', '')
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- 4. Автообновление updated_at
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger tickets_updated_at
  before update on public.tickets
  for each row execute procedure public.set_updated_at();

-- =====================================================
-- Row Level Security (RLS)
-- =====================================================

alter table public.profiles enable row level security;
alter table public.tickets  enable row level security;

-- PROFILES: каждый видит свой профиль, admin видит все
create policy "profiles_select" on public.profiles for select
  using (
    auth.uid() = id
    or exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
    )
    or exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'operator'
    )
  );

create policy "profiles_update_own" on public.profiles for update
  using (auth.uid() = id);

create policy "profiles_update_admin" on public.profiles for update
  using (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
    )
  );

-- TICKETS: user видит только свои, operator/admin видят все
create policy "tickets_select_own" on public.tickets for select
  using (
    created_by = auth.uid()
    or assigned_to = auth.uid()
    or exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role in ('operator', 'admin')
    )
  );

create policy "tickets_insert" on public.tickets for insert
  with check (auth.uid() is not null);

create policy "tickets_update_operator" on public.tickets for update
  using (
    created_by = auth.uid()
    or exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role in ('operator', 'admin')
    )
  );

create policy "tickets_delete_admin" on public.tickets for delete
  using (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
    )
  );

-- =====================================================
-- Тестовые данные (опционально)
-- После регистрации первого пользователя сделай его admin:
-- update public.profiles set role = 'admin' where email = 'your@email.com';
-- =====================================================
