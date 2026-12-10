[CmdletBinding()]
param(
    [string]$AppCsprojPath = $env:APP_CSPROJ_PATH,
    [string]$ResourceGroupName = $env:RESOURCE_GROUP_NAME,
    [string]$WebAppName = $env:WEB_APP_NAME,
    [string]$Configuration = $(if ($env:PUBLISH_CONFIGURATION) { $env:PUBLISH_CONFIGURATION } else { "Release" })
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

foreach ($tool in @("dotnet", "az")) {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        throw "No se encontró '$tool' en el PATH. Instálalo antes de desplegar la aplicación."
    }
}

foreach ($required in @("AppCsprojPath", "ResourceGroupName", "WebAppName")) {
    $val = (Get-Variable -Name $required -ValueOnly)
    if ([string]::IsNullOrWhiteSpace($val)) {
        throw "Falta el parámetro o variable de entorno requerida: $required"
    }
}

if (-not (Test-Path -LiteralPath $AppCsprojPath)) {
    throw "No se encontró el proyecto ASP.NET Core: $AppCsprojPath"
}

$workDir = Join-Path ([System.IO.Path]::GetTempPath()) ("generaluz_deploy_" + [System.Guid]::NewGuid().ToString("N"))
$publishDir = Join-Path $workDir "publish"
$zipPath = Join-Path $workDir "app.zip"

function New-LinuxCompatibleZip {
    param(
        [Parameter(Mandatory = $true)]
        [string]$SourceDir,
        [Parameter(Mandatory = $true)]
        [string]$DestinationZip
    )

    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem

    $resolvedSource = (Resolve-Path -LiteralPath $SourceDir).Path.TrimEnd('\', '/')
    $zipStream = [System.IO.File]::Open($DestinationZip, [System.IO.FileMode]::Create)
    try {
        $archive = New-Object System.IO.Compression.ZipArchive($zipStream, [System.IO.Compression.ZipArchiveMode]::Create, $false)
        try {
            $files = Get-ChildItem -LiteralPath $resolvedSource -Recurse -File
            foreach ($file in $files) {
                $relativePath = $file.FullName.Substring($resolvedSource.Length + 1).Replace('\', '/')
                [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                    $archive,
                    $file.FullName,
                    $relativePath,
                    [System.IO.Compression.CompressionLevel]::Optimal
                ) | Out-Null
            }
        }
        finally {
            $archive.Dispose()
        }
    }
    finally {
        $zipStream.Dispose()
    }
}

try {
    New-Item -ItemType Directory -Path $publishDir -Force | Out-Null

    Write-Host "[1/3] Publicando aplicación ASP.NET Core ($Configuration)..."
    & dotnet publish $AppCsprojPath -c $Configuration -o $publishDir
    if ($LASTEXITCODE -ne 0) {
        throw "dotnet publish falló con código $LASTEXITCODE."
    }

    Write-Host "[2/3] Empaquetando artefacto ZIP compatible con App Service Linux..."
    New-LinuxCompatibleZip -SourceDir $publishDir -DestinationZip $zipPath

    Write-Host "[3/3] Desplegando ZIP en Azure App Service '$WebAppName' ($ResourceGroupName)..."
    & az webapp deploy `
        --resource-group $ResourceGroupName `
        --name $WebAppName `
        --src-path $zipPath `
        --type zip `
        --clean true `
        --restart true

    if ($LASTEXITCODE -ne 0) {
        throw "az webapp deploy falló con código $LASTEXITCODE."
    }

    Write-Host "Despliegue completado correctamente en '$WebAppName'."
}
finally {
    if (Test-Path -LiteralPath $workDir) {
        Remove-Item -LiteralPath $workDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
