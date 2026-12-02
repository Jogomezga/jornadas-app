-- =====================================================================
-- MIGRACIÓN: vehículo y conductor por trayecto
-- Cada trayecto de la ruta puede hacerlo un conductor distinto en un
-- vehículo distinto. Ejecutar en Supabase > SQL Editor, después de 002.
-- Se puede ejecutar más de una vez: solo agrega columnas si no existen.
-- (Las columnas de ruta_logistica_dia y contacto/observaciones de los
-- trayectos se conservan para no perder datos, pero la app ya no las usa.)
-- =====================================================================

alter table public.ruta_logistica_paradas
  add column if not exists vehiculo text;

alter table public.ruta_logistica_paradas
  add column if not exists conductor text;
