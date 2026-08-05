$ErrorActionPreference = 'Stop'

$KeycloakUrl = if ($env:KEYCLOAK_URL) { $env:KEYCLOAK_URL } else { 'http://localhost:8180' }
$AdminUser = if ($env:KEYCLOAK_ADMIN) { $env:KEYCLOAK_ADMIN } else { 'admin' }
$AdminPassword = if ($env:KEYCLOAK_ADMIN_PASSWORD) { $env:KEYCLOAK_ADMIN_PASSWORD } else { 'admin' }
$RealmName = 'yuumi'

$tokenResponse = curl.exe -s -X POST "$KeycloakUrl/realms/master/protocol/openid-connect/token" `
  -H 'Content-Type: application/x-www-form-urlencoded' `
  -d "username=$AdminUser" `
  -d "password=$AdminPassword" `
  -d 'grant_type=password' `
  -d 'client_id=admin-cli'

$token = ($tokenResponse | ConvertFrom-Json).access_token
if (-not $token) {
  throw "Failed to obtain Keycloak admin token: $tokenResponse"
}

$existingRealmStatus = curl.exe -s -o NUL -w '%{http_code}' "$KeycloakUrl/realms/$RealmName"
if ($existingRealmStatus -eq '200') {
  Write-Host "Realm '$RealmName' already exists - skipping realm import."
  exit 0
}

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$realmFile = Join-Path $scriptDir 'yuumi-realm.json'

if (-not (Test-Path $realmFile)) {
  throw "Realm file not found: $realmFile"
}

Write-Host "Creating realm '$RealmName' from $realmFile ..."
$response = curl.exe -s -w "`nHTTP_STATUS:%{http_code}" -X POST "$KeycloakUrl/admin/realms" `
  -H "Authorization: Bearer $token" `
  -H 'Content-Type: application/json' `
  --data-binary "@$realmFile"

if ($response -notmatch 'HTTP_STATUS:201') {
  throw "Realm creation failed:`n$response"
}

Write-Host "Realm '$RealmName' created with client yuumi-admin and test user merchant (password: merchant)."
