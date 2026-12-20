# Creates the Google Play upload key and android/key.properties.
# The password is typed by you here; it is never printed or sent anywhere.
# Run once:  powershell -ExecutionPolicy Bypass -File tool\make_upload_key.ps1

$ErrorActionPreference = 'Stop'
$jks = Join-Path $HOME 'tailorbook-upload.jks'
$props = Join-Path $PSScriptRoot '..\android\key.properties'
$keytool = 'C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe'

if (Test-Path $jks) { Write-Host "Key already exists: $jks (nothing changed)"; exit 1 }

function Read-Plain([string]$prompt) {
    $s = Read-Host $prompt -AsSecureString
    [Runtime.InteropServices.Marshal]::PtrToStringAuto(
        [Runtime.InteropServices.Marshal]::SecureStringToBSTR($s))
}

do {
    $p1 = Read-Plain 'Naya password (kam az kam 8 harf)'
    $p2 = Read-Plain 'Dobara wahi password'
    if ($p1 -ne $p2) { Write-Host 'Dono password mukhtalif hain, dobara.' }
    elseif ($p1.Length -lt 8) { Write-Host 'Kam az kam 8 harf.'; $p1 = $null }
} until ($p1 -and $p1 -eq $p2)

$env:TB_UPLOAD_PASS = $p1
& $keytool -genkeypair -keystore $jks -alias upload -keyalg RSA -keysize 4096 `
    -validity 10000 -storetype PKCS12 -dname 'CN=TailorBook, O=TailorBook, C=PK' `
    -storepass:env TB_UPLOAD_PASS -keypass:env TB_UPLOAD_PASS
Remove-Item Env:TB_UPLOAD_PASS
if ($LASTEXITCODE -ne 0) { throw 'keytool failed' }

$store = $jks -replace '\\', '/'
@"
storePassword=$p1
keyPassword=$p1
keyAlias=upload
storeFile=$store
"@ | Set-Content -Path $props -Encoding ascii

Write-Host ''
Write-Host "Ban gayi: $jks"
Write-Host "Aur:      $((Resolve-Path $props).Path)"
Write-Host 'In dono files + password ka backup USB aur Google Drive par rakhein.'
