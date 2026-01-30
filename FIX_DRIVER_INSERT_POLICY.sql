-- Permitir que admins inserten repartidores
DROP POLICY IF EXISTS "Admins can insert drivers" ON public.drivers;
CREATE POLICY "Admins can insert drivers"
  ON public.drivers FOR INSERT
  TO authenticated
  WITH CHECK (
    public.has_role(auth.uid(), 'super_admin'::app_role) OR 
    public.has_role(auth.uid(), 'admin_ops'::app_role)
  );

-- Verificar políticas de drivers
SELECT 
  policyname,
  cmd,
  permissive,
  roles
FROM pg_policies
WHERE tablename = 'drivers'
ORDER BY policyname;
