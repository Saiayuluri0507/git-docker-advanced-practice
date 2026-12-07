$ErrorActionPreference = "Stop"

$health = Invoke-RestMethod -Uri "http://127.0.0.1:8080/health" -TimeoutSec 10
if ($health.status -ne "healthy") {
    throw "Unexpected health response: $($health | ConvertTo-Json -Compress)"
}

$headers = Invoke-WebRequest -Uri "http://127.0.0.1:8080/" -TimeoutSec 10
if ($headers.Headers["X-Content-Type-Options"] -ne "nosniff") {
    throw "Nginx security header is missing."
}

Write-Output "PASS: Nginx reached the application by container name."
Write-Output "PASS: /health returned status=$($health.status)."
Write-Output "PASS: Nginx returned the X-Content-Type-Options security header."
