-- ============================================================
-- ConsentiDogs Tampico — migración v1.6
-- Ejecutar completo en el SQL Editor del proyecto Supabase
-- "consentidogs" (ref vweddychhwlahzvaeziw).
-- Es seguro ejecutarlo más de una vez.
--
-- Qué agrega:
--   1. Promoción de temporada editable por la administradora
--      (clave 'promo_temporada' en configuracion; nace vacía =
--      la app muestra "por confirmar", sin prometer descuentos).
--   2. horas_ocupadas(fecha): devuelve SOLO las horas ya
--      apartadas ese día, sin nombres ni teléfonos, para que
--      la app marque "ocupado" al agendar. Las citas siguen
--      privadas: solo la administradora puede leerlas.
--   3. cancelar_cita(id, telefono): el cliente cancela su
--      propia cita en 1 toque; solo funciona si el id y el
--      teléfono coinciden con la cita guardada.
-- ============================================================

insert into public.configuracion (clave, valor) values
  ('promo_temporada', null)
on conflict (clave) do nothing;

-- ---------- horas ocupadas (sin datos personales) ----------
create or replace function public.horas_ocupadas(p_fecha date)
returns table(hora text)
language sql
security definer
set search_path = public
as $$
  select c.hora
  from public.citas c
  where c.fecha = p_fecha
    and c.estado <> 'cancelada';
$$;

revoke all on function public.horas_ocupadas(date) from public;
grant execute on function public.horas_ocupadas(date) to anon, authenticated;

-- ---------- cancelar mi cita (id + teléfono deben coincidir) ----------
create or replace function public.cancelar_cita(p_id uuid, p_telefono text)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare
  afectadas int;
begin
  update public.citas
     set estado = 'cancelada'
   where id = p_id
     and estado = 'apartada'
     and regexp_replace(telefono, '\D', '', 'g')
         = regexp_replace(coalesce(p_telefono, ''), '\D', '', 'g');
  get diagnostics afectadas = row_count;
  return afectadas > 0;
end;
$$;

revoke all on function public.cancelar_cita(uuid, text) from public;
grant execute on function public.cancelar_cita(uuid, text) to anon, authenticated;
