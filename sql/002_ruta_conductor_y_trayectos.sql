-- =====================================================================
-- MIGRACIÓN: conductor como texto + trayectos con origen y destino
-- Ejecutar en Supabase > SQL Editor, después de 001_ruta_logistica.sql.
-- Se puede ejecutar más de una vez sin problema: solo agrega columnas
-- si no existen y no borra datos.
-- =====================================================================

-- El conductor se elige de una lista fija (Oscar Muñoz, Camilo Restrepo,
-- Edwin Lopez) o se escribe en "Otro", así que se guarda como texto.
alter table public.ruta_logistica_dia
  add column if not exists conductor text;

-- Cada trayecto de la ruta tiene su hora (hora_estimada), origen y destino.
-- La columna "lugar" se sigue llenando con el destino por compatibilidad.
alter table public.ruta_logistica_paradas
  add column if not exists origen text;

alter table public.ruta_logistica_paradas
  add column if not exists destino text;
