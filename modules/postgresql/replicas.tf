resource "google_sql_database_instance" "replicas" {
  for_each = { for sql in var.read_replicas : sql.name => sql }

  project             = var.project
  region              = var.region
  name                = each.value["name"]
  database_version    = var.database_version
  deletion_protection = var.read_replica_deletion_protection

  master_instance_name = google_sql_database_instance.this.name

  replica_configuration {
    failover_target = false
  }

  settings {
    tier                        = lookup(each.value, "tier", var.tier)
    activation_policy           = lookup(each.value, "activation_policy", var.activation_policy)
    availability_type           = lookup(each.value, "availability_type", var.availability_type)
    deletion_protection_enabled = var.read_replica_deletion_protection_enabled

    disk_autoresize = lookup(each.value, "disk_autoresize", var.disk_autoresize)
    disk_size       = lookup(each.value, "disk_size", var.disk_size)
    disk_type       = lookup(each.value, "disk_type", var.disk_type)
    pricing_plan    = lookup(each.value, "pricing_plan", var.pricing_plan)

    dynamic "ip_configuration" {
      for_each = [lookup(each.value, "ip_configuration", {})]
      content {
        ipv4_enabled    = lookup(ip_configuration.value, "ipv4_enabled", null)
        private_network = lookup(ip_configuration.value, "private_network", null)

        dynamic "authorized_networks" {
          for_each = lookup(ip_configuration.value, "authorized_networks", [])
          content {
            expiration_time = lookup(authorized_networks.value, "expiration_time", null)
            name            = lookup(authorized_networks.value, "name", null)
            value           = lookup(authorized_networks.value, "value", null)
          }
        }
      }
    }

    dynamic "insights_config" {
      for_each = var.insights_config != null ? [var.insights_config] : []

      content {
        query_insights_enabled  = true
        query_plans_per_minute  = lookup(insights_config.value, "query_plans_per_minute", 5)
        query_string_length     = lookup(insights_config.value, "query_string_length", 1024)
        record_application_tags = lookup(insights_config.value, "record_application_tags", false)
        record_client_address   = lookup(insights_config.value, "record_client_address", false)
      }
    }

    dynamic "database_flags" {
      for_each = lookup(each.value, "database_flags", [])
      content {
        name  = lookup(database_flags.value, "name", null)
        value = lookup(database_flags.value, "value", null)
      }
    }

    dynamic "location_preference" {
      for_each = var.zone != null ? ["location_preference"] : []
      content {
        zone = var.zone
      }
    }
  }

  depends_on = [
    google_sql_database_instance.this
  ]

  lifecycle {
    ignore_changes = [
      settings[0].disk_size,
      settings[0].maintenance_window,
    ]
  }
}
