# Clases 5 y 6 · Proyecto dbt de modelado y calidad de datos

**Práctica para Derlis Ríos, con apoyo técnico de César Ferreira** — Maestría en Inteligencia Artificial y Análisis de Datos.

## Propósito
Transformar las dos fuentes cargadas con Airbyte usando dbt y MotherDuck. El
diseño de GitHub desarrolla la OBT planteada en la Clase 4. PokeAPI tiene su
propia salida analítica, pues no existe una relación de negocio demostrada
entre ambas fuentes.

## Capas
| Capa | Modelo | Función |
| --- | --- | --- |
| Staging | stg_pokemon | Normalizar nombre y URL de Pokémon. |
| Staging | stg_github_repositories | Limpiar y tipificar repositorios. |
| Intermediate | int_repo_current | Extraer propietario y consolidar por ID. |
| Mart | obt_repo_analysis | Una fila por repositorio. |
| Mart | mart_repo_owner_language | Repositorios públicos no archivados por propietario y lenguaje. |
| Mart | mart_pokemon_catalog | Catálogo de Pokémon sin cruces artificiales con GitHub. |

Fuentes esperadas por defecto: `maestria_ia.main._pokeapi_maestria` y
`maestria_ia.main.repositories`. Ajustar los nombres a las tablas y columnas
que Derlis tenga realmente en su cuenta; no se requiere sincronizar de nuevo si
ya existen datos propios con el mismo esquema. La columna opcional
`_airbyte_extracted_at` se utiliza si existe; si no, la deduplicación usa
`updated_at`. Las filas sin identificador de repositorio requieren revisión
(las pruebas staging lo señalarán). Los resultados se materializan en el
esquema separado `derlis_clase5`, no se actualizan las tablas de origen.

## Ejecución en Windows (PowerShell)
Abrir PowerShell en la carpeta extraída. Antes de comenzar, confirmar que Derlis
dispone de las dos extracciones de Airbyte, permisos de lectura y permiso de
escritura en la base de destino de MotherDuck.

```powershell
# 1. Diagnosticar
Get-Command python,py,git,dbt -ErrorAction SilentlyContinue
python --version
git --version

# 2. Preparar dbt (Python 3.11 recomendado)
py -3.11 -m venv .venv
& .\.venv\Scripts\python.exe -m pip install -r requirements.txt
if ($LASTEXITCODE -ne 0) { throw "No se instalaron todas las dependencias." }
if (-not (Test-Path profiles.yml)) { Copy-Item profiles.example.yml profiles.yml }

# 3. Nombres de base y tablas: ajustar a los datos reales
$env:DBT_MOTHERDUCK_DATABASE = "maestria_ia"
$env:DBT_SOURCE_DATABASE = "maestria_ia"
$env:DBT_SOURCE_SCHEMA = "main"
$env:DBT_POKEMON_TABLE = "_pokeapi_maestria"
$env:DBT_GITHUB_TABLE = "repositories"

# Token de la cuenta autorizada: ingresar solo en el PowerShell local.
$secret = Read-Host "Token de MotherDuck" -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secret)
try {
    $env:DBT_ENV_SECRET_MOTHERDUCK_TOKEN = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
} finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    $secret.Dispose()
}

# 4. Verificar conexión, construir modelos y probar
$dbt = ".\.venv\Scripts\dbt.exe"
& $dbt deps --profiles-dir .
if ($LASTEXITCODE -ne 0) { throw "Revisar instalacion de dependencias." }
& $dbt debug --profiles-dir .
if ($LASTEXITCODE -ne 0) { throw "Revisar la conexión." }
& $dbt build --profiles-dir .
if ($LASTEXITCODE -ne 0) { throw "Revisar los modelos y pruebas." }
& $dbt docs generate --profiles-dir .
if ($LASTEXITCODE -ne 0) { throw "Revisar generación de docs." }
& $dbt docs serve --profiles-dir . --port 8088
```

En el navegador abierto por dbt docs, visualizar el DAG completo y capturarlo
con Windows + Shift + S. Guardar la imagen en `evidencias/DAG_Clase_5.png`.
Cerrar el servidor con Ctrl+C; luego eliminar el secreto de la sesión con:

```powershell
Remove-Item Env:DBT_ENV_SECRET_MOTHERDUCK_TOKEN -ErrorAction SilentlyContinue
```

## Ejemplo de consulta analítica
```sql
select owner_login, language_name, repository_count, total_forks
from derlis_clase5.mart_repo_owner_language
order by repository_count desc;
```

## Publicación y entrega
Repositorio separado alojado en la cuenta GitHub de César Ferreira, con su apoyo técnico. La modalidad de entrega queda sujeta a la autorización del docente. No publicar secretos, archivos de conexión
reales, datos crudos, logs ni `.venv`. Revisar `git status` antes del commit.
Entregar el enlace del repositorio al docente por la vía autorizada.

## Clase 5: validación registrada

La ejecución de la Clase 5 se realizó en el entorno de César Ferreira, usando
el esquema independiente `derlis_clase5`: 6 modelos y 10 pruebas aprobadas
(16 operaciones, sin errores). La evidencia original se conserva en
[`DAG_Clase_5.png`](evidencias/DAG_Clase_5.png) y
[`Resultados_dbt.json`](evidencias/Resultados_dbt.json).

## Clase 6: ampliación de calidad

Se incorpora `metaplane/dbt_expectations` (0.10.9), instalado con `dbt deps`.
El proyecto conserva los 10 tests genéricos de dbt y agrega 4 expectativas
y 2 tests SQL singulares. Las descripciones abarcan todos los modelos y sus
columnas mediante `models/schema.yml`.

| Tipo | Validación |
| --- | --- |
| Genérico | NOT NULL y unicidad en identificadores y campos esenciales (10 tests). |
| Expectativa | OBT con al menos un registro. |
| Expectativa | Cantidad de forks no negativa cuando se informa. |
| Expectativa | Tamaño reportado no negativo cuando se informa. |
| Expectativa | Cada grupo del catálogo Pokémon representa al menos un registro. |
| Singular | Reconcilia cantidad y total de forks por propietario/lenguaje con la OBT. |
| Singular | Reconcilia los conteos por nombre y URL de PokeAPI con staging. |

Los tests singulares devuelven filas únicamente si detectan diferencias.
Validacion completada: 6 modelos, 16 tests aprobados, 22 operaciones exitosas y 0 errores. DAG generado y evidencias registradas.
