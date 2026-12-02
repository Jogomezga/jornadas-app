-- =====================================================================
-- MIGRACIÓN: Ruta logística (recogida y entrega de material)
-- Ejecutar UNA vez en Supabase > SQL Editor (mismo proyecto de Jornadas
-- y Control-asistencia). Solo crea tablas nuevas: no modifica las existentes.
-- =====================================================================

-- 1) Datos generales del recorrido de cada día (una fila por fecha)
create table if not exists public.ruta_logistica_dia (
  fecha date primary key,
  vehiculo text,
  conductor_id integer references public.colaboradores(id),
  hora_salida time,
  punto_partida text,
  observaciones text,
  actualizado_en timestamptz not null default now()
);

alter table public.ruta_logistica_dia enable row level security;

drop policy if exists "anon_select_ruta_dia" on public.ruta_logistica_dia;
create policy "anon_select_ruta_dia" on public.ruta_logistica_dia
  for select to anon using (true);

drop policy if exists "anon_insert_ruta_dia" on public.ruta_logistica_dia;
create policy "anon_insert_ruta_dia" on public.ruta_logistica_dia
  for insert to anon with check (true);

drop policy if exists "anon_update_ruta_dia" on public.ruta_logistica_dia;
create policy "anon_update_ruta_dia" on public.ruta_logistica_dia
  for update to anon using (true);

-- 2) Paradas de la ruta (recogidas y entregas), en orden
create table if not exists public.ruta_logistica_paradas (
  id uuid primary key default gen_random_uuid(),
  fecha date not null,
  orden integer not null default 0,
  tipo text not null check (tipo in ('recogida','entrega')),
  lugar text not null,                -- proveedor, bodega u obra
  direccion text,
  centro_costo_id integer references public.centros_costo(id),  -- proyecto relacionado (opcional)
  material text,
  hora_estimada time,
  contacto text,                      -- nombre / teléfono de quien recibe o entrega
  observaciones text,
  creado_en timestamptz not null default now()
);

alter table public.ruta_logistica_paradas enable row level security;

drop policy if exists "anon_select_ruta_paradas" on public.ruta_logistica_paradas;
create policy "anon_select_ruta_paradas" on public.ruta_logistica_paradas
  for select to anon using (true);

drop policy if exists "anon_insert_ruta_paradas" on public.ruta_logistica_paradas;
create policy "anon_insert_ruta_paradas" on public.ruta_logistica_paradas
  for insert to anon with check (true);

drop policy if exists "anon_update_ruta_paradas" on public.ruta_logistica_paradas;
create policy "anon_update_ruta_paradas" on public.ruta_logistica_paradas
  for update to anon using (true);

drop policy if exists "anon_delete_ruta_paradas" on public.ruta_logistica_paradas;
create policy "anon_delete_ruta_paradas" on public.ruta_logistica_paradas
  for delete to anon using (true);

create index if not exists idx_ruta_paradas_fecha
  on public.ruta_logistica_paradas (fecha, orden);
