# Script para aplicar la migración ADD_SERVICES_COLUMNS.sql
# Agrega columnas faltantes a la tabla services

Write-Host "🚀 Aplicando migración: ADD_SERVICES_COLUMNS.sql" -ForegroundColor Cyan
Write-Host "=================================================" -ForegroundColor Cyan
Write-Host ""

# Verificar si el archivo existe
$sqlFile = "ADD_SERVICES_COLUMNS.sql"
if (-not (Test-Path $sqlFile)) {
    Write-Host "❌ Error: No se encuentra el archivo $sqlFile" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Archivo encontrado: $sqlFile" -ForegroundColor Green
Write-Host ""

# Leer el contenido del archivo
$sqlContent = Get-Content $sqlFile -Raw

Write-Host "📋 Contenido del script SQL:" -ForegroundColor Yellow
Write-Host "=================================================" -ForegroundColor Gray
Write-Host $sqlContent -ForegroundColor DarkGray
Write-Host "=================================================" -ForegroundColor Gray
Write-Host ""

# Verificar Supabase CLI
Write-Host "📋 Verificando Supabase CLI..." -ForegroundColor Yellow
$supabaseInstalled = Get-Command supabase -ErrorAction SilentlyContinue

if (-not $supabaseInstalled) {
    Write-Host "❌ Supabase CLI no está instalado" -ForegroundColor Red
    Write-Host ""
    Write-Host "Opciones para ejecutar la migración:" -ForegroundColor Yellow
    Write-Host "1. Instalar Supabase CLI: npm install -g supabase" -ForegroundColor White
    Write-Host "2. Copiar el contenido de $sqlFile y ejecutarlo en:" -ForegroundColor White
    Write-Host "   https://supabase.com/dashboard/project/odwhvaqggzcmmpoerlnf/sql/new" -ForegroundColor Cyan
    Write-Host ""
    exit 1
}

Write-Host "✅ Supabase CLI instalado" -ForegroundColor Green
Write-Host ""

# Vincular proyecto
Write-Host "🔗 Vinculando proyecto..." -ForegroundColor Yellow
$projectRef = "odwhvaqggzcmmpoerlnf"

supabase link --project-ref $projectRef 2>$null

if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠️  Proyecto no vinculado, intentando vincular..." -ForegroundColor Yellow
    supabase link --project-ref $projectRef
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Error al vincular proyecto" -ForegroundColor Red
        Write-Host ""
        Write-Host "Ejecuta manualmente en el SQL Editor:" -ForegroundColor Yellow
        Write-Host "https://supabase.com/dashboard/project/$projectRef/sql/new" -ForegroundColor Cyan
        exit 1
    }
}

Write-Host "✅ Proyecto vinculado" -ForegroundColor Green
Write-Host ""

# Ejecutar migración
Write-Host "🔄 Ejecutando migración..." -ForegroundColor Yellow
Write-Host ""

# Usar supabase db execute para ejecutar el archivo SQL
Get-Content $sqlFile | supabase db execute

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "❌ Error al ejecutar la migración" -ForegroundColor Red
    Write-Host ""
    Write-Host "Por favor, ejecuta el script manualmente:" -ForegroundColor Yellow
    Write-Host "1. Abre: https://supabase.com/dashboard/project/$projectRef/sql/new" -ForegroundColor Cyan
    Write-Host "2. Copia el contenido de $sqlFile" -ForegroundColor White
    Write-Host "3. Pégalo en el editor SQL y ejecuta" -ForegroundColor White
    Write-Host ""
    exit 1
}

Write-Host ""
Write-Host "=================================================" -ForegroundColor Cyan
Write-Host "✅ MIGRACIÓN COMPLETADA EXITOSAMENTE" -ForegroundColor Green
Write-Host "=================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "📊 Cambios aplicados:" -ForegroundColor Yellow
Write-Host "✓ Agregado ENUM service_type (per_kg, per_item, per_pair)" -ForegroundColor White
Write-Host "✓ Agregada columna service_type" -ForegroundColor White
Write-Host "✓ Agregada columna price_per_unit" -ForegroundColor White
Write-Host "✓ Agregada columna unit_label" -ForegroundColor White
Write-Host "✓ Agregada columna estimated_hours (Tiempo Normal)" -ForegroundColor White
Write-Host "✓ Agregada columna estimated_hours_express (Tiempo Express)" -ForegroundColor White
Write-Host "✓ Agregada columna display_order" -ForegroundColor White
Write-Host "✓ Agregada columna is_express_available" -ForegroundColor White
Write-Host "✓ Agregada columna express_fee" -ForegroundColor White
Write-Host "✓ Creados índices para optimización" -ForegroundColor White
Write-Host ""
Write-Host "🎉 ¡Ahora puedes usar los campos de Tiempo Normal y Tiempo Express!" -ForegroundColor Green
Write-Host ""
