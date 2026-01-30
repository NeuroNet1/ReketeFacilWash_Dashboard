-- =====================================================
-- TABLA DE CATEGORÍAS DE SERVICIOS PERSONALIZADAS
-- Permite crear categorías y subcategorías dinámicas
-- =====================================================

CREATE TABLE IF NOT EXISTS public.service_categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL,
  description TEXT,
  icon TEXT,
  display_order INTEGER DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tabla de subcategorías
CREATE TABLE IF NOT EXISTS public.service_subcategories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  category_id UUID REFERENCES public.service_categories(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  display_name TEXT NOT NULL,
  description TEXT,
  display_order INTEGER DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(category_id, name)
);

-- Índices
CREATE INDEX IF NOT EXISTS idx_service_categories_active ON public.service_categories(is_active) WHERE is_active = true;
CREATE INDEX IF NOT EXISTS idx_service_subcategories_category ON public.service_subcategories(category_id);
CREATE INDEX IF NOT EXISTS idx_service_subcategories_active ON public.service_subcategories(is_active) WHERE is_active = true;

-- RLS
ALTER TABLE public.service_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.service_subcategories ENABLE ROW LEVEL SECURITY;

-- Políticas: Todos pueden ver categorías activas
DROP POLICY IF EXISTS "Anyone can view active categories" ON public.service_categories;
CREATE POLICY "Anyone can view active categories"
  ON public.service_categories FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "Anyone can view active subcategories" ON public.service_subcategories;
CREATE POLICY "Anyone can view active subcategories"
  ON public.service_subcategories FOR SELECT
  TO authenticated
  USING (true);

-- Solo admins pueden gestionar categorías
DROP POLICY IF EXISTS "Admins can manage categories" ON public.service_categories;
CREATE POLICY "Admins can manage categories"
  ON public.service_categories FOR ALL
  TO authenticated
  USING (
    public.has_role(auth.uid(), 'super_admin'::app_role) OR 
    public.has_role(auth.uid(), 'admin_ops'::app_role)
  );

DROP POLICY IF EXISTS "Admins can manage subcategories" ON public.service_subcategories;
CREATE POLICY "Admins can manage subcategories"
  ON public.service_subcategories FOR ALL
  TO authenticated
  USING (
    public.has_role(auth.uid(), 'super_admin'::app_role) OR 
    public.has_role(auth.uid(), 'admin_ops'::app_role)
  );

-- Triggers para updated_at
DROP TRIGGER IF EXISTS update_service_categories_updated_at ON public.service_categories;
CREATE TRIGGER update_service_categories_updated_at
  BEFORE UPDATE ON public.service_categories
  FOR EACH ROW
  EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS update_service_subcategories_updated_at ON public.service_subcategories;
CREATE TRIGGER update_service_subcategories_updated_at
  BEFORE UPDATE ON public.service_subcategories
  FOR EACH ROW
  EXECUTE FUNCTION public.update_updated_at_column();

-- Agregar columna subcategory_id a services
ALTER TABLE public.services 
ADD COLUMN IF NOT EXISTS subcategory_id UUID REFERENCES public.service_subcategories(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_services_subcategory ON public.services(subcategory_id);

-- Datos iniciales: Categorías predefinidas
INSERT INTO public.service_categories (name, display_name, description, display_order) VALUES
('LAVANDERIA', 'Lavandería', 'Servicios de lavado y planchado de ropa', 1),
('SNEAKERS', 'Sneakers', 'Limpieza y cuidado de calzado deportivo', 2),
('TINTORERIA', 'Tintorería', 'Servicios de tintorería profesional', 3),
('SASTRERIA', 'Sastrería', 'Arreglos y confección de prendas', 4)
ON CONFLICT (name) DO NOTHING;

-- Subcategorías para Lavandería
INSERT INTO public.service_subcategories (category_id, name, display_name, display_order)
SELECT id, 'CAMISETAS', 'Camisetas', 1 FROM public.service_categories WHERE name = 'LAVANDERIA'
UNION ALL
SELECT id, 'PANTALONES', 'Pantalones', 2 FROM public.service_categories WHERE name = 'LAVANDERIA'
UNION ALL
SELECT id, 'ROPA_DELICADA', 'Ropa Delicada', 3 FROM public.service_categories WHERE name = 'LAVANDERIA'
UNION ALL
SELECT id, 'SABANAS', 'Sábanas y Cobijas', 4 FROM public.service_categories WHERE name = 'LAVANDERIA'
UNION ALL
SELECT id, 'CORTINAS', 'Cortinas', 5 FROM public.service_categories WHERE name = 'LAVANDERIA'
ON CONFLICT (category_id, name) DO NOTHING;

-- Subcategorías para Sneakers
INSERT INTO public.service_subcategories (category_id, name, display_name, display_order)
SELECT id, 'TENIS_DEPORTIVOS', 'Tenis Deportivos', 1 FROM public.service_categories WHERE name = 'SNEAKERS'
UNION ALL
SELECT id, 'TENIS_CASUAL', 'Tenis Casual', 2 FROM public.service_categories WHERE name = 'SNEAKERS'
UNION ALL
SELECT id, 'BOTAS', 'Botas', 3 FROM public.service_categories WHERE name = 'SNEAKERS'
UNION ALL
SELECT id, 'ZAPATOS_PIEL', 'Zapatos de Piel', 4 FROM public.service_categories WHERE name = 'SNEAKERS'
ON CONFLICT (category_id, name) DO NOTHING;

-- Subcategorías para Tintorería
INSERT INTO public.service_subcategories (category_id, name, display_name, display_order)
SELECT id, 'TRAJES', 'Trajes', 1 FROM public.service_categories WHERE name = 'TINTORERIA'
UNION ALL
SELECT id, 'VESTIDOS', 'Vestidos', 2 FROM public.service_categories WHERE name = 'TINTORERIA'
UNION ALL
SELECT id, 'ABRIGOS', 'Abrigos', 3 FROM public.service_categories WHERE name = 'TINTORERIA'
ON CONFLICT (category_id, name) DO NOTHING;

-- Vista para servicios con categoría y subcategoría
CREATE OR REPLACE VIEW public.services_with_categories AS
SELECT 
  s.*,
  c.display_name as category_display_name,
  sc.display_name as subcategory_display_name
FROM public.services s
LEFT JOIN public.service_categories c ON s.category = c.name
LEFT JOIN public.service_subcategories sc ON s.subcategory_id = sc.id;

GRANT SELECT ON public.services_with_categories TO authenticated;

-- Verificar
SELECT 
  'Categorías creadas' as mensaje,
  COUNT(*) as total
FROM public.service_categories;

SELECT 
  c.display_name as categoria,
  COUNT(sc.id) as subcategorias
FROM public.service_categories c
LEFT JOIN public.service_subcategories sc ON c.id = sc.category_id
GROUP BY c.id, c.display_name
ORDER BY c.display_order;
