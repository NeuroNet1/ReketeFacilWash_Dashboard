-- =====================================================
-- SINCRONIZAR CURRENT_USES CON COUPON_USAGE
-- Actualiza el contador de usos basado en registros reales
-- =====================================================

-- Actualizar current_uses para que coincida con los registros reales
UPDATE public.promotions p
SET current_uses = (
  SELECT COUNT(*)
  FROM public.coupon_usage cu
  WHERE cu.promotion_id = p.id
);

-- Verificar la sincronización
SELECT 
  p.name,
  p.code,
  p.current_uses as usos_en_tabla,
  COUNT(cu.id) as usos_reales,
  CASE 
    WHEN p.current_uses = COUNT(cu.id) THEN '✅ Sincronizado'
    ELSE '⚠️ Desincronizado'
  END as estado
FROM public.promotions p
LEFT JOIN public.coupon_usage cu ON p.id = cu.promotion_id
GROUP BY p.id, p.name, p.code, p.current_uses
ORDER BY p.name;

-- Crear trigger para mantener sincronizado automáticamente
CREATE OR REPLACE FUNCTION public.sync_promotion_uses()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  -- Cuando se inserta un nuevo uso
  IF TG_OP = 'INSERT' THEN
    UPDATE public.promotions
    SET current_uses = current_uses + 1
    WHERE id = NEW.promotion_id;
    RETURN NEW;
  END IF;

  -- Cuando se elimina un uso
  IF TG_OP = 'DELETE' THEN
    UPDATE public.promotions
    SET current_uses = GREATEST(0, current_uses - 1)
    WHERE id = OLD.promotion_id;
    RETURN OLD;
  END IF;

  RETURN NULL;
END;
$$;

-- Crear trigger
DROP TRIGGER IF EXISTS sync_promotion_uses_trigger ON public.coupon_usage;
CREATE TRIGGER sync_promotion_uses_trigger
  AFTER INSERT OR DELETE ON public.coupon_usage
  FOR EACH ROW
  EXECUTE FUNCTION public.sync_promotion_uses();

-- Mensaje de confirmación
SELECT 
  'Sincronización completada' as mensaje,
  SUM(current_uses) as total_usos
FROM public.promotions;
