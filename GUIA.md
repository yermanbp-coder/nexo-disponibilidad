# Puesta en marcha (unos 10 minutos, todo gratis)

Ahora la web funciona en **modo demo**: cada uno solo ve sus propios cambios. Para que todo el grupo comparta la misma tabla:

## 1. Base de datos (Supabase)
1. Entra en https://supabase.com → **Start your project** → crea una cuenta.
2. **New project**: ponle un nombre (p. ej. `nexo-disponibilidad`) y una contraseña de base de datos. La contraseña no hace falta en la web, pero guárdala. Región: **Europe (Frankfurt o Paris)**.
3. Cuando se cree, abre **SQL Editor** → **New query**, pega todo `supabase.sql` y pulsa **Run**.
   Así se crea la tabla y se cargan los datos de la semana del 18 al 24 de diciembre.
4. Ve a **Project Settings → API** y copia:
   - **Project URL** (`https://xxxx.supabase.co`)
   - **anon public key** (una clave larga que empieza por `eyJ…`, o `sb_publishable_…`)
5. Pégalas en `index.html`, arriba del todo:
   ```js
   const SUPABASE_URL = "https://xxxx.supabase.co";
   const SUPABASE_ANON_KEY = "eyJ...";
   ```
   La clave «anon/publishable» está pensada para ir en una web pública. **No uses nunca la `service_role` / `secret`.**

## 2. Publicar la web (Netlify)
1. Entra en https://app.netlify.com/drop e inicia sesión.
2. Arrastra la carpeta `dayz-disponibilidad` a la página.
3. Te da un enlace del tipo `https://nombre-raro.netlify.app`. En **Site configuration → Change site name** puedes cambiarlo a algo como `nexo-dayz`.
4. Pasa ese enlace al grupo por Discord.

Si más adelante cambias algo en `index.html`, vuelve a arrastrar la carpeta en **Deploys** del mismo sitio.

## Cómo funciona
- Cada uno toca su nombre en «Jugadores» y lo arrastra a una franja, o toca directamente la franja.
- Un jugador solo puede estar una vez por franja, pero sí en varias franjas del mismo día.
- Los **4 primeros en apuntarse** salen en **verde** y son los que juegan. Del 5.º en adelante salen en **gris** (reserva).
- Si uno de los verdes se quita, el primero en gris pasa a verde.
- Con las flechas `‹ ›` se cambia de semana. Las semanas van de viernes a jueves.
- No hay contraseña: cualquiera con el enlace puede mover cualquier nombre. Si alguna vez da problemas, se puede añadir un PIN por jugador.

## Añadir o quitar jugadores
- `index.html`: lista `PLAYERS`.
- Supabase: la lista de nombres permitidos (está explicado al final de `supabase.sql`).

## Contraseña del grupo
La web pide una contraseña común, que se comprueba en Supabase (no en la página). Para ponerla o cambiarla:
Supabase → SQL Editor → `select public.set_password('nueva-contraseña');` → Run.
Cada navegador la recuerda. Al cambiarla, a todos se les vuelve a pedir.
