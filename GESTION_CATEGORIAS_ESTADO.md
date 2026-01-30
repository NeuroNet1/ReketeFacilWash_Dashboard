# 🎯 GESTIÓN DE CATEGORÍAS Y SUBCATEGORÍAS

## ✅ Lo que se ha Implementado

### **1. Hooks Completos (`useServiceCategories.ts`)**
- ✅ `useServiceCategories()` - Obtener categorías
- ✅ `useServiceSubcategories()` - Obtener subcategorías
- ✅ `useAllSubcategories()` - Obtener todas las subcategorías
- ✅ `useCreateCategory()` - Crear categoría
- ✅ `useUpdateCategory()` - Actualizar categoría
- ✅ `useDeleteCategory()` - Eliminar categoría
- ✅ `useCreateSubcategory()` - Crear subcategoría
- ✅ `useUpdateSubcategory()` - Actualizar subcategoría
- ✅ `useDeleteSubcategory()` - Eliminar subcategoría

### **2. Formularios de Servicios Actualizados**
- ✅ `AddServiceDialog.tsx` - Usa categorías/subcategorías dinámicas
- ✅ `EditServiceDialog.tsx` - Usa categorías/subcategorías dinámicas

---

## 📋 Próximos Pasos para Completar

### **Opción 1: Página Dedicada de Configuración**
Crear una nueva página `/servicios/categorias` con:
- 📊 Lista de categorías con sus subcategorías
- ➕ Botón para crear nueva categoría
- ✏️ Editar categoría existente
- 🗑️ Eliminar categoría
- ➕ Agregar subcategoría a una categoría
- ✏️ Editar subcategoría
- 🗑️ Eliminar subcategoría

### **Opción 2: Modal en la Página de Servicios**
Agregar un botón "Gestionar Categorías" en la página de servicios que abra un modal con:
- Tabs para Categorías y Subcategorías
- Formularios inline para crear/editar
- Botones de eliminar

---

## 🚀 Cómo Usar Actualmente

### **Crear Categoría (Desde Código)**
```typescript
const createCategory = useCreateCategory();

createCategory.mutate({
  name: 'HOGAR',
  display_name: 'Hogar',
  description: 'Servicios para el hogar'
});
```

### **Crear Subcategoría (Desde Código)**
```typescript
const createSubcategory = useCreateSubcategory();

createSubcategory.mutate({
  category_id: 'uuid-de-la-categoria',
  name: 'ALFOMBRAS',
  display_name: 'Alfombras',
  description: 'Limpieza de alfombras'
});
```

### **Eliminar Categoría**
```typescript
const deleteCategory = useDeleteCategory();

deleteCategory.mutate('uuid-de-la-categoria');
```

---

## ⚠️ Importante

Las categorías y subcategorías ya están funcionando en los formularios de servicios.
Solo falta crear la interfaz de usuario para gestionarlas sin código.

---

## 🎨 ¿Qué Prefieres?

1. **Página dedicada** - Más espacio, mejor organización
2. **Modal en servicios** - Más rápido de acceder

¿Cuál prefieres que implemente?
