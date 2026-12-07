# Secure CI/CD Infrastructure Project

This project deploys a small security-focused web stack with Terraform and Docker. Nginx is the only service exposed to the host. It reverse-proxies requests to a non-root Python application over a private, user-defined Docker network.

The repository supports both the Terraform & Docker IaC assignment and the CI/CD Pipeline Integration project for CIS4930.

## Architecture

```text
Client -> 127.0.0.1:8080 -> Nginx proxy -> app:8000
                              |              |
                              + secure-cicd-network
```

- `secure-cicd-nginx`: public entry point with a bind-mounted configuration and security headers.
- `secure-cicd-app`: private Python service with `/` and `/health` endpoints; it runs as a non-root user.
- `secure-cicd-network`: Terraform-managed Docker network used for name-based service discovery.
- `nginx.conf`: read-only bind mount that demonstrates configuration management.

## Deploy and test locally

Prerequisites: Docker Desktop and Terraform 1.6 or newer.

```bash
docker build -t secure-cicd-app:latest .
terraform init
terraform fmt -check
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

Verify the running infrastructure:

```bash
docker ps --filter name=secure-cicd
docker network inspect secure-cicd-network
sh test.sh
terraform plan -detailed-exitcode
```

On Windows PowerShell, run `./test.ps1` instead of `sh test.sh`. A successful second plan exits with code `0` and reports `No changes`.

Remove the infrastructure after collecting evidence:

```bash
terraform destroy -auto-approve
```

## Automated CI/CD pipeline

`.github/workflows/cicd.yml` runs automatically for pushes and pull requests to `main`, and it also supports manual runs. The job:

1. checks out the repository;
2. builds the application image;
3. initializes and validates Terraform;
4. plans and applies the two-container deployment;
5. verifies networking, application health, and Nginx security headers;
6. confirms that a second Terraform plan has no changes; and
7. destroys the temporary infrastructure even if a verification step fails.

No cloud credentials or saved secrets are required because the pipeline uses the Docker engine on the GitHub-hosted runner.
