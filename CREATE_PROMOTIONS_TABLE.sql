-- =====================================================
-- TABLA DE PROMOCIONES
-- =====================================================

CREATE TABLE IF NOT EXISTS public.promotions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  code TEXT NOT NULL UNIQUE,
  description TEXT,
  discount_type TEXT NOT NULL CHECK (discount_type IN ('percentage', 'fixed_amount')),
  discount_value DECIMAL(10,2) NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  is_active BOOLEAN DEFAULT true,
  max_uses INTEGER,
  current_uses INTEGER DEFAULT 0,
  min_order_amount DECIMAL(10,2),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Índices
CREATE INDEX IF NOT EXISTS idx_promotions_code ON public.promotions(code);
CREATE INDEX IF NOT EXISTS idx_promotions_active ON public.promotions(is_active) WHERE is_active = true;
CREATE INDEX IF NOT EXISTS idx_promotions_dates ON public.promotions(start_date, end_date);

-- RLS
ALTER TABLE public.promotions ENABLE ROW LEVEL SECURITY;

-- Políticas: Todos pueden ver promociones activas
DROP POLICY IF EXISTS "Anyone can view active promotions" ON public.promotions;
CREATE POLICY "Anyone can view active promotions"
  ON public.promotions FOR SELECT
  TO authenticated
  USING (true);

-- Solo admins pueden crear promociones
DROP POLICY IF EXISTS "Admins can insert promotions" ON public.promotions;
CREATE POLICY "Admins can insert promotions"
  ON public.promotions FOR INSERT
  TO authenticated
  WITH CHECK (
    public.has_role(auth.uid(), 'super_admin'::app_role) OR 
    public.has_role(auth.uid(), 'admin_ops'::app_role)
  );

-- Solo admins pueden actualizar promociones
DROP POLICY IF EXISTS "Admins can update promotions" ON public.promotions;
CREATE POLICY "Admins can update promotions"
  ON public.promotions FOR UPDATE
  TO authenticated
  USING (
    public.has_role(auth.uid(), 'super_admin'::app_role) OR 
    public.has_role(auth.uid(), 'admin_ops'::app_role)
  );

-- Solo admins pueden eliminar promociones
DROP POLICY IF EXISTS "Admins can delete promotions" ON public.promotions;
CREATE POLICY "Admins can delete promotions"
  ON public.promotions FOR DELETE
  TO authenticated
  USING (
    public.has_role(auth.uid(), 'super_admin'::app_role) OR 
    public.has_role(auth.uid(), 'admin_ops'::app_role)
  );

-- Trigger para updated_at
DROP TRIGGER IF EXISTS update_promotions_updated_at ON public.promotions;
CREATE TRIGGER update_promotions_updated_at
  BEFORE UPDATE ON public.promotions
  FOR EACH ROW
  EXECUTE FUNCTION public.update_updated_at_column();

-- Datos de prueba
INSERT INTO public.promotions (name, code, description, discount_type, discount_value, start_date, end_date, is_active, max_uses, current_uses, min_order_amount) VALUES
('Descuento de Verano', 'VERANO2024', 'Gran descuento para toda la temporada de verano', 'percentage', 20, '2024-06-01', '2024-08-31', true, 100, 45, 500),
('Primera Compra', 'BIENVENIDO', 'Descuento especial para nuevos clientes', 'fixed_amount', 150, '2024-01-01', '2024-12-31', true, NULL, 234, 300),
('Black Friday', 'BLACKFRIDAY', 'Super descuento para Black Friday', 'percentage', 30, '2024-11-29', '2024-11-30', false, 500, 0, NULL),
('Envío Express', 'EXPRESS50', 'Descuento en envíos express', 'fixed_amount', 50, '2024-01-01', '2024-03-31', true, NULL, 89, NULL)
ON CONFLICT (code) DO NOTHING;

-- Verificar
SELECT 
  'Tabla promotions creada' as mensaje,
  COUNT(*) as total_promociones
FROM public.promotions;
