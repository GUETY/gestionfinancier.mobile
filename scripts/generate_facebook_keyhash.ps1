<#
Generate Facebook Android key hash for debug or custom keystore.

Usage examples:
  # default (debug keystore)
  .\generate_facebook_keyhash.ps1

  # custom keystore
  .\generate_facebook_keyhash.ps1 -KeystorePath "C:\path\to\my\keystore.jks" -Alias myalias -StorePass mypass

Requires: keytool (JDK) and openssl in PATH.
#>

param(
    [string]$KeystorePath = "$env:USERPROFILE\.android\debug.keystore",
    [string]$Alias = "androiddebugkey",
    [string]$StorePass = "android"
)

function Abort($msg){ Write-Error $msg; exit 1 }

if (-not (Get-Command keytool -ErrorAction SilentlyContinue)) { Abort "keytool introuvable. Installez le JDK et ajoutez keytool au PATH." }
if (-not (Get-Command openssl -ErrorAction SilentlyContinue)) { Abort "openssl introuvable. Installez OpenSSL et ajoutez openssl au PATH." }

if (-not (Test-Path $KeystorePath)) { Abort "Keystore non trouvé: $KeystorePath" }

Write-Output "Using keystore: $KeystorePath"

# Export cert and compute base64-encoded SHA1 (Facebook key hash)
$export = & keytool -exportcert -alias $Alias -keystore $KeystorePath -storepass $StorePass -rfc 2>&1
if ($LASTEXITCODE -ne 0) { Abort "keytool failed: $export" }

$hash = $export | & openssl sha1 -binary | & openssl base64
if ($LASTEXITCODE -ne 0 -or -not $hash) { Abort "openssl failed to compute hash." }

Write-Host "Facebook Android key hash:" -ForegroundColor Green
Write-Host $hash
