# Cloud SQL for PostgreSQL: the counterpart of the RDS instance in
# infra/backend-ecs.yaml. Unlike Aurora it never pauses: it bills by the hour
# until db_activation_policy = "NEVER" (or terraform destroy).

resource "google_sql_database_instance" "main" {
  name             = "${var.project_name}-db"
  database_version = "POSTGRES_17"
  region           = var.region

  # Students tear this down at the end of the lab; production would keep true.
  deletion_protection = false

  settings {
    tier              = var.db_tier
    edition           = "ENTERPRISE" # db-f1-micro exists only in Enterprise
    availability_type = "ZONAL"
    activation_policy = var.db_activation_policy
    disk_type         = "PD_SSD"
    disk_size         = var.db_disk_gb
    disk_autoresize   = false

    backup_configuration {
      enabled = false # 7 days of backups would add to the bill; pg_dump is the backup here
    }

    ip_configuration {
      # A public IP with no authorized networks: nothing reaches it directly.
      # Cloud Run connects through the Cloud SQL connector (IAM-checked, TLS).
      ipv4_enabled = true
      ssl_mode     = "ENCRYPTED_ONLY"
    }

    user_labels = {
      project_name = var.project_name
    }
  }

  depends_on = [google_project_service.this]
}

resource "google_sql_database" "app" {
  name     = "peach"
  instance = google_sql_database_instance.main.name
}

# Generated here, stored in Secret Manager, never in the repository.
# No special characters: the URL goes through alembic's configparser.
resource "random_password" "db" {
  length  = 32
  special = false
}

resource "google_sql_user" "app" {
  name     = "peach"
  instance = google_sql_database_instance.main.name
  password = random_password.db.result
}

# The whole URL is the secret, so the API reads one variable as on AWS.
# Cloud Run mounts the instance's socket under /cloudsql/<connection name>.
resource "google_secret_manager_secret" "database_url" {
  secret_id = "${var.project_name}-database-url"

  replication {
    auto {}
  }

  depends_on = [google_project_service.this]
}

resource "google_secret_manager_secret_version" "database_url" {
  secret = google_secret_manager_secret.database_url.id
  secret_data = format(
    "postgresql+asyncpg://%s:%s@/%s?host=/cloudsql/%s",
    google_sql_user.app.name,
    random_password.db.result,
    google_sql_database.app.name,
    google_sql_database_instance.main.connection_name,
  )
}
