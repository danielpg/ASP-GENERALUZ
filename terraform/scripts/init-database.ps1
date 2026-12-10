[CmdletBinding()]
param(
    [string]$ServerFqdn = $env:SQL_SERVER_FQDN,
    [string]$DatabaseName = $env:SQL_DATABASE_NAME,
    [string]$AdminLogin = $env:SQL_ADMIN_LOGIN,
    [string]$AdminPassword = $env:SQL_ADMIN_PASSWORD,
    [string]$SchemaSqlPath = $env:SCHEMA_SQL_PATH,
    [string]$StoredProceduresSqlPath = $env:STORED_PROCEDURES_SQL_PATH,
    [int]$MaxRetries = 6,
    [int]$RetryDelaySeconds = 10,
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Convert-SqlForAzureSql {
    param(
        [Parameter(Mandatory = $true)]
        [string]$SourcePath
    )

    if (-not (Test-Path -LiteralPath $SourcePath)) {
        throw "No se encontró el script SQL: $SourcePath"
    }

    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    $content = [System.IO.File]::ReadAllText($SourcePath, [System.Text.Encoding]::UTF8)

    # Azure SQL Database no soporta CREATE DATABASE dentro de la BD de usuario ni la sentencia USE.
    $content = [regex]::Replace(
        $content,
        '(?ims)^\s*IF\s+DB_ID\s*\([^)]*\)\s+IS\s+NULL\s*BEGIN\s+CREATE\s+DATABASE\s+[^;]+;\s*END\s*;?[ \t]*(?:\r?\n[ \t]*GO\b[^\r\n]*)?',
        ''
    )

    $content = [regex]::Replace(
        $content,
        '(?im)^[ \t]*USE[ \t]+\[?[^\s;\]]+\]?[ \t]*;?[ \t]*(?:\r?\n[ \t]*GO\b[^\r\n]*)?',
        ''
    )

    $tempFile = Join-Path ([System.IO.Path]::GetTempPath()) ("azure_sql_" + [System.Guid]::NewGuid().ToString("N") + "_" + [System.IO.Path]::GetFileName($SourcePath))
    [System.IO.File]::WriteAllText($tempFile, $content.TrimStart() + "`r`n", $utf8NoBom)
    return $tempFile
}

function Invoke-AzureSqlScript {
    param(
        [Parameter(Mandatory = $true)]
        [string]$SqlFilePath,
        [Parameter(Mandatory = $true)]
        [string]$Label
    )

    $attempt = 1
    while ($attempt -le $MaxRetries) {
        Write-Host "[$Label] Ejecutando intento $attempt de $MaxRetries en $ServerFqdn/$DatabaseName..."

        & sqlcmd `
            -S "tcp:$ServerFqdn,1433" `
            -d $DatabaseName `
            -U $AdminLogin `
            -P $AdminPassword `
            -N `
            -I `
            -b `
            -x `
            -l 30 `
            -t 120 `
            -f 65001 `
            -i $SqlFilePath

        if ($LASTEXITCODE -eq 0) {
            Write-Host "[$Label] Ejecutado correctamente."
            return
        }

        if ($attempt -eq $MaxRetries) {
            throw "Error al ejecutar '$Label' después de $MaxRetries intentos (código sqlcmd: $LASTEXITCODE)."
        }

        Write-Warning "[$Label] Falló el intento $attempt (posible propagación de regla de firewall en Azure SQL). Reintentando en $RetryDelaySeconds segundos..."
        Start-Sleep -Seconds $RetryDelaySeconds
        $attempt++
    }
}

$tempFiles = @()

try {
    if ([string]::IsNullOrWhiteSpace($SchemaSqlPath) -or [string]::IsNullOrWhiteSpace($StoredProceduresSqlPath)) {
        throw "Debe especificar SCHEMA_SQL_PATH y STORED_PROCEDURES_SQL_PATH."
    }

    $sanitizedSchema = Convert-SqlForAzureSql -SourcePath $SchemaSqlPath
    $tempFiles += $sanitizedSchema

    $sanitizedSps = Convert-SqlForAzureSql -SourcePath $StoredProceduresSqlPath
    $tempFiles += $sanitizedSps

    if ($DryRun) {
        Write-Host "[DryRun] Scripts adaptados correctamente para Azure SQL Database:"
        Write-Host "  1) Esquema y datos: $sanitizedSchema"
        Write-Host "  2) Stored procedures: $sanitizedSps"
        Write-Host "`n--- Primeras 20 líneas de esquema adaptado ---"
        Get-Content -LiteralPath $sanitizedSchema -Encoding UTF8 -TotalCount 20 | ForEach-Object { Write-Host $_ }
        Write-Host "`n--- Primeras 15 líneas de stored procedures adaptado ---"
        Get-Content -LiteralPath $sanitizedSps -Encoding UTF8 -TotalCount 15 | ForEach-Object { Write-Host $_ }
        return
    }

    if (-not (Get-Command sqlcmd -ErrorAction SilentlyContinue)) {
        throw "No se encontró 'sqlcmd' en el PATH. Instala Microsoft Command Line Utilities for SQL Server (sqlcmd)."
    }

    foreach ($required in @("ServerFqdn", "DatabaseName", "AdminLogin", "AdminPassword")) {
        $val = (Get-Variable -Name $required -ValueOnly)
        if ([string]::IsNullOrWhiteSpace($val)) {
            throw "Falta el parámetro o variable de entorno requerida: $required"
        }
    }

    # Orden estricto: 1) tablas + datos iniciales, 2) stored procedures.
    Invoke-AzureSqlScript -SqlFilePath $sanitizedSchema -Label "1/2 generaluz_db2_sqlserver.sql"
    Invoke-AzureSqlScript -SqlFilePath $sanitizedSps -Label "2/2 usp_luz_stored_procedures.sql"
}
finally {
    foreach ($file in $tempFiles) {
        if ($file -and (Test-Path -LiteralPath $file)) {
            Remove-Item -LiteralPath $file -Force -ErrorAction SilentlyContinue
        }
    }
}
