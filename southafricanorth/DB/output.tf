output "ouscoll_db_name" {
  description = "Name of the ouscoll db name"
  value       = azurerm_mssql_database.ouscoll_db.name
}
output "fully_qualified_domain_name" {
  value       = azurerm_mssql_server.main.fully_qualified_domain_name
}
