-- =====================================================
-- VERSIÓN SIMPLIFICADA - SOLO CREA EN DRIVERS
-- El usuario se crea manualmente después
-- =====================================================

CREATE OR REPLACE FUNCTION public.create_driver_simple(
  p_full_name TEXT,
  p_email TEXT,
  p_phone TEXT,
  p_assigned_zone TEXT
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_driver_id UUID;
BEGIN
  -- Insertar en drivers SIN user_id (se asignará después)
  INSERT INTO public.drivers (
    full_name,
    email,
    phone,
    assigned_zone,
    status,
    rating,
    total_deliveries
  ) VALUES (
    p_full_name,
    p_email,
    p_phone,
    p_assigned_zone,
    'available',
    5.0,
    0
  )
  RETURNING id INTO v_driver_id;
  
  RETURN v_driver_id;
EXCEPTION
  WHEN OTHERS THEN
    RAISE EXCEPTION 'Error al crear repartidor: %', SQLERRM;
END;
$$;

-- Dar permisos
GRANT EXECUTE ON FUNCTION public.create_driver_simple(TEXT, TEXT, TEXT, TEXT) TO authenticated;

-- Verificar
SELECT routine_name FROM information_schema.routines 
WHERE routine_schema = 'public' AND routine_name = 'create_driver_simple';
