# Integrantes

- JASON HARRY MUCHA TEJEDA
- LUIS ARTURO NUÑEZ MEZA
- DANIEL ENRIQUE PERALES GOMEZ

---

## Despliegue en Azure con Terraform (IaC)

La infraestructura y el despliegue de la aplicación ASP.NET Core (.NET 10) se gestionan desde la carpeta `terraform/`.

### Recursos que se crean

- **Azure Resource Group** (`rg-generaluz-<env>-<sufijo>`): contenedor de todos los recursos.
- **Azure App Service Plan (Linux, SKU `F1` Free)**: plan mínimo gratuito para demo.
- **Azure Linux Web App (`.NET 10`)**: aloja la aplicación con HTTPS obligatorio, `ASPNETCORE_ENVIRONMENT=Production` y cadena de conexión `generaluzdb`.
- **Azure SQL Server (`v12.0`, TLS 1.2)** y **Azure SQL Database (`generaluz_db2`)**: SKU mínimo `Basic` (2 GB) con respaldo `Local`.
- **Reglas de firewall de Azure SQL**: acceso para servicios de Azure (`0.0.0.0`) y para la IP del equipo que ejecuta Terraform.

Además, durante `terraform apply` se automatizan tres pasos:
1. Instala en orden `DSWI-GENERALUZ/sql/generaluz_db2_sqlserver.sql` y `DSWI-GENERALUZ/sql/usp_luz_stored_procedures.sql`.
2. Genera/actualiza `DSWI-GENERALUZ/appsettings.Production.json` con el connection string real.
3. Compila (`dotnet publish -c Release`) y despliega la app al App Service (`az webapp deploy`).

### Requisitos previos

- **Terraform** `>= 1.6.0`
- **Azure CLI (`az`)**
- **.NET SDK** (`.NET 10`)
- **`sqlcmd`**

### Cómo desplegar

1. Inicia sesión en Azure:
   ```powershell
   az login
   ```
2. Crea tu archivo de variables a partir del ejemplo y coloca tu `subscription_id` (y `location`, por ejemplo `chilecentral` o `centralus`):
   ```powershell
   Copy-Item terraform\terraform.tfvars.example terraform\terraform.tfvars
   ```
3. Inicializa, revisa el plan y despliega:
   ```powershell
   terraform -chdir=terraform init
   terraform -chdir=terraform plan
   terraform -chdir=terraform apply
   ```
4. Obtén la URL pública de la aplicación desplegada:
   ```powershell
   terraform -chdir=terraform output web_app_url
   ```

### Cómo eliminar los recursos

Cuando termines las pruebas o la demo, elimina todos los recursos creados en Azure para evitar costos:

```powershell
terraform -chdir=terraform destroy
```
