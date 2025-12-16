module "demo_project" {
  source = "./modules/postgresql"

  depends_on = [module.vpc_peering, google_project_service.enable_apis]

  name                = "demo-project-primary"
  project             = var.project
  region              = var.region
  database_version    = "POSTGRES_16"
  deletion_protection = true

  # Master configurations
  tier                        = "db-custom-2-8192"
  zone                        = var.zone
  activation_policy           = "ALWAYS"
  availability_type           = "ZONAL"
  deletion_protection_enabled = true

  disk_autoresize = true
  disk_size       = 16
  disk_type       = "PD_SSD"
  pricing_plan    = "PER_USE"

  maintenance_window_day          = "4"
  maintenance_window_hour         = "12"
  maintenance_window_update_track = "stable"

  database_flags = [
    { name = "autovacuum", value = "off" },
    { name = "log_min_duration_statement", value = "500" },
    { name = "shared_buffers", value = "524288" },
    { name = "work_mem", value = "6144" },
    { name = "huge_pages", value = "off" },
    { name = "wal_buffers", value = "16384" },
    { name = "max_wal_size", value = "2048" },
    { name = "min_wal_size", value = "1024" },
    { name = "effective_io_concurrency", value = "200" },
    { name = "maintenance_work_mem", value = "131072" },
    { name = "random_page_cost", value = "1.1" }
  ]

  insights_config = {
    query_plans_per_minute = 5
  }

  ip_configuration = {
    ipv4_enabled    = true
    private_network = google_compute_network.this.id

    authorized_networks = [
      { name = "PUBLIC_NETWORK", value = "203.0.113.0/24" },
      { name = "VPN_NETWORK", value = "198.51.100.254/32" }
    ]
  }

  backup_configuration = {
    enabled    = true
    start_time = "02:30"
    location   = "eu"
  }

  # Read replicas configuration
  read_replica_deletion_protection_enabled = true

  read_replicas = [
    {
      name              = "demo-project-replica-1"
      database_version  = "POSTGRES_16"
      tier              = "db-custom-2-8192"
      zone              = "${var.zone}"
      activation_policy = "ALWAYS"
      availability_type = "ZONAL"
      disk_autoresize   = true
      disk_size         = 16
      disk_type         = "PD_HDD"
      pricing_plan      = "PER_USE"

      database_flags = [
        { name = "autovacuum", value = "off" },
        { name = "log_min_duration_statement", value = "500" },
        { name = "shared_buffers", value = "524288" },
        { name = "work_mem", value = "6144" },
        { name = "huge_pages", value = "off" },
        { name = "wal_buffers", value = "16384" },
        { name = "max_wal_size", value = "2048" },
        { name = "min_wal_size", value = "1024" },
        { name = "effective_io_concurrency", value = "200" },
        { name = "maintenance_work_mem", value = "131072" },
        { name = "random_page_cost", value = "1.1" }
      ]

      ip_configuration = {
        ipv4_enabled    = true
        private_network = google_compute_network.this.id

        authorized_networks = [
          { name = "PUBLIC_NETWORK", value = "203.0.113.0/24" },
          { name = "VPN_NETWORK", value = "198.51.100.254/32" }
        ]
      }
    }
  ]

  databases = [
    {
      db_name         = "demo-project"
      charset         = "UTF8"
      collation       = "en_US.UTF8"
      deletion_policy = "ABANDON"
    }
  ]

  users = [
    {
      user_name       = "demo-project-prod"
      random_password = true
    }
  ]
}
