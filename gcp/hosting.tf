# The frontend: Firebase Hosting instead of S3 + CloudFront. CDN and a
# managed certificate are included; the free plan is 10 GB stored and
# 360 MB a day out. The files are deployed with the Firebase CLI
# (firebase.json): Terraform owns the site, not its contents.

resource "google_firebase_project" "this" {
  provider = google-beta
  project  = var.project_id

  depends_on = [google_project_service.this]
}

# The default site, <project_id>.web.app. firebase.json rewrites /api/** to
# the Cloud Run service: one origin and no CORS, as CloudFront did in lab 4.
resource "google_firebase_hosting_site" "default" {
  provider = google-beta
  project  = google_firebase_project.this.project
  site_id  = var.project_id
}
