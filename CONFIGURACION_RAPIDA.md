# 🚀 Guía Rápida - Configuración Supabase

## ✅ Paso 1: Configurar Variables de Entorno

### Opción A: Crear archivo .env manualmente

1. Crea un archivo llamado `.env` en la raíz del proyecto
2. Copia este contenido:

```env
VITE_SUPABASE_URL=https://nadekxndsatihapcertv.supabase.co
VITE_SUPABASE_PUBLISHABLE_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5hZGVreG5kc2F0aWhhcGNlcnR2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjU5MjIxNjMsImV4cCI6MjA4MTQ5ODE2M30.yB46pC1PD-QOJnm3l7jSgo-jxa_MEGkacyXEjY6VPqA
```

### Opción B: Usar PowerShell

```powershell
# Ejecuta en la raíz del proyecto
@"
VITE_SUPABASE_URL=https://nadekxndsatihapcertv.supabase.co
VITE_SUPABASE_PUBLISHABLE_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5hZGVreG5kc2F0aWhhcGNlcnR2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjU5MjIxNjMsImV4cCI6MjA4MTQ5ODE2M30.yB46pC1PD-QOJnm3l7jSgo-jxa_MEGkacyXEjY6VPqA
"@ | Out-File -FilePath .env -Encoding utf8
```

---

## ✅ Paso 2: Ejecutar Migración en Supabase

1. **Abre el Dashboard de Supabase**
   - URL: https://supabase.com/dashboard/project/nadekxndsatihapcertv

2. **Ve a SQL Editor**
   - Click en "SQL Editor" en el menú izquierdo
   - Click en "New Query"

3. **Ejecuta la Migración**
   - Abre el archivo: `MIGRACION_COMPLETA_SUPABASE.sql`
   - Copia TODO el contenido (Ctrl+A, Ctrl+C)
   - Pega en el SQL Editor (Ctrl+V)
   - Click en "Run" o presiona F5
   - Espera 30-60 segundos

4. **Verifica el Resultado**
   - Deberías ver una tabla con el resumen:
     - 14 tablas creadas
     - 8 servicios
     - 20 clientes
     - 12 repartidores
     - 43 pedidos
     - etc.

---

## ✅ Paso 3: Reiniciar Servidor de Desarrollo

```bash
# Detén el servidor actual (Ctrl+C)
# Luego reinicia:
npm run dev
```

---

## ✅ Paso 4: Crear Usuario Admin

### Opción A: Desde Supabase Dashboard

1. Ve a: https://supabase.com/dashboard/project/nadekxndsatihapcertv/auth/users
2. Click en "Add User" → "Create new user"
3. Email: `admin@rkt.com`
4. Password: `Admin123!` (o la que prefieras)
5. Click en "Create user"

### Opción B: Desde SQL Editor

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

## ✅ Paso 5: Probar el Panel

1. Abre tu navegador en: http://localhost:5173 (o el puerto que uses)
2. Inicia sesión con:
   - Email: `admin@rkt.com`
   - Password: `Admin123!`
3. Deberías ver el dashboard con datos

---

## 🔍 Verificación Rápida

### Verificar Conexión a Supabase

```sql
-- Ejecuta en SQL Editor
SELECT 
  'Tablas' as tipo,
  COUNT(*) as total
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_type = 'BASE TABLE';
```

Resultado esperado: **14 tablas**

### Verificar Datos de Prueba

```sql
-- Ejecuta en SQL Editor
SELECT 
  (SELECT COUNT(*) FROM services) as servicios,
  (SELECT COUNT(*) FROM customers) as clientes,
  (SELECT COUNT(*) FROM drivers) as repartidores,
  (SELECT COUNT(*) FROM orders) as pedidos,
  (SELECT COUNT(*) FROM alerts) as alertas;
```

---

## 🆘 Solución de Problemas

### Error: "Invalid API key"
- Verifica que copiaste correctamente las keys en `.env`
- Reinicia el servidor de desarrollo

### Error: "relation does not exist"
- Ejecuta el archivo `MIGRACION_COMPLETA_SUPABASE.sql`
- Verifica que se ejecutó sin errores

### Panel no carga datos
- Verifica que el usuario tenga rol de admin
- Revisa la consola del navegador (F12)
- Verifica las políticas RLS en Supabase

### No puedo hacer login
- Crea un usuario en Supabase Dashboard
- Verifica que el email esté confirmado
- Asegúrate de que el trigger `on_auth_user_created` se ejecutó

---

## 📊 Información del Proyecto

**Proyecto**: rkt-wash  
**Reference**: nadekxndsatihapcertv  
**URL**: https://nadekxndsatihapcertv.supabase.co  
**Dashboard**: https://supabase.com/dashboard/project/nadekxndsatihapcertv  

**Región**: Por defecto (probablemente US East)  
**Plan**: Free tier  

---

## 🎯 Checklist Final

- [ ] Archivo `.env` creado con las credenciales
- [ ] Migración `MIGRACION_COMPLETA_SUPABASE.sql` ejecutada
- [ ] 14 tablas creadas en Supabase
- [ ] Datos de prueba cargados
- [ ] Usuario admin creado
- [ ] Servidor de desarrollo reiniciado
- [ ] Login funciona
- [ ] Dashboard muestra datos

---

## 🎉 ¡Listo!

Si todos los pasos están completos, tu panel debería estar funcionando al 100%.

**Próximos pasos**:
1. Personaliza los datos de prueba
2. Configura autenticación adicional (Google, etc.)
3. Ajusta las políticas RLS según tus necesidades
4. Configura backups automáticos
5. Monitorea el uso en el dashboard de Supabase
