output "api_url" {
  description = "The Cloud Run URL of the API."
  value       = google_cloud_run_v2_service.api.uri
}

output "site_url" {
  description = "The Firebase Hosting site."
  value       = "https://${google_firebase_hosting_site.default.site_id}.web.app"
}

output "image" {
  description = "Where to push the backend image."
  value       = local.image
}

output "db_connection_name" {
  description = "For cloud-sql-proxy, to run migrations or pg_restore from a laptop."
  value       = google_sql_database_instance.main.connection_name
}

output "workload_identity_provider" {
  description = "For google-github-actions/auth: workload_identity_provider."
  value       = google_iam_workload_identity_pool_provider.github.name
}

output "deployer_service_account" {
  description = "For google-github-actions/auth: service_account."
  value       = google_service_account.deployer.email
}
