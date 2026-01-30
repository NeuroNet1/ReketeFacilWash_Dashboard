-- =====================================================
-- CREAR REPARTIDORES DE PRUEBA
-- =====================================================

-- Insertar 5 repartidores de prueba
INSERT INTO public.drivers (
  full_name,
  email,
  phone,
  status,
  is_on_shift,
  current_location
) VALUES
  (
    'Carlos Ramírez',
    'carlos.ramirez@rkt.com',
    '2281234567',
    'available',
    true,
    jsonb_build_object(
      'lat', 19.5280973 + (random() * 0.02 - 0.01),
      'lng', -96.8953576 + (random() * 0.02 - 0.01),
      'accuracy', 10,
      'speed', 0,
      'heading', 0,
      'timestamp', NOW()
    )
  ),
  (
    'María González',
    'maria.gonzalez@rkt.com',
    '2281234568',
    'available',
    true,
    jsonb_build_object(
      'lat', 19.5280973 + (random() * 0.02 - 0.01),
      'lng', -96.8953576 + (random() * 0.02 - 0.01),
      'accuracy', 10,
      'speed', 15,
      'heading', 45,
      'timestamp', NOW()
    )
  ),
  (
    'José Hernández',
    'jose.hernandez@rkt.com',
    '2281234569',
    'busy',
    true,
    jsonb_build_object(
      'lat', 19.5280973 + (random() * 0.02 - 0.01),
      'lng', -96.8953576 + (random() * 0.02 - 0.01),
      'accuracy', 10,
      'speed', 25,
      'heading', 90,
      'timestamp', NOW()
    )
  ),
  (
    'Ana Martínez',
    'ana.martinez@rkt.com',
    '2281234570',
    'available',
    true,
    jsonb_build_object(
      'lat', 19.5280973 + (random() * 0.02 - 0.01),
      'lng', -96.8953576 + (random() * 0.02 - 0.01),
      'accuracy', 10,
      'speed', 0,
      'heading', 0,
      'timestamp', NOW()
    )
  ),
  (
    'Luis Torres',
    'luis.torres@rkt.com',
    '2281234571',
    'busy',
    true,
    jsonb_build_object(
      'lat', 19.5280973 + (random() * 0.02 - 0.01),
      'lng', -96.8953576 + (random() * 0.02 - 0.01),
      'accuracy', 10,
      'speed', 30,
      'heading', 180,
      'timestamp', NOW()
    )
  );

-- Crear turnos activos para todos los repartidores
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
  AND email IN (
    'carlos.ramirez@rkt.com',
    'maria.gonzalez@rkt.com',
    'jose.hernandez@rkt.com',
    'ana.martinez@rkt.com',
    'luis.torres@rkt.com'
  )
ON CONFLICT DO NOTHING;

-- Verificar repartidores creados
SELECT 
  id,
  full_name,
  email,
  phone,
  status,
  is_on_shift,
  (current_location->>'lat')::numeric AS latitude,
  (current_location->>'lng')::numeric AS longitude,
  (current_location->>'speed')::numeric AS speed
FROM public.drivers
WHERE email IN (
  'carlos.ramirez@rkt.com',
  'maria.gonzalez@rkt.com',
  'jose.hernandez@rkt.com',
  'ana.martinez@rkt.com',
  'luis.torres@rkt.com'
)
ORDER BY full_name;

-- Resumen general
SELECT 
  COUNT(*) as total_repartidores,
  COUNT(*) FILTER (WHERE is_on_shift = true) as activos,
  COUNT(*) FILTER (WHERE status = 'available') as disponibles,
  COUNT(*) FILTER (WHERE status = 'busy') as en_ruta,
  COUNT(*) FILTER (WHERE current_location IS NOT NULL) as con_ubicacion
FROM public.drivers;

-- =====================================================
-- RESULTADO ESPERADO:
-- - 5 nuevos repartidores creados
-- - Todos activos (is_on_shift = true)
-- - 3 disponibles, 2 en ruta
-- - Todos con ubicaciones cerca de Xalapa
-- - Turnos activos creados
-- =====================================================
