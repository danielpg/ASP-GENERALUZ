variable "subscription_id" {
  description = "ID de la suscripción de Azure donde se desplegarán los recursos. Si es null, se usará ARM_SUBSCRIPTION_ID o la suscripción activa de Azure CLI."
  type        = string
  default     = null
}

variable "project_name" {
  description = "Nombre base del proyecto para nombrar los recursos en Azure (solo minúsculas y números)."
  type        = string
  default     = "generaluz"

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{2,15}$", var.project_name))
    error_message = "project_name debe empezar con una letra minúscula y contener solo letras minúsculas y números (3 a 16 caracteres)."
  }
}

variable "environment" {
  description = "Nombre del entorno de despliegue (por ejemplo: prod, staging, dev)."
  type        = string
  default     = "prod"

  validation {
    condition     = can(regex("^[a-z0-9]{2,10}$", var.environment))
    error_message = "environment debe contener solo letras minúsculas y números (2 a 10 caracteres)."
  }
}

variable "location" {
  description = "Región de Azure donde se crearán los recursos."
  type        = string
  default     = "eastus2"
}

variable "app_service_sku_name" {
  description = "SKU del App Service Plan en Linux (F1 es gratuito para demos; B1/S1 para cargas mayores)."
  type        = string
  default     = "F1"
}

variable "sql_database_name" {
  description = "Nombre de la base de datos en Azure SQL Database."
  type        = string
  default     = "generaluz_db2"
}

variable "sql_sku_name" {
  description = "SKU de Azure SQL Database (ej. Basic, S0, S1, GP_S_Gen5_1)."
  type        = string
  default     = "Basic"
}

variable "sql_max_size_gb" {
  description = "Tamaño máximo en GB para Azure SQL Database (Basic soporta hasta 2 GB)."
  type        = number
  default     = 2
}

variable "sql_storage_account_type" {
  description = "Redundancia de almacenamiento para respaldos de Azure SQL (Local es la opción mínima/más económica)."
  type        = string
  default     = "Local"

  validation {
    condition     = contains(["Local", "Zone", "Geo", "GeoZone"], var.sql_storage_account_type)
    error_message = "sql_storage_account_type debe ser Local, Zone, Geo o GeoZone."
  }
}

variable "sql_admin_login" {
  description = "Usuario administrador del servidor lógico de Azure SQL."
  type        = string
  default     = "generaluzadmin"
}

variable "sql_admin_password" {
  description = "Contraseña del administrador de Azure SQL. Si se deja en null, Terraform generará una contraseña segura automáticamente."
  type        = string
  default     = null
  sensitive   = true
}

variable "allow_azure_services" {
  description = "Habilita la regla de firewall 0.0.0.0 para permitir que Azure App Service se conecte a Azure SQL."
  type        = bool
  default     = true
}

variable "allow_deployer_ip" {
  description = "Crea una regla de firewall para la IP pública del equipo que ejecuta Terraform (necesario para instalar los scripts SQL)."
  type        = bool
  default     = true
}

variable "deployer_ip_address" {
  description = "IP pública fija para la regla de firewall del desplegador. Si es null y allow_deployer_ip=true, se detecta automáticamente."
  type        = string
  default     = null
}

variable "run_sql_scripts" {
  description = "Ejecuta generaluz_db2_sqlserver.sql y luego usp_luz_stored_procedures.sql en Azure SQL Database."
  type        = bool
  default     = true
}

variable "deploy_application" {
  description = "Compila la aplicación ASP.NET Core con dotnet publish y la despliega al Azure App Service mediante Azure CLI."
  type        = bool
  default     = true
}

variable "generate_production_appsettings" {
  description = "Actualiza automáticamente DSWI-GENERALUZ/appsettings.Production.json con la cadena de conexión real de Azure SQL."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Etiquetas comunes aplicadas a todos los recursos de Azure."
  type        = map(string)
  default = {
    Project   = "DSWI-GENERALUZ"
    ManagedBy = "Terraform"
  }
}
