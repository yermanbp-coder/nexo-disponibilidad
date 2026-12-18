-- Contraseña de grupo para la web de disponibilidad.
-- Se ejecuta DESPUÉS de supabase.sql. La web ya no toca la tabla directamente:
-- solo puede usar estas funciones, y todas comprueban la contraseña en el servidor.

create extension if not exists pgcrypto with schema extensions;

create table if not exists public.app_secret (
  id      int  primary key default 1 check (id = 1),
  pw_hash text not null
);
alter table public.app_secret enable row level security;     -- sin políticas: nadie la lee desde la web
revoke all on public.app_secret from anon, authenticated;

-- Cambiar la contraseña (solo desde el SQL Editor de Supabase):
--   select public.set_password('la-contraseña-nueva');
create or replace function public.set_password(new_pw text) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  insert into app_secret (id, pw_hash) values (1, crypt(new_pw, gen_salt('bf')))
  on conflict (id) do update set pw_hash = excluded.pw_hash;
end $$;

create or replace function public._check_pw(pw text) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  if pw is null or not exists (select 1 from app_secret where pw_hash = crypt(pw, pw_hash)) then
    perform pg_sleep(1);                                       -- frena a quien pruebe contraseñas a lo bruto
    raise exception 'bad_password';
  end if;
end $$;

create or replace function public.check_password(pw text) returns boolean
language plpgsql security definer set search_path = public, extensions as $$
begin
  perform _check_pw(pw); return true;
exception when others then return false;
end $$;

create or replace function public.list_signups(pw text, p_week date) returns setof public.signups
language plpgsql security definer set search_path = public, extensions as $$
begin
  perform _check_pw(pw);
  return query select * from signups where week = p_week order by created_at, id;
end $$;

create or replace function public.add_signup(pw text, p_week date, p_day int, p_slot text, p_player text) returns text
language plpgsql security definer set search_path = public, extensions as $$
begin
  perform _check_pw(pw);
  insert into signups (week, day, slot, player) values (p_week, p_day, p_slot, p_player);
  return 'ok';
exception when unique_violation then return 'dup';
end $$;

create or replace function public.remove_signup(pw text, p_id bigint) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  perform _check_pw(pw);
  delete from signups where id = p_id;
end $$;

-- Permisos: la web solo puede llamar a estas cuatro funciones
revoke execute on function public.set_password(text), public._check_pw(text) from public, anon, authenticated;
revoke execute on function public.check_password(text), public.list_signups(text, date),
  public.add_signup(text, date, int, text, text), public.remove_signup(text, bigint) from public;
grant  execute on function public.check_password(text), public.list_signups(text, date),
  public.add_signup(text, date, int, text, text), public.remove_signup(text, bigint) to anon;

-- Cerrar el acceso directo a la tabla
drop policy if exists "leer" on public.signups;
drop policy if exists "apuntarse" on public.signups;
drop policy if exists "quitarse" on public.signups;
revoke all on public.signups from anon, authenticated;
do $$ begin
  alter publication supabase_realtime drop table public.signups;
exception when others then null; end $$;
