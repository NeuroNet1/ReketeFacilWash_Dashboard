-- =====================================================
-- TABLA DE USO DE PROMOCIONES/CUPONES
-- Rastrea cada vez que un cliente usa una promoción
-- =====================================================

CREATE TABLE IF NOT EXISTS public.coupon_usage (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  promotion_id UUID REFERENCES public.promotions(id) ON DELETE CASCADE,
  customer_id UUID REFERENCES public.customers(id) ON DELETE CASCADE,
  order_id UUID REFERENCES public.orders(id) ON DELETE SET NULL,
  code_used TEXT NOT NULL,
  discount_applied DECIMAL(10,2) NOT NULL,
  order_total DECIMAL(10,2),
  used_at TIMESTAMPTZ DEFAULT NOW(),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Índices para búsquedas rápidas
CREATE INDEX IF NOT EXISTS idx_coupon_usage_promotion ON public.coupon_usage(promotion_id);
CREATE INDEX IF NOT EXISTS idx_coupon_usage_customer ON public.coupon_usage(customer_id);
CREATE INDEX IF NOT EXISTS idx_coupon_usage_order ON public.coupon_usage(order_id);
CREATE INDEX IF NOT EXISTS idx_coupon_usage_date ON public.coupon_usage(used_at);

-- RLS
ALTER TABLE public.coupon_usage ENABLE ROW LEVEL SECURITY;

-- Políticas: Admins pueden ver todo
DROP POLICY IF EXISTS "Admins can view all coupon usage" ON public.coupon_usage;
CREATE POLICY "Admins can view all coupon usage"
  ON public.coupon_usage FOR SELECT
  TO authenticated
  USING (
    public.has_role(auth.uid(), 'super_admin'::app_role) OR 
    public.has_role(auth.uid(), 'admin_ops'::app_role)
  );

-- Clientes pueden ver su propio historial
DROP POLICY IF EXISTS "Customers can view own usage" ON public.coupon_usage;
CREATE POLICY "Customers can view own usage"
  ON public.coupon_usage FOR SELECT
  TO authenticated
  USING (
    customer_id IN (
      SELECT id FROM public.customers WHERE user_id = auth.uid()
    )
  );

-- Sistema puede insertar registros de uso
DROP POLICY IF EXISTS "System can insert usage" ON public.coupon_usage;
CREATE POLICY "System can insert usage"
  ON public.coupon_usage FOR INSERT
  TO authenticated
  WITH CHECK (true);

-- Función para registrar uso de promoción
CREATE OR REPLACE FUNCTION public.use_promotion(
  p_promotion_id UUID,
  p_customer_id UUID,
  p_order_id UUID,
  p_code_used TEXT,
  p_discount_applied DECIMAL,
  p_order_total DECIMAL
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_usage_id UUID;
  v_max_uses INTEGER;
  v_current_uses INTEGER;
BEGIN
  -- Verificar si la promoción existe y está activa
  SELECT max_uses, current_uses 
  INTO v_max_uses, v_current_uses
  FROM public.promotions
  WHERE id = p_promotion_id AND is_active = true;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Promoción no encontrada o inactiva';
  END IF;

  -- Verificar si ha alcanzado el límite de usos
  IF v_max_uses IS NOT NULL AND v_current_uses >= v_max_uses THEN
    RAISE EXCEPTION 'Promoción ha alcanzado el límite de usos';
  END IF;

  -- Registrar el uso
  INSERT INTO public.coupon_usage (
    promotion_id,
    customer_id,
    order_id,
    code_used,
    discount_applied,
    order_total
  ) VALUES (
    p_promotion_id,
    p_customer_id,
    p_order_id,
    p_code_used,
    p_discount_applied,
    p_order_total
  )
  RETURNING id INTO v_usage_id;

  -- Incrementar contador de usos
  UPDATE public.promotions
  SET current_uses = current_uses + 1
  WHERE id = p_promotion_id;

  RETURN v_usage_id;
END;
$$;

-- Dar permisos
GRANT EXECUTE ON FUNCTION public.use_promotion(UUID, UUID, UUID, TEXT, DECIMAL, DECIMAL) TO authenticated;

-- Datos de prueba (simular usos de promociones)
INSERT INTO public.coupon_usage (promotion_id, customer_id, code_used, discount_applied, order_total, used_at) 
SELECT 
  p.id,
  c.id,
  p.code,
  CASE 
    WHEN p.discount_type = 'percentage' THEN (500 * p.discount_value / 100)
    ELSE p.discount_value
  END,
  500,
  NOW() - (random() * interval '30 days')
FROM public.promotions p
CROSS JOIN LATERAL (
  SELECT id FROM public.customers ORDER BY random() LIMIT 3
) c
WHERE p.code IN ('VERANO2024', 'BIENVENIDO', 'EXPRESS50')
LIMIT 20;

-- Vista para análisis de uso de promociones
CREATE OR REPLACE VIEW public.promotion_usage_stats AS
SELECT 
  p.id as promotion_id,
  p.name as promotion_name,
  p.code,
  COUNT(cu.id) as total_uses,
  COUNT(DISTINCT cu.customer_id) as unique_customers,
  SUM(cu.discount_applied) as total_discount_given,
  AVG(cu.discount_applied) as avg_discount_per_use,
  SUM(cu.order_total) as total_order_value,
  MIN(cu.used_at) as first_used,
  MAX(cu.used_at) as last_used
FROM public.promotions p
LEFT JOIN public.coupon_usage cu ON p.id = cu.promotion_id
GROUP BY p.id, p.name, p.code;

-- Dar permisos a la vista
GRANT SELECT ON public.promotion_usage_stats TO authenticated;

-- Verificar
SELECT 
  'Tabla coupon_usage creada' as mensaje,
  COUNT(*) as usos_registrados
FROM public.coupon_usage;

SELECT * FROM public.promotion_usage_stats;
