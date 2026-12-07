resource "docker_network" "secure_app" {
  name = "secure-cicd-network"
}

resource "docker_image" "app" {
  name         = "secure-cicd-app:latest"
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_container" "app" {
  name  = "secure-cicd-app"
  image = docker_image.app.image_id

  networks_advanced {
    name    = docker_network.secure_app.name
    aliases = ["app"]
  }

  healthcheck {
    test         = ["CMD", "python", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/health')"]
    interval     = "10s"
    timeout      = "3s"
    retries      = 3
    start_period = "2s"
  }
}

resource "docker_container" "nginx" {
  name  = "secure-cicd-nginx"
  image = docker_image.nginx.image_id

  networks_advanced {
    name    = docker_network.secure_app.name
    aliases = ["web"]
  }

  ports {
    internal = 80
    external = 8080
    ip       = "127.0.0.1"
  }

  volumes {
    host_path      = abspath("${path.module}/nginx.conf")
    container_path = "/etc/nginx/conf.d/default.conf"
    read_only      = true
  }

  healthcheck {
    test         = ["CMD", "wget", "-qO-", "http://127.0.0.1/health"]
    interval     = "10s"
    timeout      = "3s"
    retries      = 3
    start_period = "2s"
  }

  depends_on = [docker_container.app]
}
