-- =====================================================
-- FUNCIÓN PARA CREAR REPARTIDORES
-- Crea usuario en auth.users y registro en drivers
-- =====================================================

CREATE OR REPLACE FUNCTION public.create_driver_user(
  p_email TEXT,
  p_password TEXT,
  p_full_name TEXT,
  p_phone TEXT,
  p_assigned_zone TEXT
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id UUID;
  v_encrypted_password TEXT;
BEGIN
  -- Generar ID para el nuevo usuario
  v_user_id := gen_random_uuid();
  
  -- Encriptar contraseña
  v_encrypted_password := crypt(p_password, gen_salt('bf'));
  
  -- Insertar en auth.users
  INSERT INTO auth.users (
    instance_id,
    id,
    aud,
    role,
    email,
    encrypted_password,
    email_confirmed_at,
    raw_app_meta_data,
    raw_user_meta_data,
    created_at,
    updated_at,
    confirmation_token,
    email_change,
    email_change_token_new,
    recovery_token
  ) VALUES (
    '00000000-0000-0000-0000-000000000000',
    v_user_id,
    'authenticated',
    'authenticated',
    p_email,
    v_encrypted_password,
    NOW(), -- Email confirmado automáticamente
    '{"provider":"email","providers":["email"]}',
    jsonb_build_object('full_name', p_full_name, 'user_type', 'driver'),
    NOW(),
    NOW(),
    '',
    '',
    '',
    ''
  );
  
  -- Insertar en profiles
  INSERT INTO public.profiles (id, email, full_name, phone)
  VALUES (v_user_id, p_email, p_full_name, p_phone);
  
  -- Insertar en drivers
  INSERT INTO public.drivers (
    user_id,
    full_name,
    email,
    phone,
    assigned_zone,
    status,
    rating,
    total_deliveries
  ) VALUES (
    v_user_id,
    p_full_name,
    p_email,
    p_phone,
    p_assigned_zone,
    'available',
    5.0,
    0
  );
  
  RETURN v_user_id;
EXCEPTION
  WHEN OTHERS THEN
    RAISE EXCEPTION 'Error al crear repartidor: %', SQLERRM;
END;
$$;

-- Dar permisos
GRANT EXECUTE ON FUNCTION public.create_driver_user(TEXT, TEXT, TEXT, TEXT, TEXT) TO authenticated;

-- Verificar que se creó
SELECT routine_name, routine_type
FROM information_schema.routines
WHERE routine_schema = 'public'
  AND routine_name = 'create_driver_user';
