# 🔧 Solución: Agregar Tiempo Normal y Tiempo Express a Servicios

## 📋 Problema Identificado

La tabla `services` en la base de datos no tiene las columnas necesarias para manejar:
- **Tiempo Normal** (`estimated_hours`)
- **Tiempo Express** (`estimated_hours_express`)
- **Tipo de servicio** (`service_type`: por kg, por pieza, por par)
- **Disponibilidad de Express** (`is_express_available`)
- **Cargo Express** (`express_fee`)

El código TypeScript espera estas columnas, pero no existen en la base de datos.

## ✅ Solución Implementada

Se han creado los siguientes archivos:

### 1. `ADD_SERVICES_COLUMNS.sql`
Script SQL que agrega todas las columnas faltantes a la tabla `services`:
- Crea el ENUM `service_type`
- Agrega 8 nuevas columnas
- Actualiza servicios existentes con valores por defecto
- Crea índices para optimización

### 2. `apply-services-migration.ps1`
Script PowerShell para ejecutar la migración automáticamente.

### 3. `1_ESQUEMA_SUPABASE.sql` (actualizado)
El esquema principal ahora incluye todas las columnas desde el inicio.

## 🚀 Cómo Aplicar la Migración

### Opción 1: Usando PowerShell (Recomendado)

```powershell
.\apply-services-migration.ps1
```

### Opción 2: Manualmente en Supabase Dashboard

1. Abre el SQL Editor en Supabase:
   ```
   https://supabase.com/dashboard/project/odwhvaqggzcmmpoerlnf/sql/new
   ```

2. Copia el contenido completo de `ADD_SERVICES_COLUMNS.sql`

3. Pégalo en el editor SQL

4. Haz clic en "Run" para ejecutar

### Opción 3: Usando Supabase CLI

```powershell
# Vincular proyecto
supabase link --project-ref odwhvaqggzcmmpoerlnf

# Ejecutar migración
Get-Content ADD_SERVICES_COLUMNS.sql | supabase db execute
```

## 📊 Columnas Agregadas

| Columna | Tipo | Por Defecto | Descripción |
|---------|------|-------------|-------------|
| `service_type` | ENUM | 'per_item' | Tipo: por kg, pieza o par |
| `price_per_unit` | DECIMAL | NULL | Precio por unidad |
| `unit_label` | TEXT | 'pieza' | Etiqueta de unidad |
| `estimated_hours` | INTEGER | 48 | **Tiempo Normal** en horas |
| `estimated_hours_express` | INTEGER | 24 | **Tiempo Express** en horas |
| `display_order` | INTEGER | 0 | Orden de visualización |
| `is_express_available` | BOOLEAN | true | Si está disponible Express |
| `express_fee` | DECIMAL | 100.00 | Cargo adicional por Express |

## 🔍 Verificación

Después de ejecutar la migración, verifica que las columnas se crearon correctamente:

```sql
-- Ver estructura de la tabla
SELECT 
  column_name,
  data_type,
  column_default
FROM information_schema.columns
WHERE table_name = 'services'
ORDER BY ordinal_position;

-- Ver servicios con nuevas columnas
SELECT 
  name,
  category,
  estimated_hours as tiempo_normal,
  estimated_hours_express as tiempo_express,
  is_express_available,
  service_type
FROM public.services;
```

## 🎯 Resultado Esperado

Después de aplicar la migración:

✅ La tabla `LavanderiaServicesTable` mostrará correctamente las columnas:
- **Tiempo Normal** (48h por defecto)
- **Tiempo Express** (24h por defecto)

✅ Los servicios existentes tendrán valores por defecto asignados

✅ Podrás editar estos valores desde el panel administrativo

✅ El servicio Express estará disponible en el catálogo

## 📝 Notas Importantes

1. **Servicios Existentes**: Todos los servicios existentes recibirán valores por defecto:
   - Tiempo Normal: 48 horas
   - Tiempo Express: 24 horas
   - Express disponible: Sí
   - Cargo Express: $100.00

2. **Compatibilidad**: La migración es compatible con versiones anteriores. Los servicios existentes seguirán funcionando.

3. **Índices**: Se crean índices automáticamente para mejorar el rendimiento de las consultas.

## 🔄 Próximos Pasos

1. Ejecuta la migración usando una de las opciones arriba
2. Verifica que las columnas se crearon correctamente
3. Actualiza los tiempos de los servicios según tus necesidades desde el panel admin
4. Configura qué servicios tienen disponible la opción Express

## 💡 Ejemplo de Uso

Después de la migración, podrás:

```typescript
// Crear un servicio con tiempos personalizados
const nuevoServicio = {
  name: "Lavado de Edredón",
  category: "lavanderia",
  service_type: "per_item",
  base_price: 250,
  estimated_hours: 72,        // 3 días normal
  estimated_hours_express: 24, // 1 día express
  is_express_available: true,
  express_fee: 150
};
```

## ❓ Solución de Problemas

### Error: "type service_type already exists"
- Esto es normal, el script maneja este caso automáticamente

### Error: "column already exists"
- Las columnas ya fueron agregadas previamente
- Puedes verificar con la query de verificación arriba

### No puedo ejecutar el script PowerShell
- Ejecuta manualmente en el SQL Editor de Supabase (Opción 2)

---

**Creado**: 2025-12-16  
**Versión**: 1.0  
**Autor**: Antigravity AI
