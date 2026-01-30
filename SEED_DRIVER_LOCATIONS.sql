-- =====================================================
-- AGREGAR UBICACIONES DE PRUEBA A REPARTIDORES
-- Para que aparezcan en el mapa de Tracking en Vivo
-- =====================================================

-- Activar algunos repartidores y ubicarles en el mapa
UPDATE public.drivers
SET 
  is_on_shift = true,
  status = 'available',
  current_location = jsonb_build_object(
    'lat', 19.5280973 + (random() * 0.02 - 0.01),
    'lng', -96.8953576 + (random() * 0.02 - 0.01),
    'accuracy', 10,
    'speed', 0,
    'heading', 0,
    'timestamp', NOW()
  )
WHERE id IN (
  SELECT id FROM public.drivers LIMIT 5
);

-- Crear algunos turnos activos para los repartidores
INSERT INTO public.driver_shifts (driver_id, check_in_at, check_in_location, status)
SELECT 
  id,
  NOW() - interval '2 hours',
  jsonb_build_object(
    'lat', 19.5280973,
    'lng', -96.8953576,
    'accuracy', 10
  ),
  'active'
FROM public.drivers
WHERE is_on_shift = true
ON CONFLICT DO NOTHING;

-- Actualizar algunos repartidores como "ocupados" (en ruta)
UPDATE public.drivers
SET status = 'busy'
WHERE id IN (
  SELECT id FROM public.drivers WHERE is_on_shift = true LIMIT 2
);

-- Verificar los datos de repartidores
SELECT 
  id,
  full_name,
  status,
  is_on_shift,
  (current_location->>'lat')::numeric AS latitude,
  (current_location->>'lng')::numeric AS longitude,
  (current_location->>'timestamp')::timestamptz AS last_update
FROM public.drivers
WHERE is_on_shift = true
ORDER BY full_name;

-- Verificar turnos activos
SELECT 
  ds.id,
  d.full_name,
  ds.check_in_at,
  ds.status
FROM public.driver_shifts ds
JOIN public.drivers d ON ds.driver_id = d.id
WHERE ds.status = 'active'
ORDER BY ds.check_in_at DESC;

-- Resumen final
SELECT 
  COUNT(*) FILTER (WHERE is_on_shift = true) as repartidores_activos,
  COUNT(*) FILTER (WHERE status = 'available') as disponibles,
  COUNT(*) FILTER (WHERE status = 'busy') as en_ruta,
  COUNT(*) FILTER (WHERE current_location IS NOT NULL) as con_ubicacion
FROM public.drivers;

-- =====================================================
-- RESULTADO ESPERADO:
-- - 5 repartidores activos con ubicaciones
-- - 2 marcados como "en ruta" (busy)
-- - 3 marcados como "disponibles" (available)
-- - Todos con ubicaciones cerca de Xalapa (19.528, -96.895)
-- =====================================================
