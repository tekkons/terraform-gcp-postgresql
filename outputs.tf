output "demo_project_users" {
  value     = module.demo_project.db_users
  sensitive = true
}
