output "application_url" {
  description = "Host URL exposed by the Nginx reverse proxy."
  value       = "http://127.0.0.1:8080"
}

output "deployment_summary" {
  description = "Names of the Terraform-managed runtime resources."
  value = {
    network     = docker_network.secure_app.name
    application = docker_container.app.name
    proxy       = docker_container.nginx.name
  }
}
