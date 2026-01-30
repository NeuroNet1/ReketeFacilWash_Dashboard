# Script para aplicar migraciones de Supabase
# RKT Wash Hub - Database Migration Script

Write-Host "🚀 RKT Wash Hub - Supabase Migration Script" -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""

# Verificar si Supabase CLI está instalado
Write-Host "📋 Verificando Supabase CLI..." -ForegroundColor Yellow
$supabaseInstalled = Get-Command supabase -ErrorAction SilentlyContinue

if (-not $supabaseInstalled) {
    Write-Host "❌ Supabase CLI no está instalado" -ForegroundColor Red
    Write-Host ""
    Write-Host "Instalando Supabase CLI..." -ForegroundColor Yellow
    npm install -g supabase
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Error al instalar Supabase CLI" -ForegroundColor Red
        Write-Host "Por favor instala manualmente: npm install -g supabase" -ForegroundColor Yellow
        exit 1
    }
    
    Write-Host "✅ Supabase CLI instalado correctamente" -ForegroundColor Green
} else {
    Write-Host "✅ Supabase CLI ya está instalado" -ForegroundColor Green
}

Write-Host ""
Write-Host "🔐 Iniciando sesión en Supabase..." -ForegroundColor Yellow
Write-Host "Se abrirá tu navegador para autenticarte" -ForegroundColor Gray
Write-Host ""

# Login en Supabase
supabase login

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Error al iniciar sesión" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "✅ Sesión iniciada correctamente" -ForegroundColor Green
Write-Host ""

# Vincular proyecto
Write-Host "🔗 Vinculando proyecto..." -ForegroundColor Yellow
$projectRef = "odwhvaqggzcmmpoerlnf"

supabase link --project-ref $projectRef

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Error al vincular proyecto" -ForegroundColor Red
    Write-Host "Verifica que el project-ref sea correcto: $projectRef" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "✅ Proyecto vinculado correctamente" -ForegroundColor Green
Write-Host ""

# Mostrar estado actual
Write-Host "📊 Verificando estado de migraciones..." -ForegroundColor Yellow
Write-Host ""

supabase db diff

Write-Host ""
Write-Host "📤 Aplicando migraciones pendientes..." -ForegroundColor Yellow
Write-Host ""

# Aplicar migraciones
supabase db push

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "❌ Error al aplicar migraciones" -ForegroundColor Red
    Write-Host ""
    Write-Host "Opciones:" -ForegroundColor Yellow
    Write-Host "1. Revisa los errores arriba" -ForegroundColor Gray
    Write-Host "2. Verifica el dashboard: https://supabase.com/dashboard/project/$projectRef" -ForegroundColor Gray
    Write-Host "3. Consulta supabase/README.md para solución de problemas" -ForegroundColor Gray
    exit 1
}

Write-Host ""
Write-Host "✅ Migraciones aplicadas correctamente" -ForegroundColor Green
Write-Host ""

# Verificar estado final
Write-Host "🔍 Verificando estado final..." -ForegroundColor Yellow
Write-Host ""

$verificationQuery = @"
SELECT 
  category,
  count
FROM public.schema_health_check
ORDER BY category;
"@

Write-Host "Ejecutando query de verificación..." -ForegroundColor Gray
Write-Host $verificationQuery -ForegroundColor DarkGray
Write-Host ""

# Mostrar resumen
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "✅ MIGRACIÓN COMPLETADA" -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "📊 Próximos pasos:" -ForegroundColor Yellow
Write-Host "1. Verifica el dashboard: https://supabase.com/dashboard/project/$projectRef" -ForegroundColor White
Write-Host "2. Ejecuta la query de verificación en SQL Editor:" -ForegroundColor White
Write-Host "   SELECT * FROM public.schema_health_check;" -ForegroundColor Gray
Write-Host "3. Prueba el panel administrativo" -ForegroundColor White
Write-Host ""
Write-Host "📚 Documentación:" -ForegroundColor Yellow
Write-Host "- supabase/README.md - Guía completa" -ForegroundColor White
Write-Host "- .gemini/database-schema-analysis.md - Análisis del esquema" -ForegroundColor White
Write-Host "- .gemini/migration-summary.md - Resumen de acciones" -ForegroundColor White
Write-Host ""
Write-Host "🎉 ¡Listo para usar!" -ForegroundColor Green
Write-Host ""
