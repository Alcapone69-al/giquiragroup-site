-- Giquira Group · Faturação — esquema da base de dados (Supabase / Postgres)
-- Só os emails da tabela members podem criar conta e ver ou alterar dados.

create table if not exists public.members (
  email text primary key check (email = lower(email)),
  role text not null default 'staff' check (role in ('admin','staff')),
  added_at timestamptz not null default now()
);
create table if not exists public.settings (id text primary key, data jsonb not null, updated_at timestamptz not null default now());
create table if not exists public.clients  (id text primary key, data jsonb not null, updated_at timestamptz not null default now());
create table if not exists public.products (id text primary key, data jsonb not null, updated_at timestamptz not null default now());
create table if not exists public.docs     (id text primary key, data jsonb not null, updated_at timestamptz not null default now());
create table if not exists public.counters (key text primary key, last int not null default 0);

create or replace function public.is_member() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.members where email = lower(coalesce(auth.jwt() ->> 'email', '')));
$$;
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.members where email = lower(coalesce(auth.jwt() ->> 'email', '')) and role = 'admin');
$$;

-- numeração sequencial sem repetições, mesmo com várias pessoas a emitir ao mesmo tempo
create or replace function public.next_seq(p_key text, p_min int) returns int
language plpgsql security definer set search_path = public as $$
declare n int;
begin
  if not public.is_member() then raise exception 'not allowed'; end if;
  insert into public.counters(key, last) values (p_key, greatest(p_min, 1))
  on conflict (key) do update set last = greatest(public.counters.last + 1, p_min)
  returning last into n;
  return n;
end $$;

-- só emails autorizados podem criar conta
create or replace function public.gate_signup() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if not exists (select 1 from public.members where email = lower(new.email)) then
    raise exception 'Email não autorizado';
  end if;
  return new;
end $$;
drop trigger if exists gate_signup on auth.users;
create trigger gate_signup before insert on auth.users for each row execute function public.gate_signup();

-- não deixar ficar sem administradores
create or replace function public.keep_one_admin() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if (tg_op = 'DELETE' and old.role = 'admin') or (tg_op = 'UPDATE' and old.role = 'admin' and new.role <> 'admin') then
    if (select count(*) from public.members where role = 'admin') <= 1 then
      raise exception 'Tem de haver pelo menos um administrador';
    end if;
  end if;
  return coalesce(new, old);
end $$;
drop trigger if exists keep_one_admin on public.members;
create trigger keep_one_admin before update or delete on public.members for each row execute function public.keep_one_admin();

alter table public.members  enable row level security;
alter table public.settings enable row level security;
alter table public.clients  enable row level security;
alter table public.products enable row level security;
alter table public.docs     enable row level security;
alter table public.counters enable row level security;

drop policy if exists m_read on public.members;   create policy m_read  on public.members for select to authenticated using (public.is_member());
drop policy if exists m_ins  on public.members;   create policy m_ins   on public.members for insert to authenticated with check (public.is_admin());
drop policy if exists m_upd  on public.members;   create policy m_upd   on public.members for update to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists m_del  on public.members;   create policy m_del   on public.members for delete to authenticated using (public.is_admin());

do $$ declare t text; begin
  foreach t in array array['settings','clients','products','docs'] loop
    execute format('drop policy if exists %1$s_all on public.%1$s', t);
    execute format('create policy %1$s_all on public.%1$s for all to authenticated using (public.is_member()) with check (public.is_member())', t);
  end loop;
end $$;

revoke all on function public.next_seq(text,int) from public, anon;
grant execute on function public.next_seq(text,int) to authenticated;
revoke all on function public.gate_signup() from public, anon, authenticated;
revoke all on function public.keep_one_admin() from public, anon, authenticated;

-- atualizações em tempo real
do $$ begin
  begin alter publication supabase_realtime add table public.settings, public.clients, public.products, public.docs, public.members; exception when others then null; end;
end $$;

-- primeiro administrador
insert into public.members(email, role) values ('yassinibrahimo69@gmail.com', 'admin') on conflict do nothing;
