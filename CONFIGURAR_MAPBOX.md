# 🗺️ CONFIGURACIÓN DE MAPBOX

## ✅ Token Agregado al Template

He agregado tu token de Mapbox al archivo `.env.template`.

---

## 🚀 Pasos para Activar Mapbox

### **1. Agregar Token a tu archivo `.env`**

Abre tu archivo `.env` (o créalo si no existe) y agrega:

```bash
VITE_MAPBOX_TOKEN=pk.eyJ1IjoibmV1cm9uZXQxIiwiYSI6ImNtaDI5NGdkczBheXMybHI1eTFtbGp3aGQifQ.EWLEYW7lXK-vrmLaiTEp4Q
```

### **2. Reiniciar el Servidor de Desarrollo**

**Opción A: Detener y Reiniciar**
1. En la terminal donde corre `npm run dev`
2. Presiona `Ctrl + C` para detener
3. Ejecuta de nuevo: `npm run dev`

**Opción B: Desde PowerShell**
```powershell
# Detener el servidor actual
# Luego ejecutar:
npm run dev
```

---

## 📍 Dónde se Usa Mapbox

El token de Mapbox se usa en:

1. **Tracking en Vivo** (`/pedidos/tracking`)
   - Mapa en tiempo real de repartidores
   - Rutas de entrega

2. **Planificación de Rutas** (`/rutas/planificacion`)
   - Optimización de rutas
   - Visualización de entregas

---

## ⚠️ Importante

- ✅ El token ya está en `.env.template`
- ⚠️ **Debes agregarlo manualmente a `.env`**
- 🔄 **Debes reiniciar el servidor** para que funcione

---

## 🔍 Verificar que Funciona

Después de reiniciar:

1. Ve a `/pedidos/tracking`
2. Deberías ver el mapa de Mapbox cargando
3. Si ves errores de Mapbox, verifica que:
   - El token esté en `.env`
   - El servidor se haya reiniciado
   - La variable se llame `VITE_MAPBOX_TOKEN`

---

## 📝 Contenido Completo del .env

Tu archivo `.env` debería tener:

```bash
# Supabase
VITE_SUPABASE_URL=https://nadekxndsatihapcertv.supabase.co
VITE_SUPABASE_PUBLISHABLE_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5hZGVreG5kc2F0aWhhcGNlcnR2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjU5MjIxNjMsImV4cCI6MjA4MTQ5ODE2M30.yB46pC1PD-QOJnm3l7jSgo-jxa_MEGkacyXEjY6VPqA
SUPABASE_SERVICE_ROLE_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5hZGVreG5kc2F0aWhhcGNlcnR2Iiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc2NTkyMjE2MywiZXhwIjoyMDgxNDk4MTYzfQ.kfE-geelElH6a8Rfg1koC8gPW1ZCaXJdJvecTIRn7h0

# Mapbox
VITE_MAPBOX_TOKEN=pk.eyJ1IjoibmV1cm9uZXQxIiwiYSI6ImNtaDI5NGdkczBheXMybHI1eTFtbGp3aGQifQ.EWLEYW7lXK-vrmLaiTEp4Q
```

---

**Agrega el token a `.env` y reinicia el servidor** 🗺️
