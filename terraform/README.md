# Infraestructura como Código (Terraform) — DSWI-GENERALUZ en Azure

Esta carpeta contiene la solución IaC con **Terraform** para aprovisionar y desplegar la aplicación ASP.NET Core (.NET 10) **DSWI-GENERALUZ** en **Microsoft Azure** junto con **Azure SQL Database**.

## Recursos que aprovisiona

1. **Azure Resource Group** (`rg-<project>-<env>-<suffix>`)
2. **Azure SQL Server + Azure SQL Database** (`generaluz_db2`) con TLS 1.2 y reglas de firewall para servicios de Azure y la IP del desplegador.
3. **Inicialización automática de base de datos** (`scripts/init-database.ps1`), ejecutando en orden:
   1. `DSWI-GENERALUZ/sql/generaluz_db2_sqlserver.sql` (tablas + datos semilla)
   2. `DSWI-GENERALUZ/sql/usp_luz_stored_procedures.sql` (procedimientos almacenados `usp_luz_*`)
   > Nota: El script adapta temporalmente en memoria/TEMP las sentencias `CREATE DATABASE` y `USE` (que Azure SQL Database no soporta) sin modificar los archivos `.sql` originales.
4. **Azure App Service Plan (Linux)** + **Azure Linux Web App (.NET 10)** con HTTPS obligatorio, `ASPNETCORE_ENVIRONMENT=Production` y la cadena de conexión `generaluzdb` configurada como `SQLAzure`.
5. **Actualización automática de `DSWI-GENERALUZ/appsettings.Production.json`** mediante `local_sensitive_file` con el connection string real generado.
6. **Publicación y despliegue automático de la aplicación** (`scripts/deploy-app.ps1`) con `dotnet publish -c Release` + `az webapp deploy`.

## Requisitos previos

Antes de ejecutar el despliegue, asegúrate de tener instalados en el `PATH`:

- [Terraform](https://developer.hashicorp.com/terraform/install) `>= 1.6.0` (el proveedor `azurerm >= 4.54.0` se descarga automáticamente al hacer `terraform init` para soportar `.NET 10`)
- [Azure CLI (`az`)](https://learn.microsoft.com/cli/azure/install-azure-cli)
- `.NET SDK` (ya instalado en este equipo)
- `sqlcmd` (ya instalado en este equipo)

## Uso (cuando decidas desplegar)

1. Inicia sesión en Azure y selecciona la suscripción:
   ```powershell
   az login
   az account show --query id -o tsv
   ```

2. Copia el archivo de ejemplo de variables dentro de `terraform/`:
   ```powershell
   cd terraform
   Copy-Item terraform.tfvars.example terraform.tfvars
   ```
   Edita `terraform.tfvars` y coloca tu `subscription_id` (o define `$env:ARM_SUBSCRIPTION_ID`).

3. Inicializa y revisa el plan sin aplicar cambios:
   ```powershell
   terraform init
   terraform plan
   ```

4. Aplica la infraestructura, inicializa la BD y despliega la app:
   ```powershell
   terraform apply
   ```

5. Consulta las salidas (incluyendo la URL pública y credenciales sensibles):
   ```powershell
   terraform output web_app_url
   terraform output -raw sql_connection_string
   ```

6. Para eliminar todos los recursos creados en Azure:
   ```powershell
   terraform destroy
   ```

## Notas de seguridad

- `DSWI-GENERALUZ/appsettings.Production.json`, `terraform/terraform.tfvars` y `terraform/*.tfstate*` están incluidos en `.gitignore` para evitar subir contraseñas o credenciales a Git.
- Si no defines `sql_admin_password` en `terraform.tfvars`, Terraform genera automáticamente una contraseña segura de 24 caracteres.
