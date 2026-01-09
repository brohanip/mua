# Cara Membuat Keystore untuk Signing Release

## Langkah-langkah:

1. **Buka terminal/command prompt** di folder `android`

2. **Jalankan perintah berikut** untuk membuat keystore:
   ```bash
   keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

3. **Isi informasi yang diminta:**
   - **Password keystore**: Masukkan password (contoh: `android` atau password Anda sendiri)
   - **Konfirmasi password**: Masukkan password yang sama
   - **Nama lengkap**: Nama Anda atau nama organisasi
   - **Unit organisasi**: (bisa dikosongkan dengan menekan Enter)
   - **Organisasi**: Nama organisasi/bisnis Anda
   - **Kota**: Nama kota
   - **Provinsi**: Nama provinsi
   - **Kode negara**: ID (untuk Indonesia) atau kode negara 2 huruf lainnya

4. **Konfirmasi**: Ketik `yes` untuk konfirmasi

5. **Update password di key.properties** (jika menggunakan password berbeda dari `android`):
   - Buka file `android/key.properties`
   - Ganti `storePassword` dan `keyPassword` dengan password yang Anda buat

## Catatan Penting:
- **Simpan keystore dengan aman!** File `upload-keystore.jks` sangat penting dan tidak bisa dibuat ulang
- Jika kehilangan keystore, Anda tidak bisa update aplikasi di Play Store
- Backup keystore di tempat yang aman
- Jangan commit keystore ke repository Git (sudah ada di .gitignore)

## Setelah keystore dibuat:
Jalankan build ulang:
```bash
flutter clean
flutter build appbundle --release
```

File AAB yang baru akan ditandatangani dengan keystore release.

