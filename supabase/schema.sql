-- ============================================================
-- ConsentiDogs Tampico — esquema de sincronización (Supabase)
-- Ejecutar completo en el SQL Editor del proyecto Supabase.
--
-- Modelo de seguridad:
--   * Público (anon, sin cuenta): leer precios, configuración y
--     reseñas; crear citas, reseñas y canjes; leer/crear/actualizar
--     puntos identificados por teléfono.
--   * Administradora (usuario autenticado de Supabase Auth):
--     escribir precios y configuración, leer y actualizar citas.
--
-- LIMITACIÓN HONESTA (puntos): el saldo de fidelidad se identifica
-- solo por número de teléfono, sin contraseña del cliente. Es un
-- programa de puntos de bajo riesgo (descuento/baño gratis), pero
-- alguien que conozca el teléfono de un cliente podría consultar
-- o alterar su saldo desde la API pública. Si el negocio crece,
-- migrar a cuentas de cliente con Supabase Auth y políticas por
-- usuario. Igual con citas/reseñas/canjes: cualquiera puede crear
-- registros (spam posible); la administradora los revisa en el
-- panel y la cita real se confirma por WhatsApp.
--
-- IMPORTANTE: cualquier usuario autenticado cuenta como admin.
-- Crear SOLO la cuenta de la administradora y desactivar el
-- registro público (Authentication > Providers > Email >
-- "Allow new users to sign up" apagado) después de crearla,
-- o nadie más debe poder registrarse.
-- ============================================================

create extension if not exists pgcrypto;

-- ---------- precios ----------
create table if not exists public.precios (
  id          text primary key,          -- id del servicio en la app
  precio      numeric,                   -- null = "Por confirmar"
  actualizado timestamptz not null default now()
);

-- ---------- configuración (datos de transferencia, etc.) ----------
create table if not exists public.configuracion (
  clave text primary key,                -- 'banco' | 'titular' | 'clabe'
  valor text
);

-- ---------- citas ----------
create table if not exists public.citas (
  id            uuid primary key default gen_random_uuid(),
  creada        timestamptz not null default now(),
  servicio      text not null,
  fecha         date not null,
  hora          text not null,
  dueno         text not null,
  telefono      text not null,
  perro         text not null,
  raza          text,
  edad          text,
  alergias      text,
  observaciones text,
  estado        text not null default 'apartada',   -- apartada | completada
  pago          text,
  pago_estado   text not null default 'pendiente'   -- pendiente | aprobado | rechazado
);

-- ---------- reseñas ----------
create table if not exists public.resenas (
  id         uuid primary key default gen_random_uuid(),
  creada     timestamptz not null default now(),
  nombre     text,
  estrellas  int not null check (estrellas between 1 and 5),
  comentario text not null
);

-- ---------- puntos de fidelidad (por teléfono) ----------
create table if not exists public.puntos (
  telefono    text primary key,
  saldo       int not null default 0 check (saldo >= 0),
  actualizado timestamptz not null default now()
);

-- ---------- canjes ----------
create table if not exists public.canjes (
  id       uuid primary key default gen_random_uuid(),
  creada   timestamptz not null default now(),
  telefono text,
  tipo     text not null,                -- 'bano' | 'descuento'
  nombre   text not null,
  costo    int not null,
  codigo   text not null
);

-- ============================================================
-- Row Level Security
-- ============================================================
alter table public.precios       enable row level security;
alter table public.configuracion enable row level security;
alter table public.citas         enable row level security;
alter table public.resenas       enable row level security;
alter table public.puntos        enable row level security;
alter table public.canjes        enable row level security;

-- precios: lectura pública, escritura solo admin autenticada
drop policy if exists precios_lectura_publica on public.precios;
create policy precios_lectura_publica on public.precios
  for select to anon, authenticated using (true);

drop policy if exists precios_escritura_admin on public.precios;
create policy precios_escritura_admin on public.precios
  for all to authenticated using (true) with check (true);

-- configuracion: lectura pública, escritura solo admin autenticada
drop policy if exists configuracion_lectura_publica on public.configuracion;
create policy configuracion_lectura_publica on public.configuracion
  for select to anon, authenticated using (true);

drop policy if exists configuracion_escritura_admin on public.configuracion;
create policy configuracion_escritura_admin on public.configuracion
  for all to authenticated using (true) with check (true);

-- citas: cualquiera puede crear; solo admin lee y actualiza
drop policy if exists citas_crear_publico on public.citas;
create policy citas_crear_publico on public.citas
  for insert to anon, authenticated with check (true);

drop policy if exists citas_admin on public.citas;
create policy citas_admin on public.citas
  for select to authenticated using (true);

drop policy if exists citas_actualizar_admin on public.citas;
create policy citas_actualizar_admin on public.citas
  for update to authenticated using (true) with check (true);

-- reseñas: lectura y creación públicas
drop policy if exists resenas_lectura_publica on public.resenas;
create policy resenas_lectura_publica on public.resenas
  for select to anon, authenticated using (true);

drop policy if exists resenas_crear_publico on public.resenas;
create policy resenas_crear_publico on public.resenas
  for insert to anon, authenticated with check (true);

-- puntos: lectura/creación/actualización públicas por teléfono
-- (ver limitación documentada arriba)
drop policy if exists puntos_lectura_publica on public.puntos;
create policy puntos_lectura_publica on public.puntos
  for select to anon, authenticated using (true);

drop policy if exists puntos_crear_publico on public.puntos;
create policy puntos_crear_publico on public.puntos
  for insert to anon, authenticated with check (true);

drop policy if exists puntos_actualizar_publico on public.puntos;
create policy puntos_actualizar_publico on public.puntos
  for update to anon, authenticated using (true) with check (true);

-- canjes: creación pública; lectura solo admin (para verificar códigos)
drop policy if exists canjes_crear_publico on public.canjes;
create policy canjes_crear_publico on public.canjes
  for insert to anon, authenticated with check (true);

drop policy if exists canjes_lectura_admin on public.canjes;
create policy canjes_lectura_admin on public.canjes
  for select to authenticated using (true);

-- ============================================================
-- Semilla: servicios con precio "por confirmar" (null).
-- Los ids coinciden con SERVICIOS en la app.
-- ============================================================
insert into public.precios (id, precio) values
  ('bano',        null),
  ('corte',       null),
  ('unas',        null),
  ('oidos',       null),
  ('tratamiento', null),
  ('basico',      null),
  ('completo',    null)
on conflict (id) do nothing;

insert into public.configuracion (clave, valor) values
  ('banco',   null),
  ('titular', null),
  ('clabe',   null)
on conflict (clave) do nothing;

-- Permisos de acceso por rol (RLS filtra las filas; sin GRANT no hay acceso)
grant select on public.precios, public.configuracion, public.resenas to anon, authenticated;
grant insert on public.citas, public.resenas, public.canjes to anon, authenticated;
grant select, insert, update on public.puntos to anon, authenticated;
grant insert, update, delete on public.precios, public.configuracion to authenticated;
grant select, update on public.citas to authenticated;
grant select on public.canjes to authenticated;
