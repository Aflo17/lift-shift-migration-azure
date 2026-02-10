# -----------------------
# Log Analytics Workspace
# -----------------------
resource "azurerm_log_analytics_workspace" "law" {
  name                = "law-${var.project_name}-liftshift"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  sku               = "PerGB2018"
  retention_in_days = 30

  tags = local.tags
}

# -----------------------
# Azure Monitor Agent (AMA) on all VMs (Linux)
# -----------------------
resource "azurerm_virtual_machine_extension" "ama_jumpbox" {
  name                       = "AzureMonitorLinuxAgent"
  virtual_machine_id         = azurerm_linux_virtual_machine.vm_jumpbox.id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorLinuxAgent"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
}

resource "azurerm_virtual_machine_extension" "ama_source_web" {
  name                       = "AzureMonitorLinuxAgent"
  virtual_machine_id         = azurerm_linux_virtual_machine.vm_source_web.id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorLinuxAgent"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
}

resource "azurerm_virtual_machine_extension" "ama_source_db" {
  name                       = "AzureMonitorLinuxAgent"
  virtual_machine_id         = azurerm_linux_virtual_machine.vm_source_db.id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorLinuxAgent"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
}

resource "azurerm_virtual_machine_extension" "ama_target_web" {
  name                       = "AzureMonitorLinuxAgent"
  virtual_machine_id         = azurerm_linux_virtual_machine.vm_target_web.id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorLinuxAgent"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
}

resource "azurerm_virtual_machine_extension" "ama_target_db" {
  name                       = "AzureMonitorLinuxAgent"
  virtual_machine_id         = azurerm_linux_virtual_machine.vm_target_db.id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorLinuxAgent"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
}

# -----------------------
# Data Collection Rule (Syslog + Perf Counters -> Log Analytics)
# -----------------------
resource "azurerm_monitor_data_collection_rule" "dcr" {
  name                = "dcr-${var.project_name}-liftshift-linux"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  destinations {
    log_analytics {
      name                  = "lawdest"
      workspace_resource_id = azurerm_log_analytics_workspace.law.id
    }
  }

  data_sources {
    syslog {
      name           = "syslogds"
      streams        = ["Microsoft-Syslog"]
      facility_names = ["auth", "authpriv", "daemon", "syslog", "user"]
      log_levels     = ["Debug", "Info", "Notice", "Warning", "Error", "Critical", "Alert", "Emergency"]
    }

    performance_counter {
      name                          = "perfcounters"
      streams                       = ["Microsoft-Perf"]
      sampling_frequency_in_seconds = 60
      counter_specifiers = [
        "\\Processor Information(_Total)\\% Processor Time",
        "\\Memory\\Available MBytes"
      ]
    }
  }

  data_flow {
    streams      = ["Microsoft-Syslog", "Microsoft-Perf"]
    destinations = ["lawdest"]
  }

  tags = local.tags
}

# -----------------------
# Associate DCR to all VMs
# -----------------------
resource "azurerm_monitor_data_collection_rule_association" "assoc_jumpbox" {
  name                    = "assoc-jumpbox"
  target_resource_id      = azurerm_linux_virtual_machine.vm_jumpbox.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.dcr.id

  depends_on = [azurerm_virtual_machine_extension.ama_jumpbox]
}

resource "azurerm_monitor_data_collection_rule_association" "assoc_source_web" {
  name                    = "assoc-source-web"
  target_resource_id      = azurerm_linux_virtual_machine.vm_source_web.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.dcr.id

  depends_on = [azurerm_virtual_machine_extension.ama_source_web]
}

resource "azurerm_monitor_data_collection_rule_association" "assoc_source_db" {
  name                    = "assoc-source-db"
  target_resource_id      = azurerm_linux_virtual_machine.vm_source_db.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.dcr.id

  depends_on = [azurerm_virtual_machine_extension.ama_source_db]
}

resource "azurerm_monitor_data_collection_rule_association" "assoc_target_web" {
  name                    = "assoc-target-web"
  target_resource_id      = azurerm_linux_virtual_machine.vm_target_web.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.dcr.id

  depends_on = [azurerm_virtual_machine_extension.ama_target_web]
}

resource "azurerm_monitor_data_collection_rule_association" "assoc_target_db" {
  name                    = "assoc-target-db"
  target_resource_id      = azurerm_linux_virtual_machine.vm_target_db.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.dcr.id

  depends_on = [azurerm_virtual_machine_extension.ama_target_db]
}

# -----------------------
# CPU Metric Alert across all VMs (no action group required)
# -----------------------
resource "azurerm_monitor_metric_alert" "cpu_high" {
  name                = "alert-${var.project_name}-cpu-high"
  resource_group_name = azurerm_resource_group.rg.name

  target_resource_type     = "Microsoft.Compute/virtualMachines"
  target_resource_location = azurerm_resource_group.rg.location

  scopes = [
    azurerm_linux_virtual_machine.vm_jumpbox.id,
    azurerm_linux_virtual_machine.vm_source_web.id,
    azurerm_linux_virtual_machine.vm_source_db.id,
    azurerm_linux_virtual_machine.vm_target_web.id,
    azurerm_linux_virtual_machine.vm_target_db.id
  ]
  description = "CPU > 80% for 5 minutes"
  severity    = 2
  enabled     = true
  frequency   = "PT1M"
  window_size = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  tags = local.tags
}
