# Quick Start for VS Code

Karena platform folders (android/, ios/, dll) belum di-generate (Flutter tidak dijalankan di environment ini), ikuti langkah ini:

1. Install Flutter SDK jika belum: https://docs.flutter.dev/get-started/install
2. Buka terminal di folder project:
   ```bash
   cd klinik_romana_flutter
   flutter create .
   flutter pub get
   flutter run
   ```

Perintah `flutter create .` akan menambahkan folder android/, ios/, web/, dll tanpa menimpa kode di `lib/`.

Setelah itu aplikasi siap dijalankan dan di-build menjadi APK.

## Testing Case Study

Semua akun demo password: **123456**

Alur lengkap sudah terhubung via SQLite lokal sehingga dosen bisa menguji:
- Registrasi → Antrian → Triage → Pemeriksaan → Resep → Dispensing → Pembayaran
- Data konsisten antar role
- Stok obat berkurang setelah dispensing
- Status visit berubah sesuai tahap
