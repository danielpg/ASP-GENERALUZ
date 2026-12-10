output "resource_group_name" {
  description = "Nombre del Resource Group creado en Azure."
  value       = azurerm_resource_group.main.name
}

output "web_app_name" {
  description = "Nombre del Azure App Service."
  value       = azurerm_linux_web_app.main.name
}

output "web_app_url" {
  description = "URL pública HTTPS de la aplicación desplegada."
  value       = "https://${azurerm_linux_web_app.main.default_hostname}"
}

output "sql_server_fqdn" {
  description = "FQDN del servidor de Azure SQL Database."
  value       = azurerm_mssql_server.main.fully_qualified_domain_name
}

output "sql_database_name" {
  description = "Nombre de la base de datos creada."
  value       = azurerm_mssql_database.main.name
}

output "sql_admin_login" {
  description = "Usuario administrador de Azure SQL."
  value       = azurerm_mssql_server.main.administrator_login
}

output "sql_admin_password" {
  description = "Contraseña del administrador de Azure SQL (sensible)."
  value       = local.sql_admin_password
  sensitive   = true
}

output "sql_connection_string" {
  description = "Cadena de conexión 'generaluzdb' para Azure SQL Database (sensible)."
  value       = local.sql_connection_string
  sensitive   = true
}

output "appsettings_production_path" {
  description = "Ruta del archivo appsettings.Production.json gestionado por Terraform."
  value       = local.appsettings_production_path
}
