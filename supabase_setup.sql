-- ================================================================
-- SUPABASE SETUP — Mini HelpDesk v2
-- Выполни этот SQL в Supabase → SQL Editor
-- ================================================================

-- 1. Таблица профилей пользователей
create table if not exists public.profiles (
  id          uuid references auth.users on delete cascade primary key,
  email       text not null,
  full_name   text not null default '',
  role        text not null default 'user'
                check (role in ('user', 'operator', 'admin')),
  created_at  timestamptz default now()
);

-- 2. Таблица заявок
create table if not exists public.tickets (
  id            bigserial primary key,
  title         text not null,
  description   text not null,
  status        text not null default 'new'
                  check (status in ('new', 'in_progress', 'done')),
  priority      text not null default 'medium'
                  check (priority in ('low', 'medium', 'high')),
  created_by    uuid references public.profiles(id) on delete set null,
  assigned_to   uuid references public.profiles(id) on delete set null,
  created_at    timestamptz default now(),
  updated_at    timestamptz default now()
);

-- 3. Автоматически создавать профиль при регистрации
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email, full_name, role)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'full_name', ''),
    coalesce(new.raw_user_meta_data->>'role', 'user')
  );
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- 4. Автоматически обновлять updated_at у заявок
create or replace function public.update_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

drop trigger if exists set_updated_at on public.tickets;
create trigger set_updated_at
  before update on public.tickets
  for each row execute procedure public.update_updated_at();

-- 5. RLS (Row Level Security) — включаем защиту
alter table public.profiles enable row level security;
alter table public.tickets  enable row level security;

-- 6. Политики для profiles
-- Каждый видит свой профиль
create policy "Users can view own profile"
  on public.profiles for select
  using (auth.uid() = id);

-- Операторы и админы видят всех пользователей
create policy "Operators see all profiles"
  on public.profiles for select
  using (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid()
      and p.role in ('operator', 'admin')
    )
  );

-- Только своё можно обновлять
create policy "Users update own profile"
  on public.profiles for update
  using (auth.uid() = id);

-- Админ может обновлять роли
create policy "Admin updates any profile"
  on public.profiles for update
  using (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
    )
  );

-- 7. Политики для tickets
-- Пользователь видит только свои заявки
create policy "User sees own tickets"
  on public.tickets for select
  using (created_by = auth.uid());

-- Оператор и админ видят все заявки
create policy "Operator sees all tickets"
  on public.tickets for select
  using (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid()
      and p.role in ('operator', 'admin')
    )
  );

-- Создавать могут все авторизованные
create policy "Authenticated can create tickets"
  on public.tickets for insert
  with check (auth.uid() is not null);

-- Обновлять могут операторы и автор
create policy "Operator or author can update ticket"
  on public.tickets for update
  using (
    created_by = auth.uid()
    or exists (
      select 1 from public.profiles p
      where p.id = auth.uid()
      and p.role in ('operator', 'admin')
    )
  );

-- Удалять только админ
create policy "Admin can delete tickets"
  on public.tickets for delete
  using (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
    )
  );

-- 8. Тестовые данные (опционально)
-- Создай пользователей через Auth, потом обнови роли:
-- update public.profiles set role = 'admin' where email = 'admin@test.com';
-- update public.profiles set role = 'operator' where email = 'operator@test.com';
