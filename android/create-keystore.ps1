# Script untuk membuat keystore secara otomatis
# Pastikan Anda sudah menginstall Java JDK

Write-Host "Membuat keystore untuk signing release..." -ForegroundColor Green

$keystorePath = "upload-keystore.jks"
$alias = "upload"
$password = "android"
$validity = "10000"

# Informasi default (bisa diubah sesuai kebutuhan)
$name = "MUA App"
$org = "MUA"
$city = "Jakarta"
$state = "Jakarta"
$country = "ID"

# Perintah untuk membuat keystore
$dname = "CN=$name, OU=$org, O=$org, L=$city, ST=$state, C=$country"

Write-Host "Membuat keystore dengan informasi:" -ForegroundColor Yellow
Write-Host "  Name: $name"
Write-Host "  Organization: $org"
Write-Host "  Location: $city, $state, $country"
Write-Host ""

# Buat keystore dengan input otomatis
$input = @"
$password
$password
$name
$org
$org
$city
$state
$country
yes
"@

$input | keytool -genkey -v -keystore $keystorePath -keyalg RSA -keysize 2048 -validity $validity -alias $alias -storepass $password -keypass $password -dname $dname

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "Keystore berhasil dibuat!" -ForegroundColor Green
    Write-Host "File: $keystorePath" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Sekarang jalankan:" -ForegroundColor Yellow
    Write-Host "  flutter clean" -ForegroundColor White
    Write-Host "  flutter build appbundle --release" -ForegroundColor White
} else {
    Write-Host ""
    Write-Host "Gagal membuat keystore. Coba jalankan secara manual:" -ForegroundColor Red
    Write-Host "  keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload" -ForegroundColor Yellow
}

