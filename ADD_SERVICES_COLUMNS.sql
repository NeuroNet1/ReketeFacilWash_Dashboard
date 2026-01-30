-- =====================================================
-- AGREGAR COLUMNAS FALTANTES A LA TABLA SERVICES
-- Incluye: Tiempo Normal, Tiempo Express, y otras columnas
-- =====================================================

-- 1. Crear ENUM para service_type si no existe
DO $$ BEGIN
  CREATE TYPE public.service_type AS ENUM ('per_kg', 'per_item', 'per_pair');
EXCEPTION WHEN duplicate_object THEN null; END $$;

-- 2. Agregar columnas faltantes a la tabla services
ALTER TABLE public.services 
  ADD COLUMN IF NOT EXISTS service_type public.service_type DEFAULT 'per_item',
  ADD COLUMN IF NOT EXISTS price_per_unit DECIMAL(10,2) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS unit_label TEXT DEFAULT 'pieza',
  ADD COLUMN IF NOT EXISTS estimated_hours INTEGER DEFAULT 48,
  ADD COLUMN IF NOT EXISTS estimated_hours_express INTEGER DEFAULT 24,
  ADD COLUMN IF NOT EXISTS display_order INTEGER DEFAULT 0,
  ADD COLUMN IF NOT EXISTS is_express_available BOOLEAN DEFAULT true,
  ADD COLUMN IF NOT EXISTS express_fee DECIMAL(10,2) DEFAULT 100.00;

-- 3. Actualizar servicios existentes con valores por defecto razonables
UPDATE public.services
SET 
  service_type = COALESCE(service_type, 'per_item'),
  unit_label = COALESCE(unit_label, 'pieza'),
  estimated_hours = COALESCE(estimated_hours, 48),
  estimated_hours_express = COALESCE(estimated_hours_express, 24),
  display_order = COALESCE(display_order, 0),
  is_express_available = COALESCE(is_express_available, true),
  express_fee = COALESCE(express_fee, 100.00)
WHERE service_type IS NULL 
   OR unit_label IS NULL 
   OR estimated_hours IS NULL 
   OR estimated_hours_express IS NULL;

-- 4. Crear índice para mejorar performance
CREATE INDEX IF NOT EXISTS idx_services_category ON public.services(category) WHERE is_active = true;
CREATE INDEX IF NOT EXISTS idx_services_display_order ON public.services(display_order);

-- 5. Verificar las columnas agregadas
SELECT 
  column_name,
  data_type,
  column_default,
  is_nullable
FROM information_schema.columns
WHERE table_schema = 'public' 
  AND table_name = 'services'
ORDER BY ordinal_position;

-- 6. Mostrar servicios actualizados
SELECT 
  id,
  name,
  category,
  service_type,
  base_price,
  estimated_hours as tiempo_normal,
  estimated_hours_express as tiempo_express,
  is_express_available as express_disponible,
  express_fee as cargo_express,
  is_active
FROM public.services
ORDER BY category, display_order, name;

-- =====================================================
-- ✅ MIGRACIÓN COMPLETADA
-- =====================================================

SELECT 'Columnas agregadas exitosamente a la tabla services' as mensaje;
