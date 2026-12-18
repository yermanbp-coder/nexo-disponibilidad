-- Disponibilidad de jugadores · Nexo
-- Pegar entero en Supabase → SQL Editor → Run.

create table if not exists public.signups (
  id          bigint generated always as identity primary key,
  week        date        not null,                       -- viernes que abre la semana
  day         smallint    not null check (day between 0 and 6),
  slot        text        not null check (slot in ('manana','tarde','noche')),
  player      text        not null check (player in
                ('Yerman','Peroniax','AlexNorte','Lira','pucheee11','Kingra','Sergi','PuMuKy','iiaannn')),
  created_at  timestamptz not null default now(),         -- orden de llegada: los 4 primeros juegan
  unique (week, day, slot, player)                        -- un jugador una sola vez por franja
);

alter table public.signups enable row level security;

drop policy if exists "leer" on public.signups;
drop policy if exists "apuntarse" on public.signups;
drop policy if exists "quitarse" on public.signups;
create policy "leer"      on public.signups for select to anon using (true);
create policy "apuntarse" on public.signups for insert to anon with check (true);
create policy "quitarse"  on public.signups for delete to anon using (true);

-- Permisos para la web (la clave pública «anon»)
grant usage on schema public to anon;
grant select, insert, delete on public.signups to anon;

-- Avisos en tiempo real a todos los que tengan la web abierta
alter publication supabase_realtime add table public.signups;

-- Si se añade un jugador nuevo al grupo, ampliar la lista así (y también en index.html → PLAYERS):
-- alter table public.signups drop constraint signups_player_check;
-- alter table public.signups add constraint signups_player_check check (player in ('Yerman', ..., 'NuevoJugador'));


-- ===== Datos de la semana 18–24 dic 2026 (los de la imagen), en el mismo orden =====
-- day: 0 = vie 18, 1 = sáb 19, 2 = dom 20, 3 = lun 21, 4 = mar 22, 5 = mié 23, 6 = jue 24
insert into public.signups (week, day, slot, player)
select '2026-12-18'::date, v.day, v.slot, v.player
from (values
  (0,'tarde','Yerman'),(0,'tarde','Peroniax'),(0,'tarde','AlexNorte'),(0,'tarde','Lira'),
  (0,'noche','Peroniax'),(0,'noche','pucheee11'),(0,'noche','Kingra'),
  (1,'manana','Peroniax'),(1,'manana','Kingra'),
  (1,'tarde','Yerman'),(1,'tarde','Peroniax'),(1,'tarde','Lira'),(1,'tarde','Kingra'),
  (1,'noche','Peroniax'),(1,'noche','Sergi'),(1,'noche','Kingra'),
  (2,'manana','Peroniax'),(2,'manana','Sergi'),(2,'manana','Kingra'),
  (2,'tarde','Yerman'),(2,'tarde','Sergi'),(2,'tarde','Lira'),(2,'tarde','Kingra'),
  (2,'noche','Peroniax'),(2,'noche','PuMuKy'),(2,'noche','Sergi'),(2,'noche','Kingra'),
  (3,'manana','pucheee11'),(3,'manana','Sergi'),(3,'manana','Kingra'),
  (3,'tarde','Yerman'),(3,'tarde','AlexNorte'),(3,'tarde','pucheee11'),(3,'tarde','Sergi'),
  (3,'noche','AlexNorte'),(3,'noche','pucheee11'),(3,'noche','Sergi'),(3,'noche','Kingra'),
  (4,'manana','pucheee11'),(4,'manana','iiaannn'),(4,'manana','Kingra'),
  (4,'tarde','Yerman'),(4,'tarde','AlexNorte'),(4,'tarde','pucheee11'),
  (4,'noche','AlexNorte'),(4,'noche','pucheee11'),(4,'noche','PuMuKy'),(4,'noche','iiaannn'),(4,'noche','Sergi'),(4,'noche','Kingra'),
  (5,'manana','pucheee11'),(5,'manana','PuMuKy'),(5,'manana','iiaannn'),(5,'manana','Kingra'),
  (5,'tarde','Yerman'),(5,'tarde','Peroniax'),(5,'tarde','pucheee11'),(5,'tarde','PuMuKy'),
  (5,'noche','Peroniax'),(5,'noche','pucheee11'),(5,'noche','PuMuKy'),(5,'noche','iiaannn'),(5,'noche','Sergi'),(5,'noche','Kingra'),
  (6,'manana','pucheee11'),(6,'manana','PuMuKy'),(6,'manana','iiaannn'),(6,'manana','Kingra'),
  (6,'tarde','Yerman'),(6,'tarde','Peroniax'),(6,'tarde','pucheee11'),(6,'tarde','PuMuKy'),
  (6,'noche','Peroniax'),(6,'noche','pucheee11'),(6,'noche','PuMuKy'),(6,'noche','iiaannn'),(6,'noche','Sergi'),(6,'noche','Kingra')
) as v(day, slot, player)
on conflict do nothing;
