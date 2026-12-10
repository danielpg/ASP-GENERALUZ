resource "azurerm_service_plan" "main" {
  name                = local.service_plan_name
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  os_type             = "Linux"
  sku_name            = var.app_service_sku_name
  tags                = local.common_tags
}

resource "azurerm_linux_web_app" "main" {
  name                = local.web_app_name
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  service_plan_id     = azurerm_service_plan.main.id
  https_only          = true
  tags                = local.common_tags

  site_config {
    always_on           = !contains(["F1", "D1"], upper(var.app_service_sku_name))
    ftps_state          = "Disabled"
    minimum_tls_version = "1.2"

    application_stack {
      dotnet_version = "10.0"
    }
  }

  app_settings = {
    ASPNETCORE_ENVIRONMENT         = "Production"
    SCM_DO_BUILD_DURING_DEPLOYMENT = "false"
  }

  # Inyecta la cadena de conexión 'generaluzdb' en Azure App Service (SQLAZURECONNSTR_generaluzdb).
  connection_string {
    name  = "generaluzdb"
    type  = "SQLAzure"
    value = local.sql_connection_string
  }
}

# Genera o actualiza DSWI-GENERALUZ/appsettings.Production.json con la cadena de conexión real.
resource "local_sensitive_file" "appsettings_production" {
  count    = var.generate_production_appsettings ? 1 : 0
  filename = local.appsettings_production_path
  content = templatefile("${path.module}/templates/appsettings.Production.json.tftpl", {
    connection_string = local.sql_connection_string
  })
}

locals {
  app_source_files = sort(concat(
    ["DSWI-GENERALUZ.csproj", "Program.cs", "appsettings.json"],
    tolist(fileset(local.app_project_dir, "Controllers/**")),
    tolist(fileset(local.app_project_dir, "Data/**")),
    tolist(fileset(local.app_project_dir, "Models/**")),
    tolist(fileset(local.app_project_dir, "Views/**")),
    tolist(fileset(local.app_project_dir, "wwwroot/**"))
  ))

  app_source_hash = sha256(join("", [
    for rel_path in local.app_source_files :
    "${rel_path}:${filesha256("${local.app_project_dir}/${rel_path}")}"
  ]))
}

# Compila y despliega la aplicación ASP.NET Core (.NET 10) en Azure App Service.
resource "terraform_data" "deploy_app" {
  count = var.deploy_application ? 1 : 0

  triggers_replace = {
    web_app_id                 = azurerm_linux_web_app.main.id
    app_source_hash            = local.app_source_hash
    appsettings_production_sha = var.generate_production_appsettings ? sha256(local.sql_connection_string) : "disabled"
  }

  provisioner "local-exec" {
    interpreter = ["powershell.exe", "-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-File"]
    command     = "${path.module}/scripts/deploy-app.ps1"

    environment = {
      APP_CSPROJ_PATH       = local.app_csproj_path
      RESOURCE_GROUP_NAME   = azurerm_resource_group.main.name
      WEB_APP_NAME          = azurerm_linux_web_app.main.name
      PUBLISH_CONFIGURATION = "Release"
    }
  }

  depends_on = [
    azurerm_linux_web_app.main,
    azurerm_mssql_firewall_rule.allow_azure_services,
    terraform_data.init_sql_database,
    local_sensitive_file.appsettings_production
  ]
}
