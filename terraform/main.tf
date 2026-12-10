resource "random_string" "suffix" {
  length  = 6
  upper   = false
  special = false
}

resource "random_password" "sql_admin" {
  count            = var.sql_admin_password == null ? 1 : 0
  length           = 24
  special          = true
  min_upper        = 2
  min_lower        = 2
  min_numeric      = 2
  min_special      = 2
  override_special = "!@#%^&*()-_=+"
}

locals {
  name_prefix = "${var.project_name}-${var.environment}"
  unique_id   = random_string.suffix.result

  resource_group_name = "rg-${local.name_prefix}-${local.unique_id}"
  service_plan_name   = "asp-${local.name_prefix}-${local.unique_id}"
  web_app_name        = "app-${local.name_prefix}-${local.unique_id}"
  sql_server_name     = "sql-${local.name_prefix}-${local.unique_id}"

  sql_admin_password = coalesce(
    var.sql_admin_password,
    try(random_password.sql_admin[0].result, null)
  )

  sql_connection_string = "Server=tcp:${azurerm_mssql_server.main.fully_qualified_domain_name},1433;Initial Catalog=${azurerm_mssql_database.main.name};Persist Security Info=False;User ID=${azurerm_mssql_server.main.administrator_login};Password=${local.sql_admin_password};MultipleActiveResultSets=False;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;"

  app_project_dir             = abspath("${path.module}/../DSWI-GENERALUZ")
  app_csproj_path             = abspath("${path.module}/../DSWI-GENERALUZ/DSWI-GENERALUZ.csproj")
  appsettings_production_path = abspath("${path.module}/../DSWI-GENERALUZ/appsettings.Production.json")
  schema_sql_path             = abspath("${path.module}/../DSWI-GENERALUZ/sql/generaluz_db2_sqlserver.sql")
  stored_procedures_sql_path  = abspath("${path.module}/../DSWI-GENERALUZ/sql/usp_luz_stored_procedures.sql")

  common_tags = merge(var.tags, {
    Environment = var.environment
  })
}

resource "azurerm_resource_group" "main" {
  name     = local.resource_group_name
  location = var.location
  tags     = local.common_tags
}
