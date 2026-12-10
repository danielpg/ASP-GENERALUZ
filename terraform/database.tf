resource "azurerm_mssql_server" "main" {
  name                          = local.sql_server_name
  resource_group_name           = azurerm_resource_group.main.name
  location                      = azurerm_resource_group.main.location
  version                       = "12.0"
  administrator_login           = var.sql_admin_login
  administrator_login_password  = local.sql_admin_password
  minimum_tls_version           = "1.2"
  public_network_access_enabled = true
  tags                          = local.common_tags
}

resource "azurerm_mssql_database" "main" {
  name                 = var.sql_database_name
  server_id            = azurerm_mssql_server.main.id
  collation            = "SQL_Latin1_General_CP1_CI_AS"
  sku_name             = var.sql_sku_name
  max_size_gb          = var.sql_max_size_gb
  storage_account_type = var.sql_storage_account_type
  tags                 = local.common_tags
}

resource "azurerm_mssql_firewall_rule" "allow_azure_services" {
  count            = var.allow_azure_services ? 1 : 0
  name             = "AllowAzureServices"
  server_id        = azurerm_mssql_server.main.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

data "http" "deployer_ip" {
  count = var.allow_deployer_ip && var.deployer_ip_address == null ? 1 : 0
  url   = "https://api.ipify.org"
}

locals {
  effective_deployer_ip = var.allow_deployer_ip ? coalesce(
    var.deployer_ip_address,
    try(trimspace(data.http.deployer_ip[0].response_body), null)
  ) : null
}

resource "azurerm_mssql_firewall_rule" "allow_deployer" {
  count            = var.allow_deployer_ip ? 1 : 0
  name             = "AllowTerraformDeployer"
  server_id        = azurerm_mssql_server.main.id
  start_ip_address = local.effective_deployer_ip
  end_ip_address   = local.effective_deployer_ip
}

# Instala el esquema/datos iniciales y luego los stored procedures en Azure SQL Database.
# El script PowerShell adapta automáticamente las sentencias CREATE DATABASE / USE
# que Azure SQL Database no soporta, sin modificar los archivos SQL originales.
resource "terraform_data" "init_sql_database" {
  count = var.run_sql_scripts ? 1 : 0

  triggers_replace = {
    database_id = azurerm_mssql_database.main.id
    schema_hash = filesha256(local.schema_sql_path)
    sp_hash     = filesha256(local.stored_procedures_sql_path)
  }

  provisioner "local-exec" {
    interpreter = ["powershell.exe", "-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-File"]
    command     = "${path.module}/scripts/init-database.ps1"

    environment = {
      SQL_SERVER_FQDN            = azurerm_mssql_server.main.fully_qualified_domain_name
      SQL_DATABASE_NAME          = azurerm_mssql_database.main.name
      SQL_ADMIN_LOGIN            = azurerm_mssql_server.main.administrator_login
      SQL_ADMIN_PASSWORD         = local.sql_admin_password
      SCHEMA_SQL_PATH            = local.schema_sql_path
      STORED_PROCEDURES_SQL_PATH = local.stored_procedures_sql_path
    }
  }

  depends_on = [
    azurerm_mssql_database.main,
    azurerm_mssql_firewall_rule.allow_deployer
  ]
}
