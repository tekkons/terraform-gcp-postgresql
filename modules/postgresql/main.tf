resource "google_sql_database_instance" "this" {
  project             = var.project
  region              = var.region
  name                = var.name
  database_version    = var.database_version
  deletion_protection = var.deletion_protection

  settings {
    tier                        = var.tier
    activation_policy           = var.activation_policy
    availability_type           = var.availability_type
    deletion_protection_enabled = var.deletion_protection_enabled

    disk_autoresize = var.disk_autoresize
    disk_size       = var.disk_size
    disk_type       = var.disk_type
    pricing_plan    = var.pricing_plan

    dynamic "backup_configuration" {
      for_each = [var.backup_configuration]
      content {
        enabled                        = lookup(backup_configuration.value, "enabled", true)
        start_time                     = lookup(backup_configuration.value, "start_time", null)
        location                       = lookup(backup_configuration.value, "location", null)
        transaction_log_retention_days = lookup(backup_configuration.value, "transaction_log_retention_days", null)
      }
    }

    dynamic "ip_configuration" {
      for_each = [var.ip_configuration]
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
      for_each = var.database_flags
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

    maintenance_window {
      day          = var.maintenance_window_day
      hour         = var.maintenance_window_hour
      update_track = var.maintenance_window_update_track
    }
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes = [
      settings[0].disk_size
    ]
  }
}

resource "google_sql_database" "this" {
  for_each = { for sql in var.databases : sql.db_name => sql }

  project         = var.project
  instance        = google_sql_database_instance.this.name
  name            = each.value["db_name"]
  charset         = lookup(each.value, "charset", null)
  collation       = lookup(each.value, "collation", null)
  deletion_policy = lookup(each.value, "deletion_policy", null)

  depends_on = [
    google_sql_database_instance.this
  ]

  lifecycle {
    prevent_destroy = true
  }
}

resource "random_password" "this" {
  for_each = { for sql in var.users : sql.user_name => sql }

  # keepers = {
  #   name = google_sql_database_instance.this.name
  # }

  length  = 16
  special = false
}

resource "google_sql_user" "this" {
  for_each = { for sql in var.users : sql.user_name => sql }

  project         = var.project
  instance        = google_sql_database_instance.this.name
  name            = each.value["user_name"]
  password        = each.value["random_password"] ? random_password.this[each.value["user_name"]].result : each.value.user_password
  deletion_policy = lookup(each.value, "user_deletion_policy", "ABANDON")

  depends_on = [
    google_sql_database_instance.this
  ]
}
