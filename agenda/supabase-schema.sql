-- Igreja Promessas | Agenda anual de cultos
-- Execute no SQL Editor do Supabase após criar o projeto.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  phone text not null unique,
  role text not null default 'participant' check (role in ('participant','leader','pastor','admin')),
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.events (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  location text,
  event_date date not null,
  start_time time not null,
  status text not null default 'draft' check (status in ('draft','published','cancelled')),
  created_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists events_date_status_idx on public.events(event_date,status);

create table if not exists public.assignments (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events(id) on delete cascade,
  person_id uuid not null references public.profiles(id) on delete cascade,
  role_label text not null,
  display_name text not null,
  notes text,
  created_at timestamptz not null default now(),
  unique(event_id,person_id,role_label)
);
create index if not exists assignments_person_idx on public.assignments(person_id);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  person_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  body text not null,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create or replace function public.current_role()
returns text language sql stable security definer set search_path=public
as $$ select role from public.profiles where id=auth.uid() and active=true $$;

create or replace function public.is_staff()
returns boolean language sql stable security definer set search_path=public
as $$ select coalesce(public.current_role() in ('admin','pastor'),false) $$;

alter table public.profiles enable row level security;
alter table public.events enable row level security;
alter table public.assignments enable row level security;
alter table public.notifications enable row level security;

drop policy if exists "profiles self or staff read" on public.profiles;
create policy "profiles self or staff read" on public.profiles for select to authenticated
using (id=auth.uid() or public.is_staff());
drop policy if exists "staff manage profiles" on public.profiles;
create policy "staff manage profiles" on public.profiles for all to authenticated
using (public.is_staff()) with check (public.is_staff());

drop policy if exists "published events public read" on public.events;
create policy "published events public read" on public.events for select to anon,authenticated
using (status='published' or public.is_staff());
drop policy if exists "staff manage events" on public.events;
create policy "staff manage events" on public.events for all to authenticated
using (public.is_staff()) with check (public.is_staff());

drop policy if exists "published assignments public read" on public.assignments;
create policy "published assignments public read" on public.assignments for select to anon,authenticated
using (exists(select 1 from public.events e where e.id=event_id and e.status='published') or public.is_staff());
drop policy if exists "participant own assignments read" on public.assignments;
create policy "participant own assignments read" on public.assignments for select to authenticated
using (person_id=auth.uid() or public.is_staff());
drop policy if exists "staff manage assignments" on public.assignments;
create policy "staff manage assignments" on public.assignments for all to authenticated
using (public.is_staff()) with check (public.is_staff());

drop policy if exists "own notifications read" on public.notifications;
create policy "own notifications read" on public.notifications for select to authenticated using(person_id=auth.uid() or public.is_staff());
drop policy if exists "own notifications update" on public.notifications;
create policy "own notifications update" on public.notifications for update to authenticated using(person_id=auth.uid()) with check(person_id=auth.uid());

-- IMPORTANTE: cadastre o primeiro administrador somente depois de criar o usuário
-- em Authentication > Users. Substitua o UUID pelo ID real:
-- insert into public.profiles(id,full_name,phone,role)
-- values ('UUID-DO-USUARIO','Nome do pastor','+55DDDNUMERO','admin');
--
-- Para criar usuários pelo painel, implemente uma Edge Function que use a
-- SUPABASE_SERVICE_ROLE_KEY apenas no servidor. Nunca coloque essa chave no HTML.
