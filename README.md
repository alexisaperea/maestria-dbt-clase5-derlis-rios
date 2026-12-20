# Clase 5 Â· Proyecto dbt de modelado analÃ­tico

**Base de trabajo para Derlis RÃ­os** â€” MaestrÃ­a en Inteligencia Artificial y AnÃ¡lisis de Datos.

## PropÃ³sito
Transformar las dos fuentes cargadas con Airbyte usando dbt y MotherDuck. El
diseÃ±o de GitHub desarrolla la OBT planteada en la Clase 4. PokeAPI tiene su
propia salida analÃ­tica, pues no existe una relaciÃ³n de negocio demostrada
entre ambas fuentes.

## Capas
| Capa | Modelo | FunciÃ³n |
| --- | --- | --- |
| Staging | stg_pokemon | Normalizar nombre y URL de PokÃ©mon. |
| Staging | stg_github_repositories | Limpiar y tipificar repositorios. |
| Intermediate | int_repo_current | Extraer propietario y consolidar por ID. |
| Mart | obt_repo_analysis | Una fila por repositorio. |
| Mart | mart_repo_owner_language | Repositorios pÃºblicos no archivados por propietario y lenguaje. |
| Mart | mart_pokemon_catalog | CatÃ¡logo de PokÃ©mon sin cruces artificiales con GitHub. |

Fuentes esperadas por defecto: `maestria_ia.main._pokeapi_maestria` y
`maestria_ia.main.repositories`. Ajustar los nombres a las tablas y columnas
que Derlis tenga realmente en su cuenta; no se requiere sincronizar de nuevo si
ya existen datos propios con el mismo esquema. La columna opcional
`_airbyte_extracted_at` se utiliza si existe; si no, la deduplicaciÃ³n usa
`updated_at`. Las filas sin identificador de repositorio requieren revisiÃ³n
(las pruebas staging lo seÃ±alarÃ¡n). Los resultados se materializan en el
esquema separado `derlis_clase5`, no se actualizan las tablas de origen.

## EjecuciÃ³n en Windows (PowerShell)
Abrir PowerShell en la carpeta extraÃ­da. Antes de comenzar, confirmar que Derlis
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

# 4. Verificar conexiÃ³n, construir modelos y probar
$dbt = ".\.venv\Scripts\dbt.exe"
& $dbt debug --profiles-dir .
if ($LASTEXITCODE -ne 0) { throw "Revisar la conexiÃ³n." }
& $dbt build --profiles-dir .
if ($LASTEXITCODE -ne 0) { throw "Revisar los modelos y pruebas." }
& $dbt docs generate --profiles-dir .
if ($LASTEXITCODE -ne 0) { throw "Revisar generaciÃ³n de docs." }
& $dbt docs serve --profiles-dir . --port 8088
```

En el navegador abierto por dbt docs, visualizar el DAG completo y capturarlo
con Windows + Shift + S. Guardar la imagen en `evidencias/DAG_Clase_5.png`.
Cerrar el servidor con Ctrl+C; luego eliminar el secreto de la sesiÃ³n con:

```powershell
Remove-Item Env:DBT_ENV_SECRET_MOTHERDUCK_TOKEN -ErrorAction SilentlyContinue
```

## Ejemplo de consulta analÃ­tica
```sql
select owner_login, language_name, repository_count, total_forks
from derlis_clase5.mart_repo_owner_language
order by repository_count desc;
```

## PublicaciÃ³n y entrega
Crear un repositorio nuevo en la cuenta GitHub de Derlis y publicar este
proyecto revisado junto a su captura. No publicar secretos, archivos de conexiÃ³n
reales, datos crudos, logs ni `.venv`. Revisar `git status` antes del commit.
Entregar el enlace del repositorio al docente por la vÃ­a autorizada.

**Estado de validacion:** ejecucion completada exitosamente.

- 2 fuentes de datos.
- 6 modelos dbt.
- 10 pruebas aprobadas.
- 16 operaciones exitosas.
- 0 errores.
- DAG generado mediante dbt docs.

Ejecucion realizada en el entorno de Cesar Ferreira,
utilizando un esquema independiente: derlis_clase5.
