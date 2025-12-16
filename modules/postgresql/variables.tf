variable "project" {}
variable "region" {}
variable "name" {}
variable "database_version" {}
variable "deletion_protection" {}
variable "disk_autoresize" {}
variable "disk_size" {}
variable "disk_type" {}
variable "pricing_plan" {}
variable "tier" {}
variable "activation_policy" {}
variable "availability_type" {}
variable "deletion_protection_enabled" {}
variable "backup_configuration" {}
variable "ip_configuration" {}
variable "insights_config" {}
variable "database_flags" {}
variable "zone" {}
variable "maintenance_window_day" {}
variable "maintenance_window_hour" {}
variable "maintenance_window_update_track" {}
variable "databases" {}
variable "users" {}
# Read replicas variables
variable "read_replicas" {
  default = []
}
variable "read_replica_deletion_protection" {
  default = false
}
variable "read_replica_deletion_protection_enabled" {
  default = false
}
