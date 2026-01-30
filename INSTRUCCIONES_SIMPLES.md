# 🚀 INSTRUCCIONES SIMPLES - 2 Archivos SQL (VERSIÓN CORREGIDA)

## ✅ CORRECCIÓN APLICADA
El orden de las tablas y funciones ha sido corregido:
- `user_roles` se crea ANTES de `has_role()`
- `orders` se crea ANTES de `generate_order_number()`
- Todas las dependencias están en el orden correcto

## ⚠️ IMPORTANTE: Ejecuta en este orden

### **Paso 1: Crear Esquema (Tablas vacías)**

1. Ve a: https://supabase.com/dashboard/project/nadekxndsatihapcertv/sql
2. Click en "New Query"
3. Abre el archivo: `1_ESQUEMA_SUPABASE.sql`
4. Copia TODO el contenido
5. Pega en Supabase
6. Click en "Run" (F5)
7. Espera que termine (30 segundos)

**Resultado esperado**: "Esquema creado correctamente - 14 tablas"

---

### **Paso 2: Cargar Datos de Prueba**

1. En Supabase, click en "New Query" otra vez
2. Abre el archivo: `supabase/migrations/20251216110000_essential_test_data.sql`
3. Copia TODO el contenido
4. Pega en Supabase
5. Click en "Run" (F5)
6. Espera que termine (1 minuto)

**Resultado esperado**: Datos cargados sin errores

---

## ✅ Verificar que Funcionó

Ejecuta esta query en Supabase:

```sql
SELECT 
  'Servicios' as tabla, COUNT(*) as total FROM services
UNION ALL
SELECT 'Clientes', COUNT(*) FROM customers
UNION ALL
SELECT 'Repartidores', COUNT(*) FROM drivers
UNION ALL
SELECT 'Pedidos', COUNT(*) FROM orders
UNION ALL
SELECT 'Alertas', COUNT(*) FROM alerts
UNION ALL
SELECT 'Planes REKETE', COUNT(*) FROM membership_plans;
```

**Deberías ver**:
- Servicios: 8
- Clientes: 20
- Repartidores: 12
- Pedidos: 43
- Alertas: 25
- Planes REKETE: 3

---

## 🎯 Crear Usuario Admin

Ejecuta en Supabase:

```sql
-- Crear usuario admin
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
  gen_random_uuid(),
  'authenticated',
  'authenticated',
  'admin@rkt.com',
  crypt('Admin123!', gen_salt('bf')),
  NOW(),
  '{"provider":"email","providers":["email"]}',
  '{"full_name":"Admin RKT"}',
  NOW(),
  NOW(),
  '',
  '',
  '',
  ''
);
```

---

## 🔄 Reiniciar Servidor

```bash
# Detén el servidor (Ctrl+C)
# Reinicia:
npm run dev
```

---

## 🎉 ¡Listo!

Ahora puedes hacer login en:
- Email: `admin@rkt.com`
- Password: `Admin123!`

---

## 🆘 Si algo falla

### Error en Paso 1:
- Verifica que estés en el proyecto correcto (nadekxndsatihapcertv)
- Asegúrate de copiar TODO el archivo

### Error en Paso 2:
- Asegúrate de que el Paso 1 se completó sin errores
- Verifica que las 14 tablas existan

### No puedo hacer login:
- Verifica que el usuario se creó correctamente
- Revisa el archivo `.env` tenga las credenciales correctas
- Reinicia el servidor de desarrollo
