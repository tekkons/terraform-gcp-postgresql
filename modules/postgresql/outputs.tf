output "private_ip_address" {
  value = google_sql_database_instance.this.private_ip_address
}

output "public_ip_address" {
  value = google_sql_database_instance.this.public_ip_address
}

output "db_users" {
  value = [for user in google_sql_user.this : {
    name     = user.name
    password = user.password
  }]
  sensitive = true
}
