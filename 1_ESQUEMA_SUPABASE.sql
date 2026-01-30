-- =====================================================
-- RKT WASH HUB - ESQUEMA COMPLETO (ORDEN CORREGIDO)
-- Versión corregida con dependencias en orden correcto
-- =====================================================

-- =====================================================
-- PARTE 1: EXTENSIONES
-- =====================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- =====================================================
-- PARTE 2: ENUMS
-- =====================================================

DO $$ BEGIN
  CREATE TYPE public.app_role AS ENUM ('super_admin', 'admin_ops', 'executive');
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
  CREATE TYPE public.driver_status AS ENUM ('available', 'busy', 'offline');
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
  CREATE TYPE public.order_status AS ENUM (
    'pending', 'assigned', 'collected', 'in_process', 
    'ready', 'in_delivery', 'in_route', 'completed', 'canceled',
    'en_route_pickup', 'in_transit'
  );
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
  CREATE TYPE public.alert_type AS ENUM (
    'order_unassigned', 'delivery_delayed', 'driver_offline',
    'customer_complaint', 'demand_spike'
  );
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
  CREATE TYPE public.alert_priority AS ENUM ('urgent', 'high', 'medium', 'low');
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
  CREATE TYPE public.alert_status AS ENUM ('unresolved', 'in_progress', 'resolved');
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
  CREATE TYPE public.event_type AS ENUM (
    'order_created', 'driver_assigned', 'order_in_route',
    'order_completed', 'order_canceled', 'payment_processed',
    'complaint_registered', 'driver_status_changed'
  );
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
  CREATE TYPE public.timeline_event_type AS ENUM (
    'created', 'assigned', 'collected', 'in_process',
    'ready', 'out_for_delivery', 'completed', 'canceled',
    'reassigned', 'status_changed', 'note_added'
  );
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
  CREATE TYPE public.service_type AS ENUM ('per_kg', 'per_item', 'per_pair');
EXCEPTION WHEN duplicate_object THEN null; END $$;

-- =====================================================
-- PARTE 3: TABLAS BASE (antes de funciones)
-- =====================================================

-- 1. PROFILES (necesaria para referencias)
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT UNIQUE NOT NULL,
  full_name TEXT,
  avatar_url TEXT,
  phone TEXT,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. USER_ROLES (DEBE estar ANTES de has_role())
CREATE TABLE IF NOT EXISTS public.user_roles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  role app_role NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, role)
);

-- =====================================================
-- PARTE 4: FUNCIONES (después de user_roles)
-- =====================================================

CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.has_role(_user_id UUID, _role app_role)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_roles
    WHERE user_id = _user_id AND role = _role
  )
$$;

-- =====================================================
-- PARTE 5: RESTO DE TABLAS
-- =====================================================

-- 3. CUSTOMERS
CREATE TABLE IF NOT EXISTS public.customers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id),
  full_name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  phone TEXT NOT NULL,
  avatar_url TEXT,
  total_orders INTEGER DEFAULT 0,
  total_spent DECIMAL(10,2) DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 4. DRIVERS
CREATE TABLE IF NOT EXISTS public.drivers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) UNIQUE,
  full_name TEXT NOT NULL,
  phone TEXT NOT NULL,
  email TEXT,
  status driver_status DEFAULT 'available',
  rating DECIMAL(3,2) DEFAULT 5.0,
  total_deliveries INTEGER DEFAULT 0,
  current_location JSONB DEFAULT NULL,
  last_location_update TIMESTAMPTZ,
  is_on_shift BOOLEAN DEFAULT false,
  current_shift_id UUID,
  assigned_zone TEXT DEFAULT 'xalapa_centro',
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- 5. SERVICES
CREATE TABLE IF NOT EXISTS public.services (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  description TEXT,
  base_price DECIMAL(10,2) NOT NULL,
  category TEXT NOT NULL,
  service_type public.service_type DEFAULT 'per_item',
  price_per_unit DECIMAL(10,2),
  unit_label TEXT DEFAULT 'pieza',
  estimated_hours INTEGER DEFAULT 48,
  estimated_hours_express INTEGER DEFAULT 24,
  display_order INTEGER DEFAULT 0,
  is_express_available BOOLEAN DEFAULT true,
  express_fee DECIMAL(10,2) DEFAULT 100.00,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 6. MEMBERSHIP_PLANS
CREATE TABLE IF NOT EXISTS public.membership_plans (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL,
  description TEXT,
  kg_included DECIMAL(10,2) NOT NULL,
  price_monthly DECIMAL(10,2) NOT NULL,
  express_included BOOLEAN DEFAULT false,
  express_limit INTEGER DEFAULT 0,
  extra_kg_discount_percent DECIMAL(5,2) DEFAULT 0,
  sneakers_discount_percent DECIMAL(5,2) DEFAULT 0,
  kg_rollover BOOLEAN DEFAULT false,
  display_order INTEGER DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7. CUSTOMER_MEMBERSHIPS
CREATE TABLE IF NOT EXISTS public.customer_memberships (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id UUID NOT NULL REFERENCES public.customers(id) ON DELETE CASCADE,
  membership_plan_id UUID NOT NULL REFERENCES public.membership_plans(id),
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'paused', 'cancelled', 'expired')),
  start_date DATE NOT NULL,
  end_date DATE,
  renewal_date DATE,
  kg_used_this_period DECIMAL(10,2) DEFAULT 0,
  kg_remaining DECIMAL(10,2),
  express_used_this_period INTEGER DEFAULT 0,
  payment_method TEXT CHECK (payment_method IN ('card', 'cash')),
  auto_renew BOOLEAN DEFAULT true,
  cancelled_at TIMESTAMPTZ,
  cancellation_reason TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 8. ORDERS
CREATE TABLE IF NOT EXISTS public.orders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_number TEXT UNIQUE NOT NULL,
  customer_id UUID REFERENCES public.customers(id) ON DELETE CASCADE NOT NULL,
  driver_id UUID REFERENCES public.drivers(id) ON DELETE SET NULL,
  status order_status DEFAULT 'pending',
  total_amount DECIMAL(10,2) NOT NULL,
  delivery_fee DECIMAL(10,2) DEFAULT 0,
  discount DECIMAL(10,2) DEFAULT 0,
  pickup_address TEXT NOT NULL,
  delivery_address TEXT NOT NULL,
  notes TEXT,
  priority TEXT DEFAULT 'normal',
  payment_method TEXT DEFAULT 'cash',
  payment_status TEXT DEFAULT 'pending',
  is_new BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now(),
  completed_at TIMESTAMPTZ,
  canceled_at TIMESTAMPTZ
);

-- Función para generar número de orden (después de crear tabla orders)
CREATE OR REPLACE FUNCTION public.generate_order_number()
RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  next_num INTEGER;
BEGIN
  SELECT COALESCE(MAX(CAST(SUBSTRING(order_number FROM 2) AS INTEGER)), 0) + 1
  INTO next_num
  FROM public.orders;
  
  RETURN '#' || LPAD(next_num::TEXT, 4, '0');
END;
$$;

-- 9. ORDER_ITEMS
CREATE TABLE IF NOT EXISTS public.order_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID REFERENCES public.orders(id) ON DELETE CASCADE NOT NULL,
  service_id UUID REFERENCES public.services(id) ON DELETE CASCADE NOT NULL,
  quantity INTEGER NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  subtotal DECIMAL(10,2) NOT NULL
);

-- 10. ORDER_TIMELINE
CREATE TABLE IF NOT EXISTS public.order_timeline (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
  event_type timeline_event_type NOT NULL,
  description TEXT NOT NULL,
  performed_by UUID REFERENCES public.profiles(id),
  performed_by_type TEXT NOT NULL CHECK (performed_by_type IN ('customer', 'driver', 'admin', 'system')),
  metadata JSONB DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 11. ORDER_CHAT_MESSAGES
CREATE TABLE IF NOT EXISTS public.order_chat_messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
  sender_id UUID NOT NULL,
  sender_type TEXT NOT NULL CHECK (sender_type IN ('customer', 'admin')),
  message TEXT NOT NULL,
  is_read BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 12. ALERTS
CREATE TABLE IF NOT EXISTS public.alerts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  type alert_type NOT NULL,
  priority alert_priority NOT NULL,
  status alert_status NOT NULL DEFAULT 'unresolved',
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  related_entity_type TEXT,
  related_entity_id UUID,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now(),
  resolved_at TIMESTAMPTZ,
  resolved_by UUID REFERENCES public.profiles(id),
  notes TEXT
);

-- 13. ACTIVITY_EVENTS
CREATE TABLE IF NOT EXISTS public.activity_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_type event_type NOT NULL,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  related_entity_type TEXT NOT NULL,
  related_entity_id UUID NOT NULL,
  metadata JSONB,
  created_at TIMESTAMPTZ DEFAULT now(),
  created_by UUID REFERENCES public.profiles(id)
);

-- 14. DRIVER_SHIFTS
CREATE TABLE IF NOT EXISTS public.driver_shifts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  driver_id UUID NOT NULL REFERENCES public.drivers(id) ON DELETE CASCADE,
  check_in_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  check_out_at TIMESTAMPTZ,
  check_in_location JSONB NOT NULL,
  check_out_location JSONB,
  total_deliveries INTEGER DEFAULT 0,
  total_distance_km NUMERIC DEFAULT 0,
  total_duration_minutes INTEGER,
  status TEXT CHECK (status IN ('active', 'completed', 'interrupted')) DEFAULT 'active',
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- =====================================================
-- PARTE 6: ÍNDICES
-- =====================================================

CREATE INDEX IF NOT EXISTS idx_customers_user_id ON public.customers(user_id);
CREATE INDEX IF NOT EXISTS idx_services_category ON public.services(category) WHERE is_active = true;
CREATE INDEX IF NOT EXISTS idx_services_display_order ON public.services(display_order);
CREATE INDEX IF NOT EXISTS idx_drivers_status ON public.drivers(status) WHERE status != 'offline';
CREATE INDEX IF NOT EXISTS idx_drivers_shift ON public.drivers(is_on_shift) WHERE is_on_shift = true;
CREATE INDEX IF NOT EXISTS idx_orders_created_at ON public.orders(created_at);
CREATE INDEX IF NOT EXISTS idx_orders_completed_at ON public.orders(completed_at);
CREATE INDEX IF NOT EXISTS idx_orders_status ON public.orders(status);
CREATE INDEX IF NOT EXISTS idx_orders_customer_id ON public.orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_driver_id ON public.orders(driver_id);
CREATE INDEX IF NOT EXISTS idx_orders_is_new ON public.orders(is_new) WHERE is_new = true;
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON public.order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_timeline_order ON public.order_timeline(order_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_chat_order ON public.order_chat_messages(order_id, created_at ASC);
CREATE INDEX IF NOT EXISTS idx_alerts_status ON public.alerts(status);
CREATE INDEX IF NOT EXISTS idx_alerts_priority ON public.alerts(priority);
CREATE INDEX IF NOT EXISTS idx_alerts_type ON public.alerts(type);
CREATE INDEX IF NOT EXISTS idx_alerts_created ON public.alerts(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_events_type ON public.activity_events(event_type);
CREATE INDEX IF NOT EXISTS idx_events_created ON public.activity_events(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_events_entity ON public.activity_events(related_entity_type, related_entity_id);
CREATE INDEX IF NOT EXISTS idx_shifts_driver ON public.driver_shifts(driver_id, check_in_at DESC);
CREATE INDEX IF NOT EXISTS idx_shifts_active ON public.driver_shifts(driver_id) WHERE status = 'active';
CREATE INDEX IF NOT EXISTS idx_customer_memberships_customer ON public.customer_memberships(customer_id);
CREATE INDEX IF NOT EXISTS idx_customer_memberships_status ON public.customer_memberships(status);

-- =====================================================
-- PARTE 7: RLS (Row Level Security)
-- =====================================================

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.drivers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.services ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_timeline ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_chat_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.alerts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.activity_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.driver_shifts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.membership_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.customer_memberships ENABLE ROW LEVEL SECURITY;

-- Políticas para profiles
DROP POLICY IF EXISTS "Users can view own profile" ON public.profiles;
CREATE POLICY "Users can view own profile"
  ON public.profiles FOR SELECT
  TO authenticated
  USING (auth.uid() = id);

DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
CREATE POLICY "Users can update own profile"
  ON public.profiles FOR UPDATE
  TO authenticated
  USING (auth.uid() = id);

-- Políticas para user_roles
DROP POLICY IF EXISTS "Users can view own roles" ON public.user_roles;
CREATE POLICY "Users can view own roles"
  ON public.user_roles FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

-- Políticas para customers
DROP POLICY IF EXISTS "Authenticated users can view customers" ON public.customers;
CREATE POLICY "Authenticated users can view customers"
  ON public.customers FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "Admins can insert customers" ON public.customers;
CREATE POLICY "Admins can insert customers"
  ON public.customers FOR INSERT
  TO authenticated
  WITH CHECK (public.has_role(auth.uid(), 'super_admin'::app_role) OR public.has_role(auth.uid(), 'admin_ops'::app_role));

DROP POLICY IF EXISTS "Admins can update customers" ON public.customers;
CREATE POLICY "Admins can update customers"
  ON public.customers FOR UPDATE
  TO authenticated
  USING (public.has_role(auth.uid(), 'super_admin'::app_role) OR public.has_role(auth.uid(), 'admin_ops'::app_role));

-- Políticas para drivers
DROP POLICY IF EXISTS "Authenticated users can view drivers" ON public.drivers;
CREATE POLICY "Authenticated users can view drivers"
  ON public.drivers FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "Admins can update drivers" ON public.drivers;
CREATE POLICY "Admins can update drivers"
  ON public.drivers FOR UPDATE
  TO authenticated
  USING (public.has_role(auth.uid(), 'super_admin'::app_role) OR public.has_role(auth.uid(), 'admin_ops'::app_role));

-- Políticas para services
DROP POLICY IF EXISTS "Authenticated users can view services" ON public.services;
CREATE POLICY "Authenticated users can view services"
  ON public.services FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "Admins can manage services" ON public.services;
CREATE POLICY "Admins can manage services"
  ON public.services FOR ALL
  TO authenticated
  USING (public.has_role(auth.uid(), 'super_admin'::app_role) OR public.has_role(auth.uid(), 'admin_ops'::app_role));

-- Políticas para orders
DROP POLICY IF EXISTS "Authenticated users can view orders" ON public.orders;
CREATE POLICY "Authenticated users can view orders"
  ON public.orders FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "Admins can manage orders" ON public.orders;
CREATE POLICY "Admins can manage orders"
  ON public.orders FOR ALL
  TO authenticated
  USING (public.has_role(auth.uid(), 'super_admin'::app_role) OR public.has_role(auth.uid(), 'admin_ops'::app_role));

-- Políticas para order_items
DROP POLICY IF EXISTS "Authenticated users can view order_items" ON public.order_items;
CREATE POLICY "Authenticated users can view order_items"
  ON public.order_items FOR SELECT
  TO authenticated
  USING (true);

-- Políticas para order_timeline
DROP POLICY IF EXISTS "All can view timeline" ON public.order_timeline;
CREATE POLICY "All can view timeline" 
  ON public.order_timeline FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "System can create timeline" ON public.order_timeline;
CREATE POLICY "System can create timeline" 
  ON public.order_timeline FOR INSERT
  TO authenticated
  WITH CHECK (true);

-- Políticas para order_chat_messages
DROP POLICY IF EXISTS "All can view chat" ON public.order_chat_messages;
CREATE POLICY "All can view chat" 
  ON public.order_chat_messages FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "Admins can send messages" ON public.order_chat_messages;
CREATE POLICY "Admins can send messages" 
  ON public.order_chat_messages FOR INSERT
  TO authenticated
  WITH CHECK (public.has_role(auth.uid(), 'super_admin'::app_role) OR public.has_role(auth.uid(), 'admin_ops'::app_role));

-- Políticas para alerts
DROP POLICY IF EXISTS "All authenticated users can view alerts" ON public.alerts;
CREATE POLICY "All authenticated users can view alerts"
  ON public.alerts FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "Admins can manage alerts" ON public.alerts;
CREATE POLICY "Admins can manage alerts"
  ON public.alerts FOR ALL
  TO authenticated
  USING (public.has_role(auth.uid(), 'super_admin'::app_role) OR public.has_role(auth.uid(), 'admin_ops'::app_role));

-- Políticas para activity_events
DROP POLICY IF EXISTS "All authenticated users can view events" ON public.activity_events;
CREATE POLICY "All authenticated users can view events"
  ON public.activity_events FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "System can create events" ON public.activity_events;
CREATE POLICY "System can create events"
  ON public.activity_events FOR INSERT
  TO authenticated
  WITH CHECK (true);

-- Políticas para driver_shifts
DROP POLICY IF EXISTS "Admins can view all shifts" ON public.driver_shifts;
CREATE POLICY "Admins can view all shifts"
  ON public.driver_shifts FOR SELECT
  TO authenticated
  USING (public.has_role(auth.uid(), 'super_admin'::app_role) OR public.has_role(auth.uid(), 'admin_ops'::app_role));

-- Políticas para membership_plans
DROP POLICY IF EXISTS "Authenticated read membership_plans" ON public.membership_plans;
CREATE POLICY "Authenticated read membership_plans"
  ON public.membership_plans FOR SELECT
  TO authenticated
  USING (true);

-- Políticas para customer_memberships
DROP POLICY IF EXISTS "Admins manage all memberships" ON public.customer_memberships;
CREATE POLICY "Admins manage all memberships"
  ON public.customer_memberships FOR ALL
  TO authenticated
  USING (public.has_role(auth.uid(), 'super_admin'::app_role) OR public.has_role(auth.uid(), 'admin_ops'::app_role));

-- =====================================================
-- PARTE 8: TRIGGERS
-- =====================================================

DROP TRIGGER IF EXISTS update_drivers_updated_at ON public.drivers;
CREATE TRIGGER update_drivers_updated_at
  BEFORE UPDATE ON public.drivers
  FOR EACH ROW
  EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS update_orders_updated_at ON public.orders;
CREATE TRIGGER update_orders_updated_at
  BEFORE UPDATE ON public.orders
  FOR EACH ROW
  EXECUTE FUNCTION public.update_updated_at_column();

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', '')
  );
  
  INSERT INTO public.user_roles (user_id, role)
  VALUES (NEW.id, 'admin_ops');
  
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();

-- =====================================================
-- PARTE 9: REALTIME
-- =====================================================

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.orders;
    ALTER PUBLICATION supabase_realtime ADD TABLE public.drivers;
    ALTER PUBLICATION supabase_realtime ADD TABLE public.alerts;
    ALTER PUBLICATION supabase_realtime ADD TABLE public.activity_events;
    ALTER PUBLICATION supabase_realtime ADD TABLE public.customer_memberships;
  END IF;
EXCEPTION
  WHEN duplicate_object THEN null;
END $$;

-- =====================================================
-- ✅ ESQUEMA COMPLETADO
-- =====================================================

SELECT 'Esquema creado correctamente - 14 tablas' as mensaje;
