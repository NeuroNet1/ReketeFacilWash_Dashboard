-- Actualizar el perfil del usuario admin para agregar full_name
UPDATE public.profiles
SET full_name = 'Administrador RKT'
WHERE email = 'admin@rkt.com';

-- Verificar que se actualizó
SELECT id, email, full_name, created_at
FROM public.profiles
WHERE email = 'admin@rkt.com';
