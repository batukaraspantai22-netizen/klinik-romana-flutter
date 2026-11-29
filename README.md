# Klinik Romana - Flutter Clinic Management System

Aplikasi manajemen klinik digital premium untuk Klinik Romana. Dibangun dengan Flutter, mendukung alur lengkap dari registrasi pasien hingga pembayaran, dengan data yang konsisten antar role.

## Fitur Utama

- **Role-based access**: Resepsionis, Perawat, Dokter, Farmasi, Kasir, Administrator
- **Alur pasien lengkap**:
  1. Registrasi pasien (Resepsionis)
  2. Pembuatan antrian
  3. Triage (Perawat)
  4. Pemeriksaan & diagnosis + resep (Dokter)
  5. Dispensing obat (Farmasi)
  6. Pembayaran (Kasir)
- **Persistensi data lokal** menggunakan SQLite (sqflite)
- **Desain premium** dengan tema navy + teal
- Akun demo siap pakai untuk testing

## Akun Demo (Password semua: `123456`)

| Role | Email |
|------|-------|
| Resepsionis | resepsionis@klinikromana.com |
| Perawat | perawat@klinikromana.com |
| Dokter | dokter@klinikromana.com |
| Farmasi | farmasi@klinikromana.com |
| Kasir | kasir@klinikromana.com |
| Admin | admin@klinikromana.com |

## Cara Menjalankan

### Prasyarat
- Flutter SDK (3.0+)
- VS Code dengan Flutter extension (opsional tapi recommended)
- Android Studio / Xcode untuk emulator, atau device fisik

### Langkah

1. Buka folder project ini di VS Code:
   ```bash
   code klinik_romana_flutter
   ```

2. Jalankan di terminal:
   ```bash
   flutter create .
   flutter pub get
   flutter run
   ```

3. Atau build APK:
   ```bash
   flutter build apk --release
   ```
   APK akan ada di `build/app/outputs/flutter-apk/app-release.apk`

## Alur Testing untuk Case Study Dosen

### Skenario 1: Pasien Baru End-to-End

1. Login sebagai **Resepsionis**
2. Klik "Registrasi Pasien" → isi nama, dll → Simpan
3. Klik pasien yang baru dibuat → otomatis dibuat kunjungan + nomor antrian
4. Logout

5. Login sebagai **Perawat**
6. Lihat pasien di antrian → klik "Triage" → isi tanda vital & keluhan → Selesaikan
7. Logout

8. Login sebagai **Dokter**
9. Lihat pasien siap periksa → klik "Periksa"
10. Isi diagnosis, rencana, pilih obat + dosis → "Sahkan Pemeriksaan"
11. Logout

12. Login sebagai **Farmasi**
13. Lihat resep pending → klik "Serahkan"
14. Logout

15. Login sebagai **Kasir**
16. Lihat tagihan → klik "Bayar" → lihat rincian total
17. Selesai

### Skenario 2: Cek Data Konsistensi

- Data pasien, status kunjungan, stok obat, dan invoice tersimpan di SQLite yang sama untuk semua role.
- Setelah dispensing, stok obat berkurang.
- Setelah pembayaran, status visit menjadi PAID.

## Struktur Project

```
lib/
├── main.dart                 # Entry point + routing
├── core/
│   ├── theme/                # Design system
│   └── database/             # SQLite helper + seed data
├── models/                   # Data models
├── providers/                # State management (Auth)
└── screens/
    ├── auth/
    ├── receptionist/
    ├── nurse/
    ├── doctor/
    ├── pharmacy/
    ├── cashier/
    └── admin/
```

## Catatan untuk Pengembangan Selanjutnya

Aplikasi ini adalah **prototype fungsional** yang sudah memenuhi kebutuhan testing alur utama. Untuk produksi:

- Tambahkan backend (Firebase / Supabase / custom API)
- Implementasi audit log lengkap
- FEFO/FIFO inventory yang lebih detail
- BPJS eligibility check
- Print/PDF untuk resep, invoice, rekam medis
- Role permission yang lebih granular
- Offline sync

## Design Direction

Menggunakan palet **Navy Blue (#0A2540)** + **Teal Accent (#00A896)** untuk kesan premium, modern, dan trustworthy healthcare SaaS. Typography clean dengan hierarchy yang kuat.

---

Dibuat untuk kebutuhan testing akademik dan digitalisasi proses klinik.
