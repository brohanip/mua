# Cara Menambahkan Icon Aplikasi

## Langkah-langkah:

1. **Siapkan icon Anda**
   - Buat icon dengan ukuran **1024x1024 pixels**
   - Format: PNG dengan background transparan (disarankan)
   - Nama file: `app_icon.png`
   - Simpan di folder ini: `assets/icon/app_icon.png`

2. **Generate icon**
   Setelah icon Anda siap, jalankan perintah berikut:
   ```bash
   flutter pub get
   flutter pub run flutter_launcher_icons
   ```

3. **Rebuild aplikasi**
   ```bash
   flutter clean
   flutter run
   ```

## Catatan:
- Icon akan otomatis di-generate untuk semua ukuran yang dibutuhkan (Android & iOS)
- Background adaptive icon menggunakan warna ungu (#B980F0) sesuai tema aplikasi
- Pastikan icon Anda memiliki kontras yang baik agar terlihat jelas di berbagai background

