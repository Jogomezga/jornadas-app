# Jornadas App — SAV Ingeniería SAS

App web para **programar la jornada diaria** de los colaboradores: qué turno tiene cada uno, en qué proyecto (centro de costo) trabaja y sus novedades (vacaciones, incapacidad, permiso). Es la fuente de la programación que luego usa la app **Control-asistencia** (repositorio hermano en `../Control-asistencia`).

## Estructura
- Todo está en un solo archivo: `index.html` (HTML + CSS + JavaScript, sin build ni dependencias locales).
- Librerías por CDN: `@supabase/supabase-js@2`, `jspdf 2.5.1`, `xlsx 0.18.5`.
- Para probar basta con abrir `index.html` en el navegador (se conecta a la base de datos real).

## Base de datos (Supabase)
- La URL y la llave `anon` están al inicio del `<script>` (`SUPABASE_URL`, `SUPABASE_KEY`). Es el **mismo proyecto Supabase** que usa Control-asistencia.
- Tablas que usa: `colaboradores`, `centros_costo` (proyectos), `turnos`, `programacion`.
- `programacion` tiene una fila por `fecha + colaborador_id` (los upsert usan `onConflict: 'fecha,colaborador_id'`). Campos clave: `turno_id`, `centro_costo_id`, `centro_costo_id2` (día repartido entre dos proyectos), `hora_entrada_custom`/`hora_salida_custom` (y `...2` para el segundo bloque), `novedad`.
- Ruta logística: tabla `ruta_logistica_paradas` (trayectos del día con `orden`, `hora_estimada`, `origen`, `destino`, `vehiculo`, `conductor`, `tipo` recogida/entrega, `direccion`, `centro_costo_id`, `material`; `lugar` se llena con el destino por compatibilidad). Migraciones en `sql/001…003` (ejecutar en el SQL Editor de Supabase). Control-asistencia no la usa.
- Vehículo y conductor van **por trayecto** y se eligen de listas fijas (`VEHICULOS_RUTA`, `CONDUCTORES_RUTA` en `index.html`) o "Otro" con texto libre; se guardan como texto.
- En desuso (se conservan en la base, la app ya no las usa): tabla `ruta_logistica_dia` y columnas `contacto`/`observaciones` de los trayectos.
- Supabase devuelve máximo 1000 filas por consulta: para rangos grandes usar `fetchTodas()`.
- ⚠️ Cambiar nombres de tablas o columnas rompe también Control-asistencia.

## Pestañas
- **Programar**: asignar turno/proyecto/novedad por colaborador o por proyecto; repetir la programación de otro día; PDF del día.
- **Ruta**: ruta logística del día (recogida y entrega de material): tantos trayectos como se necesiten, cada uno con hora, origen, destino, vehículo, conductor, tipo y material. Sale también en el PDF del día.
- **Reporte**: resumen del día por proyecto.
- **Proyectos**: crear, editar, activar/desactivar centros de costo.
- **Equipo**: crear y activar/desactivar colaboradores (se desactivan, no se borran, para conservar historial).
- Exportaciones: Excel por rango, FIC por proyecto, reporte de quincena.

## Reglas de horario
- Turnos especiales por nombre: `Normal` y `Nocturno` (funciones `horarioNormal()` y `horarioNocturno()`).
- Normal: Lun–Jue 07:00–16:30, Vie 07:00–16:00, Sáb/Dom extra 07:00–16:30.
- Nocturno: 20:00–05:30, viernes 20:00–05:00.
- Descuento de 1 h de almuerzo (`descansoAlmuerzo()`): desde 2026-11-03 se descuenta **todos los días**, incluidos sábado y domingo (igual que Control-asistencia); antes de esa fecha, solo de lunes a viernes.
- Control-asistencia tiene su propia versión de estas reglas (horario vigente desde 2026-11-03). Si cambia el horario de la compañía, revisar ambas apps.

## Forma de trabajo
- Rama única `main`; los cambios se suben directo a `main`.
- Textos de la interfaz y comentarios en español.
